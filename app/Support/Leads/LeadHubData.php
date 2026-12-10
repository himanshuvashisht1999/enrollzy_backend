<?php

namespace App\Support\Leads;

use App\Support\Phone;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/** Queries behind CRM > Lead Hub (28 Nov 2026): list, counts, student timeline and the new-lead bell. */
final class LeadHubData
{
    /** form key => label (same keys as the website's App\Support\Leads\LeadHub; later sources: Meta, Google, surveys, WhatsApp) */
    public const SOURCES = [
        'institution_enquiry' => 'Institution page enquiry', 'course_enquiry' => 'Course page enquiry', 'home_enquiry' => 'Home page enquiry',
        'scholarship' => 'Scholarship enquiry', 'platform' => 'E-learning platform enquiry', 'online_degree' => 'Online degree enquiry',
        'expert_enquiry' => 'Expert enquiry', 'contact_us' => 'Contact Us form', 'career_roadmap' => 'Career roadmap',
        'book_session' => 'Expert session booking', 'exam_alert' => 'Exam / counselling alerts', 'signup' => 'Website sign-up',
        'enquiry' => 'Other enquiry form', 'meta_ads' => 'Meta lead form', 'google_ads' => 'Google lead form', 'survey' => 'Survey form',
        'whatsapp' => 'WhatsApp campaign', 'import' => 'Imported list', 'reference' => 'Student reference',
    ];

    public static function label(?string $source): string
    {
        return self::SOURCES[$source] ?? ($source ? ucfirst(str_replace('_', ' ', $source)) : 'Enquiry');
    }

    public static function overdueMinutes(): int
    {
        return max(5, (int) (DB::table('lead_hub_settings')->where('key', 'overdue_minutes')->value('value') ?: 30));
    }

    /** SQL: a call to this student after the enquiry arrived */
    private const CALLED = 'EXISTS (SELECT 1 FROM calling_histories h WHERE h.user_id = l.customer_id AND h.created_at >= l.created_at)';

    /** Enquiries in the pools of $me, newest first, with filters q / source / pool / status / from / to / campaign / assigned. */
    public static function query($me, array $f = [])
    {
        $q = DB::table('leads as l')
            ->leftJoin('users as u', 'u.id', '=', 'l.customer_id')
            ->leftJoin('lead_assignments as la', 'la.customer_id', '=', 'l.customer_id')
            ->leftJoin('admin as a', 'a.id', '=', 'la.staff_id')
            ->select('l.*', 'u.name as student_name', 'la.staff_id', 'a.name as staff_name')
            ->selectRaw('(SELECT MAX(h.created_at) FROM calling_histories h WHERE h.user_id = l.customer_id) AS last_call_at')
            ->selectRaw(self::CALLED . ' AS was_called')
            ->orderByDesc('l.id');
        LeadAccess::scope($q, $me, 'l.lead_pool_id');
        // 4 Dec 2026 (owner): a telecaller (no admin role, nobody reporting to them) sees only the leads assigned to them
        if ($me && !\App\Support\Calling\LeadAssign::isManager($me)) $q->where('la.staff_id', $me->id);

        if (!empty($f['q'])) {
            $term = trim($f['q']);
            $ten = Phone::ten($term);
            $q->where(function ($w) use ($term, $ten) {
                if ($ten) $w->orWhere('l.phone10', $ten);
                $w->orWhere('l.name', 'like', '%' . $term . '%')->orWhere('l.email', 'like', '%' . $term . '%')->orWhere('l.subject', 'like', '%' . $term . '%');
                if (preg_match('/^ENZ-?(\d+)$/i', $term, $m)) $w->orWhere('l.id', (int) $m[1] - 10000);
            });
        }
        if (!empty($f['source'])) $q->where('l.source', $f['source']);
        if (!empty($f['pool'])) LeadAccess::wherePools($q, [(int) $f['pool']], 'l.lead_pool_id');
        if (!empty($f['from'])) $q->where('l.created_at', '>=', Carbon::parse($f['from'])->startOfDay());
        if (!empty($f['to'])) $q->where('l.created_at', '<=', Carbon::parse($f['to'])->endOfDay());
        if (!empty($f['campaign'])) $q->where(fn ($w) => $w->where('l.utm_campaign', 'like', '%' . $f['campaign'] . '%')->orWhere('l.utm_source', 'like', '%' . $f['campaign'] . '%'));
        if (($f['assigned'] ?? '') === 'yes') $q->whereNotNull('la.staff_id');
        if (($f['assigned'] ?? '') === 'no') $q->whereNull('la.staff_id')->whereNotNull('l.customer_id');
        if (($f['assigned'] ?? '') === 'me') $q->where('la.staff_id', auth()->id());

        $cut = now()->subMinutes(self::overdueMinutes());
        match ($f['status'] ?? '') {
            'new' => $q->whereNotNull('l.customer_id')->whereRaw('NOT ' . self::CALLED)->where('l.created_at', '>=', $cut),
            'overdue' => $q->whereNotNull('l.customer_id')->whereRaw('NOT ' . self::CALLED)->where('l.created_at', '<', $cut)->where('l.source', '<>', 'signup'),
            'waiting' => $q->whereNotNull('l.customer_id')->whereRaw('NOT ' . self::CALLED),
            'contacted' => $q->whereRaw(self::CALLED),
            'no_mobile' => $q->whereNull('l.customer_id'),
            default => null,
        };
        return $q;
    }

