<?php

namespace App\Support\CallingApp;

use App\Models\Admin;
use App\Models\CallingDevice;
use App\Models\PhoneCall;
use App\Support\Calling\CommandCenter;
use App\Support\Leads\LeadAccess;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Data for the Calling App's mobile CRM screens (29 Nov 2026). Reuses the calling dashboard's own rules
 * (CommandCenter: roles, team scope, queues, targets), so the phone and the laptop always show the same numbers.
 */
class MobileData
{
    public function __construct(private CommandCenter $cc) {}

    /** telecaller | teamlead | admin (anyone else with calling access is treated as a telecaller) */
    public function role(Admin $u): string
    {
        return $this->cc->role($u) ?? (LeadAccess::isTop($u) ? 'admin' : 'telecaller');
    }

    public function scope(Admin $u): array
    {
        $role = $this->role($u);
        return $role === 'telecaller' ? [$u->id] : $this->cc->scope($u);
    }

    /** the calling dashboard's filters the phone passes on (same names as the laptop's filter form) */
    public const FILTERS = ['start_date', 'end_date', 'call_status_id', 'category', 'city', 'filter_name', 'important', 'staff_id', 'session_id'];

    /**
     * 30 Nov 2026: the logged-in person's lists exactly as the laptop Calling Dashboard builds them
     * (CallingController::dashboard): My Queue (today's follow-ups, overdue, reassigned, new, in its order), Team
     * (leads given to the team, not yet called) and Completed (called in the date range, latest call per lead).
     * Same date range (default: the last 7 days), same filters, same rules: after a status is saved with a later
     * follow-up date the lead leaves the queue and shows under Completed, as on the laptop.
     */
    public function crmLists(array $filters = []): array
    {
        $params = array_filter(array_intersect_key($filters, array_flip(self::FILTERS)), fn ($v) => $v !== null && $v !== '');
        $req = \Illuminate\Http\Request::create('/admin/students-crm/calling-dashboard', 'GET', $params);
        $req->setUserResolver(fn () => auth()->user());
        $req->attributes->set('ez_lists', true);
        $req->attributes->set('ez_all_pending', true); // 2 Dec 2026: every assigned lead not called yet, after the follow-ups
        $res = app(\App\Http\Controllers\Admin\Hr\CallingController::class)->dashboard($req);

        $names = $this->cc->codes()['status_names'];
        $cats = DB::table('customer_categories')->pluck('name', 'id');
        $imp = array_flip(DB::table('important_leads')->pluck('customer_id')->all());
        $today = Carbon::today()->toDateString();
        $row = function ($c, $h, string $type, array $extra = []) use ($names, $cats, $imp, $today) {
            $due = $h && preg_match('/^\d{4}-\d{2}-\d{2}/', (string) $h->date_required) ? substr((string) $h->date_required, 0, 10) : null; // free-text column
            return (object) ($extra + [
                'id' => (int) $c->id, 'name' => $c->name, 'city' => $c->city, 'category' => $cats[$c->category_id] ?? null,
                'type' => $type, 'status' => $h ? ($names[$h->reason] ?? null) : null, 'comment' => $h ? trim(strip_tags((string) $h->comment)) : null,
                'due' => $due, 'call_id' => $h->id ?? null, 'called_at' => $h && $h->created_at ? Carbon::parse($h->created_at) : null,
                'important' => isset($imp[(int) $c->id]), 'staff' => null, 'today' => $today,
            ]);
        };

        $queue = [];
        foreach ($res['queue'] as $q) {
            $queue[] = $row($q['customer'], $q['history'] ?? null, $q['type'], ['called_today' => !empty($q['called_today']), 'was_reassigned' => !empty($q['was_reassigned'])]);
        }
        $team = [];
        foreach ($res['team']->load('customer') as $a) {
            if (!$a->customer) continue;
            $team[] = $row($a->customer, $a->latest_history, (string) $a->lead_type, ['staff' => $a->staff->name ?? null, 'assigned_at' => $a->updated_at]);
        }
        $done = [];
        foreach ($res['done']->load('customer') as $h) {
            if (!$h->customer) continue;
            $done[] = $row($h->customer, $h, 'done', ['staff' => $h->staff->name ?? null]);
        }
        $types = array_count_values(array_map(fn ($r) => $r->type, $queue));
        return ['queue' => $queue, 'team' => $team, 'done' => $done, 'start' => $res['start'], 'end' => $res['end'], 'isTop' => $res['isTop'],
            'counts' => ['queue' => count($queue), 'team' => count($team), 'done' => count($done),
                'due_today' => $types['due_today'] ?? 0, 'overdue' => $types['overdue'] ?? 0, 'reassigned' => $types['reassigned'] ?? 0, 'new' => $types['new'] ?? 0]];
    }

