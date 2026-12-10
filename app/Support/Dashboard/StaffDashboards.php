<?php

namespace App\Support\Dashboard;

use App\Models\Admin;
use App\Support\Attendance\Punch;
use App\Support\Calling\CommandCenter;
use App\Support\Leads\LeadAccess;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Schema;

/**
 * Staff dashboards by department (owner, 10 Dec 2026): Telecalling, Work management and HR, as tabs beside the main dashboard.
 *  - Telecalling: the calling team's calls, connects, follow-ups, admissions, who is calling / idle / on break, lead queues.
 *    Admins see the whole calling team, a calling team lead their own team.
 *  - Work: tasks open / overdue / due today / done, who has not reported their open tasks today, overdue list, projects.
 *  - HR: who is in, late, on leave, not in yet, hours and breaks today, this month per person, leave requests, holidays.
 * Who sees which tab: admins all; others by role (RoleDashboard::ROLE_SECTIONS) or permission. Every block is computed in
 * rescue(), so a missing table hides that block, never the page.
 */
final class StaffDashboards
{
    public const RANGES = ['today' => 'Today', 'yesterday' => 'Yesterday', 'week' => 'This week', 'month' => 'This month'];
    private const PROJECT_DONE = ['completed', 'closed', 'cancelled', 'archived', 'on_hold'];
    private const DONE = ['completed', 'verified', 'closed', 'archived'];

    private CommandCenter $cc;

    public function __construct(private Admin $u)
    {
        $this->cc = app(CommandCenter::class);
    }

    // ------------------------------------------------------------------ access

    public function isTop(): bool
    {
        return LeadAccess::isTop($this->u) || strtolower((string) $this->u->role) === 'ceo';
    }

    private function roleHas(string $section): bool
    {
        return in_array($section, RoleDashboard::ROLE_SECTIONS[strtolower(trim((string) $this->u->role))] ?? [], true);
    }

    private function can(string ...$perms): bool
    {
        foreach ($perms as $p) if (rescue(fn () => $this->u->can($p), false, false)) return true;
        return false;
    }

    public function allowed(string $tab): bool
    {
        if ($this->isTop()) return true;
        return match ($tab) {
            'telecalling' => $this->cc->role($this->u) === 'teamlead' || $this->can('calling-dashboard-browse', 'calling-monitor-browse'),
            'work' => $this->roleHas('work') || $this->can('work-management-team-work-browse', 'work-management-dashboard-browse'),
            'hr' => $this->roleHas('team') || $this->can('staff-browse', 'attandance-browse', 'leaves-browse'),
            default => false,
        };
    }

    /** the tabs this person sees (the main dashboard first) */
    public function tabs(): array
    {
        $t = [['key' => 'overview', 'label' => 'My dashboard', 'icon' => 'fa-gauge', 'url' => route('admin.dashboard')]];
        foreach (['telecalling' => ['Telecalling', 'fa-headset'], 'work' => ['Work management', 'fa-list-check'], 'hr' => ['HR', 'fa-users']] as $k => [$label, $icon]) {
            if ($this->allowed($k)) $t[] = ['key' => $k, 'label' => $label, 'icon' => $icon, 'url' => route('admin.dashboard.staff', $k)];
        }
        return $t;
    }

    private static function url(string $route, array $p = []): ?string
    {
        return Route::has($route) ? route($route, $p) : null;
    }

    private static function has(string $table, ?string $col = null): bool
    {
        return (bool) rescue(fn () => $col ? Schema::hasColumn($table, $col) : Schema::hasTable($table), false, false);
    }

    /** active staff of this organisation (not admins), keyed by id */
    private function staff(): Collection
    {
        return Admin::where(fn ($q) => $q->whereNull('status')->orWhere('status', 'active'))
            ->when($this->u->organization_id, fn ($q) => $q->where('organization_id', $this->u->organization_id))
            ->orderBy('name')->get(['id', 'name', 'role', 'manager_id'])
            ->reject(fn ($s) => LeadAccess::isTop($s))->keyBy('id');
    }

