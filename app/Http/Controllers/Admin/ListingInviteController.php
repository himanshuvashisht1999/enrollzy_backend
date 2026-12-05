<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Support\ListingInvites\Ai;
use App\Support\ListingInvites\EmailFinder;
use App\Support\ListingInvites\Invites;
use App\Support\Listings\OwnerFields;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * Listing emails (5 Dec 2026, owner): from Organisations / Campuses, staff send "your listing is on Enrollzy, please check it;
 * it can be edited only after you claim it" to the institution, written for its type and level, with an AI helper
 * (personalise, find the email on the official website). See App\Support\ListingInvites\Invites for the rules.
 * Routes need can:organisations-edit (same as Listing Claims); the unsubscribe page is public and signed.
 */
class ListingInviteController extends Controller
{
    private function target(Request $request): array
    {
        $t = Invites::target((int) $request->input('o'), $request->input('c') ?: null);
        abort_unless($t, 404, 'This listing was not found.');
        return $t;
    }

    private function adminId(): ?int
    {
        return auth('admin')->id() ?: auth()->id();
    }

    /** the log of every listing email sent */
    public function index(Request $request)
    {
        $status = (string) $request->query('status', '');
        $q = trim((string) $request->query('q', ''));
        $rows = DB::table('listing_invites as i')
            ->leftJoin('organisations as o', 'o.id', '=', 'i.organisation_id')
            ->leftJoin('campuses as c', 'c.id', '=', 'i.campus_id')
            ->leftJoin('admin as a', 'a.id', '=', 'i.sent_by')
            ->when($status !== '', fn ($w) => $w->where('i.status', $status))
            ->when($q !== '', fn ($w) => $w->where(fn ($x) => $x->where('o.name', 'like', "%$q%")->orWhere('i.email', 'like', "%$q%")->orWhere('c.campus_name', 'like', "%$q%")))
            ->orderByDesc('i.id')
            ->select('i.*', 'o.name as org_name', 'o.organisation_type_id', 'c.campus_name', 'c.city as campus_city', 'a.name as sender')
            ->paginate(30)->withQueryString();
        $counts = DB::table('listing_invites')->selectRaw('status, COUNT(*) n')->groupBy('status')->pluck('n', 'status');
        $today = DB::table('listing_invites')->where('status', 'sent')->where('created_at', '>=', today())->count();
        $claimed = DB::table('listing_invites as i')->where('i.status', 'sent')
            ->whereExists(fn ($x) => $x->from('listing_claims as l')->whereColumn('l.organisation_id', 'i.organisation_id')->whereIn('l.status', ['approved', 'pending'])
                ->whereColumn('l.created_at', '>=', 'i.created_at'))
            ->distinct()->count(DB::raw("CONCAT(i.organisation_id, '|', COALESCE(i.campus_id, ''))"));
        $optouts = DB::table('listing_invite_optouts')->count();
        return view('admin.listing-invites.index', compact('rows', 'counts', 'today', 'claimed', 'optouts', 'status', 'q'));
    }

    /** write / check / send the email for one organisation (o) or campus (o + c) */
    public function compose(Request $request)
    {
        $t = $this->target($request);
        [$subject, $body] = Invites::render($t);
        $history = DB::table('listing_invites as i')->leftJoin('admin as a', 'a.id', '=', 'i.sent_by')
            ->where('i.organisation_id', $t['org']->id)->where('i.campus_id', $t['campus']?->id)
            ->orderByDesc('i.id')->limit(10)->get(['i.*', 'a.name as sender']);
        $campuses = $t['campus'] ? collect() : DB::table('campuses')->where('organisation_id', $t['org']->id)->whereNull('deleted_at')
            ->orderBy('campus_name')->limit(60)->get(['id', 'campus_name', 'city', 'campus_email', 'status']);
        return view('admin.listing-invites.compose', [
            't' => $t, 'subject' => $subject, 'body' => $body, 'blockers' => Invites::listingBlockers($t), 'history' => $history, 'campuses' => $campuses,
        ]);
    }

    /** the email as it will look (HTML), for the preview window */
    public function preview(Request $request)
    {
        $request->validate(['body' => 'required|string|max:20000', 'email' => 'nullable|string|max:190']);
        $email = filter_var($request->input('email'), FILTER_VALIDATE_EMAIL) ? $request->input('email') : 'preview@example.com';
        return response()->json(['html' => Invites::html((string) $request->input('body'), $email)]);
    }

    /** can this address get it? (shown under the To box as staff pick or type it) */
    public function check(Request $request)
    {
        $t = $this->target($request);
        $why = array_merge(Invites::listingBlockers($t), Invites::addressBlockers((string) $request->input('email')));
        return response()->json(['ok' => !$why, 'why' => $why]);
    }

    public function send(Request $request)
    {
        $t = $this->target($request);
        $data = $request->validate([
            'email' => 'required|email|max:190', 'subject' => 'required|string|max:250', 'body' => 'required|string|max:20000', 'ai_used' => 'nullable|boolean',
        ]);
        try {
            Invites::send($t, $data['email'], $data['subject'], $data['body'], $this->adminId(), (bool) ($data['ai_used'] ?? false));
        } catch (\RuntimeException $e) {
            return back()->withInput()->with('error', $e->getMessage());
        }
        return redirect()->route('listing-invites.compose', array_filter(['o' => $t['org']->id, 'c' => $t['campus']?->id]))
            ->with('success', 'Email sent to ' . mb_strtolower($data['email']) . '. It is in the Listing Emails log.');
    }

