<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Symfony\Component\HttpFoundation\Response;

/**
 * Permission gate for every Work Management address (admin.work_management.*).
 * - Own work (My Work, calendar, task lists and a task's page, status, checklist, time, files, comments) is open to every
 *   staff login; the controllers then show only tasks that person may see (theirs, their team's, their reports').
 * - Everything else needs a work-management-* permission (HR > Roles). Admin / superadmin pass through Gate::before.
 * - An address not listed here is refused, so a new route can't be left open by mistake.
 */
class WorkManagementAccess
{
    private const PREFIX = 'admin.work_management.';

    /** Open to every staff login (records are still filtered per person in the controllers). */
    private const OWN_WORK = [
        'dashboard.my_work', 'dashboard.calendar', 'dashboard.calendar_events',
        'tasks.index', 'tasks.kanban', 'tasks.task_board', 'tasks.show', 'tasks.change_status',
        'tasks.add_checklist', 'tasks.toggle_checklist', 'tasks.delete_checklist',
        'tasks.add_time_entry', 'tasks.delete_time_entry', 'tasks.add_attachment', 'tasks.delete_attachment',
        'comments.store',
        'meetings.show', // a meeting they take part in (calendar link); filtered per person
    ];

    /** Non-resource addresses => any of these permissions (without the "work-management-" prefix). */
    private const OTHER = [
        'dashboard' => ['dashboard-browse', 'browse'],
        'dashboard.overview' => ['dashboard-browse', 'browse'],
        'dashboard.team_work' => ['team-work-browse', 'browse'],
        'projects.upload_document' => ['projects-edit'],
        'milestones.change_status' => ['milestones-edit'],
        'tasks.ajax_project_data' => ['tasks-add', 'tasks-create', 'tasks-edit'],
        'tasks.reassign' => ['tasks-reassign', 'tasks-edit'],
        'tasks.delegate' => ['tasks-delegate', 'tasks-edit'],
        'tasks.add_dependency' => ['tasks-edit'],
        'tasks.delete_dependency' => ['tasks-edit'],
        'teams.get_members' => ['teams-browse', 'tasks-add', 'tasks-create', 'tasks-edit'],
        'teams.add_member' => ['teams-edit'],
        'teams.remove_member' => ['teams-edit'],
        'partners.add_contact' => ['partners-edit'],
        'partners.add_team' => ['partners-edit'],
        'meetings.decision_to_task' => ['meetings-edit', 'tasks-add', 'tasks-create'],
        'reports.index' => ['reports-browse', 'reports-read'],
        'reports.export' => ['reports-browse', 'reports-read'],
        'categories.quick_store' => ['categories-add', 'projects-add', 'projects-create', 'projects-edit'],
        'types.quick_store' => ['types-add', 'projects-add', 'projects-create', 'projects-edit'],
    ];

    /** Resource action => permission suffixes. */
    private const ACTIONS = [
        'index' => ['browse'],
        'show' => ['read', 'browse'],
        'create' => ['add', 'create'],
        'store' => ['add', 'create'],
        'edit' => ['edit'],
        'update' => ['edit'],
        'destroy' => ['delete'],
    ];

    private const RESOURCES = ['projects', 'milestones', 'tasks', 'teams', 'partners', 'meetings', 'categories', 'types'];

    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();
        $name = (string) optional($request->route())->getName();
        if (!$user || !str_starts_with($name, self::PREFIX)) {
            return $this->deny($request);
        }
        $key = substr($name, strlen(self::PREFIX));

        // repeating tasks: make any copies that are due (fallback for servers without cron; at most every 15 min)
        \App\Services\WorkManagement\RecurringTaskService::runIfDue();

        if (in_array($key, self::OWN_WORK, true)) {
            return $next($request);
        }

        $needed = self::OTHER[$key] ?? null;
        if ($needed === null && str_contains($key, '.')) {
            [$resource, $action] = explode('.', $key, 2);
            if (in_array($resource, self::RESOURCES, true) && isset(self::ACTIONS[$action])) {
                $needed = array_map(fn ($a) => $resource . '-' . $a, self::ACTIONS[$action]);
            }
        }
        if ($needed === null) {
            return $this->deny($request);
        }

        $perms = array_map(fn ($p) => 'work-management-' . $p, $needed);
        if (Gate::forUser($user)->any($perms)) {
            return $next($request);
        }
        return $this->deny($request);
    }

    private function deny(Request $request): Response
    {
        $msg = 'You do not have permission for this part of Work Management. Please ask an admin to add it to your role.';
        if ($request->expectsJson() || $request->ajax()) {
            return response()->json(['status' => 0, 'message' => $msg], 403);
        }
        abort(403, $msg);
    }
}
