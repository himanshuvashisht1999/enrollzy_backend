<?php

namespace App\Support\Mail;

/**
 * 5 Dec 2026: reads one raw email (RFC 822 / MIME): headers, the text and HTML bodies, inline images and attachments.
 * Handles multipart (mixed / alternative / related), base64, quoted-printable, any charset (converted to UTF-8), encoded
 * header words and RFC 2231 file names.
 */
class MimeMessage
{
    public array $headers = [];
    public string $text = '';
    public string $html = '';
    /** [['part' => '1.2', 'name' => ..., 'mime' => ..., 'size' => bytes, 'cid' => ..., 'inline' => bool, 'data' => decoded bytes]] */
    public array $attachments = [];

    public static function parse(string $raw): self
    {
        $m = new self();
        [$head, $body] = self::split($raw);
        $m->headers = self::parseHeaders($head);
        $m->walk($m->headers, $head, $body, '1');
        // inline images (cid:) shown in the HTML as data: addresses (small ones only)
        foreach ($m->attachments as $a) {
            if ($a['cid'] && $a['size'] <= 3 * 1024 * 1024 && str_starts_with($a['mime'], 'image/')) {
                $m->html = str_ireplace('cid:' . $a['cid'], 'data:' . $a['mime'] . ';base64,' . base64_encode($a['data']), $m->html);
            }
        }
        return $m;
    }

    public function header(string $name): string
    {
        return $this->headers[strtolower($name)] ?? '';
    }

    /** Visible attachments (not the inline images already shown in the HTML). */
    public function files(): array
    {
        return array_values(array_filter($this->attachments, fn ($a) => !($a['inline'] && $a['cid'] && str_starts_with($a['mime'], 'image/') && str_contains($this->html, 'data:' . $a['mime']))));
    }

    public function attachment(string $part): ?array
    {
        foreach ($this->attachments as $a) if ($a['part'] === $part) return $a;
        return null;
    }

    private function walk(array $headers, string $head, string $body, string $part): void
    {
        [$type, $params] = self::contentType($headers['content-type'] ?? 'text/plain');
        $disposition = strtolower(trim(explode(';', $headers['content-disposition'] ?? '')[0]));
        $name = self::filename($headers);

        if (str_starts_with($type, 'multipart/') && !empty($params['boundary'])) {
            $parts = self::splitMultipart($body, $params['boundary']);
            foreach ($parts as $i => $p) {
                [$ph, $pb] = self::split($p);
                $this->walk(self::parseHeaders($ph), $ph, $pb, $part . '.' . ($i + 1));
            }
            return;
        }

        $data = self::decodeBody($body, $headers['content-transfer-encoding'] ?? '');
        $isText = in_array($type, ['text/plain', 'text/html'], true);
        if ($isText && $disposition !== 'attachment' && $name === '') {
            $text = self::toUtf8($data, $params['charset'] ?? '');
            if ($type === 'text/html') $this->html .= $text;
            else $this->text .= ($this->text !== '' ? "\n\n" : '') . $text;
            return;
        }
        if ($type === 'message/rfc822' && $name === '') $name = 'attached-message.eml';
        $cid = trim($headers['content-id'] ?? '', " <>\t");
        $this->attachments[] = [
            'part' => $part, 'name' => $name !== '' ? $name : ('attachment-' . str_replace('.', '-', $part) . self::extFor($type)),
            'mime' => $type ?: 'application/octet-stream', 'size' => strlen($data), 'cid' => $cid,
            'inline' => $disposition === 'inline' || ($disposition === '' && $cid !== ''), 'data' => $data,
        ];
    }

    /** [head, body] of a message or part */
    public static function split(string $raw): array
    {
        $raw = ltrim($raw, "\r\n");
        $pos = strpos($raw, "\r\n\r\n");
        $len = 4;
        $alt = strpos($raw, "\n\n");
        if ($pos === false || ($alt !== false && $alt < $pos)) { $pos = $alt; $len = 2; }
        if ($pos === false) return [$raw, ''];
        return [substr($raw, 0, $pos), substr($raw, $pos + $len)];
    }

    /** lower-case name => decoded value (first occurrence; Received etc. are not needed) */
    public static function parseHeaders(string $head): array
    {
        $head = preg_replace("/\r?\n[ \t]+/", ' ', $head);
        $out = [];
        foreach (preg_split("/\r?\n/", $head) as $line) {
            if (!str_contains($line, ':')) continue;
            [$k, $v] = explode(':', $line, 2);
            $k = strtolower(trim($k));
            if ($k === '' || isset($out[$k])) continue;
            $out[$k] = in_array($k, ['content-type', 'content-disposition', 'content-transfer-encoding', 'content-id', 'message-id', 'references', 'in-reply-to'], true)
                ? trim($v) : self::decodeWords(trim($v));
        }
        return $out;
    }

