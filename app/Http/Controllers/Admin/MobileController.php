<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\PhoneCall;
use App\Support\CallingApp\CallingApp;
use App\Support\CallingApp\MobileData;
use App\Support\Leads\LeadAccess;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * The Calling App's CRM screens (29 Nov 2026): /admin/m. Mobile-first pages shown inside the Enrollzy Calling app (or
 * a phone browser). Home follows the role: telecaller = my day + next lead; calling manager = team today + own leads;
 * admin = overview. Saving a call status uses the calling module's own store route, so the rules stay the same.
 */
class MobileController extends Controller
{
    public function __construct(private MobileData $data) {}

    private function base(string $tab): array
    {
        $me = auth()->user();
        return [
            'me' => $me,
            'role' => $this->data->role($me),
            'tab' => $tab,
            'inApp' => str_contains((string) request()->userAgent(), 'EnrollzyCalling'),
            'hideNumbers' => CallingApp::numbersHiddenFor($me),
            'appReady' => CallingApp::ready(),
            // 30 Nov 2026: this person's phone runs an app too old to send the details SMS (shown as a notice on every page)
            'oldApp' => $this->oldApp($me),
        ];
    }

    /**
     * 2 Dec 2026 (owner): after a call started in the app, its status must be saved before the next student shows.
     * The latest app call of the last 3 hours with no status saved for that student since it began; null when none.
     */
    public static function pendingStatusFor($me): ?int
    {
        if (!$me || !CallingApp::ready()) return null;
        $r = DB::table('call_requests')->where('admin_id', $me->id)->where('kind', 'call')->where('payload', 'app')
            ->whereIn('status', ['picked', 'done'])->where('created_at', '>=', now()->subHours(3))->orderByDesc('id')->first(['customer_id', 'created_at']);
        if (!$r) return null;
        $saved = DB::table('calling_histories')->where('user_id', $r->customer_id)->where('created_at', '>=', $r->created_at)->exists();
        return $saved || !DB::table('users')->where('id', $r->customer_id)->exists() ? null : (int) $r->customer_id;
    }

    private function statusGate($me)
    {
        $cid = self::pendingStatusFor($me);
        if (!$cid || !$this->data->canOpen($me, $cid)) return null;
        // 3 Dec 2026: keep the "Saved" message of the status just saved (a callback, say), so it is clear that save worked
        // and that this form is a different student's earlier app call (before, it looked as if the save had failed)
        $keep = array_filter(['saved' => request('saved') ? 1 : null, 'note' => request('note') ? mb_substr((string) request('note'), 0, 140) : null]);
        return redirect()->to(route('admin.mobile.status', $cid) . '?' . http_build_query(['after_call' => 1, 'must' => 1] + $keep));
    }

    /** when the pending app call to this student was made (for the "save this call first" banner) */
    private static function pendingCallAt($me, int $cid): ?\Carbon\Carbon
    {
        $at = DB::table('call_requests')->where('admin_id', $me->id)->where('customer_id', $cid)->where('kind', 'call')->where('payload', 'app')
            ->orderByDesc('id')->value('created_at');
        return $at ? \Carbon\Carbon::parse($at) : null;
    }

    private function oldApp($me): ?string
    {
        if (!$me || !CallingApp::ready()) return null;
        $d = CallingApp::activeDevice($me->id);
        // 1 Dec 2026: the latest app (1.2: attendance at the office + details SMS)
        return $d && version_compare((string) $d->app_version, CallingApp::LATEST_APP, '<') ? (string) $d->app_version : null;
    }

    public function home()
    {
        $b = $this->base('home');
        $me = $b['me'];
        if ($gate = $this->statusGate($me)) return $gate;
        if ($b['role'] === 'telecaller') {
            $lists = $this->data->crmLists();
            $callbacks = $this->data->callbacks([$me->id]);
            return view('admin.mobile.home_caller', $b + [
                'lists' => $lists, 'callbacks' => $callbacks, 'next' => $this->data->nextLead($lists, $callbacks),
                'today' => $this->data->today([$me->id]), 'target' => $this->data->dailyTarget($me->id),
            ]);
        }
        $ids = $this->data->scope($me);
        $team = $this->data->team(array_values(array_diff($ids, $b['role'] === 'teamlead' ? [] : [$me->id])));
        $extra = [];
        if ($b['role'] === 'admin' && $b['appReady']) {
            $extra['recent'] = PhoneCall::with(['customer:id,name', 'staff:id,name'])->orderByDesc('started_at')->limit(8)->get();
        }
        return view('admin.mobile.home_team', $b + $extra + [
            'team' => $team, 'today' => $this->data->today($ids),
            'callbacks' => $this->data->callbacks($ids, 5),
        ]);
    }

