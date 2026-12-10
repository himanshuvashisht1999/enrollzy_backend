<?php

namespace App\Support\Mail;

use RuntimeException;

/**
 * 5 Dec 2026: a small IMAP client for Gmail (the PHP imap extension is not available on PHP 8.4), over TLS on imap.gmail.com:993.
 * Login with the staff member's Gmail address + Google app password. Reads folders, searches (Gmail's own search syntax through
 * X-GM-RAW), lists headers, fetches one whole message, marks as read. Nothing is stored: every page asks Gmail directly.
 */
class GmailImap
{
    private $stream;
    private int $tag = 0;
    /** literal blocks of the last response; the response lines hold "\x00{n}\x00" where each one was */
    private array $literals = [];

    public function __construct(private string $email, private string $password, private string $server = 'ssl://imap.gmail.com:993')
    {
    }

    public function connect(): self
    {
        $ctx = stream_context_create(['ssl' => ['verify_peer' => true, 'verify_peer_name' => true, 'SNI_enabled' => true]]);
        $this->stream = @stream_socket_client($this->server, $errno, $errstr, 15, STREAM_CLIENT_CONNECT, $ctx);
        if (!$this->stream) throw new RuntimeException('Could not reach Gmail (' . ($errstr ?: 'network') . '). Please try again.');
        stream_set_timeout($this->stream, 30);
        $greeting = fgets($this->stream);
        if ($greeting === false || !str_starts_with($greeting, '* OK')) throw new RuntimeException('Gmail did not answer as expected.');
        [$ok, , $last] = $this->command('LOGIN ' . $this->quote($this->email) . ' ' . $this->quote($this->password));
        if (!$ok) {
            throw new MailAuthException(str_contains(strtolower($last), 'application-specific') || str_contains(strtolower($last), 'invalid credentials')
                ? 'Gmail refused the login. Check the Gmail address and the 16-letter app password (2-Step Verification must be on).'
                : 'Gmail refused the login: ' . trim(preg_replace('/^\S+\s+NO\s+/i', '', $last)));
        }
        return $this;
    }

    public function logout(): void
    {
        if ($this->stream) {
            rescue(fn () => $this->command('LOGOUT'), null, false);
            @fclose($this->stream);
            $this->stream = null;
        }
    }

    public function __destruct()
    {
        $this->logout();
    }

    /** Folders as [name => ['label' => ..., 'role' => inbox|sent|drafts|starred|spam|trash|all|important|null]] */
    public function folders(): array
    {
        [, $lines] = $this->command('LIST "" "*"');
        $out = [];
        foreach ($lines as $l) {
            if (!preg_match('/^\* LIST \(([^)]*)\) (?:"[^"]*"|NIL) (.+)$/', $l, $m)) continue;
            $flags = strtolower($m[1]);
            if (str_contains($flags, '\\noselect')) continue;
            $name = $this->unquote(trim($m[2]));
            $role = null;
            foreach (['inbox' => '\\inbox', 'sent' => '\\sent', 'drafts' => '\\drafts', 'starred' => '\\flagged', 'spam' => '\\junk', 'trash' => '\\trash', 'all' => '\\all', 'important' => '\\important'] as $r => $f) {
                if (str_contains($flags, $f)) $role = $r;
            }
            if (strtoupper($name) === 'INBOX') $role = 'inbox';
            $label = rescue(fn () => mb_convert_encoding($name, 'UTF-8', 'UTF7-IMAP'), $name, false) ?: $name;
            $out[$name] = ['label' => preg_replace('#^\[Gmail\]/#', '', $label), 'role' => $role];
        }
        return $out;
    }

    /** Open a folder; read-only unless $write (marking as read needs write). Returns the message count. */
    public function open(string $folder, bool $write = false): int
    {
        [$ok, $lines, $last] = $this->command(($write ? 'SELECT ' : 'EXAMINE ') . $this->quote($folder));
        if (!$ok) throw new RuntimeException('Gmail could not open this folder (' . trim($last) . ').');
        foreach ($lines as $l) if (preg_match('/^\* (\d+) EXISTS/', $l, $m)) return (int) $m[1];
        return 0;
    }

    /** Message UIDs, newest first; $query uses Gmail's search box syntax (from:, subject:, has:attachment ...). */
    public function search(?string $query = null): array
    {
        $cmd = $query !== null && trim($query) !== '' ? 'UID SEARCH X-GM-RAW ' . $this->quote(trim($query)) : 'UID SEARCH ALL';
        [$ok, $lines] = $this->command($cmd);
        if (!$ok) return [];
        $uids = [];
        foreach ($lines as $l) if (preg_match('/^\* SEARCH ?(.*)$/', $l, $m)) $uids = array_merge($uids, array_filter(array_map('intval', preg_split('/\s+/', trim($m[1])))));
        rsort($uids);
        return $uids;
    }

