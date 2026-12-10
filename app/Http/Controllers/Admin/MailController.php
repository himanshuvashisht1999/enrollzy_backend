<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Admin;
use App\Models\StaffMailbox;
use App\Support\Mail\MailAuthException;
use App\Support\Mail\MimeMessage;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/**
 * CRM > Mail (5 Dec 2026, owner): every employee connects their own Gmail and works in it from the CRM: inbox and folders,
 * Gmail search, read, reply / reply all / forward, new mail with attachments, all from their own address.
 * One CRM account can connect several Gmail addresses (owner, 5 Dec): ?box=<id> picks the mailbox (else the last one used, else
 * the first); when sending, "From" picks which of your own addresses sends.
 * Admins (and roles given "mailboxes-admin") can open any employee's mailboxes to read them (?staff=<id>); each such visit is
 * logged in mailbox_access_logs. Sending is only ever from your own mailboxes.
 * Mail is not copied into the CRM: every page asks Gmail. Mail to or from a student's email address is noted in their lead history.
 */
class MailController extends Controller
{
    private const PER_PAGE = 25;
    private const MAX_BOXES = 10;

    private function ready(): void
    {
        abort_unless(Schema::hasTable('staff_mailboxes'), 404, 'Import database/db_changes_2026_12_05_staff_mailboxes.sql first.');
    }

    public static function canAdmin($user): bool
    {
        return $user && $user->can('mailboxes-admin');
    }

    /** [owner Admin, chosen mailbox or null, viewing someone else?, all of the owner's mailboxes] for ?staff= (admins only) or me */
    private function target(Request $request): array
    {
        $me = auth()->user();
        $owner = $me;
        $other = false;
        $staffId = (int) $request->input('staff');
        if ($staffId && $staffId !== (int) $me->id) {
            abort_unless(self::canAdmin($me), 403, 'Only admins can open another person\'s mailbox.');
            $owner = Admin::findOrFail($staffId);
            $other = true;
        }
        $boxes = StaffMailbox::where('admin_id', $owner->id)->orderBy('id')->get();
        return [$owner, $this->pickBox($request, $boxes, $other), $other, $boxes];
    }

    /** ?box=<id> (must be one of these), else the mailbox I used last, else the first */
    private function pickBox(Request $request, Collection $boxes, bool $other): ?StaffMailbox
    {
        if ($id = (int) $request->input('box')) {
            $box = $boxes->firstWhere('id', $id);
            abort_unless($box, 404, 'This mailbox is not connected.');
        } else {
            $last = $other ? 0 : (int) session('mail_box');
            $box = ($last ? $boxes->firstWhere('id', $last) : null) ?? $boxes->first();
        }
        if ($box && !$other) session(['mail_box' => $box->id]);
        return $box;
    }

    private function myBoxes(): Collection
    {
        return StaffMailbox::where('admin_id', auth()->id())->orderBy('id')->get();
    }

    private function logAccess(Admin $owner, string $action, ?StaffMailbox $box, ?string $detail = null): void
    {
        $detail = trim(($box ? $box->email : '') . ($detail !== null && $detail !== '' ? ' · ' . $detail : ''));
        rescue(fn () => DB::table('mailbox_access_logs')->insert([
            'owner_id' => $owner->id, 'viewer_id' => auth()->id(), 'action' => $action,
            'detail' => $detail !== '' ? Str::limit($detail, 250, '') : null, 'ip' => request()->ip(), 'created_at' => now(),
        ]), null, false);
    }

    private function failed(StaffMailbox $box, \Throwable $e): string
    {
        $box->forceFill(['status' => $e instanceof MailAuthException ? 'login_failed' : 'error', 'last_error' => Str::limit($e->getMessage(), 250, '')])->save();
        return $e->getMessage();
    }