    private static function hm(int $min): string
    {
        return $min <= 0 ? '0m' : (intdiv($min, 60) ? intdiv($min, 60) . 'h ' : '') . ($min % 60) . 'm';
    }

    // ------------------------------------------------------------------ telecalling

    public function telecalling(string $range): array
    {
        $w = fn (callable $f) => rescue($f, null, false);
        $ids = $this->isTop() ? $this->cc->callers()->keys()->all() : $this->cc->scope($this->u);
        $names = $this->cc->callers();
        [$from, $to] = $this->cc->range($range);
        $per = $w(fn () => $this->cc->metrics($ids, $from, $to)) ?? [];
        $sum = $this->cc->sum($per);
        $live = $w(fn () => $this->cc->live($ids)) ?? [];
        $queues = $w(fn () => $this->cc->queues($ids)) ?? [];
        $q = ['overdue' => 0, 'today' => 0, 'fresh' => 0, 'owned' => 0];
        foreach ($queues as $x) foreach ($q as $k => $_) $q[$k] += $x[$k];
        $state = ['calling' => 0, 'idle' => 0, 'break' => 0, 'offline' => 0];
        foreach ($live as $l) $state[$l['status']] = ($state[$l['status']] ?? 0) + 1;
        $mon = self::url('admin.calling.monitor');

        $kpis = [
            ['label' => 'Calls', 'value' => number_format($sum['calls']), 'icon' => 'fa-phone', 'tone' => 'primary', 'url' => $mon],
            ['label' => 'Connected', 'value' => number_format($sum['conn']), 'icon' => 'fa-phone-volume', 'tone' => 'info', 'sub' => CommandCenter::pct($sum['conn'], $sum['calls']) . '% of calls', 'url' => $mon],
            ['label' => 'Students reached', 'value' => number_format($sum['uniq']), 'icon' => 'fa-user', 'tone' => 'secondary', 'url' => null],
            ['label' => 'Interested', 'value' => number_format($sum['pos']), 'icon' => 'fa-thumbs-up', 'tone' => 'success', 'url' => null],
            ['label' => 'Follow-ups set', 'value' => number_format($sum['fups']), 'icon' => 'fa-calendar-check', 'tone' => 'warning', 'url' => null],
            ['label' => 'Applications', 'value' => number_format($sum['apps']), 'icon' => 'fa-file-signature', 'tone' => 'info', 'url' => null],
            ['label' => 'Admissions', 'value' => number_format($sum['adm']), 'icon' => 'fa-graduation-cap', 'tone' => 'success', 'url' => null],
            ['label' => 'Follow-ups overdue', 'value' => number_format($q['overdue']), 'icon' => 'fa-calendar-xmark', 'tone' => 'danger', 'sub' => $q['today'] . ' due today · ' . $q['fresh'] . ' leads not called', 'url' => null],
        ];
        $rows = [];
        foreach ($ids as $id) {
            $m = $per[$id] ?? ['calls' => 0, 'conn' => 0, 'fups' => 0, 'apps' => 0, 'adm' => 0, 'pos' => 0];
            $l = $live[$id] ?? null;
            $qq = $queues[$id] ?? ['overdue' => 0, 'today' => 0, 'fresh' => 0, 'owned' => 0];
            $rows[] = ['name' => $names[$id]->name ?? 'Staff #' . $id, 'role' => $this->cc->roleLabel((string) ($names[$id]->role ?? '')),
                'status' => $l['status'] ?? 'offline', 'status_label' => $l ? ($l['status'] === 'offline' ? ($l['offline_reason'] ?: $l['label']) : ucfirst($l['status']) . ' · ' . $l['since']->diffForHumans(null, true)) : '—',
                'in' => $l && $l['in'] ? $l['in']->format('g:i A') : null, 'late' => (bool) ($l['late'] ?? false),
                'calls' => $m['calls'], 'conn' => $m['conn'], 'pct' => CommandCenter::pct($m['conn'], $m['calls']), 'fups' => $m['fups'], 'apps' => $m['apps'], 'adm' => $m['adm'],
                'overdue' => $qq['overdue'], 'due' => $qq['today'], 'fresh' => $qq['fresh'],
                'last' => $l['last'] ?? null];
        }
        usort($rows, fn ($a, $b) => $b['calls'] <=> $a['calls']);
        return ['kpis' => $kpis, 'rows' => $rows, 'state' => $state, 'people' => count($ids),
            'disposition' => $w(fn () => $this->cc->disposition($ids, $from, $to, 7)) ?? [], 'monitorUrl' => $mon,
            'performanceUrl' => self::url('admin.calling.performance')];
    }

