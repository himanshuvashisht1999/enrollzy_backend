<?php

namespace App\Models;

use App\Support\Mail\GmailImap;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Crypt;
use Symfony\Component\Mailer\Transport;
use Symfony\Component\Mime\Address;
use Symfony\Component\Mime\Email;

/**
 * 5 Dec 2026: a staff member's own Gmail, connected with a Google app password (stored encrypted with the app key, never shown
 * again). Reading = GmailImap (imap.gmail.com), sending = Gmail's SMTP (smtp.gmail.com:587), so sent mail is in Gmail's Sent.
 */
class StaffMailbox extends Model
{
    protected $fillable = ['admin_id', 'email', 'app_password', 'display_name', 'signature', 'status', 'last_ok_at', 'last_error'];
    protected $hidden = ['app_password'];
    protected $casts = ['last_ok_at' => 'datetime'];

    /** for tests: another IMAP server / SMTP address */
    public static ?string $imapServer = null;
    public static ?string $smtpDsn = null;

    public function owner()
    {
        return $this->belongsTo(Admin::class, 'admin_id');
    }

    public function setPassword(string $plain): void
    {
        $this->app_password = Crypt::encryptString(preg_replace('/\s+/', '', $plain));   // Google shows it in 4 groups of 4
    }

    private function password(): string
    {
        return Crypt::decryptString($this->app_password);
    }

    public function imap(): GmailImap
    {
        return (new GmailImap($this->email, $this->password(), self::$imapServer ?? 'ssl://imap.gmail.com:993'))->connect();
    }

    /** Send through the staff member's own Gmail. $files: [['name' =>, 'path' =>, 'mime' =>]] */
    public function send(array $to, array $cc, array $bcc, string $subject, string $text, array $files = [], ?string $inReplyTo = null, ?string $references = null): string
    {
        $dsn = self::$smtpDsn ?? ('smtp://' . rawurlencode($this->email) . ':' . rawurlencode($this->password()) . '@smtp.gmail.com:587');
        $transport = Transport::fromDsn($dsn);
        $name = $this->display_name ?: ($this->owner->name ?? '');
        $body = rtrim($text) . ($this->signature ? "\n\n-- \n" . $this->signature : '');
        $email = (new Email())
            ->from(new Address($this->email, $name))
            ->to(...array_map(fn ($a) => new Address($a), $to))
            ->subject($subject)
            ->text($body)
            ->html('<div style="font-family:Arial,sans-serif;font-size:14px;line-height:1.5">' . nl2br(e($body)) . '</div>');
        if ($cc) $email->cc(...array_map(fn ($a) => new Address($a), $cc));
        if ($bcc) $email->bcc(...array_map(fn ($a) => new Address($a), $bcc));
        foreach ($files as $f) $email->attachFromPath($f['path'], $f['name'], $f['mime'] ?? null);
        if ($inReplyTo) {
            $email->getHeaders()->addIdHeader('In-Reply-To', trim($inReplyTo, '<> '));
            $refs = array_values(array_filter(preg_split('/\s+/', trim((string) $references . ' ' . $inReplyTo))));
            $email->getHeaders()->addIdHeader('References', array_map(fn ($r) => trim($r, '<> '), $refs));
        }
        $sent = $transport->send($email);   // the transport answers with the Message-ID Gmail stored
        return (string) ($sent?->getMessageId() ?? '');
    }
}