    /**
     * Leads, 30 Nov 2026: the laptop Calling Dashboard's own tabs and order (MobileData::crmLists): My Queue, Team
     * (team leads / admins), Completed, plus Important and "Called you". Filters = the dashboard's filters.
     */
    public function leads(Request $request)
    {
        $b = $this->base('leads');
        $me = $b['me'];
        if ($gate = $this->statusGate($me)) return $gate;
        $f = $request->only(MobileData::FILTERS);
        $people = collect();
        if ($b['role'] !== 'telecaller') {
            $ids = $this->data->scope($me);
            $people = \App\Models\Admin::whereIn('id', $ids)->where('id', '<>', $me->id)->orderBy('name')->get(['id', 'name']);
            if (!empty($f['staff_id']) && $f['staff_id'] !== 'all' && !in_array((int) $f['staff_id'], $ids, true)) unset($f['staff_id']);
        } else {
            unset($f['staff_id']);
        }
        $lists = $this->data->crmLists($f);
        $important = $this->data->importantList($me);
        $referred = $this->data->referredList($me); // 2 Dec 2026
        $callbacks = $this->data->callbacks([$me->id]);

        $tabs = ['queue' => 'My queue', 'team' => 'Team', 'done' => 'Completed', 'important' => 'Important', 'referred' => 'Referred'];
        if ($b['role'] === 'telecaller' && !$lists['counts']['team']) unset($tabs['team']);
        if ($lists['isTop']) unset($tabs['queue']);   // admins have no calling queue (same as the laptop)
        $tab = isset($tabs[$request->input('tab')]) ? $request->input('tab') : array_key_first($tabs);
        $rows = $tab === 'important' ? $important : ($tab === 'referred' ? $referred : $lists[$tab]);
        $type = $tab === 'queue' && in_array($request->input('type'), ['due_today', 'overdue', 'reassigned', 'new'], true) ? $request->input('type') : null;
        if ($type) $rows = array_values(array_filter($rows, fn ($r) => $r->type === $type));
        // search box: every student I may open, any date (e.g. a student who called back)
        $search = trim((string) $request->input('q', ''));
        if ($search !== '') { $rows = $this->data->search($me, $search); $type = null; }
        $shown = min(count($rows), 50 * max(1, (int) $request->input('more', 1)));

        // filter choices (the laptop's lists)
        $org = $me->organization_id;
        $statuses = DB::table('calling_status')->whereNull('deleted_at')->where('status', 1)
            ->when($org, fn ($q) => $q->where('organization_id', $org))->orderBy('name')->get(['id', 'name']);
        $categories = DB::table('customer_categories')->where('parent_id', 0)->when($org, fn ($q) => $q->where('organization_id', $org))->orderBy('name')->get(['id', 'name']);
        $cities = DB::table('users as c')->join('lead_assignments as la', 'la.customer_id', '=', 'c.id')
            ->whereIn('la.staff_id', $b['role'] === 'telecaller' ? [$me->id] : $this->data->scope($me))
            ->whereNotNull('c.city')->where('c.city', '<>', '')->distinct()->orderBy('c.city')->limit(400)->pluck('c.city');

        return view('admin.mobile.leads', $b + [
            'lists' => $lists, 'important' => $important, 'referred' => $referred, 'callbacks' => $callbacks, 'tabs' => $tabs, 'ltab' => $tab, 'type' => $type, // 2 Dec 2026: ltab (the layout's $tab is the bottom menu)
            'rows' => array_slice($rows, 0, $shown), 'total' => count($rows), 'f' => $f, 'people' => $people,
            'statuses' => $statuses, 'categories' => $categories, 'cities' => $cities, 'search' => $search,
            'filtered' => (bool) array_diff_key(array_filter($f, fn ($v) => $v !== null && $v !== ''), array_flip(['staff_id'])),
        ]);
    }

