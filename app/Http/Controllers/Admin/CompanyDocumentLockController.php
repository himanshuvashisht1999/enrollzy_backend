<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Middleware\CompanyDocsLock;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;

/**
 * 6 Dec 2026 (owner): "these documents can be viewed only from admin and super admin profile followed by the otp
 * authentication" on mobile 9216499664. A 6-digit code is sent to that number through MSG91 (the CRM server setting
 * MSG91_AUTH_KEY, the same key as the website); a right code unlocks Company Documents for 30 minutes in this session.
 * Code: 5 minutes, 5 tries; at most 3 codes in 10 minutes and 10 a day per staff account. Every step is logged
 * (company_document_logs with document_id 0). Without the SMS key nobody can open the documents (it stays locked).
 */
class CompanyDocumentLockController extends Controller
{
    public const MOBILE = '9216499664';
    private const CODE_TTL = 300;
    private const TRIES = 5;
    private const UNLOCK_MINUTES = 30;
    private const KEY = 'company_docs_otp';

    public static function maskedMobile(): string
    {
        return '+91 ' . substr(self::MOBILE, 0, 2) . 'XXXXX' . substr(self::MOBILE, -3);
    }

    /** where the key may be: the CRM's own settings file first, then the website's (same server, sibling folder) */
    private const WEBSITE_DIRS = ['enrollzy.com_public_html', 'enrollzy_frontend'];   // live, this laptop

    /**
     * The settings files to look in, in order: fixed places only (nothing comes from a request).
     * $base: the CRM folder (tests pass a sample folder).
     */
    public static function envFiles(?string $base = null): array
    {
        $own = $base ? $base . DIRECTORY_SEPARATOR . '.env' : app()->environmentFilePath();
        $root = dirname($base ?: base_path());
        $files = [$own];
        foreach (self::WEBSITE_DIRS as $d) $files[] = $root . DIRECTORY_SEPARATOR . $d . DIRECTORY_SEPARATOR . '.env';
        return $files;
    }

    /**
     * The MSG91 key (6 Dec 2026, owner: "do it the other way, no safety compromises"): the CRM's own setting, else the
     * MSG91_AUTH_KEY line of the website's settings file on the same server, so nobody copies the key. Only that one line is
     * read; the value goes straight into the SMS call and is never stored, logged or shown. If the server does not allow
     * reading the website's folder, there is no key and Company Documents stay locked.
     */
    private static function smsKey(): ?string
    {
        $k = config('services.msg91.key') ?: env('MSG91_AUTH_KEY');
        return $k ? (string) $k : self::keyFromFiles();
    }

    /** The first MSG91_AUTH_KEY found in envFiles(); null when none can be read. */
    public static function keyFromFiles(?string $base = null): ?string
    {
        foreach (self::envFiles($base) as $f) {
            try {
                if (!@is_file($f) || !@is_readable($f)) continue;   // @: a server rule (open_basedir) may forbid the folder
                $text = (string) @file_get_contents($f);
            } catch (\Throwable $e) {
                continue;
            }
            if ($text === '') continue;
            try {
                $v = \Dotenv\Dotenv::parse($text)['MSG91_AUTH_KEY'] ?? null;
                if ($v) return trim((string) $v);
            } catch (\Throwable $e) {
                // a file the parser cannot read as a whole: try the one line below
            }
            if (preg_match('/^\s*(?:export\s+)?MSG91_AUTH_KEY\s*=\s*["\']?([^"\'\s#]+)/m', $text, $m)) return $m[1];
        }
        return null;
    }

    /**
     * What the CRM sees in its settings file, for the error message: the file read and the NAMES of lines that mention MSG91
     * (never a value). Shows a line switched off with "#" and a name stuck to the end of another line (missing line break).
     */
    public static function keyDiagnosis(?string $base = null): string
    {
        $out = [];
        foreach (self::envFiles($base) as $i => $file) {
            $where = basename(dirname($file)) . '/' . basename($file);
            if (!@is_file($file)) {
                // the laptop folder name is not reported on the server (and the other way round)
                if ($i === 0 || ($base === null && str_contains($file, 'public_html')) || ($base !== null && $i === 1)) $out[] = $where . ' not found or not allowed';
                continue;
            }
            if (!@is_readable($file)) { $out[] = $where . ' cannot be read by the CRM'; continue; }
            $found = [];
            foreach (preg_split('/\R/', (string) @file_get_contents($file)) as $n => $line) {
                if (stripos($line, 'MSG91') === false) continue;
                if (preg_match('/^\s*(#)?\s*(?:export\s+)?([A-Za-z0-9_.]*MSG91[A-Za-z0-9_.]*)\s*=/i', $line, $m)) {
                    $found[] = ($m[1] ? 'switched off with #: ' : '') . $m[2] . ' (line ' . ($n + 1) . ')';
                } elseif (preg_match('/(MSG91[A-Za-z0-9_]*)\s*=/i', $line, $m)) {   // only the name: nothing of the other line's value
                    $found[] = $m[1] . ' stuck to the end of another line (line ' . ($n + 1) . ', press Enter before it)';
                } else {
                    $found[] = 'line ' . ($n + 1) . ' mentions MSG91 but has no "name=" form';
                }
            }
            $out[] = $where . ': ' . ($found ? implode('; ', $found) : 'no MSG91 line');
        }
        return implode(' | ', $out);
    }