    /** Header summaries for these UIDs (in the given order). */
    public function summaries(array $uids): array
    {
        if (!$uids) return [];
        [, $lines] = $this->command('UID FETCH ' . implode(',', array_map('intval', $uids)) . ' (UID FLAGS INTERNALDATE RFC822.SIZE BODYSTRUCTURE BODY.PEEK[HEADER.FIELDS (FROM TO CC SUBJECT DATE MESSAGE-ID)])');
        $byUid = [];
        foreach ($lines as $l) {
            if (!preg_match('/^\* \d+ FETCH \(/', $l) || !preg_match('/\bUID (\d+)/', $l, $u)) continue;
            preg_match('/\bFLAGS \(([^)]*)\)/', $l, $f);
            preg_match('/\bINTERNALDATE "([^"]+)"/', $l, $d);
            preg_match('/\bRFC822\.SIZE (\d+)/', $l, $s);
            $head = '';
            if (preg_match('/BODY\[HEADER\.FIELDS[^\]]*\] \x00(\d+)\x00/', $l, $h)) $head = $this->literals[(int) $h[1]] ?? '';
            $headers = MimeMessage::parseHeaders($head);
            $flags = strtolower($f[1] ?? '');
            $byUid[(int) $u[1]] = [
                'uid' => (int) $u[1],
                'from' => MimeMessage::addresses($headers['from'] ?? ''),
                'to' => MimeMessage::addresses($headers['to'] ?? ''),
                'subject' => $headers['subject'] ?? '',
                'date' => isset($d[1]) ? rescue(fn () => \Carbon\Carbon::parse($d[1])->setTimezone(config('app.timezone')), null, false) : null,
                'size' => (int) ($s[1] ?? 0),
                'seen' => str_contains($flags, '\\seen'),
                'flagged' => str_contains($flags, '\\flagged'),
                'attachment' => (bool) preg_match('/"(?:attachment|ATTACHMENT)"/', $l),
                'message_id' => trim($headers['message-id'] ?? ''),
            ];
        }
        return array_values(array_filter(array_map(fn ($u) => $byUid[(int) $u] ?? null, $uids)));
    }

    /** The whole message (raw RFC 822), or null. */
    public function raw(int $uid): ?string
    {
        [$ok, $lines] = $this->command('UID FETCH ' . $uid . ' (UID BODY.PEEK[])');
        if (!$ok) return null;
        foreach ($lines as $l) {
            if (preg_match('/BODY\[\] \x00(\d+)\x00/', $l, $m)) return $this->literals[(int) $m[1]] ?? null;
        }
        return null;
    }

    /** Mark as read (folder opened with $write = true). */
    public function markSeen(int $uid): void
    {
        $this->command('UID STORE ' . $uid . ' +FLAGS.SILENT (\\Seen)');
    }

    /**
     * Send one command and read up to its tagged answer. Literals ({n} + n bytes) are kept aside in $this->literals and marked in
     * the line as "\x00<index>\x00". Returns [ok, untagged lines, tagged line].
     */
    private function command(string $cmd): array
    {
        if (!$this->stream) throw new RuntimeException('Not connected to Gmail.');
        $tag = 'E' . (++$this->tag);
        fwrite($this->stream, $tag . ' ' . $cmd . "\r\n");
        $this->literals = [];
        $lines = [];
        $current = '';
        while (true) {
            $line = fgets($this->stream);
            if ($line === false) {
                $meta = stream_get_meta_data($this->stream);
                throw new RuntimeException($meta['timed_out'] ? 'Gmail took too long to answer.' : 'The Gmail connection was closed.');
            }
            if (preg_match('/\{(\d+)\}\r\n$/', $line, $m)) {
                $current .= substr($line, 0, -strlen($m[0]));
                $want = (int) $m[1];
                $data = '';
                while (strlen($data) < $want) {
                    $chunk = fread($this->stream, min(65536, $want - strlen($data)));
                    if ($chunk === false || $chunk === '') throw new RuntimeException('The Gmail connection was closed while reading a message.');
                    $data .= $chunk;
                }
                $this->literals[] = $data;
                $current .= "\x00" . (count($this->literals) - 1) . "\x00";
                continue;   // the rest of this response line follows
            }
            $current .= rtrim($line, "\r\n");
            if (str_starts_with($current, $tag . ' ')) {
                return [(bool) preg_match('/^' . $tag . ' OK/i', $current), $lines, $current];
            }
            $lines[] = $current;
            $current = '';
        }
    }

    private function quote(string $s): string
    {
        // no line breaks: a search text or folder name must never become a second IMAP command (an admin's read-only view could
        // otherwise delete or move a staff member's mail)
        $s = str_replace(["\r", "\n", "\0"], ' ', $s);
        return '"' . str_replace(['\\', '"'], ['\\\\', '\\"'], $s) . '"';
    }

    private function unquote(string $s): string
    {
        if (strlen($s) >= 2 && $s[0] === '"' && substr($s, -1) === '"') $s = stripcslashes(substr($s, 1, -1));
        return $s;
    }
}
