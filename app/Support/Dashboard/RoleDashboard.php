<?php

namespace App\Support\Dashboard;

use App\Models\Admin;
use App\Support\Calling\CommandCenter;
use App\Support\Leads\LeadAccess;
use App\Support\Leads\LeadHubData;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Schema;

/**
 * Dashboard per employee role (28 Nov 2026).
 *  - Calling team (telecallers, team leads): their calling command-center home, unchanged (DashboardController).
 *  - Admin / super admin / CEO: "Business overview": leads, calling, team, approvals, work, money, with the calling monitor one click away.
 *  - Everyone else: "My day" (attendance, my tasks, today's meetings, notices) plus the sections their permissions allow:
 *    Lead Hub (lead-hub-browse), Team & leave (staff-browse / attandance-browse / leaves-browse), approvals (experts-browse,
 *    organisations-edit, exm-watcher-manage, community-questions-browse), work (work-management-team-work-browse),
 *    money (accounting-dashboard-browse, billing-invoices-browse), content (organisations-browse, blogs-browse).
 * Every widget is computed in rescue(): a missing table or column hides that widget, never the page.
 */
final class RoleDashboard
{
    /**
     * Sections a role always sees, even when the role has few permissions (owner, 28 Nov 2026: "dashboard as per the role").
     * Numbers only: a tile or row links to its page only when the person may open that page.
     */
    public const ROLE_SECTIONS = [
        'human resource' => ['team'], 'hr' => ['team'],
        'manager' => ['team', 'work'],
        'operations' => ['approvals', 'work'],
        'content manager' => ['content', 'approvals'],
        'social media' => ['content'],
        'counselor' => ['followups', 'leads'], 'counsellor' => ['followups', 'leads'],
        'cto' => ['work', 'approvals'],
    ];

    public function __construct(private Admin $u) {}

    /** Shows a section: admins always; others by their role's defaults or by any of these permissions. */
    private function sees(string $section, string ...$perms): bool
    {
        if ($this->isTop()) return true;
        if (in_array($section, self::ROLE_SECTIONS[strtolower(trim((string) $this->u->role))] ?? [], true)) return true;
        return $perms && $this->can(...$perms);
    }

    /** The page link only when this person may open it. */
    private function link(?string $url, string ...$perms): ?string
    {
        return $url && ($this->isTop() || !$perms || $this->can(...$perms)) ? $url : null;
    }

    public function isTop(): bool
    {
        return LeadAccess::isTop($this->u) || strtolower((string) $this->u->role) === 'ceo';
    }

    private function can(string ...$perms): bool
    {
        if ($this->isTop()) return true;
        foreach ($perms as $p) if ($this->u->can($p)) return true;
        return false;
    }

    private static function url(string $route, array $params = []): ?string
    {
        return Route::has($route) ? route($route, $params) : null;
    }

    private static function has(string $table, ?string $column = null): bool
    {
        return (bool) rescue(fn () => $column ? Schema::hasColumn($table, $column) : Schema::hasTable($table), false, false);
    }