    public function index(Request $request)
    {
        $this->ready();
        [$owner, $box, $other, $boxes] = $this->target($request);
        if (!$box || ($request->boolean('add') && !$other)) {
            return view('admin.mail.connect', ['owner' => $owner, 'other' => $other, 'boxes' => $boxes, 'full' => $boxes->count() >= self::MAX_BOXES]);
        }
        $folder = (string) $request->query('folder', 'INBOX');
        $q = trim((string) $request->query('q'));
        $page = max(1, (int) $request->query('page', 1));
        $data = ['owner' => $owner, 'box' => $box, 'boxes' => $boxes, 'other' => $other, 'folder' => $folder, 'q' => $q, 'page' => $page, 'folders' => [], 'messages' => [], 'total' => 0, 'error' => null];
        try {
            $imap = $box->imap();
            $data['folders'] = $imap->folders();
            if (!isset($data['folders'][$folder])) {
                // a role name (sent, starred, drafts, spam, trash, all): Gmail's folder names depend on the account's language
                $byRole = array_search(strtolower($folder), array_map(fn ($x) => $x['role'], $data['folders']), true);
                $folder = $data['folder'] = $byRole !== false ? (string) $byRole : 'INBOX';
            }
            $imap->open($folder);
            $uids = $imap->search($q !== '' ? $q : null);
            $data['total'] = count($uids);
            $data['messages'] = $imap->summaries(array_slice($uids, ($page - 1) * self::PER_PAGE, self::PER_PAGE));
            $imap->logout();
            $box->forceFill(['status' => 'ok', 'last_ok_at' => now(), 'last_error' => null])->save();
        } catch (\Throwable $e) {
            $data['error'] = $this->failed($box, $e);
        }
        if ($other) $this->logAccess($owner, 'opened inbox', $box, $folder . ($q !== '' ? ' · search: ' . $q : ''));
        $data['pages'] = (int) ceil($data['total'] / self::PER_PAGE);
        return view('admin.mail.index', $data);
    }

    public function show(Request $request, int $uid)
    {
        $this->ready();
        [$owner, $box, $other, $boxes] = $this->target($request);
        abort_unless($box, 404, 'No mailbox connected.');
        $folder = (string) $request->query('folder', 'INBOX');
        try {
            $imap = $box->imap();
            $imap->open($folder, !$other);                  // only the owner marks mail as read
            $raw = $imap->raw($uid);
            abort_unless($raw !== null, 404, 'This email is no longer in this folder.');
            if (!$other) $imap->markSeen($uid);
            $imap->logout();
        } catch (\Symfony\Component\HttpKernel\Exception\HttpException $e) {
            throw $e;
        } catch (\Throwable $e) {
            return redirect()->route('admin.mail.index', array_filter(['folder' => $folder, 'box' => $box->id, 'staff' => $other ? $owner->id : null]))->with('error', $this->failed($box, $e));
        }
        $msg = MimeMessage::parse($raw);
        if ($other) $this->logAccess($owner, 'read email', $box, $msg->header('subject'));
        else $this->noteLead('email_received', MimeMessage::addresses($msg->header('from')), $msg->header('subject'), $msg->header('message-id'));

        return view('admin.mail.show', ['owner' => $owner, 'box' => $box, 'boxes' => $boxes, 'other' => $other, 'folder' => $folder, 'uid' => $uid, 'msg' => $msg]);
    }