    private function guard(Request $request): void
    {
        abort_unless(CompanyDocsLock::allowed($request->user()), 403, 'Company Documents can be opened only from an admin or super admin account.');
    }

    public function show(Request $request)
    {
        $this->guard($request);
        if (CompanyDocsLock::unlocked()) return redirect()->route('admin.company-documents.index');
        $c = session(self::KEY);
        return view('admin.company_documents.lock', [
            'mobile' => self::maskedMobile(),
            'waiting' => $c && ($c['expires'] ?? 0) > now()->timestamp,
            // live: MSG91's OTP widget in the page (as the website's sign-in); a test computer uses a local code instead
            'widget' => !app()->environment('local', 'testing'),
            'widgetConfig' => ['widgetId' => self::widgetId(), 'tokenAuth' => self::WIDGET_TOKEN_AUTH],
            'number' => self::MOBILE,
            // the website's tested widget script (same server family); never a localhost address on the live CRM
            'scriptUrl' => (preg_match('#^https://#', (string) config('cns.frontend_url')) ? rtrim((string) config('cns.frontend_url'), '/') : 'https://enrollzy.com') . '/assets/js/msg91-otp.js',
        ]);
    }

    /**
     * Start a code. Live (6 Dec 2026): the page's MSG91 widget sends the SMS to the fixed number (MSG91 makes the code and sends
     * it with the widget's approved template, behind its captcha); this only checks the limits and opens a 15-minute challenge
     * (JSON answer for the page). A test computer makes a local code instead (nothing is sent).
     */
    public function send(Request $request)
    {
        $this->guard($request);
        $id = (int) $request->user()->id;
        $json = $request->expectsJson();
        $fail = fn (string $m, int $status = 429) => $json ? response()->json(['ok' => false, 'message' => $m], $status) : back()->with('lock_error', $m);
        foreach ([['cdotp:' . $id, 3, 600], ['cdotp-day:' . $id, 10, 86400]] as [$k, $max, $sec]) {
            if (RateLimiter::tooManyAttempts($k, $max)) {
                return $fail('Too many codes asked. Try again in ' . max(1, (int) ceil(RateLimiter::availableIn($k) / 60)) . ' minute(s).');
            }
        }
        $test = app()->environment('local', 'testing');
        if (!$test && !self::smsKey()) {
            $seen = self::keyDiagnosis();
            $this->log('otp not sent', Str::limit('no MSG91_AUTH_KEY: ' . $seen, 250, ''));
            return $fail('The code cannot be checked: no MSG91_AUTH_KEY could be read from the CRM settings file. What the CRM sees: ' . $seen . '.', 503);
        }
        RateLimiter::hit('cdotp:' . $id, 600);
        RateLimiter::hit('cdotp-day:' . $id, 86400);
        if ($test && !$json) {
            $code = (string) random_int(100000, 999999);   // test computer: a local code, nothing is sent
            session([self::KEY => ['hash' => Hash::make($code), 'expires' => now()->addSeconds(self::CODE_TTL)->timestamp, 'tries' => 0]]);
            $this->log('otp sent', self::maskedMobile() . ' (test computer)');
            return redirect()->route('admin.company-documents.lock')->with('lock_ok', 'A 6-digit code has been sent to ' . self::maskedMobile() . '. It is valid for 5 minutes.')
                ->with('lock_test_code', $code);   // shown only on a test computer, never on the live CRM
        }
        session([self::KEY => ['widget' => true, 'expires' => now()->addMinutes(15)->timestamp, 'tries' => 0]]);
        $this->log('otp sent', self::maskedMobile() . ' (MSG91 widget)');
        return response()->json(['ok' => true, 'mobile' => self::MOBILE]);
    }