    /** Everything the view needs. */
    public function build(): array
    {
        $kpis = [];
        $panels = [];
        $w = fn (callable $f) => rescue($f, null, false);

        // ---- leads (Lead Hub)
        if ($this->sees('leads', 'lead-hub-browse') && LeadAccess::ready()) {
            $c = $w(fn () => LeadHubData::counts($this->u, []));
            if ($c) {
                $hub = $this->link(self::url('admin.lead-hub.index'), 'lead-hub-browse');
                $kpis[] = ['group' => 'Leads', 'label' => 'New enquiries today', 'value' => $c['today'], 'icon' => 'fa-inbox', 'tone' => 'primary', 'url' => $hub];
                $kpis[] = ['group' => 'Leads', 'label' => 'Not called yet', 'value' => $c['new'] + $c['overdue'], 'icon' => 'fa-phone-slash', 'tone' => 'warning', 'url' => $this->link(self::url('admin.lead-hub.index', ['status' => 'waiting']), 'lead-hub-browse')];
                $kpis[] = ['group' => 'Leads', 'label' => 'Overdue leads', 'value' => $c['overdue'], 'icon' => 'fa-exclamation-triangle', 'tone' => 'danger', 'url' => $this->link(self::url('admin.lead-hub.index', ['status' => 'overdue']), 'lead-hub-browse')];
                $kpis[] = ['group' => 'Leads', 'label' => 'New students (30 days)', 'value' => $c['new_students'], 'icon' => 'fa-user-plus', 'tone' => 'success', 'url' => $hub];
            }
            $latest = $w(fn () => LeadHubData::decorate(LeadHubData::query($this->u, ['status' => 'waiting'])->limit(6)->get()));
            if ($latest !== null) {
                $panels[] = ['key' => 'leads', 'title' => 'Leads waiting for a call', 'icon' => 'fa-inbox', 'url' => $this->link(self::url('admin.lead-hub.index', ['status' => 'waiting']), 'lead-hub-browse'),
                    'empty' => 'Every enquiry has been called.',
                    'items' => $latest->map(fn ($l) => ['text' => $l->name, 'meta' => $l->source_label . ' · ' . Carbon::parse($l->created_at)->diffForHumans(),
                        'badge' => $l->hub_status === 'overdue' ? ['Overdue', 'danger'] : ['New', 'primary'],
                        'url' => $l->customer_id ? $this->link(self::url('admin.lead-hub.student', ['customer' => $l->customer_id]), 'lead-hub-browse') : null])->all()];
            }
        }

        // ---- calling team (admins; team leads and telecallers have their own home)
        if ($this->isTop()) {
            $cc = app(CommandCenter::class);
            $calling = $w(function () use ($cc) {
                $ids = $cc->callers()->keys()->all();
                $today = $cc->sum($cc->metrics($ids, ...$cc->range('today')));
                $month = $cc->sum($cc->metrics($ids, ...$cc->range('month')));
                $per = $cc->metrics($ids, ...$cc->range('today'));
                return compact('ids', 'today', 'month', 'per');
            });
            if ($calling) {
                $mon = self::url('admin.calling.monitor');
                $kpis[] = ['group' => 'Calling', 'label' => 'Calls today', 'value' => $calling['today']['calls'], 'icon' => 'fa-phone', 'tone' => 'primary', 'url' => $mon];
                $kpis[] = ['group' => 'Calling', 'label' => 'Connected today', 'value' => $calling['today']['conn'], 'icon' => 'fa-phone-volume', 'tone' => 'info', 'url' => $mon,
                    'sub' => CommandCenter::pct($calling['today']['conn'], $calling['today']['calls']) . '% of calls'];
                $kpis[] = ['group' => 'Calling', 'label' => 'Follow-ups set today', 'value' => $calling['today']['fups'], 'icon' => 'fa-calendar-check', 'tone' => 'warning', 'url' => $mon];
                $kpis[] = ['group' => 'Calling', 'label' => 'Admissions this month', 'value' => $calling['month']['adm'], 'icon' => 'fa-graduation-cap', 'tone' => 'success', 'url' => $mon];
                $names = $cc->callers();
                $panels[] = ['key' => 'calling', 'title' => 'Calling team today', 'icon' => 'fa-headset', 'url' => $mon, 'empty' => 'No calling team members yet.',
                    'items' => collect($calling['per'])->map(fn ($m, $id) => ['text' => $names[$id]->name ?? ('Staff #' . $id),
                        'meta' => $m['calls'] . ' calls · ' . $m['conn'] . ' connected · ' . $m['fups'] . ' follow-ups',
                        'badge' => $m['calls'] ? null : ['No calls yet', 'secondary'], 'url' => null])->sortByDesc(fn ($i) => (int) $i['meta'])->values()->all()];
            }
        }

        // ---- team today + leave (HR, managers, admins)
        if ($this->sees('team', 'staff-browse', 'attandance-browse', 'leaves-browse')) {
            $team = $w(function () {
                $today = now()->toDateString();
                $staff = Admin::where(fn ($q) => $q->whereNull('status')->orWhere('status', 'active'))
                    ->when($this->u->organization_id, fn ($q) => $q->where('organization_id', $this->u->organization_id))->get(['id', 'name', 'role']);
                $staff = $staff->reject(fn ($s) => LeadAccess::isTop($s))->values();
                $ids = $staff->pluck('id')->all();
                $att = DB::table('attendance')->whereIn('staff_id', $ids ?: [0])->where('date', $today)->get(['staff_id', 'check_in', 'check_out'])->keyBy('staff_id');
                $onLeave = self::has('leaves') ? DB::table('leaves')->whereIn('staff_id', $ids ?: [0])->where('status', 'approved')
                    ->whereDate('date_from', '<=', $today)->whereDate('date_till', '>=', $today)->pluck('staff_id')->all() : [];
                $pending = self::has('leaves') ? DB::table('leaves')->whereIn('staff_id', $ids ?: [0])->where('status', 'pending')->count() : 0;
                $start = app(CommandCenter::class)->rules()->calling_shift_start ?? '10:00';
                $late = $att->filter(fn ($a) => $a->check_in && substr(Carbon::parse($a->check_in)->format('H:i'), 0, 5) > Carbon::parse($start)->addMinutes(15)->format('H:i'))->count();
                return compact('staff', 'att', 'onLeave', 'pending', 'late');
            });
            if ($team) {
                $present = $team['att']->count();
                $total = $team['staff']->count();
                $kpis[] = ['group' => 'Team', 'label' => 'Present today', 'value' => $present . ' / ' . $total, 'icon' => 'fa-user-check', 'tone' => 'success', 'url' => $this->link(self::url('admin.hr.attendance.index'), 'attandance-browse')];
                $kpis[] = ['group' => 'Team', 'label' => 'Late today', 'value' => $team['late'], 'icon' => 'fa-user-clock', 'tone' => 'warning', 'url' => $this->link(self::url('admin.hr.attendance.index'), 'attandance-browse')];
                $kpis[] = ['group' => 'Team', 'label' => 'On leave today', 'value' => count($team['onLeave']), 'icon' => 'fa-umbrella-beach', 'tone' => 'info', 'url' => $this->link(self::url('admin.hr.leaves.index'), 'leaves-browse')];
                $kpis[] = ['group' => 'Team', 'label' => 'Leave requests waiting', 'value' => $team['pending'], 'icon' => 'fa-envelope-open-text', 'tone' => 'danger', 'url' => $this->link(self::url('admin.hr.leaves.index'), 'leaves-browse')];
                $panels[] = ['key' => 'team', 'title' => 'Team today', 'icon' => 'fa-users', 'url' => $this->link(self::url('admin.hr.attendance.index'), 'attandance-browse'), 'empty' => 'No staff yet.',
                    'items' => $team['staff']->map(function ($s) use ($team) {
                        $a = $team['att'][$s->id] ?? null;
                        $badge = in_array($s->id, $team['onLeave']) ? ['On leave', 'info'] : (!$a ? ['Not in', 'secondary'] : ($a->check_out ? ['Left', 'dark'] : ['In', 'success']));
                        return ['text' => $s->name, 'meta' => trim(($s->role ?: '') . ($a && $a->check_in ? ' · in at ' . Carbon::parse($a->check_in)->format('h:i A') : '')), 'badge' => $badge, 'url' => null];
                    })->sortBy(fn ($i) => $i['badge'][0] === 'Not in' ? 0 : 1)->values()->all()];
            }
        }

        // ---- waiting for approval
        $approvals = [];
        if ($this->sees('approvals', 'experts-browse')) {
            $n = $w(fn () => DB::table('expert_applications')->whereIn('status', ['pending', 'under_review'])->count());
            if ($n !== null) $approvals[] = ['text' => 'Expert applications', 'count' => $n, 'url' => $this->link(self::url('expert-applications.index'), 'experts-browse')];
        }
        if ($this->sees('approvals', 'organisations-edit') && self::has('listing_claims')) {
            $n = $w(fn () => DB::table('listing_claims')->where('status', 'pending')->count());
            if ($n !== null) $approvals[] = ['text' => 'Institution claims', 'count' => $n, 'url' => $this->link(self::url('listing-claims.index'), 'organisations-edit')];
            if (self::has('listing_change_requests')) {
                $n = $w(fn () => DB::table('listing_change_requests')->where('status', 'pending')->count());
                if ($n !== null) $approvals[] = ['text' => 'Owner change requests', 'count' => $n, 'url' => $this->link(self::url('listing-claims.index'), 'organisations-edit')];
            }
        }
        if ($this->sees('approvals', 'exm-watcher-manage') && self::has('exm_watch_changes')) {
            $n = $w(fn () => DB::table('exm_watch_changes')->where('status', 'pending')->count());
            if ($n !== null) $approvals[] = ['text' => 'Exam updates found by the watcher', 'count' => $n, 'url' => $this->link(self::url('admin.exam-module.watcher'), 'exm-watcher-manage')];
        }
        if ($this->sees('approvals', 'community-questions-browse')) {
            $n = $w(fn () => DB::table('community_questions')->where('is_verified', 0)->count());
            if ($n !== null) $approvals[] = ['text' => 'Community questions to check', 'count' => $n, 'url' => $this->link(self::url('admin.community-questions.index'), 'community-questions-browse')];
        }
        if ($this->sees('approvals', 'accounting-expenses-browse') && self::has('expenses', 'status')) {
            $n = $w(fn () => DB::table('expenses')->where('status', 'submitted')->whereNull('deleted_at')->count());
            if ($n !== null) $approvals[] = ['text' => 'Expenses to approve', 'count' => $n, 'url' => $this->link(self::url('admin.accounting.expenses.index'), 'accounting-expenses-browse')];
        }
        if ($approvals) {
            $total = array_sum(array_column($approvals, 'count'));
            $panels[] = ['key' => 'approvals', 'title' => 'Waiting for approval', 'icon' => 'fa-clipboard-check', 'url' => null, 'empty' => 'Nothing is waiting.',
                'items' => array_map(fn ($a) => ['text' => $a['text'], 'meta' => null, 'badge' => [(string) $a['count'], $a['count'] ? 'danger' : 'secondary'], 'url' => $a['url']], $approvals),
                'total' => $total];
        }

        // ---- money
        if ($this->can('accounting-dashboard-browse', 'accounting-invoices-browse', 'billing-invoices-browse')) {
            $m = $w(function () {
                $out = [];
                if (self::has('sales_invoices', 'balance_due')) {
                    $q = DB::table('sales_invoices')->whereNull('deleted_at')->where('status', 'posted')->where('balance_due', '>', 0);
                    $out['due'] = (float) (clone $q)->sum('balance_due');
                    $out['overdue'] = (int) (clone $q)->whereDate('due_date', '<', now()->toDateString())->count();
                }
                if (self::has('billing_invoices')) $out['billing_unpaid'] = (int) DB::table('billing_invoices')->whereNull('deleted_at')->where('status', 'unpaid')->count();
                return $out;
            });
            if ($m) {
                if (isset($m['due'])) {
                    $kpis[] = ['group' => 'Money', 'label' => 'To be received', 'value' => '₹' . number_format($m['due']), 'icon' => 'fa-rupee-sign', 'tone' => 'success', 'url' => self::url('admin.accounting.invoices.index')];
                    $kpis[] = ['group' => 'Money', 'label' => 'Invoices overdue', 'value' => $m['overdue'], 'icon' => 'fa-file-invoice', 'tone' => 'danger', 'url' => self::url('admin.accounting.invoices.index')];
                }
                if (isset($m['billing_unpaid'])) {
                    $kpis[] = ['group' => 'Money', 'label' => 'Unpaid institute bills', 'value' => $m['billing_unpaid'], 'icon' => 'fa-file-invoice-dollar', 'tone' => 'warning', 'url' => self::url('admin.billing.invoices.index')];
                }
            }
        }

        // ---- work (my tasks for everyone; team view for admins / team managers)
        $orgId = $this->u->organization_id;
        $myTasks = $w(fn () => DB::table('tasks')->whereNull('deleted_at')->where('assigned_to', $this->u->id)->whereNotIn('status', ['completed', 'closed', 'verified'])
            ->orderByRaw('due_date IS NULL, due_date')->limit(6)->get(['id', 'title', 'due_date', 'status', 'priority']));
        $myOpen = $w(fn () => DB::table('tasks')->whereNull('deleted_at')->where('assigned_to', $this->u->id)->whereNotIn('status', ['completed', 'closed', 'verified'])->count()) ?? 0;
        $myOverdue = $w(fn () => DB::table('tasks')->whereNull('deleted_at')->where('assigned_to', $this->u->id)->whereNotIn('status', ['completed', 'closed', 'verified'])
            ->whereDate('due_date', '<', now()->toDateString())->count()) ?? 0;
        $myWork = self::url('admin.work_management.dashboard.my_work');
        if (!$this->isTop()) {
            $kpis[] = ['group' => 'My work', 'label' => 'My open tasks', 'value' => $myOpen, 'icon' => 'fa-tasks', 'tone' => 'primary', 'url' => $myWork];
            $kpis[] = ['group' => 'My work', 'label' => 'My overdue tasks', 'value' => $myOverdue, 'icon' => 'fa-hourglass-end', 'tone' => 'danger', 'url' => $myWork];
        }
        if ($this->sees('work', 'work-management-team-work-browse', 'work-management-dashboard-browse')) {
            $team = $w(function () use ($orgId) {
                $q = DB::table('tasks')->whereNull('deleted_at')->whereNotIn('status', ['completed', 'closed', 'verified'])->when($orgId, fn ($x) => $x->where('organization_id', $orgId));
                return ['open' => (clone $q)->count(), 'overdue' => (clone $q)->whereDate('due_date', '<', now()->toDateString())->count(),
                    'today' => (clone $q)->whereDate('due_date', now()->toDateString())->count(),
                    'projects' => self::has('projects') ? DB::table('projects')->whereNull('deleted_at')->whereIn('status', ['active', 'in_progress'])->count() : 0];
            });
            if ($team) {
                $wm = $this->link(self::url('admin.work_management.dashboard.team_work') ?? self::url('admin.work_management.dashboard'), 'work-management-team-work-browse', 'work-management-dashboard-browse');
                $kpis[] = ['group' => 'Work', 'label' => 'Team tasks open', 'value' => $team['open'], 'icon' => 'fa-list-check', 'tone' => 'primary', 'url' => $wm];
                $kpis[] = ['group' => 'Work', 'label' => 'Team tasks overdue', 'value' => $team['overdue'], 'icon' => 'fa-hourglass-end', 'tone' => 'danger', 'url' => $wm];
                $kpis[] = ['group' => 'Work', 'label' => 'Due today', 'value' => $team['today'], 'icon' => 'fa-calendar-day', 'tone' => 'warning', 'url' => $wm];
                $kpis[] = ['group' => 'Work', 'label' => 'Active projects', 'value' => $team['projects'], 'icon' => 'fa-diagram-project', 'tone' => 'info', 'url' => $this->link(self::url('admin.work_management.projects.index'), 'work-management-projects-browse')];
            }
        }
        if ($myTasks !== null) {
            $panels[] = ['key' => 'tasks', 'title' => 'My tasks', 'icon' => 'fa-tasks', 'url' => $myWork, 'empty' => 'No open tasks. Well done!',
                'items' => $myTasks->map(fn ($t) => ['text' => $t->title, 'meta' => $t->due_date ? 'Due ' . Carbon::parse($t->due_date)->format('d M') : 'No due date',
                    'badge' => $t->due_date && Carbon::parse($t->due_date)->lt(now()->startOfDay()) ? ['Overdue', 'danger'] : [ucfirst(str_replace('_', ' ', (string) $t->status)), 'secondary'],
                    'url' => self::url('admin.work_management.tasks.show', ['task' => $t->id])])->all()];
        }

        // ---- my follow-ups: students whose last call by me asked for a next call (counsellors and anyone who logs calls)
        if (!$this->isTop() && ($this->sees('followups') || $w(fn () => DB::table('calling_histories')->where('updated_by', $this->u->id)->exists()))) {
            $f = $w(function () {
                $last = DB::table('calling_histories')->where('updated_by', $this->u->id)->groupBy('user_id')->selectRaw('user_id, MAX(id) AS id');
                $rows = DB::table('calling_histories as h')->joinSub($last, 'l', 'l.id', '=', 'h.id')->leftJoin('users as u', 'u.id', '=', 'h.user_id')
                    ->whereNotNull('h.date_required')->where('h.date_required', '<>', '')
                    ->get(['h.user_id', 'h.date_required', 'u.name', 'u.mobile']);
                $today = now()->toDateString();
                $due = $rows->filter(fn ($r) => rescue(fn () => Carbon::parse($r->date_required)->toDateString() <= $today, false, false))
                    ->sortBy(fn ($r) => $r->date_required)->values();
                return ['today' => $due->filter(fn ($r) => Carbon::parse($r->date_required)->toDateString() === $today)->count(),
                    'overdue' => $due->filter(fn ($r) => Carbon::parse($r->date_required)->toDateString() < $today)->count(), 'list' => $due->take(8)];
            });
            if ($f) {
                $cm = $this->link(self::url('admin.hr.calling-module.index') ?? self::url('admin.students-crm.calling-module.index'), 'calling-module-browse', 'calling-dashboard-browse');
                $kpis[] = ['group' => 'My follow-ups', 'label' => 'Follow-ups due today', 'value' => $f['today'], 'icon' => 'fa-calendar-day', 'tone' => 'warning', 'url' => $cm];
                $kpis[] = ['group' => 'My follow-ups', 'label' => 'Follow-ups overdue', 'value' => $f['overdue'], 'icon' => 'fa-calendar-xmark', 'tone' => 'danger', 'url' => $cm];
                $panels[] = ['key' => 'followups', 'title' => 'My follow-ups', 'icon' => 'fa-phone', 'url' => $cm, 'empty' => 'No follow-ups due.',
                    'items' => $f['list']->map(fn ($r) => ['text' => $r->name ?: ($r->mobile ?: 'Student #' . $r->user_id), 'meta' => 'Call by ' . Carbon::parse($r->date_required)->format('d M'),
                        'badge' => Carbon::parse($r->date_required)->toDateString() < now()->toDateString() ? ['Overdue', 'danger'] : ['Today', 'warning'], 'url' => null])->all()];
            }
        }

        // ---- today's meetings + notices (everyone)
        $meetings = $w(fn () => DB::table('meetings as m')->leftJoin('meeting_participants as p', fn ($j) => $j->on('p.meeting_id', '=', 'm.id')->where('p.user_id', $this->u->id))
            ->whereNull('m.deleted_at')->whereDate('m.meeting_date', now()->toDateString())
            ->where(fn ($q) => $q->where('m.created_by', $this->u->id)->orWhereNotNull('p.id'))
            ->orderBy('m.start_time')->limit(6)->get(['m.id', 'm.title', 'm.start_time', 'm.meeting_link', 'm.location']));
        if ($meetings !== null) {
            $panels[] = ['key' => 'meetings', 'title' => "Today's meetings", 'icon' => 'fa-video', 'url' => self::url('admin.work_management.meetings.index'), 'empty' => 'No meetings today.',
                'items' => $meetings->map(fn ($m) => ['text' => $m->title, 'meta' => trim(($m->start_time ? Carbon::parse($m->start_time)->format('h:i A') : '') . ' ' . ($m->location ?: '')),
                    'badge' => null, 'url' => self::url('admin.work_management.meetings.show', ['meeting' => $m->id])])->all()];
        }
        $notices = $w(fn () => DB::table('notices')->whereNull('deleted_at')
            ->where(fn ($q) => $q->where('audience', 'all')->orWhere(fn ($x) => $x->where('audience', 'user')->where('audience_id', $this->u->id)))
            ->where(fn ($q) => $q->whereNull('expires_on')->orWhereDate('expires_on', '>=', now()->toDateString()))
            ->orderByDesc('pinned')->orderByDesc('id')->limit(4)->get(['id', 'title', 'priority', 'pinned', 'created_at']));
        if ($notices !== null && $notices->count()) {
            $panels[] = ['key' => 'notices', 'title' => 'Notice board', 'icon' => 'fa-thumbtack', 'url' => self::url('admin.calling.notices.index'), 'empty' => 'No notices.',
                'items' => $notices->map(fn ($n) => ['text' => $n->title, 'meta' => Carbon::parse($n->created_at)->format('d M'),
                    'badge' => $n->pinned ? ['Pinned', 'warning'] : ($n->priority === 'high' ? ['Important', 'danger'] : null), 'url' => self::url('admin.calling.notices.index')])->all()];
        }

        // ---- content (content team)
        if (!$this->isTop() && $this->sees('content', 'organisations-browse', 'blogs-browse', 'pages-browse')) {
            $c = $w(fn () => [
                'orgs' => DB::table('organisations')->where('status', 1)->when(self::has('organisations', 'deleted_at'), fn ($q) => $q->whereNull('deleted_at'))->count(),
                'blogs' => self::has('blogs') ? DB::table('blogs')->where('created_at', '>=', now()->startOfMonth())->count() : 0,
                'reviews' => self::has('entity_reviews') ? DB::table('entity_reviews')->whereNull('deleted_at')->where('verification_status', 'unverified')->count() : 0,
            ]);
            if ($c) {
                $kpis[] = ['group' => 'Content', 'label' => 'Institutions live', 'value' => number_format($c['orgs']), 'icon' => 'fa-university', 'tone' => 'primary', 'url' => $this->link(self::url('admin.organisations.index'), 'organisations-browse')];
                $kpis[] = ['group' => 'Content', 'label' => 'Blogs this month', 'value' => $c['blogs'], 'icon' => 'fa-blog', 'tone' => 'info', 'url' => $this->link(self::url('blogs.index'), 'blogs-browse')];
                $kpis[] = ['group' => 'Content', 'label' => 'Reviews to verify', 'value' => $c['reviews'], 'icon' => 'fa-star-half-alt', 'tone' => 'warning', 'url' => null];
            }
        }

        return [
            'profile' => $this->isTop() ? 'admin' : 'staff',
            'roleLabel' => $this->isTop() ? 'Admin' : ($this->u->role ?: 'Staff'),
            'kpiGroups' => collect($kpis)->groupBy('group')->all(),
            'panels' => $panels,
            'quick' => $this->quickLinks(),
            'monitorUrl' => $this->isTop() ? self::url('admin.calling.monitor') : null,
        ];
    }