    // ------------------------------------------------------------------ work management

    public function work(string $range): array
    {
        $w = fn (callable $f) => rescue($f, null, false);
        $staff = $this->staff();
        [$from, $to] = $this->cc->range($range);
        $today = Carbon::today()->toDateString();
        $orgId = $this->u->organization_id;

        $tasks = $w(fn () => DB::table('tasks')->whereNull('deleted_at')->when($orgId, fn ($q) => $q->where('organization_id', $orgId))
            ->where(fn ($q) => $q->whereNotIn('status', self::DONE)->orWhere('updated_at', '>=', $from))
            ->get(['id', 'title', 'status', 'priority', 'due_date', 'assigned_to', 'project_id', 'completed_at', 'updated_at'])) ?? collect();
        // who each task is with: assigned_to and the active assignees
        $with = [];
        foreach ($tasks as $t) if ($t->assigned_to) $with[$t->id][(int) $t->assigned_to] = 1;
        if (self::has('task_assignees') && $tasks->isNotEmpty()) {
            foreach ($tasks->pluck('id')->chunk(1000) as $chunk) {
                foreach ($w(fn () => DB::table('task_assignees')->whereIn('task_id', $chunk)->where('status', 'active')->get(['task_id', 'user_id'])) ?? [] as $a) $with[$a->task_id][(int) $a->user_id] = 1;
            }
        }
        $open = $tasks->filter(fn ($t) => !in_array($t->status, self::DONE, true));
        $isOverdue = fn ($t) => $t->due_date && substr($t->due_date, 0, 10) < $today;
        $doneIn = $tasks->filter(fn ($t) => in_array($t->status, self::DONE, true) && Carbon::parse($t->completed_at ?: $t->updated_at)->betweenIncluded($from, $to));

        // today's reports per person (comment, time entry, activity) on the tasks they hold
        $reported = [];
        $openIds = $open->pluck('id')->all();
        if ($openIds) {
            $add = function ($rows) use (&$reported) { foreach ($rows as $r) $reported[(int) $r->u][(int) $r->t] = 1; };
            $add($w(fn () => DB::table('task_comments')->whereIn('task_id', $openIds)->whereDate('created_at', $today)->get(['user_id as u', 'task_id as t'])) ?? []);
            if (self::has('task_time_entries')) $add($w(fn () => DB::table('task_time_entries')->whereIn('task_id', $openIds)->whereDate('created_at', $today)->get(['user_id as u', 'task_id as t'])) ?? []);
            if (self::has('task_activity_logs')) $add($w(fn () => DB::table('task_activity_logs')->whereIn('task_id', $openIds)->whereDate('created_at', $today)->get(['performed_by as u', 'task_id as t'])) ?? []);
        }
        $people = [];
        foreach ($staff as $id => $s) $people[$id] = ['name' => $s->name, 'role' => $s->role, 'open' => 0, 'overdue' => 0, 'due' => 0, 'done' => 0, 'toReport' => 0, 'reported' => 0];
        foreach ($open as $t) foreach (array_keys($with[$t->id] ?? []) as $uid) {
            if (!isset($people[$uid])) continue;
            $people[$uid]['open']++;
            if ($isOverdue($t)) $people[$uid]['overdue']++;
            if ($t->due_date && substr($t->due_date, 0, 10) === $today) $people[$uid]['due']++;
            if (in_array($t->status, Punch::OPEN_STATUSES, true)) {
                $people[$uid]['toReport']++;
                if (isset($reported[$uid][$t->id])) $people[$uid]['reported']++;
            }
        }
        foreach ($doneIn as $t) foreach (array_keys($with[$t->id] ?? []) as $uid) if (isset($people[$uid])) $people[$uid]['done']++;
        $people = collect($people)->filter(fn ($p) => $p['open'] || $p['done'])->sortByDesc(fn ($p) => $p['overdue'] * 1000 + $p['open'])->values()->all();
        $notReported = collect($people)->filter(fn ($p) => $p['toReport'] > $p['reported'])->count();

        $wm = self::url('admin.work_management.dashboard.team_work') ?? self::url('admin.work_management.dashboard');
        $kpis = [
            ['label' => 'Open tasks', 'value' => $open->count(), 'icon' => 'fa-list-check', 'tone' => 'primary', 'url' => $wm],
            ['label' => 'Overdue', 'value' => $open->filter($isOverdue)->count(), 'icon' => 'fa-hourglass-end', 'tone' => 'danger', 'url' => $wm],
            ['label' => 'Due today', 'value' => $open->filter(fn ($t) => $t->due_date && substr($t->due_date, 0, 10) === $today)->count(), 'icon' => 'fa-calendar-day', 'tone' => 'warning', 'url' => $wm],
            ['label' => 'Completed (' . strtolower(self::RANGES[$range] ?? 'today') . ')', 'value' => $doneIn->count(), 'icon' => 'fa-circle-check', 'tone' => 'success', 'url' => null],
            ['label' => 'Waiting for review', 'value' => $open->where('status', 'under_review')->count(), 'icon' => 'fa-magnifying-glass', 'tone' => 'info', 'url' => $wm],
            ['label' => 'On hold', 'value' => $open->where('status', 'on_hold')->count(), 'icon' => 'fa-pause', 'tone' => 'secondary', 'url' => $wm],
            ['label' => 'Staff yet to report open tasks', 'value' => $notReported, 'icon' => 'fa-bell', 'tone' => 'danger', 'sub' => 'They cannot punch out until they do', 'url' => null],
            ['label' => 'Active projects', 'value' => $w(fn () => self::has('projects') ? DB::table('projects')->whereNull('deleted_at')->whereNotIn('status', self::PROJECT_DONE)->count() : 0) ?? 0,
                'icon' => 'fa-diagram-project', 'tone' => 'info', 'url' => self::url('admin.work_management.projects.index')],
        ];
        $nameOf = fn ($t) => implode(', ', array_filter(array_map(fn ($id) => $staff[$id]->name ?? null, array_keys($with[$t->id] ?? [])))) ?: 'Not assigned';
        $overdue = $open->filter($isOverdue)->sortBy('due_date')->take(12)->map(fn ($t) => ['title' => $t->title ?: 'Task #' . $t->id, 'who' => $nameOf($t),
            'due' => Carbon::parse($t->due_date)->format('d M'), 'late' => Carbon::parse($t->due_date)->diffInDays(Carbon::today()), 'status' => ucwords(str_replace('_', ' ', (string) $t->status)),
            'url' => self::url('admin.work_management.tasks.show', ['task' => $t->id])])->values()->all();

        $projects = $w(function () {
            if (!self::has('projects')) return [];
            $p = DB::table('projects')->whereNull('deleted_at')->whereNotIn('status', self::PROJECT_DONE)->orderByRaw('due_date IS NULL, due_date')->limit(10)->get(['id', 'title as name', 'due_date as end_date']);
            $c = DB::table('tasks')->whereNull('deleted_at')->whereIn('project_id', $p->pluck('id'))->groupBy('project_id')
                ->selectRaw("project_id, COUNT(*) n, SUM(status IN ('" . implode("','", self::DONE) . "')) d")->get()->keyBy('project_id');
            return $p->map(fn ($x) => ['name' => $x->name, 'end' => $x->end_date ? Carbon::parse($x->end_date)->format('d M Y') : null,
                'n' => (int) ($c[$x->id]->n ?? 0), 'pct' => ($c[$x->id]->n ?? 0) ? (int) round($c[$x->id]->d * 100 / $c[$x->id]->n) : 0,
                'url' => self::url('admin.work_management.projects.show', ['project' => $x->id])])->all();
        }) ?? [];
        $status = $open->groupBy('status')->map->count()->sortDesc()->map(fn ($n, $s) => [ucwords(str_replace('_', ' ', (string) $s ?: 'none')), $n])->values()->all();
        return compact('kpis', 'people', 'overdue', 'projects', 'status');
    }