    public function lead(int $id)
    {
        $b = $this->base('leads');
        abort_unless($this->data->canOpen($b['me'], $id), 403, 'This student is not in your list.');
        $d = $this->data->lead($id);
        abort_unless($d, 404);
        return view('admin.mobile.lead', $b + $d + ['punches' => \App\Support\Calling\LeadPunch::forLead($id),
            'isImportant' => DB::table('important_leads')->where('customer_id', $id)->exists()]);
    }

    public function status(int $id)
    {
        $b = $this->base('leads');
        abort_unless($this->data->canOpen($b['me'], $id), 403, 'This student is not in your list.');
        $d = $this->data->lead($id);
        abort_unless($d, 404);
        $last = $b['appReady'] ? PhoneCall::where('customer_id', $id)->where('admin_id', $b['me']->id)->where('direction', 'outgoing')
            ->where('started_at', '>=', now()->subMinutes(30))->orderByDesc('started_at')->first() : null;
        $me = $b['me'];
        return view('admin.mobile.status', $b + $d + $this->data->formChoices($me) + [
            'lastCall' => $last, 'afterCall' => request()->boolean('after_call'), 'mustSave' => request()->boolean('must') && self::pendingStatusFor($me) === $id, 'mustAt' => request()->boolean('must') ? self::pendingCallAt($me, $id) : null, 'justSaved' => request()->boolean('saved'),
            // 30 Nov 2026: programme of interest, important / escalate (the laptop form's flags), Punch lead
            'prog' => $this->data->programme($d['lead']),
            'flags' => app(\App\Support\Calling\LeadFlags::class)->state($id),
            'manager' => $me->manager_id ? \App\Models\Admin::where('id', $me->manager_id)->value('name') : null,
            'punchTo' => \App\Support\Calling\LeadPunch::ready() ? \App\Support\Calling\LeadPunch::punchTo() : null,
        ]);
    }

    /** programme of interest search on the phone form: courses or universities by name (id + name) */
    public function options(Request $request)
    {
        $q = trim((string) $request->input('q', ''));
        if (mb_strlen($q) < 2) return response()->json([]);
        $like = '%' . str_replace(['%', '_'], ['\%', '\_'], $q) . '%';
        $rows = $request->input('type') === 'university'
            ? DB::table('organisations')->where('status', 1)->where('name', 'like', $like)->orderByRaw('name LIKE ? DESC', [$q . '%'])->orderBy('name')->limit(20)->get(['id', 'name'])
            : DB::table('courses')->where('status', 1)->where('name', 'like', $like)->orderByRaw('name LIKE ? DESC', [$q . '%'])->orderBy('name')->limit(20)->get(['id', 'name']);
        return response()->json($rows);
    }

    /** the punch person's requests on the phone (copy the message, mark punched) */
    public function punches(Request $request)
    {
        $b = $this->base('more');
        abort_unless(\App\Support\Calling\LeadPunch::ready(), 404);
        // 30 Nov 2026: callers follow their own requests (punched or waiting)
        if (!\App\Support\Calling\LeadPunch::canHandle($b['me'])) {
            return view('admin.mobile.punches_mine', $b + ['rows' => \App\Support\Calling\LeadPunch::mine($b['me']->id)]);
        }
        $status = $request->input('status') === 'done' ? 'done' : 'open';
        return view('admin.mobile.punches', $b + ['status' => $status, 'rows' => \App\Support\Calling\LeadPunch::list($status, 100),
            'openCount' => DB::table('lead_punches')->where('status', 'open')->count()]);
    }

    /** 30 Nov 2026: student references saved by me (team leads: the team), with the lead's status and the commission state */
    /** 2 Dec 2026: escalations on the phone: open threads (raised by me or sent to me) + history search */
    public function escalations(Request $request)
    {
        $b = $this->base('more');
        abort_unless(\App\Support\Calling\Escalations::ready(), 404);
        $esc = app(\App\Support\Calling\Escalations::class);
        $tab = $request->input('tab') === 'history' ? 'history' : 'open';
        $open = $esc->open($b['me']);
        [$from, $to] = \App\Http\Controllers\Admin\Calling\EscalationController::range($request);
        $history = $tab === 'history' ? $esc->history($b['me'], (string) $request->input('q', ''), $from, $to)->paginate(30)->withQueryString() : null;
        return view('admin.mobile.escalations', $b + ['etab' => $tab, 'open' => $open, 'unread' => $esc->unreadFor($b['me'], $open), 'history' => $history,
            'q' => (string) $request->input('q', ''), 'from' => $from, 'to' => $to]);
    }

