<?php

namespace App\Support\Attendance;

use App\Models\Attendance;
use App\Models\Breaks;
use App\Models\TaskComment;
use App\Models\Tasks;
use Carbon\Carbon;
use Illuminate\Support\Facades\Schema;

/**
 * 1 Dec 2026: one punch logic for the laptop (ClockController) and the Calling App (API). The rules are the CRM's own
 * (recurring tasks reset at punch-in; punch-out needs today's task update and no open break), now also: one open punch
 * per person, punch-out only of your own record, and (when switched on) the office check (OfficeCheck).
 */
final class Punch
{
    /** today's open attendance, its open break, and whether the person already punched out today */
    public static function today(int $staffId): array
    {
        $open = Attendance::where('staff_id', $staffId)->whereNull('check_out')->whereNotNull('check_in')
            ->where('check_in', '>=', now()->subHours(20))->orderByDesc('id')->first();
        $break = $open ? Breaks::where('attendance_id', $open->id)->whereNull('end')->orderByDesc('id')->first() : null;
        $out = !$open && Attendance::where('staff_id', $staffId)->whereDate('date', today())->whereNotNull('check_out')->exists();
        return ['open' => $open, 'break' => $break, 'punched_out' => $out];
    }

    private static function proofColumns(string $prefix, array $check, array $proof, string $source, ?int $deviceId): array
    {
        if (!OfficeCheck::ready()) return [];
        $cols = [
            "{$prefix}_source" => $source, "{$prefix}_method" => $check['method'],
            "{$prefix}_lat" => isset($proof['lat']) && is_numeric($proof['lat']) ? round((float) $proof['lat'], 7) : null,
            "{$prefix}_lng" => isset($proof['lng']) && is_numeric($proof['lng']) ? round((float) $proof['lng'], 7) : null,
            "{$prefix}_distance" => $check['distance'],
        ];
        if ($prefix === 'check_in') {
            $cols += ['check_in_office_id' => $check['office']->id ?? null, 'check_in_device_id' => $deviceId,
                'check_in_accuracy' => isset($proof['accuracy']) && is_numeric($proof['accuracy']) ? (int) round((float) $proof['accuracy']) : null];
        }
        return $cols;
    }

    /** returns [ok, message, attendance|null] */
    public static function in($admin, array $d, array $proof = [], ?string $ip = null, string $source = 'web', ?int $deviceId = null): array
    {
        $t = self::today($admin->id);
        if ($t['open']) return [false, 'You are already punched in (since ' . Carbon::parse($t['open']->check_in)->format('g:i A') . ').', $t['open']];

        $check = OfficeCheck::verify($admin, $proof, $ip, $source === 'app');
        if (!$check['ok']) return [false, $check['message'], null];
        // working from home / a visit outside the office needs "allowed anywhere" once the check is on
        $workFrom = (string) ($d['work_from'] ?? 'office');
        if (OfficeCheck::enabled() && $workFrom !== 'office' && $check['method'] !== 'anywhere') $workFrom = 'office';

        // the CRM's rule: daily recurring tasks start again at punch-in
        $tasks = Tasks::where(fn ($q) => $q->where('assigned_to', $admin->id)->orWhereHas('activeAssignees', fn ($aq) => $aq->where('user_id', $admin->id)))
            ->whereNotIn('status', ['completed', 'verified', 'closed', 'archived'])->get();
        foreach ($tasks as $task) if (isset($task->id_recursive_task) && $task->id_recursive_task === 'yes') $task->update(['status' => 'not_started']);

        $row = Attendance::create([
            'staff_id' => $admin->id, 'work_from' => $workFrom, 'date' => date('Y-m-d'), 'check_in' => date('Y-m-d H:i:s'),
            'check_in_image' => $d['check_in_image'] ?? null, 'start_comment' => $d['comment'] ?? null, 'status' => 'present',
        ] + self::proofColumns('check_in', $check, $proof, $source, $deviceId));
        $where = $check['office'] ? ' at ' . $check['office']->name : '';
        return [true, 'Punched in at ' . now()->format('g:i A') . $where . '.', $row];
    }

    /** Task statuses that count as open work (not waiting in the backlog, on hold, with the reviewer, or finished). */
    public const OPEN_STATUSES = ['not_started', 'assigned', 'accepted', 'in_progress', 'changes_requested', 'pending', 'open', 'reopened'];