    /** AI: the email rewritten for this listing (staff read it before sending) */
    public function personalise(Request $request)
    {
        $t = $this->target($request);
        $request->validate(['subject' => 'required|string|max:250', 'body' => 'required|string|max:20000']);
        try {
            [$s, $b, $engine] = Ai::personalise($t, (string) $request->input('subject'), (string) $request->input('body'));
        } catch (\Throwable $e) {
            return response()->json(['ok' => false, 'message' => $e->getMessage()], 422);
        }
        return response()->json(['ok' => true, 'subject' => $s, 'body' => $b, 'engine' => $engine]);
    }

    /** AI agent: read the official website and suggest the best address */
    public function findEmails(Request $request)
    {
        $t = $this->target($request);
        @set_time_limit(90);
        $found = EmailFinder::find($t);
        if (!$found['emails']) {
            return response()->json(['ok' => false, 'message' => $found['error'] ?: 'No email address is written on the ' . $found['read'] . ' official page(s) we could read (' . implode(', ', $found['hosts']) . ').']);
        }
        [$list, $engine] = Ai::pickEmails($t, $found);
        foreach ($list as &$r) $r['why_not'] = Invites::addressBlockers($r['email']);
        return response()->json(['ok' => true, 'emails' => $list, 'read' => $found['read'], 'engine' => $engine, 'hosts' => $found['hosts']]);
    }

    /** keep a found address on the organisation (Admission email) or the campus (Campus email) */
    public function saveEmail(Request $request)
    {
        $t = $this->target($request);
        $email = mb_strtolower(trim((string) $request->validate(['email' => 'required|email|max:190'])['email']));
        if ($t['campus']) {
            DB::table('campuses')->where('id', $t['campus']->id)->update(['campus_email' => $email, 'updated_at' => now()]);
            $where = 'Campus email';
        } else {
            DB::table('organisations')->where('id', $t['org']->id)->update(['helpdesk_email' => $email, 'updated_at' => now()]);
            $where = 'Admission email';
        }
        return response()->json(['ok' => true, 'message' => "Saved as the $where of " . $t['label'] . '.']);
    }

    // ------------------------------------------------------------------ email texts

    public function templates()
    {
        $rows = [];
        foreach (OwnerFields::TYPES as $type => $title) {
            foreach (Invites::LEVELS as $level => $levelTitle) {
                [$s, $b, $custom] = Invites::template($type, $level);
                $rows[] = compact('type', 'title', 'level', 'levelTitle', 's', 'b', 'custom');
            }
        }
        return view('admin.listing-invites.templates', ['rows' => $rows]);
    }

    public function saveTemplate(Request $request)
    {
        $data = $request->validate([
            'type' => 'required|integer|in:' . implode(',', array_keys(OwnerFields::TYPES)), 'level' => 'required|in:organisation,campus',
            'subject' => 'required_unless:reset,1|nullable|string|max:250', 'body' => 'required_unless:reset,1|nullable|string|max:15000', 'reset' => 'nullable|boolean',
        ]);
        $label = OwnerFields::TYPES[$data['type']] . ' / ' . Invites::LEVELS[$data['level']];
        if (!empty($data['reset'])) {
            DB::table('listing_invite_templates')->where('organisation_type_id', $data['type'])->where('level', $data['level'])->delete();
            return back()->with('success', "$label: back to the built-in text.");
        }
        if (!str_contains($data['body'], '{claim_link}')) {
            return back()->withInput()->with('error', "$label: the text must keep {claim_link} (the link to claim the listing).");
        }
        DB::table('listing_invite_templates')->updateOrInsert(
            ['organisation_type_id' => $data['type'], 'level' => $data['level']],
            ['subject' => trim($data['subject']), 'body' => trim($data['body']), 'updated_by' => $this->adminId(), 'updated_at' => now(), 'created_at' => now()]
        );
        return back()->with('success', "$label: text saved.");
    }

    // ------------------------------------------------------------------ AI reply in the staff mailbox (CRM > Mail)

    public function draftReply(Request $request)
    {
        $data = $request->validate(['subject' => 'nullable|string|max:300', 'thread' => 'required|string|max:60000', 'to' => 'nullable|string|max:500']);
        $from = (string) (preg_match('/[^\s,<>"]+@[^\s,<>"]+/', (string) ($data['to'] ?? ''), $m) ? $m[0] : '');
        $staff = auth('admin')->user()?->name ?? auth()->user()?->name ?? 'Team Enrollzy';
        try {
            [$reply, $engine, $listing] = Ai::draftReply((string) ($data['subject'] ?? ''), $data['thread'], $from, $staff);
        } catch (\Throwable $e) {
            return response()->json(['ok' => false, 'message' => $e->getMessage()], 422);
        }
        return response()->json(['ok' => true, 'reply' => $reply, 'engine' => $engine, 'listing' => $listing]);
    }

    // ------------------------------------------------------------------ public: unsubscribe (signed link in every email)

    public function unsubscribe(Request $request)
    {
        abort_unless($request->hasValidSignature(), 403, 'This link is not valid.');
        $email = mb_strtolower((string) $request->query('e'));
        $done = $request->isMethod('post');
        if ($done) Invites::optOut($email);
        $already = !$done && DB::table('listing_invite_optouts')->where('email', $email)->exists();
        return view('admin.listing-invites.unsubscribe', compact('email', 'done', 'already'));
    }
}