    public function escalation(int $id)
    {
        $b = $this->base('more');
        abort_unless(\App\Support\Calling\Escalations::ready(), 404);
        $esc = app(\App\Support\Calling\Escalations::class);
        $e = $esc->find($id);
        abort_unless($e && $esc->canSee($b['me'], $e), 404);
        $esc->markRead($id, $b['me']);
        return view('admin.mobile.escalation', $b + ['e' => $e, 'thread' => $esc->thread($e), 'forwardTo' => $e->status === 'open' ? $esc->forwardOptions($e, $b['me']) : collect()]);
    }

    public function references(Request $request)
    {
        $b = $this->base('more');
        abort_unless(\App\Support\Calling\LeadReferences::ready(), 404);
        $ids = \App\Support\Calling\LeadReferences::scopeIds($b['me']);
        $rows = \App\Support\Calling\LeadReferences::base()->when($ids !== null, fn ($q) => $q->whereIn('r.added_by', $ids))
            ->orderByDesc('r.id')->paginate(30)->withQueryString();
        return view('admin.mobile.references', $b + ['rows' => $rows, 'many' => $ids === null || count($ids) > 1]);
    }

    public function calls(Request $request)
    {
        $b = $this->base('calls');
        abort_unless($b['appReady'], 404);
        $me = $b['me'];
        $ids = $this->data->scope($me);
        $type = $request->input('type');
        $day = $request->input('day', 'today');
        // 30 Nov 2026 (owner): SMS history - every "Send details" (from lead_shares), with the phone's SMS job when there
        // was one. No job = the SMS was never sent (phone not linked, offline, app older than 1.1, daily limit).
        if ($type === 'sms') {
            $sq = DB::table('lead_shares as s')
                ->leftJoin('call_requests as r', 'r.id', '=', 's.call_request_id')
                ->leftJoin('users as c', 'c.id', '=', 's.customer_id')
                ->leftJoin('admin as a', 'a.id', '=', 's.admin_id')
                ->whereIn('s.admin_id', $ids)
                ->select([DB::raw("'details' as kind"), 's.id', 's.customer_id', DB::raw("COALESCE(r.status, 'none') as status"), 'r.note', 's.created_at', 'c.name as student', 'a.name as staff',
                    's.code', 's.items', 's.opened_count', 's.last_opened_at']);
            // 1 Dec 2026: the automatic SMS after a missed call (kept as call_requests kind auto_sms; the column is varchar(8))
            $mq = DB::table('call_requests as r')
                ->leftJoin('users as c', 'c.id', '=', 'r.customer_id')
                ->leftJoin('admin as a', 'a.id', '=', 'r.admin_id')
                ->where('r.kind', 'auto_sms')->whereIn('r.admin_id', $ids)
                ->select([DB::raw("'missed' as kind"), 'r.id', 'r.customer_id', 'r.status', 'r.note', 'r.created_at', 'c.name as student', 'a.name as staff',
                    DB::raw('NULL as code'), DB::raw('NULL as items'), DB::raw('NULL as opened_count'), DB::raw('NULL as last_opened_at')]);
            foreach ([[$sq, 's'], [$mq, 'r']] as [$qq, $t]) {
                if ($day === 'today') $qq->where("$t.created_at", '>=', now()->startOfDay());
                elseif ($day === 'yesterday') $qq->whereBetween("$t.created_at", [now()->subDay()->startOfDay(), now()->startOfDay()]);
            }
            $sms = \App\Support\CallingApp\Shares::ready()
                ? DB::query()->fromSub($sq->unionAll($mq), 'u')->orderByDesc('created_at')->paginate(30)->withQueryString() : collect();
            return view('admin.mobile.calls', $b + ['calls' => null, 'sms' => $sms, 'type' => $type, 'day' => $day, 'many' => count($ids) > 1]);
        }
        $q = PhoneCall::with(['customer:id,name', 'staff:id,name'])->whereIn('admin_id', $ids)->orderByDesc('started_at');
        if ($type === 'missed') $q->whereIn('direction', ['missed', 'rejected']);
        elseif (in_array($type, ['outgoing', 'incoming'], true)) $q->where('direction', $type);
        if ($day === 'today') $q->where('started_at', '>=', now()->startOfDay());
        elseif ($day === 'yesterday') $q->whereBetween('started_at', [now()->subDay()->startOfDay(), now()->startOfDay()]);
        $calls = $q->paginate(30)->withQueryString();
        return view('admin.mobile.calls', $b + ['calls' => $calls, 'type' => $type, 'day' => $day, 'many' => count($ids) > 1]);
    }