    /** "Name <a@b>, c@d" -> [['name' => 'Name', 'email' => 'a@b'], ['name' => '', 'email' => 'c@d']] */
    public static function addresses(string $value): array
    {
        $out = [];
        preg_match_all('/(?:"?([^"<,]*?)"?\s*<([^>]+)>)|([^\s,<>"]+@[^\s,<>"]+)/u', $value, $mm, PREG_SET_ORDER);
        foreach ($mm as $m) {
            $email = strtolower(trim($m[2] ?? '') ?: trim($m[3] ?? ''));
            if ($email === '' || !str_contains($email, '@')) continue;
            $out[] = ['name' => trim($m[1] ?? '', " \t\"'"), 'email' => $email];
        }
        return $out;
    }

    public static function decodeWords(string $v): string
    {
        if (!str_contains($v, '=?')) return $v;
        $d = function_exists('iconv_mime_decode') ? @iconv_mime_decode($v, ICONV_MIME_DECODE_CONTINUE_ON_ERROR, 'UTF-8') : false;
        return $d !== false ? $d : (mb_decode_mimeheader($v) ?: $v);
    }

    /** [type, params] from a Content-Type value */
    public static function contentType(string $v): array
    {
        $bits = self::paramSplit($v);
        $type = strtolower(trim(array_shift($bits) ?? 'text/plain'));
        $params = [];
        foreach ($bits as $b) {
            if (!str_contains($b, '=')) continue;
            [$k, $val] = explode('=', $b, 2);
            $params[strtolower(trim($k))] = trim(trim($val), '"');
        }
        return [$type, $params];
    }

    private static function filename(array $headers): string
    {
        foreach (['content-disposition' => 'filename', 'content-type' => 'name'] as $h => $key) {
            if (empty($headers[$h])) continue;
            [, $p] = self::contentType($headers[$h]);
            // RFC 2231: filename*=utf-8''name or filename*0*=...
            $star = '';
            foreach ($p as $k => $val) if (preg_match('/^' . $key . '\*(\d+\*?)?$/', $k)) $star .= $val;
            if ($star !== '') {
                if (preg_match("/^([^']*)'[^']*'(.*)$/", $star, $m)) return self::clean(self::toUtf8(rawurldecode($m[2]), $m[1]));
                return self::clean(rawurldecode($star));
            }
            if (!empty($p[$key])) return self::clean(self::decodeWords($p[$key]));
        }
        return '';
    }

    private static function clean(string $name): string
    {
        $name = trim(preg_replace('/[\x00-\x1F\/\\\\:*?"<>|]+/u', '_', $name), " ._");
        return mb_substr($name, 0, 150);
    }

    /** split "a; b=c; d="e;f"" on semicolons outside quotes */
    private static function paramSplit(string $v): array
    {
        $out = []; $cur = ''; $q = false;
        for ($i = 0, $n = strlen($v); $i < $n; $i++) {
            $c = $v[$i];
            if ($c === '"') $q = !$q;
            if ($c === ';' && !$q) { $out[] = $cur; $cur = ''; continue; }
            $cur .= $c;
        }
        $out[] = $cur;
        return $out;
    }

    private static function splitMultipart(string $body, string $boundary): array
    {
        $parts = preg_split('/\r?\n?--' . preg_quote($boundary, '/') . '(?:--)?[ \t]*(?:\r?\n|$)/', "\n" . $body);
        array_shift($parts);                         // the preamble
        return array_values(array_filter($parts, fn ($p) => trim($p) !== ''));
    }

    private static function decodeBody(string $body, string $encoding): string
    {
        return match (strtolower(trim($encoding))) {
            'base64' => (string) base64_decode(preg_replace('/[^A-Za-z0-9+\/=]/', '', $body)),
            'quoted-printable' => quoted_printable_decode(preg_replace("/=\r?\n/", '', $body)),
            default => $body,
        };
    }

    private static function toUtf8(string $s, string $charset): string
    {
        $charset = strtoupper(trim($charset, " \"'"));
        if ($charset === '' || $charset === 'UTF-8' || $charset === 'US-ASCII') {
            return mb_check_encoding($s, 'UTF-8') ? $s : mb_convert_encoding($s, 'UTF-8', 'Windows-1252');
        }
        if (in_array($charset, ['ISO-8859-1', 'LATIN1'], true)) $charset = 'Windows-1252';
        try { $c = mb_convert_encoding($s, 'UTF-8', $charset); } catch (\Throwable) { $c = false; }   // unknown charset: ValueError in PHP 8
        if (($c === false || $c === '') && function_exists('iconv')) $c = @iconv($charset, 'UTF-8//IGNORE', $s);
        return $c !== false && $c !== '' ? $c : (mb_check_encoding($s, 'UTF-8') ? $s : mb_convert_encoding($s, 'UTF-8', 'Windows-1252'));
    }

    private static function extFor(string $type): string
    {
        return ['application/pdf' => '.pdf', 'image/jpeg' => '.jpg', 'image/png' => '.png', 'image/gif' => '.gif', 'text/calendar' => '.ics',
            'application/msword' => '.doc', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' => '.docx'][$type] ?? '';
    }
}
