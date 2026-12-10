<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Storage;

/**
 * Keeps the Brevo SMTP key alive (9 Nov 2026). Brevo switches off an SMTP key that sends nothing for 90 days, and the
 * website and the CRM share one key. This sends a short code email through that key once every 60 days.
 *
 * Runs daily from the scheduler (routes/console.php, needs the server cron `php artisan schedule:run` every minute)
 * and sends only when 60 days have passed since the last one. `php artisan mail:keepalive --force` sends now.
 * Who gets it: MAIL_KEEPALIVE_TO in .env (default amitbookdepot.com@gmail.com). When it last went:
 * storage/app/mail-keepalive.json.
 */
class MailKeepAlive extends Command
{
    protected $signature = 'mail:keepalive {--force : send now, whenever the last one went}';
    protected $description = 'Send the Brevo keep-alive email (once every 60 days) so the SMTP key does not expire';

    public const EVERY_DAYS = 60;
    private const STATE = 'mail-keepalive.json';

    public function handle(): int
    {
        $to = (string) env('MAIL_KEEPALIVE_TO', 'amitbookdepot.com@gmail.com');
        $state = json_decode((string) rescue(fn () => Storage::disk('local')->get(self::STATE), '', false), true) ?: [];
        $last = isset($state['sent_at']) ? \Carbon\Carbon::parse($state['sent_at']) : null;

        if (!$this->option('force') && $last && $last->gt(now()->subDays(self::EVERY_DAYS))) {
            $this->line('Not due: last sent ' . $last->toDateTimeString() . ', next after ' . $last->copy()->addDays(self::EVERY_DAYS)->toDateString() . '.');
            return self::SUCCESS;
        }

        $code = (string) random_int(100000, 999999);
        try {
            Mail::raw(
                "Enrollzy keep-alive code: $code\n\n"
                . "This automatic email is sent every " . self::EVERY_DAYS . " days so that Brevo keeps the SMTP key of enrollzy.com and crm.enrollzy.com active "
                . "(Brevo switches off a key that sends nothing for 90 days). No action is needed.\n\n"
                . 'Sent ' . now()->format('d M Y, h:i A') . ' from ' . config('app.url') . '.',
                fn ($m) => $m->to($to)->subject("$code - Enrollzy email keep-alive")
            );
        } catch (\Throwable $e) {
            report($e);
            Storage::disk('local')->put(self::STATE, json_encode($state + ['last_error' => now()->toDateTimeString() . ' ' . $e->getMessage()], JSON_PRETTY_PRINT));
            $this->error('Sending failed: ' . $e->getMessage());
            return self::FAILURE;
        }

        Storage::disk('local')->put(self::STATE, json_encode(['sent_at' => now()->toDateTimeString(), 'to' => $to], JSON_PRETTY_PRINT));
        $this->info("Keep-alive email sent to $to.");
        return self::SUCCESS;
    }
}