    public function more()
    {
        $b = $this->base('more');
        $device = $b['appReady'] ? CallingApp::activeDevice($b['me']->id) : null;
        // 7 Dec 2026 (owner): "Daily limits" opens a panel: today's calls per SIM on this phone; admins change the limits there
        $sims = [];
        if ($device) {
            $done = CallingApp::todayBySim($device->id);
            foreach (($device->sims ?: [['slot' => 0]]) as $s) {
                $slot = (int) ($s['slot'] ?? 0);
                $sims[] = ['name' => 'SIM ' . ($slot + 1) . (!empty($s['label']) ? ' (' . $s['label'] . ')' : ''), 'n' => $done[$slot] ?? 0];
                unset($done[$slot]);
            }
            foreach ($done as $slot => $n) { // calls from a SIM the phone no longer lists
                $sims[] = ['name' => 'SIM ' . ((int) $slot + 1), 'n' => $n];
            }
        }
        return view('admin.mobile.more', $b + ['device' => $device, 'isTop' => LeadAccess::isTop($b['me']), 'config' => CallingApp::appConfig($b['me']), 'simsToday' => $sims]);
    }

    /** 7 Dec 2026: admins change the two daily limits from the phone (More > Daily limits) */
    public function saveLimits(Request $request)
    {
        abort_unless(CallingApp::ready(), 404);
        abort_unless(LeadAccess::isTop(auth()->user()), 403, 'Only admins can change the daily limits.');
        $data = $request->validate([
            'sim_daily_limit' => 'required|integer|min:1|max:500',
            'lead_daily_attempts' => 'required|integer|min:1|max:20',
        ], [], ['sim_daily_limit' => 'calls a day per SIM', 'lead_daily_attempts' => 'tries a day per student']);
        CallingApp::saveSettings([
            'calling_app_sim_daily_limit' => $data['sim_daily_limit'],
            'calling_app_lead_daily_attempts' => $data['lead_daily_attempts'],
        ]);

        return redirect()->route('admin.mobile.more')->with('success', 'Daily limits saved: ' . $data['sim_daily_limit'] . ' calls per SIM, '
            . $data['lead_daily_attempts'] . ' tries per student. Phones pick this up within a few seconds.');
    }

    // ------------------------------------------------------------ 30 Nov 2026: Send details

    /** pick courses / scholarships / a link for this student */
    public function share(int $id)
    {
        $b = $this->base('leads');
        abort_unless(\App\Support\CallingApp\Shares::ready(), 404, 'Import database/db_changes_2026_11_30_lead_shares.sql first.');
        abort_unless(\App\Support\CallingApp\Shares::canShare($b['me'], $id), 403, 'This student is not in your list.');
        $d = $this->data->lead($id);
        abort_unless($d, 404);
        [$device, $why] = \App\Support\CallingApp\Shares::sender($b['me']);
        return view('admin.mobile.share', $b + $d + [
            // 30 Nov 2026 (owner): type -> organisation -> campus -> department -> course -> details
            'types' => \App\Support\CallingApp\Shares::orgTypes(),
            'startOrg' => \App\Support\CallingApp\Shares::startOrg($id),
            'details' => \App\Support\CallingApp\Shares::DETAILS,
            'defaultDetails' => \App\Support\CallingApp\Shares::DEFAULT_DETAILS,
            'canSend' => (bool) $device, 'whyNot' => $why,
            'sample' => 'Hi ' . (explode(' ', \App\Support\CallingApp\MobileData::nice($d['lead']->name))[0] ?? 'there') . ', '
                . (explode(' ', \App\Support\CallingApp\MobileData::nice($b['me']->name))[0] ?? '') . ' from Enrollzy here. Your course details: '
                . rtrim((string) config('cns.frontend_url'), '/') . '/d/xxxxxxx',
        ]);
    }

