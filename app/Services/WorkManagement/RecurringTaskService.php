<?php

namespace App\Services\WorkManagement;

use App\Models\TaskAssignee;
use App\Models\TaskActivityLog;
use App\Models\TaskChecklist;
use App\Models\TaskRecurrence;
use App\Models\Tasks;
use App\Support\WorkManagement\WorkAccess;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

/**
 * Repeating tasks (23 Nov 2026).
 * A task with a repeat rule is the template; on each repeat date a fresh copy is created (same project, milestone,
 * team, priority, estimate, description, assignee and checklist), starting that day and due after the same number of
 * days as the template. Copies point back with tasks.id_recursive_task = template id.
 * Rules live in task_recurrences (frequency daily / weekly / monthly, every N, weekdays for weekly, optional end date).
 *
 * Runs from the scheduler (php artisan work:recurring, every 15 minutes) and, as a fallback when the server has no cron,
 * after any Work Management page has answered (at most once every 15 minutes).
 * Missed days are not back-filled one by one: only the latest due copy is made, then the next date moves to the future.
 */
class RecurringTaskService
{
    public const FREQUENCIES = ['daily' => 'Every day', 'weekly' => 'Every week', 'monthly' => 'Every month'];
    public const RUN_HOUR = 6; // copies appear at 6 am (Asia/Kolkata)

    /** Save (or stop) the repeat rule from the task form. Subtasks and copies never repeat. */
    public static function saveFromRequest(Tasks $task, Request $request): void
    {
        if ($task->parent_task_id || $task->id_recursive_task) return;
        if (!$request->has('repeat_frequency')) return; // form without the repeat section

        $freq = (string) $request->input('repeat_frequency');
        $rule = TaskRecurrence::where('task_id', $task->id)->first();

        if (!array_key_exists($freq, self::FREQUENCIES)) {
            if ($rule && $rule->status === 'active') {
                $rule->update(['status' => 'paused', 'next_run_at' => null]);
                TaskActivityLog::log('updated', 'Repeating stopped by ' . (auth()->user()->name ?? 'system'), $task->id, $task->project_id, $task->milestone);
            }
            return;
        }

        $interval = max(1, min(30, (int) $request->input('repeat_interval', 1)));
        $days = array_values(array_unique(array_filter(array_map('intval', (array) $request->input('repeat_days', [])), fn ($d) => $d >= 1 && $d <= 7)));
        sort($days);
        if ($freq === 'weekly' && !$days) {
            $days = [Carbon::parse($task->start_date ?: today())->isoWeekday()];
        }
        $start = Carbon::parse($task->start_date ?: today())->startOfDay();
        $until = $request->filled('repeat_until') ? Carbon::parse($request->input('repeat_until'))->startOfDay() : null;

        $data = [
            'frequency' => $freq,
            'interval' => $interval,
            'days_of_week' => $freq === 'weekly' ? $days : null,
            'start_date' => $start->toDateString(),
            'end_date' => $until ? $until->toDateString() : null,
            'status' => 'active',
        ];
        $probe = new TaskRecurrence($data);
        // the template itself is the first occurrence; the first copy comes on the next repeat date from today on
        $from = $start->copy()->max(today()->subDay());
        $next = self::nextDate($probe, $from);
        if ($until && $next->gt($until)) {
            $data['status'] = 'completed';
            $data['next_run_at'] = null;
        } else {
            $data['next_run_at'] = $next->copy()->setTime(self::RUN_HOUR, 0);
        }

        $isNew = !$rule;
        $rule = TaskRecurrence::updateOrCreate(['task_id' => $task->id], $data);
        TaskActivityLog::log('updated', 'Repeat set: ' . self::describe($rule) . ' by ' . (auth()->user()->name ?? 'system') . ($isNew ? '' : ' (changed)'), $task->id, $task->project_id, $task->milestone);
    }

    /** "Every 2 weeks on Mon, Thu until 31 Dec 2026" */
    public static function describe(?TaskRecurrence $r): string
    {
        if (!$r) return '';
        $n = (int) ($r->interval ?: 1);
        $unit = ['daily' => 'day', 'weekly' => 'week', 'monthly' => 'month'][$r->frequency] ?? 'day';
        $text = $n === 1 ? 'Every ' . $unit : "Every {$n} {$unit}s";
        if ($r->frequency === 'weekly' && $r->days_of_week) {
            $names = [1 => 'Mon', 2 => 'Tue', 3 => 'Wed', 4 => 'Thu', 5 => 'Fri', 6 => 'Sat', 7 => 'Sun'];
            $text .= ' on ' . implode(', ', array_map(fn ($d) => $names[(int) $d] ?? $d, (array) $r->days_of_week));
        }
        if ($r->frequency === 'monthly' && $r->start_date) $text .= ' on day ' . Carbon::parse($r->start_date)->day;
        if ($r->end_date) $text .= ' until ' . Carbon::parse($r->end_date)->format('d M Y');
        return $text;
    }