    public function attachment(Request $request, int $uid, string $part)
    {
        $this->ready();
        [$owner, $box, $other] = $this->target($request);
        abort_unless($box && preg_match('/^[\d.]+$/', $part), 404);
        $imap = $box->imap();
        $imap->open((string) $request->query('folder', 'INBOX'));
        $raw = $imap->raw($uid);
        $imap->logout();
        $a = $raw ? MimeMessage::parse($raw)->attachment($part) : null;
        abort_unless($a, 404, 'Attachment not found.');
        if ($other) $this->logAccess($owner, 'opened attachment', $box, $a['name']);
        $inline = in_array($a['mime'], ['application/pdf', 'image/png', 'image/jpeg', 'image/gif'], true) && !$request->boolean('download');
        return response($a['data'], 200, [
            'Content-Type' => $inline ? $a['mime'] : 'application/octet-stream',
            'Content-Disposition' => ($inline ? 'inline' : 'attachment') . '; filename="' . addcslashes($a['name'], '"\\') . '"',
            'Cache-Control' => 'private, no-store', 'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    public function compose(Request $request)
    {
        $this->ready();
        $boxes = $this->myBoxes();                           // only ever my own mailboxes, even for admins
        if ($boxes->isEmpty()) return redirect()->route('admin.mail.index')->with('error', 'Connect your Gmail first.');
        $box = $this->pickBox($request, $boxes, false);
        $draft = ['to' => (string) $request->query('to'), 'cc' => '', 'subject' => (string) $request->query('subject'), 'body' => '', 'in_reply_to' => '', 'references' => '', 'quoted' => ''];
        // reply / reply all / forward an email of my own mailbox (the reply goes out from the mailbox the email is in)
        if ($uid = (int) $request->query('uid')) {
            $mode = (string) $request->query('mode', 'reply');
            $folder = (string) $request->query('folder', 'INBOX');
            try {
                $imap = $box->imap(); $imap->open($folder); $raw = $imap->raw($uid); $imap->logout();
            } catch (\Throwable $e) {
                return redirect()->route('admin.mail.index', ['box' => $box->id])->with('error', $this->failed($box, $e));
            }
            if ($raw) {
                $m = MimeMessage::parse($raw);
                $from = MimeMessage::addresses($m->header('reply-to') ?: $m->header('from'));
                $subject = $m->header('subject');
                $plain = $m->text !== '' ? $m->text : trim(html_entity_decode(strip_tags(preg_replace('#<(br|/p|/div|/tr|/li)[^>]*>#i', "\n", $m->html)), ENT_QUOTES | ENT_HTML5, 'UTF-8'));
                $when = $m->header('date');
                $draft['quoted'] = "\n\nOn " . $when . ', ' . $m->header('from') . " wrote:\n" . preg_replace('/^/m', '> ', Str::limit(trim($plain), 20000));
                if ($mode === 'forward') {
                    $draft['subject'] = preg_match('/^fwd?:/i', $subject) ? $subject : 'Fwd: ' . $subject;
                    $draft['quoted'] = "\n\n---------- Forwarded message ----------\nFrom: " . $m->header('from') . "\nDate: " . $when . "\nSubject: " . $subject . "\nTo: " . $m->header('to') . "\n\n" . Str::limit(trim($plain), 20000);
                } else {
                    $draft['subject'] = preg_match('/^re:/i', $subject) ? $subject : 'Re: ' . $subject;
                    $draft['to'] = implode(', ', array_column($from, 'email'));
                    if ($mode === 'all') {
                        $others = array_merge(MimeMessage::addresses($m->header('to')), MimeMessage::addresses($m->header('cc')));
                        $mine = $boxes->pluck('email')->map(fn ($e) => strtolower($e))->all();
                        $draft['cc'] = implode(', ', array_diff(array_unique(array_column($others, 'email')), $mine, array_column($from, 'email')));
                    }
                    $draft['in_reply_to'] = $m->header('message-id');
                    $draft['references'] = $m->header('references');
                }
                $draft['body'] = $draft['quoted'];
            }
        }
        return view('admin.mail.compose', ['box' => $box, 'boxes' => $boxes, 'draft' => $draft]);
    }

    public function send(Request $request)
    {
        $this->ready();
        $boxes = $this->myBoxes();                           // only ever from my own mailboxes
        abort_if($boxes->isEmpty(), 404, 'Connect your Gmail first.');
        $data = $request->validate([
            'box' => 'nullable|integer',
            'to' => 'required|string|max:2000', 'cc' => 'nullable|string|max:2000', 'bcc' => 'nullable|string|max:2000',
            'subject' => 'required|string|max:300', 'body' => 'required|string|max:200000',
            'in_reply_to' => 'nullable|string|max:500', 'references' => 'nullable|string|max:5000',
            'files' => 'nullable|array|max:10', 'files.*' => 'file|max:20480',
        ], ['files.*.max' => 'Each attachment can be up to 20 MB (Gmail allows 25 MB in total).']);
        $box = !empty($data['box']) ? $boxes->firstWhere('id', (int) $data['box']) : $boxes->first();
        abort_unless($box, 403, 'You can only send from your own mailboxes.');
        $list = function (?string $v) {
            $out = [];
            foreach (preg_split('/[,;\s]+/', (string) $v) as $a) {
                $a = strtolower(trim($a, " <>\"'"));
                if ($a !== '') $out[] = $a;
            }
            return array_values(array_unique($out));
        };
        $to = $list($data['to']); $cc = $list($data['cc'] ?? ''); $bcc = $list($data['bcc'] ?? '');
        foreach (array_merge($to, $cc, $bcc) as $a) {
            if (!filter_var($a, FILTER_VALIDATE_EMAIL)) return back()->withInput()->with('error', '"' . $a . '" is not a valid email address.');
        }
        if (!$to) return back()->withInput()->with('error', 'Add at least one address in To.');
        $files = [];
        foreach ((array) $request->file('files', []) as $f) {
            $files[] = ['path' => $f->getRealPath(), 'name' => $f->getClientOriginalName(), 'mime' => $f->getMimeType()];
        }
        try {
            $box->send($to, $cc, $bcc, $data['subject'], $data['body'], $files, $data['in_reply_to'] ?? null, $data['references'] ?? null);
            $box->forceFill(['status' => 'ok', 'last_ok_at' => now(), 'last_error' => null])->save();
        } catch (\Throwable $e) {
            $msg = str_contains($e->getMessage(), '535') || str_contains(strtolower($e->getMessage()), 'username and password')
                ? 'Gmail refused the sign-in for sending from ' . $box->email . '. Check its app password in Mail settings.' : 'The email could not be sent: ' . Str::limit($e->getMessage(), 200);
            $box->forceFill(['status' => 'error', 'last_error' => Str::limit($msg, 250, '')])->save();
            return back()->withInput()->with('error', $msg);
        }
        session(['mail_box' => $box->id]);
        $this->noteLead('email_sent', array_map(fn ($a) => ['email' => $a, 'name' => ''], array_merge($to, $cc)), $data['subject']);
        return redirect()->route('admin.mail.index', ['box' => $box->id, 'folder' => 'sent'])->with('success', 'Email sent from ' . $box->email . ' to ' . implode(', ', $to) . '.');
    }

    /** Connect a Gmail (another one adds a mailbox; the same address again only renews its app password). */
    public function connect(Request $request)
    {
        $this->ready();
        $data = $request->validate([
            'email' => 'required|email|max:190',
            'app_password' => 'required|string|max:64',
            'display_name' => 'nullable|string|max:120',
            'signature' => 'nullable|string|max:2000',
        ], ['email.email' => 'Enter your Gmail address.']);
        $email = strtolower(trim($data['email']));
        $box = StaffMailbox::firstOrNew(['admin_id' => auth()->id(), 'email' => $email]);
        if (!$box->exists && StaffMailbox::where('admin_id', auth()->id())->count() >= self::MAX_BOXES) {
            return back()->withInput($request->except('app_password'))->with('error', 'You can connect up to ' . self::MAX_BOXES . ' Gmail addresses. Disconnect one first.');
        }
        $box->display_name = $data['display_name'] ?? null;
        $box->signature = $data['signature'] ?? null;
        $box->setPassword($data['app_password']);
        try {
            $box->imap()->logout();                                   // the login works: keep it
        } catch (\Throwable $e) {
            return back()->withInput($request->except('app_password'))->with('error', $e->getMessage());
        }
        $box->status = 'ok'; $box->last_ok_at = now(); $box->last_error = null;
        $new = !$box->exists;
        $box->save();
        session(['mail_box' => $box->id]);
        return redirect()->route('admin.mail.index', ['box' => $box->id])->with('success', $new ? $email . ' is connected.' : $email . ' was already connected: its app password is updated.');
    }

    /** Settings of one of my mailboxes: name and signature (and a new app password if Google's was changed). */
    public function settings(Request $request)
    {
        $this->ready();
        $box = $this->myBoxes()->firstWhere('id', (int) $request->input('box'));
        abort_unless($box, 404, 'This mailbox is not connected.');
        $data = $request->validate(['display_name' => 'nullable|string|max:120', 'signature' => 'nullable|string|max:2000', 'app_password' => 'nullable|string|max:64']);
        $box->display_name = $data['display_name'] ?? null;
        $box->signature = $data['signature'] ?? null;
        if (!empty($data['app_password'])) {
            $box->setPassword($data['app_password']);
            try { $box->imap()->logout(); } catch (\Throwable $e) { return back()->with('error', $e->getMessage()); }
            $box->status = 'ok'; $box->last_ok_at = now(); $box->last_error = null;
        }
        $box->save();
        return back()->with('success', 'Mail settings of ' . $box->email . ' saved.');
    }

    /** Disconnect ONE mailbox (box= is required, so the wrong one can never go). Nothing in Gmail changes. */
    public function disconnect(Request $request)
    {
        $this->ready();
        abort_unless((int) $request->input('box'), 422, 'Which mailbox?');
        [$owner, $box, $other] = $this->target($request);
        $email = $box->email;
        if ($other) $this->logAccess($owner, 'disconnected mailbox', $box);
        $box->delete();   // only the CRM's link (address + encrypted app password)
        if (!$other && (int) session('mail_box') === (int) $box->id) session()->forget('mail_box');
        return $other ? redirect()->route('admin.mailboxes.index')->with('success', $email . ' of ' . $owner->name . ' disconnected.')
            : redirect()->route('admin.mail.index')->with('success', $email . ' is disconnected from the CRM. To block the app password completely, remove it in that Google account too.');
    }

    /** Admin: every active staff member and their mailboxes. */
    public function mailboxes()
    {
        $this->ready();
        abort_unless(self::canAdmin(auth()->user()), 403);
        $boxes = StaffMailbox::orderBy('id')->get()->groupBy('admin_id');
        $staff = Admin::where(fn ($w) => $w->whereNull('status')->orWhere('status', 'active'))->orderBy('name')->get(['id', 'name', 'email', 'role']);
        $logs = DB::table('mailbox_access_logs as l')->leftJoin('admin as v', 'v.id', '=', 'l.viewer_id')->leftJoin('admin as o', 'o.id', '=', 'l.owner_id')
            ->orderByDesc('l.id')->limit(40)->get(['l.*', 'v.name as viewer', 'o.name as owner']);
        return view('admin.mail.mailboxes', compact('staff', 'boxes', 'logs'));
    }

    /** a line in the student's lead history when the mail is to / from a student's email address */
    private function noteLead(string $type, array $addresses, string $subject, ?string $messageId = null): void
    {
        rescue(function () use ($type, $addresses, $subject, $messageId) {
            $emails = array_values(array_unique(array_filter(array_column($addresses, 'email'))));
            if (!$emails) return;
            $students = DB::table('users')->whereIn(DB::raw('LOWER(email)'), $emails)->limit(5)->pluck('id');
            foreach ($students as $id) {
                if ($messageId && DB::table('lead_activity_logs')->where('customer_id', $id)->where('action_type', $type)->where('description', 'like', '%' . Str::limit($subject, 60, '') . '%')->where('created_at', '>=', now()->subDays(30))->exists()) continue;
                \App\Models\LeadActivityLog::create([
                    'customer_id' => $id, 'admin_id' => auth()->id(), 'action_type' => $type,
                    'description' => ($type === 'email_sent' ? 'Email sent: ' : 'Email received: ') . Str::limit($subject, 180),
                    'properties' => array_filter(['message_id' => $messageId]),
                ]);
            }
        }, null, false);
    }
}