    /** the important leads (star on the call form) whose current owner is in these people's scope; follow-ups by date first */
    public function importantList(Admin $u): array
    {
        $q = DB::table('important_leads as il')
            ->join('users as c', 'c.id', '=', 'il.customer_id')
            ->leftJoinSub(DB::table('lead_assignments')->selectRaw('customer_id, MAX(id) AS mid')->groupBy('customer_id'), 'cur', 'cur.customer_id', '=', 'il.customer_id')
            ->leftJoin('lead_assignments as la', 'la.id', '=', 'cur.mid')
            ->leftJoin('admin as a', 'a.id', '=', 'la.staff_id')
            ->leftJoinSub(DB::table('calling_histories')->selectRaw('user_id, MAX(id) AS hid')->groupBy('user_id'), 'lh', 'lh.user_id', '=', 'il.customer_id')
            ->leftJoin('calling_histories as h', 'h.id', '=', 'lh.hid')
            ->whereNull('c.deleted_at');
        if (!LeadAccess::isTop($u)) $q->whereIn('la.staff_id', $this->scope($u));
        $rows = $q->orderByDesc('il.created_at')->limit(300)
            ->get(['c.id', 'c.name', 'c.city', 'c.category_id', 'a.name as staff', 'h.id as call_id', 'h.reason', 'h.comment', 'h.date_required', 'h.created_at as called_at']);
        $names = $this->cc->codes()['status_names'];
        $cats = DB::table('customer_categories')->pluck('name', 'id');
        $today = Carbon::today()->toDateString();
        $out = [];
        foreach ($rows as $r) {
            $due = preg_match('/^\d{4}-\d{2}-\d{2}/', (string) $r->date_required) ? substr((string) $r->date_required, 0, 10) : null;
            $out[] = (object) ['id' => (int) $r->id, 'name' => $r->name, 'city' => $r->city, 'category' => $cats[$r->category_id] ?? null,
                'type' => $r->call_id ? ($due ? ($due < $today ? 'overdue' : ($due === $today ? 'due_today' : 'upcoming')) : 'done') : 'new',
                'status' => $r->reason ? ($names[$r->reason] ?? null) : null, 'comment' => trim(strip_tags((string) $r->comment)),
                'due' => $due, 'call_id' => $r->call_id, 'called_at' => $r->called_at ? Carbon::parse($r->called_at) : null,
                'important' => true, 'staff' => $r->staff, 'today' => $today];
        }
        $rank = ['due_today' => 1, 'overdue' => 2, 'new' => 3, 'upcoming' => 4, 'done' => 5];
        usort($out, fn ($a, $b) => [$rank[$a->type], (string) $a->due] <=> [$rank[$b->type], (string) $b->due]);
        return $out;
    }