    /** Count cards (last 30 days, same filters except status and dates). */
    public static function counts($me, array $f): array
    {
        $f = array_diff_key($f, array_flip(['status', 'from', 'to']));
        $cut = now()->subMinutes(self::overdueMinutes())->format('Y-m-d H:i:s');
        $row = self::query($me, $f)->reorder()->where('l.created_at', '>=', now()->subDays(30))
            ->select(DB::raw('COUNT(*) AS c_total')) // replaces the list columns
            ->selectRaw('SUM(l.created_at >= ?) AS c_today', [now()->startOfDay()->format('Y-m-d H:i:s')])
            ->selectRaw('SUM(l.customer_id IS NOT NULL AND NOT ' . self::CALLED . ' AND l.created_at >= ?) AS c_new', [$cut])
            ->selectRaw('SUM(l.customer_id IS NOT NULL AND NOT ' . self::CALLED . ' AND l.created_at < ? AND l.source <> \'signup\') AS c_overdue', [$cut])
            ->selectRaw('SUM(' . self::CALLED . ') AS c_contacted')
            ->selectRaw('SUM(l.customer_id IS NULL) AS c_no_mobile')
            ->selectRaw('SUM(l.is_new_student = 1) AS c_new_students')
            ->first();
        $out = [];
        foreach (['total', 'today', 'new', 'overdue', 'contacted', 'no_mobile', 'new_students'] as $k) $out[$k] = (int) ($row->{'c_' . $k} ?? 0);
        return $out;
    }

    /** Status, labels and links for display. */
    public static function decorate(Collection $rows, $me = null): Collection
    {
        $cut = now()->subMinutes(self::overdueMinutes());
        // 4 Dec 2026 (owner): the student's latest call (status, action, next call, by whom) for the Status column
        $ids = $rows->pluck('customer_id')->filter()->map(fn ($v) => (int) $v)->unique()->values()->all();
        $calls = !$ids ? collect() : DB::table('calling_histories as h')
            ->joinSub(DB::table('calling_histories')->selectRaw('MAX(id) AS id')->whereIn('user_id', $ids)->groupBy('user_id'), 'm', 'm.id', '=', 'h.id')
            ->leftJoin('calling_status as s', 's.id', '=', 'h.reason')
            ->leftJoin('calling_actions as ca', 'ca.id', '=', 'h.calling_action_id')
            ->leftJoin('admin as a', 'a.id', '=', 'h.updated_by')
            ->get(['h.user_id', 'h.created_at', 'h.date_required', 's.name as status_name', 'ca.name as action_name', 'a.name as by_name'])
            ->keyBy('user_id');
        foreach ($rows as $r) {
            $c = $r->customer_id ? $calls->get((int) $r->customer_id) : null;
            $r->call_status = $c->status_name ?? null;
            $r->call_action = $c->action_name ?? null;
            $r->call_by = $c->by_name ?? null;
            $r->call_at = $c->created_at ?? null;
            $r->call_next = $c->date_required ?? null;
            $r->can_history = $me && $r->customer_id ? \App\Support\Calling\LeadAssign::canSeeHistory($me, (int) $r->customer_id, $r->staff_id ? (int) $r->staff_id : null) : false;
            $r->can_assign = $me && $r->customer_id ? \App\Support\Calling\LeadAssign::canMove($me, $r->staff_id ? (int) $r->staff_id : null) : false;
            $r->ref = 'ENZ-' . (10000 + $r->id);
            $r->source_label = self::label($r->source);
            $r->pool_name = LeadAccess::poolName($r->lead_pool_id ? (int) $r->lead_pool_id : null);
            $r->hub_status = !$r->customer_id ? 'no_mobile' : ($r->was_called ? 'contacted' : (Carbon::parse($r->created_at)->lt($cut) && $r->source !== 'signup' ? 'overdue' : 'new'));
            $r->hub_status_label = ['no_mobile' => 'No mobile', 'contacted' => 'Contacted', 'overdue' => 'Overdue', 'new' => 'Not called yet'][$r->hub_status];
        }
        return $rows;
    }