    /**
     * Check the answer: live, the widget's access token (MSG91 confirms it AND that the number it was sent to is exactly
     * MOBILE: a number changed in the browser is refused); on a test computer, the typed local code.
     */
    public function verify(Request $request)
    {
        $this->guard($request);
        $json = $request->expectsJson();
        $answer = function (string $m) use ($json) {
            return $json ? response()->json(['ok' => false, 'message' => $m], 422) : redirect()->route('admin.company-documents.lock')->with('lock_error', $m);
        };
        $c = session(self::KEY);
        if (!$c || ($c['expires'] ?? 0) < now()->timestamp) {
            session()->forget(self::KEY);
            return $answer('The code has expired. Ask for a new one.');
        }
        if (($c['tries'] ?? 0) >= self::TRIES) {
            session()->forget(self::KEY);
            $this->log('otp blocked', 'too many wrong codes');
            return $answer('Too many wrong codes. Ask for a new one.');
        }
        if (!empty($c['widget'])) {
            $request->validate(['token' => 'required|string|max:2000']);
            $mobile = self::mobileFromToken((string) $request->input('token'));
            $ok = $mobile === self::MOBILE;
            if (!$ok && $mobile) $this->log('otp wrong number', 'verified a different number: refused');
        } else {
            $request->validate(['code' => 'required|string|max:10'], ['code.required' => 'Type the 6-digit code.']);
            $typed = preg_replace('/\D/', '', (string) $request->input('code'));
            $ok = strlen($typed) >= 4 && !empty($c['hash']) && Hash::check($typed, $c['hash']);
        }
        if (!$ok) {
            $c['tries'] = ($c['tries'] ?? 0) + 1;
            session([self::KEY => $c]);
            $this->log('otp wrong', 'try ' . $c['tries'] . ' of ' . self::TRIES);
            return $answer('That code is not right. ' . (self::TRIES - $c['tries']) . ' tries left.');
        }
        session()->forget(self::KEY);
        session()->regenerate();
        session([CompanyDocsLock::SESSION_KEY => now()->addMinutes(self::UNLOCK_MINUTES)->timestamp]);
        $this->log('unlocked', 'for ' . self::UNLOCK_MINUTES . ' minutes');
        $to = (string) session()->pull('company_docs_intended', '');
        $to = $to !== '' && str_starts_with($to, url('/admin/company-documents')) ? $to : route('admin.company-documents.index');
        session()->flash('success', 'Verified. Company Documents are open for ' . self::UNLOCK_MINUTES . ' minutes.');
        return $json ? response()->json(['ok' => true, 'redirect' => $to]) : redirect()->to($to);
    }

    /** Enrollzy's MSG91 OTP widget "loginotp" (the website's sign-in widget; both values are public, they are in the website's pages). */
    private const WIDGET_TOKEN_AUTH = '531665T6dGSx75SC386a2febdcP1';

    private static function widgetId(): string
    {
        return (string) (config('services.msg91.widget_id') ?: env('MSG91_WIDGET_ID') ?: '36666f6c696d323833353533');
    }

    /** The 10-digit number MSG91's widget verified (asked of MSG91 with the server key), or null. */
    private static function mobileFromToken(string $token): ?string
    {
        $key = self::smsKey();
        if ($token === '' || !$key) return null;
        try {
            $r = Http::timeout(10)->acceptJson()->post('https://control.msg91.com/api/v5/widget/verifyAccessToken', ['authkey' => $key, 'access-token' => $token]);
            $d = $r->json();
            if (!$r->successful() || ($d['type'] ?? '') !== 'success') return null;
            $digits = preg_replace('/\D/', '', (string) ($d['message'] ?? ''));
            return strlen($digits) >= 10 ? substr($digits, -10) : null;
        } catch (\Throwable $e) {
            report($e);
            return null;
        }
    }

    /** Lock again now (the documents ask for a new code next time). */
    public function lock(Request $request)
    {
        $this->guard($request);
        session()->forget([CompanyDocsLock::SESSION_KEY, self::KEY]);
        $this->log('locked', null);
        return redirect()->route('admin.dashboard')->with('success', 'Company Documents are locked.');
    }

    private function log(string $action, ?string $detail): void
    {
        rescue(fn () => DB::table('company_document_logs')->insert([
            'document_id' => 0, 'file_id' => null, 'admin_id' => auth()->id(), 'action' => $action,
            'detail' => $detail, 'ip' => request()->ip(), 'created_at' => now(),
        ]), null, false);
    }
}