    // ------------------------------------------------------------------ HR

    public function hr(): array
    {
        $w = fn (callable $f) => rescue($f, null, false);
        $staff = $this->staff();
        $ids = $staff->keys()->all();
        $today = Carbon::today();
        $rules = $w(fn () => $this->cc->rules());
        $lateAfter = Carbon::parse($today->toDateString() . ' ' . ($rules->calling_shift_start ?? '10:00'))->addMinutes((int) ($rules->calling_grace_min ?? 15));

        $att = $w(fn () => DB::table('attendance')->whereIn('staff_id', $ids ?: [0])->whereDate('date', $today)->orderBy('id')->get()->groupBy('staff_id')) ?? collect();
        $brk = $w(fn () => DB::table('breaks')->whereIn('staff_id', $ids ?: [0])->where('start', '>=', $today)->get()->groupBy('staff_id')) ?? collect();
        $onLeave = $w(fn () => $this->cc->onLeave($ids ?: [0], $today)) ?? [];
        $holiday = $w(fn () => $this->cc->holidayOn($today));
        $c = ['in' => 0, 'out' => 0, 'late' => 0, 'leave' => 0, 'notin' => 0, 'home' => 0];
        $rows = [];
        foreach ($staff as $id => $s) {
            $a = $att[$id] ?? collect();
            $first = $a->first();
            $open = $a->first(fn ($r) => !$r->check_out);
            $in = $first && $first->check_in ? Carbon::parse($first->check_in) : null;
            $outAt = !$open && $a->isNotEmpty() && $a->last()->check_out ? Carbon::parse($a->last()->check_out) : null;
            $mins = (int) $a->sum(fn ($r) => $r->check_in ? Carbon::parse($r->check_in)->diffInMinutes($r->check_out ? Carbon::parse($r->check_out) : now()) : 0);
            $bs = $brk[$id] ?? collect();
            $bMin = (int) $bs->sum(fn ($b) => Carbon::parse($b->start)->diffInMinutes($b->end ? Carbon::parse($b->end) : now()));
            $late = $in && $in->gt($lateAfter);
            if (!$in) { $st = isset($onLeave[$id]) ? ['On leave', 'info'] : ($holiday || $today->isSunday() ? [$holiday ?: 'Week-off', 'secondary'] : ['Not in yet', 'warning']); }
            elseif ($open) $st = $bs->first(fn ($b) => !$b->end) ? ['On break', 'warning'] : ['In', 'success'];
            else $st = ['Punched out', 'dark'];
            if ($in) { $open ? $c['in']++ : $c['out']++; if ($late) $c['late']++; if ($first->work_from && $first->work_from !== 'office') $c['home']++; }
            elseif (isset($onLeave[$id])) $c['leave']++;
            elseif (!$holiday && !$today->isSunday()) $c['notin']++;
            $rows[] = ['name' => $s->name, 'role' => $s->role, 'status' => $st, 'in' => $in?->format('g:i A'), 'out' => $outAt?->format('g:i A'), 'late' => $late,
                'from' => $first->work_from ?? null, 'hours' => self::hm(max(0, $mins - $bMin)), 'breaks' => $bs->count() ? $bs->count() . ' · ' . self::hm($bMin) : '—',
                'sort' => [$st[0] === 'Not in yet' ? 0 : ($st[0] === 'On leave' ? 2 : 1), $s->name]];
        }
        usort($rows, fn ($a, $b) => $a['sort'] <=> $b['sort']);

        // this month, per person
        $month = $w(function () use ($staff) {
            $out = [];
            foreach ($staff as $id => $s) $out[] = ['name' => $s->name] + $this->cc->monthAttendance($id);
            usort($out, fn ($a, $b) => [$b['absent'], $b['late']] <=> [$a['absent'], $a['late']]);
            return $out;
        }) ?? [];
        $leaves = $w(fn () => DB::table('leaves as l')->join('admin as a', 'a.id', '=', 'l.staff_id')->whereIn('l.staff_id', $ids ?: [0])->whereRaw('LOWER(l.status) = ?', ['pending'])
            ->orderBy('l.date_from')->limit(10)->get(['l.id', 'a.name', 'l.subject', 'l.date_from', 'l.date_till'])
            ->map(fn ($l) => ['name' => $l->name, 'what' => $l->subject ?: 'Leave', 'dates' => Carbon::parse($l->date_from)->format('d M') . ($l->date_till && $l->date_till !== $l->date_from ? ' – ' . Carbon::parse($l->date_till)->format('d M') : ''),
                'days' => $l->date_till ? Carbon::parse($l->date_from)->diffInDays(Carbon::parse($l->date_till)) + 1 : 1])->all()) ?? [];
        $upcomingLeave = $w(fn () => DB::table('leaves as l')->join('admin as a', 'a.id', '=', 'l.staff_id')->whereIn('l.staff_id', $ids ?: [0])->whereRaw('LOWER(l.status) = ?', ['approved'])
            ->whereDate('l.date_from', '>', $today)->whereDate('l.date_from', '<=', $today->copy()->addDays(14))->orderBy('l.date_from')->limit(8)
            ->get(['a.name', 'l.date_from', 'l.date_till'])->map(fn ($l) => ['name' => $l->name, 'dates' => Carbon::parse($l->date_from)->format('d M') . ($l->date_till && $l->date_till !== $l->date_from ? ' – ' . Carbon::parse($l->date_till)->format('d M') : '')])->all()) ?? [];
        $holidays = $w(fn () => DB::table('declared_holidays')->whereDate('date', '>=', $today)->orderBy('date')->limit(6)->get(['name', 'date'])
            ->map(fn ($h) => ['name' => $h->name, 'date' => Carbon::parse($h->date)->format('D, d M')])->all()) ?? [];
        $avg = $w(function () use ($ids) {
            $r = DB::table('attendance')->whereIn('staff_id', $ids ?: [0])->whereDate('date', '>=', Carbon::today()->startOfWeek())->whereNotNull('check_out')
                ->selectRaw('COUNT(DISTINCT staff_id, date) d, SUM(TIMESTAMPDIFF(MINUTE, check_in, check_out)) m')->first();
            return $r && $r->d ? (int) round($r->m / $r->d) : 0;
        }) ?? 0;

        $att = self::url('admin.hr.attendance.index');
        $lv = self::url('admin.hr.leaves.index');
        $kpis = [
            ['label' => 'Staff', 'value' => count($ids), 'icon' => 'fa-id-badge', 'tone' => 'secondary', 'url' => self::url('admin.hr.staff.index')],
            ['label' => 'In now', 'value' => $c['in'], 'icon' => 'fa-user-check', 'tone' => 'success', 'sub' => $c['home'] ? $c['home'] . ' not from the office' : null, 'url' => $att],
            ['label' => 'Not in yet', 'value' => $c['notin'], 'icon' => 'fa-user-xmark', 'tone' => 'warning', 'url' => $att],
            ['label' => 'Late today', 'value' => $c['late'], 'icon' => 'fa-user-clock', 'tone' => 'danger', 'sub' => 'After ' . $lateAfter->format('g:i A'), 'url' => $att],
            ['label' => 'On leave today', 'value' => $c['leave'], 'icon' => 'fa-umbrella-beach', 'tone' => 'info', 'url' => $lv],
            ['label' => 'Punched out', 'value' => $c['out'], 'icon' => 'fa-right-from-bracket', 'tone' => 'dark', 'url' => $att],
            ['label' => 'Leave requests waiting', 'value' => count($leaves), 'icon' => 'fa-envelope-open-text', 'tone' => 'danger', 'url' => $lv],
            ['label' => 'Average day this week', 'value' => self::hm($avg), 'icon' => 'fa-clock', 'tone' => 'primary', 'url' => null],
        ];
        return compact('kpis', 'rows', 'month', 'leaves', 'upcomingLeave', 'holidays') + ['holiday' => $holiday, 'leavesUrl' => $lv, 'attendanceUrl' => $att];
    }
}