    /**
     * 2 Dec 2026 (owner): students saved as a reference, as leads to call: not called yet first, then follow-ups by date.
     * Whose: the student's current owner (latest assignment) or the person who saved the reference is in this person's scope.
     */
    public function referredList(Admin $u): array
    {
        if (!\Illuminate\Support\Facades\Schema::hasTable('lead_references')) return [];
        $q = DB::table('lead_references as r')
            ->join('users as c', 'c.id', '=', 'r.customer_id')
            ->leftJoin('users as s', 's.id', '=', 'r.referrer_id')
            ->leftJoinSub(DB::table('lead_assignments')->selectRaw('customer_id, MAX(id) AS mid')->groupBy('customer_id'), 'cur', 'cur.customer_id', '=', 'r.customer_id')
            ->leftJoin('lead_assignments as la', 'la.id', '=', 'cur.mid')
            ->leftJoin('admin as a', 'a.id', '=', 'la.staff_id')
            ->leftJoinSub(DB::table('calling_histories')->selectRaw('user_id, MAX(id) AS hid')->groupBy('user_id'), 'lh', 'lh.user_id', '=', 'r.customer_id')
            ->leftJoin('calling_histories as h', 'h.id', '=', 'lh.hid')
            ->whereNull('c.deleted_at');
        if (!LeadAccess::isTop($u)) {
            $ids = $this->scope($u);
            $q->where(fn ($w) => $w->whereIn('la.staff_id', $ids)->orWhereIn('r.added_by', $ids));
        }
        $rows = $q->orderByDesc('r.id')->limit(300)
            ->get(['c.id', 'c.name', 'c.city', 'c.category_id', 'a.name as staff', 's.name as referrer', 'r.course_interest',
                'h.id as call_id', 'h.reason', 'h.comment', 'h.date_required', 'h.created_at as called_at']);
        $names = $this->cc->codes()['status_names'];
        $cats = DB::table('customer_categories')->pluck('name', 'id');
        $imp = array_flip(DB::table('important_leads')->pluck('customer_id')->all());
        $today = Carbon::today()->toDateString();
        $out = [];
        foreach ($rows->unique('id') as $r) {
            $due = preg_match('/^\d{4}-\d{2}-\d{2}/', (string) $r->date_required) ? substr((string) $r->date_required, 0, 10) : null;
            $out[] = (object) ['id' => (int) $r->id, 'name' => $r->name, 'city' => $r->city,
                'category' => trim('Referred by ' . self::nice($r->referrer) . ($r->course_interest ? ' · wants ' . $r->course_interest : '')),
                'type' => $r->call_id ? ($due ? ($due < $today ? 'overdue' : ($due === $today ? 'due_today' : 'upcoming')) : 'done') : 'new',
                'status' => $r->reason ? ($names[$r->reason] ?? null) : null, 'comment' => trim(strip_tags((string) $r->comment)),
                'due' => $due, 'call_id' => $r->call_id, 'called_at' => $r->called_at ? Carbon::parse($r->called_at) : null,
                'important' => isset($imp[(int) $r->id]), 'staff' => $r->staff, 'today' => $today];
        }
        $rank = ['new' => 1, 'due_today' => 2, 'overdue' => 3, 'upcoming' => 4, 'done' => 5];
        usort($out, fn ($a, $b) => [$rank[$a->type], (string) $a->due] <=> [$rank[$b->type], (string) $b->due]);
        return $out;
    }

    /**
     * 30 Nov 2026: search every student this person may open (own leads; team leads: their team's; admins: all), any date,
     * by name, CRM id or the last digits of the number (results never show the number)
     */
    public function search(Admin $u, string $term): array
    {
        $term = trim($term);
        $digits = preg_replace('/\D/', '', $term);
        if (mb_strlen($term) < 2) return [];
        $q = DB::table('users as c')
            ->leftJoinSub(DB::table('lead_assignments')->selectRaw('customer_id, MAX(id) AS mid')->groupBy('customer_id'), 'cur', 'cur.customer_id', '=', 'c.id')
            ->leftJoin('lead_assignments as la', 'la.id', '=', 'cur.mid')
            ->leftJoin('admin as a', 'a.id', '=', 'la.staff_id')
            ->leftJoinSub(DB::table('calling_histories')->selectRaw('user_id, MAX(id) AS hid')->groupBy('user_id'), 'lh', 'lh.user_id', '=', 'c.id')
            ->leftJoin('calling_histories as h', 'h.id', '=', 'lh.hid')
            ->whereNull('c.deleted_at')
            ->where(function ($w) use ($term, $digits) {
                $w->where('c.name', 'like', '%' . str_replace(['%', '_'], ['\%', '\_'], $term) . '%');
                if ($digits !== '' && $digits === $term) {
                    $w->orWhere('c.id', (int) $digits);
                    if (strlen($digits) >= 4) $w->orWhere('c.phone', 'like', '%' . $digits)->orWhere('c.mobile', 'like', '%' . $digits);
                }
            });
        if (!LeadAccess::isTop($u)) $q->whereIn('la.staff_id', $this->scope($u));
        $rows = $q->orderByDesc('h.id')->limit(40)
            ->get(['c.id', 'c.name', 'c.city', 'c.category_id', 'a.name as staff', 'h.id as call_id', 'h.reason', 'h.comment', 'h.date_required', 'h.created_at as called_at']);
        $names = $this->cc->codes()['status_names'];
        $cats = DB::table('customer_categories')->pluck('name', 'id');
        $imp = array_flip(DB::table('important_leads')->whereIn('customer_id', $rows->pluck('id'))->pluck('customer_id')->all());
        $today = Carbon::today()->toDateString();
        return $rows->map(function ($r) use ($names, $cats, $imp, $today) {
            $due = preg_match('/^\d{4}-\d{2}-\d{2}/', (string) $r->date_required) ? substr((string) $r->date_required, 0, 10) : null;
            return (object) ['id' => (int) $r->id, 'name' => $r->name, 'city' => $r->city, 'category' => $cats[$r->category_id] ?? null,
                'type' => $r->call_id ? ($due ? ($due < $today ? 'overdue' : ($due === $today ? 'due_today' : 'upcoming')) : 'done') : 'new',
                'status' => $r->reason ? ($names[$r->reason] ?? null) : null, 'comment' => trim(strip_tags((string) $r->comment)), 'due' => $due,
                'call_id' => $r->call_id, 'called_at' => $r->called_at ? Carbon::parse($r->called_at) : null,
                'important' => isset($imp[(int) $r->id]), 'staff' => $r->staff, 'today' => $today];
        })->all();
    }