    /** Shortcuts this person may open. */
    private function quickLinks(): array
    {
        $links = [
            ['Lead Hub', 'admin.lead-hub.index', 'fa-inbox', ['lead-hub-browse']],
            ['Calling monitor', 'admin.calling.monitor', 'fa-headset', []],
            ['Lead Assign', 'admin.students-crm.lead-assign.index', 'fa-tasks', ['lead-assign-browse']],
            ['My Work', 'admin.work_management.dashboard.my_work', 'fa-briefcase', ['work-management-my-work-browse', 'work-management-browse']],
            ['Meetings', 'admin.work_management.meetings.index', 'fa-video', ['work-management-meetings-browse']],
            ['Staff', 'admin.hr.staff.index', 'fa-id-badge', ['staff-browse']],
            ['Attendance', 'admin.hr.attendance.index', 'fa-user-check', ['attandance-browse']],
            ['Leaves', 'admin.hr.leaves.index', 'fa-umbrella-beach', ['leaves-browse']],
            ['Accounting', 'admin.accounting.dashboard', 'fa-calculator', ['accounting-dashboard-browse']],
            ['Institute billing', 'admin.billing.invoices.index', 'fa-file-invoice-dollar', ['billing-invoices-browse']],
            ['Institutions', 'admin.organisations.index', 'fa-university', ['organisations-browse']],
            ['Institution claims', 'listing-claims.index', 'fa-certificate', ['organisations-edit']],
            ['Expert applications', 'expert-applications.index', 'fa-user-graduate', ['experts-browse']],
            ['Exam watcher', 'admin.exam-module.watcher', 'fa-eye', ['exm-watcher-manage']],
            ['Blogs', 'blogs.index', 'fa-blog', ['blogs-browse']],
            ['Community', 'admin.community-questions.index', 'fa-comments', ['community-questions-browse']],
        ];
        $out = [];
        foreach ($links as [$label, $route, $icon, $perms]) {
            if ($route === 'admin.calling.monitor' && !$this->isTop()) continue;
            if ($perms && !$this->can(...$perms)) continue;
            if ($url = self::url($route)) $out[] = ['label' => $label, 'url' => $url, 'icon' => $icon];
        }
        return $out;
    }
}