    /** Everything about one student, newest first. */
    public static function timeline(object $student): array
    {
        $events = collect();
        $leads = DB::table('leads')->where('customer_id', $student->id)->orderByDesc('id')->get();
        foreach ($leads as $l) {
            $events->push(['at' => $l->created_at, 'kind' => 'enquiry', 'icon' => 'fa-inbox', 'title' => self::label($l->source) . ' · ENZ-' . (10000 + $l->id),
                'detail' => trim(($l->subject ?: '') . "\n" . ($l->message ?: '')), 'url' => $l->page_url,
                'meta' => array_filter(['Programme' => $l->programme, 'City' => trim(($l->city ?? '') . ' ' . ($l->state ?? '')), 'Campaign' => trim(($l->utm_source ?? '') . ' ' . ($l->utm_campaign ?? '')), 'First page' => $l->landing_url])]);
        }
        $calls = DB::table('calling_histories as h')->leftJoin('calling_status as s', 's.id', '=', 'h.reason')->leftJoin('admin as a', 'a.id', '=', 'h.updated_by')
            ->where('h.user_id', $student->id)->orderByDesc('h.id')->limit(200)
            ->get(['h.created_at', 'h.comment', 'h.date_required', 's.name as status', 'a.name as staff']);
        foreach ($calls as $c) {
            $events->push(['at' => $c->created_at, 'kind' => 'call', 'icon' => 'fa-phone', 'title' => 'Call: ' . ($c->status ?: 'status not set') . ($c->staff ? ' · ' . $c->staff : ''),
                'detail' => (string) $c->comment, 'url' => null, 'meta' => array_filter(['Next call' => $c->date_required])]);
        }
        $logs = DB::table('lead_activity_logs as g')->leftJoin('admin as a', 'a.id', '=', 'g.admin_id')
            ->where('g.customer_id', $student->id)->whereIn('g.action_type', ['assigned', 'reassigned', 'auto_assigned', 'website_created', 'website_enquiry'])
            ->orderByDesc('g.id')->limit(100)->get(['g.created_at', 'g.action_type', 'g.description', 'a.name as by']);
        foreach ($logs as $g) {
            $events->push(['at' => $g->created_at, 'kind' => 'log', 'icon' => 'fa-user-tag', 'title' => $g->description ?: ucfirst(str_replace('_', ' ', $g->action_type)),
                'detail' => $g->by ? 'By ' . $g->by : '', 'url' => null, 'meta' => []]);
        }
        $assignment = DB::table('lead_assignments as la')->leftJoin('admin as a', 'a.id', '=', 'la.staff_id')->where('la.customer_id', $student->id)
            ->first(['la.created_at', 'la.updated_at', 'a.name as staff']);
        return [
            'student' => $student, 'events' => $events->sortByDesc('at')->values(), 'assignment' => $assignment,
            'pool' => LeadAccess::poolName($student->lead_pool_id ? (int) $student->lead_pool_id : null), 'leadCount' => $leads->count(), 'callCount' => $calls->count(),
        ];
    }

    /** The new-lead bell: [new, overdue, latest] for hub users, [mine, mine_latest] for callers whose students enquired. */
    public static function pulse($me): array
    {
        $out = ['on' => false, 'new' => 0, 'overdue' => 0, 'mine' => 0, 'latest' => [], 'max_id' => 0];
        $hub = $me->can('lead-hub-browse');
        $item = fn ($r) => ['id' => (int) $r->id, 'name' => $r->name, 'what' => self::label($r->source), 'ago' => Carbon::parse($r->created_at)->diffForHumans(),
            // callers open their calling dashboard (where the student is back on top); hub users the student's timeline
            'url' => $hub ? route('admin.lead-hub.student', $r->customer_id) : route('admin.students-crm.calling-dashboard.index')];
        if ($me->can('lead-hub-browse')) {
            $out['on'] = true;
            $base = self::query($me, ['status' => 'waiting'])->where('l.created_at', '>=', now()->subDays(7))->where('l.source', '<>', 'signup');
            $cut = now()->subMinutes(self::overdueMinutes());
            $out['new'] = (clone $base)->count();
            $out['overdue'] = (clone $base)->where('l.created_at', '<', $cut)->count();
            // 3 Dec 2026 (owner): a notice for EVERY new lead (any source, called or not), not only the ones still waiting
            $fresh = self::query($me)->where('l.created_at', '>=', now()->subDays(2));
            $out['latest'] = (clone $fresh)->limit(8)->get()->map(fn ($r) => $item($r) + ['called' => (bool) $r->was_called, 'staff' => $r->staff_name])->all();
            $out['max_id'] = (int) ((clone $fresh)->reorder()->max('l.id') ?? 0);
        }
        $mine = DB::table('leads as l')->join('lead_assignments as la', 'la.customer_id', '=', 'l.customer_id')
            ->where('la.staff_id', $me->id)->where('l.created_at', '>=', now()->subDays(3))->where('l.source', '<>', 'signup')
            ->whereRaw('NOT ' . self::CALLED)->select('l.id', 'l.name', 'l.source', 'l.created_at', 'l.customer_id')->orderByDesc('l.id');
        $out['mine'] = (clone $mine)->count();
        if ($out['mine']) {
            $out['on'] = true;
            if (!$out['latest']) $out['latest'] = (clone $mine)->limit(6)->get()->map($item)->all();
            $out['max_id'] = max($out['max_id'], (int) (clone $mine)->reorder()->max('l.id'));
        } elseif (!$out['on']) {
            $out['on'] = DB::table('lead_assignments')->where('staff_id', $me->id)->exists();
        }
        $out['hub_url'] = $me->can('lead-hub-browse') ? route('admin.lead-hub.index', ['status' => 'waiting']) : null;
        return $out;
    }
}