    /** the one lead to call now: a student who called back, then the top of the CRM queue */
    public function nextLead(array $lists, array $callbacks): ?object
    {
        if ($callbacks) return $callbacks[0];
        return $lists['queue'][0] ?? null;
    }

    /** students who called these staff members' phones today and haven't been called back since */
    public function callbacks(array $staffIds, int $limit = 20): array
    {
        if (!CallingApp::ready()) return [];
        // 30 Nov 2026: answered calls from students count too, until a status is saved for them
        $missed = PhoneCall::whereIn('admin_id', $staffIds)->whereIn('direction', ['missed', 'rejected', 'incoming'])
            ->where('started_at', '>=', now()->subDay())->whereNotNull('customer_id')
            ->orderByDesc('started_at')->get(['customer_id', 'started_at', 'admin_id', 'direction'])->unique('customer_id');
        // 30 Nov 2026: "Call me back" on the details page counts too
        if (\App\Support\CallingApp\Shares::ready()) {
            $asked = DB::table('lead_share_events as e')->join('lead_shares as s', 's.id', '=', 'e.share_id')
                ->whereIn('s.admin_id', $staffIds)->where('e.type', 'callback')->where('e.created_at', '>=', now()->subDay())
                ->orderByDesc('e.created_at')->get(['s.customer_id', 'e.created_at as started_at', 's.admin_id']);
            $missed = $missed->concat($asked->map(fn ($r) => (object) ['customer_id' => $r->customer_id, 'started_at' => \Carbon\Carbon::parse($r->started_at), 'admin_id' => $r->admin_id]))
                ->sortByDesc('started_at')->unique('customer_id')->values();
        }
        $out = [];
        foreach ($missed as $m) {
            $answered = ($m->direction ?? null) === 'incoming';
            // done once a status is saved after their call (or, for a missed call, once someone called them back)
            $statusSaved = DB::table('calling_histories')->where('user_id', $m->customer_id)->where('created_at', '>', $m->started_at)->exists();
            $calledBack = !$answered && PhoneCall::where('customer_id', $m->customer_id)->where('direction', 'outgoing')->where('started_at', '>', $m->started_at)->exists();
            if ($statusSaved || $calledBack) continue;
            $u = DB::table('users')->where('id', $m->customer_id)->first(['id', 'name', 'phone', 'mobile', 'city']);
            if (!$u) continue;
            $u->missed_at = $m->started_at;
            $u->answered = $answered;
            $u->type = 'callback';
            $u->status = null;
            $u->category = null;
            $u->comment = null;
            $out[] = $u;
            if (count($out) >= $limit) break;
        }
        return $out;
    }