    /** the picker's lists, one step at a time: orgs of a type, campuses, departments, courses */
    public function shareOptions(Request $request)
    {
        abort_unless(\App\Support\CallingApp\Shares::ready(), 404);
        $S = \App\Support\CallingApp\Shares::class;
        $org = (int) $request->input('org');
        $campus = preg_match('/^[0-9a-f-]{36}$/i', (string) $request->input('campus')) ? $request->input('campus') : null;
        $dept = preg_match('/^[0-9a-f-]{36}$/i', (string) $request->input('dept')) ? $request->input('dept') : null;
        return response()->json(match ($request->input('step')) {
            'orgs' => $S::orgs((int) $request->input('type', 1)),
            'campuses' => $org ? $S::campuses($org) : [],
            'departments' => $org ? $S::departments($org, $campus) : [],
            'courses' => $org ? $S::courses($org, $campus, $dept) : [],
            default => [],
        });
    }

    public function shareSearch(Request $request)
    {
        abort_unless(\App\Support\CallingApp\Shares::ready(), 404);
        $q = (string) $request->input('q', '');
        return response()->json($request->input('type') === 'scholarship'
            ? \App\Support\CallingApp\Shares::searchScholarships($q)
            : \App\Support\CallingApp\Shares::searchCourses($q));
    }

    public function shareStore(Request $request, int $id)
    {
        $me = auth()->user();
        abort_unless(\App\Support\CallingApp\Shares::ready(), 404);
        abort_unless(\App\Support\CallingApp\Shares::canShare($me, $id), 403);
        $data = $request->validate([
            'org_id' => 'nullable|integer',
            'campus_id' => ['nullable', 'regex:/^[0-9a-f-]{36}$/i'],
            'details' => 'nullable|array', 'details.*' => 'in:' . implode(',', array_keys(\App\Support\CallingApp\Shares::DETAILS)),
            'courses' => 'nullable|array|max:5', 'courses.*' => 'integer',
            'scholarships' => 'nullable|array|max:3', 'scholarships.*' => 'integer',
            'link_title' => 'nullable|string|max:80',
            'link_url' => ['nullable', 'url', 'max:500', 'regex:#^https://#i'],
            'note' => 'nullable|string|max:290',
        ], ['link_url.regex' => 'The link must start with https://']);
        // courses only from the organisation picked (the SMS and the page carry its name)
        $orgId = (int) ($data['org_id'] ?? 0);
        $orgName = $orgId ? \App\Support\CallingApp\Shares::orgName($orgId) : null;
        $courses = $orgName ? \Illuminate\Support\Facades\DB::table('organisation_courses')->whereIn('id', $data['courses'] ?? [])->where('organisation_id', $orgId)
            ->where('status', 1)->pluck('id')->map(fn ($v) => (int) $v)->values()->all() : [];
        $schol = \Illuminate\Support\Facades\DB::table('scholarships')->whereIn('id', $data['scholarships'] ?? [])->where('status', 1)->pluck('id')->map(fn ($v) => (int) $v)->values()->all();
        $links = !empty($data['link_url']) ? [['title' => trim($data['link_title'] ?? '') ?: 'More details', 'url' => $data['link_url']]] : [];
        if (!$courses && !$schol && !$links) {
            return back()->withInput()->withErrors(['courses' => 'Pick at least one course, scholarship or link.']);
        }
        $details = array_values(array_unique($data['details'] ?? \App\Support\CallingApp\Shares::DEFAULT_DETAILS));
        $items = ['courses' => $courses, 'scholarships' => $schol, 'links' => $links];
        if ($orgName) $items += ['org_id' => $orgId, 'org_name' => $orgName, 'campus_id' => $data['campus_id'] ?? null, 'details' => $details ?: ['fees']];
        [$share, $err] = \App\Support\CallingApp\Shares::create($me, $id, $items, $data['note'] ?? null);
        return redirect()->route('admin.mobile.lead', $id)->with($err ? 'shareError' : 'ok', $err
            ? 'Details page made, but the SMS was not sent: ' . $err
            : 'Sending the details SMS from your phone…')->with('shareId', $share->id);
    }

    /** the browser checks whether the phone sent the SMS */
    public function shareStatus(\App\Models\LeadShare $share)
    {
        abort_unless($share->admin_id === auth()->id() || LeadAccess::isTop(auth()->user()), 403);
        \App\Support\CallingApp\CallingApp::expireOld();
        $share->load('request');
        return response()->json(['state' => $share->smsState(), 'note' => $share->request->note ?? null]);
    }
}
