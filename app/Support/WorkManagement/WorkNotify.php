<?php

namespace App\Support\WorkManagement;

use App\Models\Admin;
use App\Models\Tasks;
use App\Models\TeamMember;
use Illuminate\Support\Facades\Mail;

/**
 * Work Management emails (Phase 3, 23 Nov 2026): tell people when work lands on them or moves on.
 * - assigned / delegated / reassigned to them (or to a team they are in);
 * - a comment on a task they work on or created;
 * - their task sent for review (to the creator), or reviewed: verified, closed or sent back (to the doers).
 * Sent after the page has answered (like the listing-claim emails), never to the person who did the action.
 * Due-soon / overdue work is shown on My Work (Overdue / Upcoming tabs), so there is no daily mail.
 * Switch off with WORK_NOTIFY_EMAILS=false in .env.
 */
class WorkNotify
{
    /** Work landed on these staff ids (and/or every member of these team ids). */
    public static function assigned(Tasks $task, array $userIds, array $teamIds = [], string $how = 'assigned to you'): void
    {
        $ids = array_merge($userIds, self::teamMembers($teamIds));
        self::send($ids, $task, "Task {$how}: {$task->title}",
            "A task has been {$how} in Enrollzy CRM" . self::by() . ".\n\n" . self::summary($task));
    }

    public static function commented(Tasks $task, string $comment): void
    {
        $ids = array_merge(self::doers($task), [(int) $task->created_by]);
        self::send($ids, $task, "New comment on: {$task->title}",
            trim(self::actorName() . ' commented:') . "\n\n\"" . mb_strimwidth(trim($comment), 0, 600, '...') . "\"\n\n" . self::summary($task));
    }

    public static function statusChanged(Tasks $task, string $old, string $new): void
    {
        $label = ucfirst(str_replace('_', ' ', $new));
        if (in_array($new, ['under_review', 'completed'], true)) {
            // ready for a check: tell whoever gave the work
            $ids = [(int) $task->created_by];
            $intro = "A task you created is now {$label}" . self::by() . ". Please review it.";
        } elseif (in_array($new, ['verified', 'closed', 'changes_requested'], true)) {
            $ids = self::doers($task);
            $intro = $new === 'changes_requested'
                ? "Changes were requested on your task" . self::by() . ". Please have a look."
                : "Your task was marked {$label}" . self::by() . ".";
        } else {
            return;
        }
        self::send($ids, $task, "Task {$label}: {$task->title}", $intro . "\n\n" . self::summary($task));
    }

    // ------------------------------------------------------------------

    private static function enabled(): bool
    {
        return filter_var(env('WORK_NOTIFY_EMAILS', true), FILTER_VALIDATE_BOOLEAN);
    }

    /** Staff ids doing the task: active assignees + legacy assigned_to. */
    private static function doers(Tasks $task): array
    {
        $ids = $task->activeAssignees()->whereNotNull('user_id')->pluck('user_id')->map(fn ($v) => (int) $v)->all();
        foreach (array_filter(explode(',', (string) $task->assigned_to)) as $a) $ids[] = (int) $a;
        $teamIds = $task->activeAssignees()->whereNull('user_id')->whereNotNull('team_id')->pluck('team_id')->all();
        return array_merge($ids, self::teamMembers($teamIds));
    }

    private static function teamMembers(array $teamIds): array
    {
        $teamIds = array_filter(array_map('intval', $teamIds));
        return $teamIds ? TeamMember::whereIn('team_id', $teamIds)->pluck('user_id')->map(fn ($v) => (int) $v)->all() : [];
    }

    private static function actorName(): string
    {
        return (string) (auth()->user()->name ?? 'Someone');
    }

    private static function by(): string
    {
        return auth()->check() ? ' by ' . self::actorName() : '';
    }

    private static function summary(Tasks $task): string
    {
        $lines = ['Task: ' . ($task->task_code ? $task->task_code . ' - ' : '') . $task->title];
        if ($task->project) $lines[] = 'Project: ' . $task->project->title;
        $lines[] = 'Priority: ' . ucfirst((string) $task->priority) . ' | Status: ' . ucfirst(str_replace('_', ' ', (string) $task->status));
        if ($task->due_date) $lines[] = 'Due: ' . date('d M Y', strtotime($task->due_date));
        $lines[] = '';
        $lines[] = 'Open it: ' . route('admin.work_management.tasks.show', encrypt($task->id));
        return implode("\n", $lines);
    }

    private static function send(array $ids, Tasks $task, string $subject, string $body): void
    {
        if (!self::enabled()) return;
        $me = (int) (auth()->id() ?? 0);
        $ids = array_values(array_unique(array_filter(array_map('intval', $ids), fn ($id) => $id > 0 && $id !== $me)));
        if (!$ids) return;
        $people = Admin::whereIn('id', $ids)->where('status', 'active')->get(['id', 'name', 'email']);
        foreach ($people as $p) {
            $to = mb_strtolower(trim((string) $p->email));
            if (!filter_var($to, FILTER_VALIDATE_EMAIL)) continue;
            $text = 'Hi ' . (trim((string) $p->name) ?: 'there') . ",\n\n" . $body . "\n\n- Enrollzy CRM (Work Management)";
            app()->terminating(fn () => rescue(fn () => Mail::raw($text, fn ($m) => $m->to($to)->subject($subject)), null, false));
        }
    }
}