    /** The first repeat date strictly after $after. */
    public static function nextDate(TaskRecurrence $r, Carbon $after): Carbon
    {
        $n = max(1, (int) ($r->interval ?: 1));
        $start = Carbon::parse($r->start_date ?: $after)->startOfDay();
        $after = $after->copy()->startOfDay();

        if ($r->frequency === 'monthly') {
            $d = $start->copy();
            for ($i = 0; $i < 600 && $d->lte($after); $i++) $d = $start->copy()->addMonthsNoOverflow($n * ($i + 1));
            return $d;
        }
        if ($r->frequency === 'weekly') {
            $days = array_map('intval', (array) ($r->days_of_week ?: [$start->isoWeekday()]));
            $weekZero = $start->copy()->startOfWeek(Carbon::MONDAY);
            $d = $after->copy()->addDay();
            for ($i = 0; $i < 3700; $i++, $d->addDay()) {
                if ($d->lt($start)) continue;
                $weeks = intdiv((int) $weekZero->diffInDays($d->copy()->startOfWeek(Carbon::MONDAY)), 7);
                if ($weeks % $n === 0 && in_array($d->isoWeekday(), $days, true)) return $d;
            }
            return $after->copy()->addWeeks($n);
        }
        // daily (and anything else): every N days counted from the start date
        $d = $start->copy();
        if ($d->gt($after)) return $d;
        $steps = intdiv((int) $start->diffInDays($after), $n) + 1;
        return $start->copy()->addDays($steps * $n);
    }

    /** Fallback when the server has no cron: run at most once every 15 minutes, after the page has answered. */
    public static function runIfDue(): void
    {
        if (!Cache::add('work-recurring-run', 1, 900)) return;
        app()->terminating(fn () => rescue(fn () => self::runDue(), null, true));
    }

    /** Make the copies that are due. Returns how many were created. */
    public static function runDue(): int
    {
        $made = 0;
        $rules = TaskRecurrence::where('status', 'active')->whereNotNull('next_run_at')->where('next_run_at', '<=', now())->limit(200)->get();
        foreach ($rules as $rule) {
            $template = Tasks::find($rule->task_id);
            if (!$template) { $rule->update(['status' => 'completed', 'next_run_at' => null]); continue; }

            // the latest due date (missed days are not back-filled one by one)
            $due = Carbon::parse($rule->next_run_at)->startOfDay();
            for ($i = 0; $i < 1000; $i++) {
                $after = self::nextDate($rule, $due);
                if ($after->gt(today()) || ($rule->end_date && $after->gt(Carbon::parse($rule->end_date)))) break;
                $due = $after;
            }

            $exists = Tasks::withTrashed()->where('id_recursive_task', (string) $template->id)->whereDate('start_date', $due->toDateString())->exists();
            // never a copy on (or before) the template's own day: the template is that occurrence
            $templateDay = $template->start_date ? Carbon::parse($template->start_date)->startOfDay() : null;
            $tooEarly = $templateDay && $due->lte($templateDay);
            if (!$exists && !$tooEarly && (!$rule->end_date || $due->lte(Carbon::parse($rule->end_date)))) {
                self::makeCopy($template, $due);
                $made++;
            }

            $next = self::nextDate($rule, $due);
            if ($rule->end_date && $next->gt(Carbon::parse($rule->end_date))) {
                $rule->update(['status' => 'completed', 'next_run_at' => null]);
            } else {
                $rule->update(['next_run_at' => $next->copy()->setTime(self::RUN_HOUR, 0)]);
            }
        }
        return $made;
    }

    private static function makeCopy(Tasks $t, Carbon $day): Tasks
    {
        $span = ($t->start_date && $t->due_date) ? max(0, (int) Carbon::parse($t->start_date)->startOfDay()->diffInDays(Carbon::parse($t->due_date)->startOfDay(), false)) : null;

        $copy = Tasks::create([
            'organization_id' => $t->organization_id,
            'project_id' => $t->project_id,
            'milestone' => $t->milestone,
            'team_id' => $t->team_id,
            'title' => $t->title,
            'description' => $t->description,
            'priority' => $t->priority,
            'estimated_hours' => $t->estimated_hours,
            'status' => 'not_started',
            'start_date' => $day->toDateString(),
            'due_date' => $span === null ? null : $day->copy()->addDays($span)->toDateString(),
            'assigned_to' => $t->assigned_to,
            'created_by' => $t->created_by,
            'staff_id' => $t->staff_id,
            'task_code' => WorkAccess::nextCode(Tasks::class, 'task_code', 'TSK-' . $day->format('ym') . '-'),
            'id_recursive_task' => (string) $t->id,
        ]);

        // same person / team as the template (this also emails them)
        $primary = $t->activeAssignees()->where('is_primary', true)->first() ?: $t->activeAssignees()->first();
        if ($primary && in_array($primary->assignee_type, ['internal_user', 'internal_team'], true)) {
            app(WorkAssignmentService::class)->assign($copy->id, $primary->assignee_type,
                $primary->assignee_type === 'internal_user' ? $primary->user_id : $primary->team_id,
                'Assignee', true, $copy->due_date, $t->created_by);
        } elseif ($t->assigned_to && is_numeric($t->assigned_to)) {
            \App\Support\WorkManagement\WorkNotify::assigned($copy, [(int) $t->assigned_to]);
        }

        foreach (TaskChecklist::where('task_id', $t->id)->orderBy('sort_order')->get() as $i => $c) {
            TaskChecklist::create(['task_id' => $copy->id, 'title' => $c->title, 'sort_order' => $i + 1]);
        }

        TaskActivityLog::log('created', "Repeating task: new copy for " . $day->format('d M Y') . " (from {$t->task_code})", $copy->id, $copy->project_id, $copy->milestone);
        ProjectMetricsService::updateProjectMetrics($copy->project_id);
        return $copy;
    }
}