    /**
     * 10 Dec 2026: the person's open tasks with no report from them today. A report is a comment, a time entry, or anything
     * they did on the task (status change, checklist...) in the task's activity log. Tasks that start after today don't count.
     * Returns [['id', 'title', 'status', 'url'], ...].
     */
    public static function unreportedTasks(int $staffId): array
    {
        $q = Tasks::where(fn ($q) => $q->where('assigned_to', $staffId)->orWhereHas('activeAssignees', fn ($aq) => $aq->where('user_id', $staffId)))
            ->whereIn('status', self::OPEN_STATUSES);
        if (Schema::hasColumn('tasks', 'start_date')) $q->where(fn ($w) => $w->whereNull('start_date')->orWhereDate('start_date', '<=', today()));
        $tasks = $q->orderBy('id')->get(['id', 'title', 'status']);
        if ($tasks->isEmpty()) return [];

        $ids = $tasks->pluck('id');
        $done = TaskComment::where('user_id', $staffId)->whereIn('task_id', $ids)->whereDate('created_at', today())->pluck('task_id');
        if (Schema::hasTable('task_time_entries')) {
            $done = $done->merge(\Illuminate\Support\Facades\DB::table('task_time_entries')->where('user_id', $staffId)->whereIn('task_id', $ids)->whereDate('created_at', today())->pluck('task_id'));
        }
        if (Schema::hasTable('task_activity_logs')) {
            $done = $done->merge(\Illuminate\Support\Facades\DB::table('task_activity_logs')->where('performed_by', $staffId)->whereIn('task_id', $ids)->whereDate('created_at', today())->pluck('task_id'));
        }
        $done = $done->map(fn ($v) => (int) $v)->flip();
        $url = fn ($id) => rescue(fn () => route('admin.work_management.tasks.show', $id), null, false);
        return $tasks->reject(fn ($t) => isset($done[(int) $t->id]))
            ->map(fn ($t) => ['id' => (int) $t->id, 'title' => trim((string) $t->title) ?: 'Task #' . $t->id, 'status' => ucwords(str_replace('_', ' ', (string) $t->status)), 'url' => $url($t->id)])
            ->values()->all();
    }

    /** returns [ok, message, open tasks still to report] */
    public static function out($admin, Attendance $attend, array $d, array $proof = [], ?string $ip = null, string $source = 'web'): array
    {
        if ((int) $attend->staff_id !== (int) $admin->id) return [false, 'This is not your attendance record.'];
        if ($attend->check_out) return [false, 'You have already punched out.'];

        $pending = Tasks::where(fn ($q) => $q->where('assigned_to', $admin->id)->orWhereHas('activeAssignees', fn ($aq) => $aq->where('user_id', $admin->id)))
            ->whereNotIn('status', ['completed', 'verified', 'closed', 'archived'])->get();
        if ($pending->contains(fn ($task) => isset($task->id_recursive_task) && $task->id_recursive_task === 'yes')) {
            return [false, 'Wait, first complete your Daily Task and Then Logout.', []];
        }
        // 10 Dec 2026 (owner): every open task needs today's report (a comment, a time entry or a change you made) before punch-out
        if ($open = self::unreportedTasks($admin->id)) {
            $names = implode(', ', array_map(fn ($t) => '"' . $t['title'] . '"', array_slice($open, 0, 3))) . (count($open) > 3 ? ' and ' . (count($open) - 3) . ' more' : '');
            return [false, 'Kindly report your open task' . (count($open) > 1 ? 's' : '') . ' before punching out: ' . $names . '. Add today\'s update on each, then punch out.', $open];
        }
        if (Breaks::where('attendance_id', $attend->id)->whereNull('end')->exists()) return [false, 'Wait, first complete your break before making logout.'];

        // punch-out is allowed anywhere (people leave the office); where it happened is recorded
        $check = ['ok' => true, 'method' => 'not_checked', 'office' => null, 'distance' => null];
        if (OfficeCheck::enabled()) {
            $check = OfficeCheck::verify($admin, $proof, $ip, $source === 'app');
            if (!$check['ok']) $check['method'] = 'outside';
        }
        $attend->update([
            'check_out' => date('Y-m-d H:i:s'), 'check_out_image' => $d['check_out_image'] ?? null, 'end_comment' => $d['comment'] ?? null,
            'duration' => abs(now()->diffInMinutes(Carbon::parse($attend->check_in))),
        ] + self::proofColumns('check_out', $check, $proof, $source, null));
        return [true, 'Good Bye Dear, will meet soon'];
    }

    public static function breakStart($admin, string $type): array
    {
        $t = self::today($admin->id);
        if (!$t['open']) return [false, 'Punch in first.'];
        if ($t['break']) return [false, 'A break is already running.'];
        Breaks::create(['staff_id' => $admin->id, 'attendance_id' => $t['open']->id, 'start' => date('Y-m-d H:i:s'), 'type' => mb_substr($type ?: 'tea', 0, 30)]);
        return [true, 'Break started.'];
    }

    public static function breakEnd($admin): array
    {
        $t = self::today($admin->id);
        if (!$t['break']) return [false, 'No break is running.'];
        $t['break']->update(['end' => date('Y-m-d H:i:s'), 'duration' => abs(now()->diffInMinutes(Carbon::parse($t['break']->start)))]);
        return [true, 'Break ended.'];
    }

    public static function proofReady(): bool
    {
        return Schema::hasColumn('attendance', 'check_in_method');
    }
}