    /** today's numbers for these people: calls saved, connected, talk time and calls made from phones */
    public function today(array $ids): array
    {
        $m = $this->cc->sum($this->cc->metrics($ids, Carbon::today(), now()->addSecond()));
        $phone = CallingApp::ready() ? PhoneCall::whereIn('admin_id', $ids)->where('started_at', '>=', Carbon::today())
            ->selectRaw("SUM(direction = 'outgoing') AS made, SUM(direction = 'outgoing' AND duration_sec > 0) AS answered,
                         SUM(direction IN ('missed','rejected')) AS missed, COALESCE(SUM(duration_sec), 0) AS talk")->first() : null;
        return $m + ['made' => (int) ($phone->made ?? 0), 'answered' => (int) ($phone->answered ?? 0),
            'missed' => (int) ($phone->missed ?? 0), 'talk' => (int) ($phone->talk ?? 0)];
    }

    public function dailyTarget(int $id): int
    {
        return rescue(fn () => $this->cc->dailyTarget($id), 60, false);
    }

    /** the team board: per person today's numbers, queue, work status and phone */
    public function team(array $ids): array
    {
        $people = Admin::whereIn('id', $ids)->orderBy('name')->get(['id', 'name', 'role', 'profile_image']);
        $metrics = $this->cc->metrics($ids, Carbon::today(), now()->addSecond());
        $queues = $this->cc->queues($ids);
        $live = rescue(fn () => $this->cc->live($ids), [], false);
        $devices = CallingApp::ready() ? CallingDevice::whereIn('admin_id', $ids)->whereNull('revoked_at')->get()->groupBy('admin_id') : collect();
        $talk = CallingApp::ready() ? PhoneCall::whereIn('admin_id', $ids)->where('started_at', '>=', Carbon::today())
            ->groupBy('admin_id')->selectRaw('admin_id, COALESCE(SUM(duration_sec),0) AS talk, SUM(direction = \'outgoing\') AS made')->get()->keyBy('admin_id') : collect();
        $rows = [];
        foreach ($people as $p) {
            $dev = ($devices[$p->id] ?? collect())->sortByDesc('last_seen_at')->first();
            $rows[] = (object) [
                'id' => $p->id, 'name' => $p->name, 'role' => $p->role,
                'm' => $metrics[$p->id] ?? ['calls' => 0, 'conn' => 0],
                'q' => $queues[$p->id] ?? ['overdue' => 0, 'today' => 0, 'fresh' => 0, 'owned' => 0],
                'live' => $live[$p->id] ?? null,
                'phone' => $dev ? ($dev->isOnline() ? 'online' : 'offline') : 'none',
                'talk' => (int) ($talk[$p->id]->talk ?? 0),
                'made' => (int) ($talk[$p->id]->made ?? 0),
                'target' => $this->dailyTarget($p->id),
            ];
        }
        usort($rows, fn ($a, $b) => $b->m['calls'] <=> $a->m['calls']);
        return $rows;
    }

    /** one lead: details, recent calls (statuses) and phone calls */
    public function lead(int $id): ?array
    {
        $u = DB::table('users as u')->leftJoin('customer_categories as cat', 'cat.id', '=', 'u.category_id')
            ->where('u.id', $id)->whereNull('u.deleted_at')
            ->first(['u.id', 'u.name', 'u.phone', 'u.mobile', 'u.email', 'u.city', 'u.state', 'u.dob', 'u.lead_quality_id', 'cat.name as category', 'u.created_at',
                'u.program_level', 'u.interested_in_course', 'u.interested_in_ids', 'u.session_ids', 'u.mode', 'u.school_type']);
        if (!$u) return null;
        $names = $this->cc->codes()['status_names'];
        $history = DB::table('calling_histories as ch')->leftJoin('admin as a', 'a.id', '=', 'ch.updated_by')
            ->leftJoin('calling_actions as ac', 'ac.id', '=', 'ch.calling_action_id')
            ->where('ch.user_id', $id)->orderByDesc('ch.id')->limit(15)
            ->get(['ch.reason', 'ch.comment', 'ch.date_required', 'ch.created_at', 'a.name as staff', 'ac.name as action'])
            ->map(function ($h) use ($names) { $h->status = $names[$h->reason] ?? '—'; return $h; });
        $calls = CallingApp::ready() ? PhoneCall::with('staff:id,name')->where('customer_id', $id)->orderByDesc('started_at')->limit(15)->get() : collect();
        $owner = DB::table('lead_assignments as la')->join('admin as a', 'a.id', '=', 'la.staff_id')->where('la.customer_id', $id)->orderByDesc('la.id')->first(['a.id', 'a.name']);
        $quality = $u->lead_quality_id ? DB::table('lead_qualities')->where('id', $u->lead_quality_id)->value('name') : null;
        return ['lead' => $u, 'history' => $history, 'calls' => $calls, 'owner' => $owner, 'quality' => $quality,
            'attempts' => CallingApp::ready() ? CallingApp::attemptsToday($id) : 0];
    }

    /** may this staff member open this lead on the phone? (own leads; team leads: their team's; admins: all) */
    public function canOpen(Admin $u, int $customerId): bool
    {
        if (!LeadAccess::canSee($u, $customerId)) return false;
        if (LeadAccess::isTop($u)) return true;
        $owner = DB::table('lead_assignments')->where('customer_id', $customerId)->orderByDesc('id')->value('staff_id');
        return $owner && in_array((int) $owner, $this->scope($u), true);
    }

    /** the status form's choices, connected statuses first */
    public function formChoices(Admin $u): array
    {
        $org = $u->organization_id;
        $byOrg = fn ($q) => $q->where(fn ($w) => $w->where('organization_id', $org)->orWhereNull('organization_id'));
        $statuses = $byOrg(DB::table('calling_status')->whereNull('deleted_at')->where('status', 1))
            ->orderByDesc('is_connected')->orderBy('name')
            ->get(['id', 'name', 'date_require', 'comment_require', 'is_more_details', 'calling_action_id', 'is_connected']);
        $actions = $byOrg(DB::table('calling_actions')->where('status', 1))->orderBy('name')->get(['id', 'name']);
        $qualities = DB::table('lead_qualities')->orderBy('id')->get(['id', 'name']);
        // 30 Nov 2026: the laptop form's "Target Program of Interest" choices
        $levels = DB::table('program_levels')->where('status', 1)->orderBy('id')->get(['id', 'title']);
        $modes = DB::table('program_types')->where('status', 1)->orderBy('id')->get(['id', 'title']);
        $sessions = DB::table('customer_sessions')->where('status', 'active')->when($org, fn ($q) => $q->where('organization_id', $org))->orderBy('name')->get(['id', 'name']);
        $schoolTypes = DB::table('campus_type_news')->where('status', 1)->orderBy('title')->get(['id', 'title']);
        return compact('statuses', 'actions', 'qualities', 'levels', 'modes', 'sessions', 'schoolTypes');
    }

    /** what the student is interested in now (the users columns the call form keeps): values and names for the form */
    public function programme(object $u): array
    {
        $first = function ($v) {
            $a = is_string($v) ? json_decode($v, true) : $v;
            return is_array($a) ? ($a[0] ?? null) : ($v ?: null);
        };
        $course = $u->interested_in_course;
        $uni = $first($u->interested_in_ids);
        return [
            'level' => (string) ($u->program_level ?? ''),
            'course' => (string) ($course ?? ''),
            'course_name' => is_numeric($course) ? (string) DB::table('courses')->where('id', $course)->value('name') : (string) $course,
            'uni' => (string) ($uni ?? ''),
            'uni_name' => is_numeric($uni) ? (string) DB::table('organisations')->where('id', $uni)->value('name') : (string) $uni,
            'session' => (string) ($first($u->session_ids) ?? ''),
            'mode' => (string) ($u->mode ?? ''),
            'school_type' => (string) ($u->school_type ?? ''),
        ];
    }

    public static function talk(int $sec): string
    {
        return $sec >= 3600 ? intdiv($sec, 3600) . 'h ' . intdiv($sec % 3600, 60) . 'm' : ($sec >= 60 ? intdiv($sec, 60) . 'm' : $sec . 's');
    }

    /** names are often saved in capitals: "RITIK PAL" -> "Ritik Pal" (mixed-case names are left as they are) */
    public static function nice(?string $name): string
    {
        $n = trim((string) $name);
        if ($n === '') return 'Student';
        return $n === mb_strtoupper($n) || $n === mb_strtolower($n) ? mb_convert_case(mb_strtolower($n), MB_CASE_TITLE) : $n;
    }

    public static function initials(?string $name): string
    {
        $parts = preg_split('/\s+/', trim((string) $name)) ?: [];
        $i = strtoupper(substr($parts[0] ?? '?', 0, 1) . substr($parts[1] ?? '', 0, 1));
        return $i !== '' ? $i : '?';
    }
}
