<?php

namespace App\Http\Controllers\Admin\WorkManagement;

use App\Http\Controllers\Controller;
use App\Models\Project;
use App\Models\Team;
use App\Models\Admin;
use App\Models\Tasks;
use App\Models\TaskTimeEntry;
use App\Services\WorkManagement\WorkHierarchyService;
use Illuminate\Http\Request;
use Yajra\DataTables\DataTables;

class WorkReportController extends Controller
{
    public function index(Request $request)
    {
        $user = auth()->user();

        $projectQuery = Project::query();
        WorkHierarchyService::applyProjectScope($projectQuery, $user);

        $totalProjects = (clone $projectQuery)->count();
        $completedProjects = (clone $projectQuery)->where('status', 'completed')->count();

        $taskQuery = Tasks::query();
        WorkHierarchyService::applyTaskScope($taskQuery, $user);

        $totalTasks = (clone $taskQuery)->count();
        $completedTasks = (clone $taskQuery)->whereIn('status', ['completed', 'verified', 'closed'])->count();
        $overdueTasks = (clone $taskQuery)->whereNotIn('status', ['completed', 'verified', 'closed'])
            ->whereNotNull('due_date')
            ->where('due_date', '<', date('Y-m-d'))
            ->count();

        $visibleTaskIds = (clone $taskQuery)->pluck('id')->toArray();
        $totalHoursLogged = round(TaskTimeEntry::whereIn('task_id', $visibleTaskIds)->sum('duration_minutes') / 60, 1);

        $teamQuery = Team::withCount(['tasks', 'members'])->where('status', 'active');
        WorkHierarchyService::applyTeamScope($teamQuery, $user);
        $teams = $teamQuery->get();

        $projects = (clone $projectQuery)->withCount(['tasks', 'milestones'])->get();

        $staffQuery = WorkHierarchyService::getVisibleStaffQuery($user)->withCount('taskAssigneeRecords');
        $staff = $staffQuery->get();

        return view('admin.work_management.reports.index', compact(
            'totalProjects', 'completedProjects', 'totalTasks', 'completedTasks', 'overdueTasks', 'totalHoursLogged',
            'teams', 'projects', 'staff'
        ));
    }

    /** CSV of the tasks this person may see (same scope as the report), for Excel / Google Sheets. */
    public function export(Request $request)
    {
        $query = Tasks::with(['project:id,title', 'milestone_assigned:id,title', 'team:id,name', 'activePrimaryAssignee.user:id,name']);
        WorkHierarchyService::applyTaskScope($query, auth()->user());
        $tasks = $query->orderBy('project_id')->orderBy('id')->get();

        // a cell starting with = + - @ would run as a formula in Excel: prefix it with '
        $cell = function ($v) {
            $v = (string) ($v ?? '');
            return preg_match('/^[=+\-@\t\r]/', $v) ? "'" . $v : $v;
        };

        $name = 'work-tasks-' . date('Y-m-d') . '.csv';
        return response()->streamDownload(function () use ($tasks, $cell) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF"); // UTF-8 for Excel
            fputcsv($out, ['Code', 'Title', 'Project', 'Milestone', 'Team', 'Assigned to', 'Status', 'Priority', 'Start', 'Due', 'Overdue', 'Completed at', 'Estimated hours', 'Actual hours', 'Subtask of']);
            foreach ($tasks as $t) {
                $open = !in_array($t->status, ['completed', 'verified', 'closed'], true);
                $overdue = $open && $t->due_date && $t->due_date < date('Y-m-d');
                $assignee = optional(optional($t->activePrimaryAssignee)->user)->name
                    ?? (is_numeric($t->assigned_to) ? optional(\App\Models\Admin::find((int) $t->assigned_to, ['id', 'name']))->name : null);
                fputcsv($out, array_map($cell, [
                    $t->task_code, $t->title, optional($t->project)->title, optional($t->milestone_assigned)->title, optional($t->team)->name,
                    $assignee, ucfirst(str_replace('_', ' ', (string) $t->status)), ucfirst((string) $t->priority),
                    $t->start_date ? date('Y-m-d', strtotime($t->start_date)) : '', $t->due_date ? date('Y-m-d', strtotime($t->due_date)) : '',
                    $overdue ? 'Yes' : '', $t->completed_at ? date('Y-m-d H:i', strtotime($t->completed_at)) : '',
                    $t->estimated_hours, $t->actual_hours, $t->parent_task_id ? optional($t->parentTask)->task_code : '',
                ]));
            }
            fclose($out);
        }, $name, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }
}
