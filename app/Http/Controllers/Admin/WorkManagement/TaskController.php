<?php

namespace App\Http\Controllers\Admin\WorkManagement;

use App\Http\Controllers\Controller;
use App\Models\Tasks;
use App\Models\Project;
use App\Models\Milestone;
use App\Models\Team;
use App\Models\Admin;
use App\Models\ExternalOrganization;
use App\Models\ExternalContact;
use App\Models\ExternalTeam;
use App\Models\TaskAssignee;
use App\Models\TaskChecklist;
use App\Models\TaskTimeEntry;
use App\Models\TaskAttachment;
use App\Models\TaskDependency;
use App\Models\TaskActivityLog;
use App\Services\WorkManagement\WorkAssignmentService;
use App\Services\WorkManagement\ProjectMetricsService;
use App\Services\WorkManagement\WorkHierarchyService;
use App\Support\WorkManagement\WorkAccess;
use Illuminate\Http\Request;
use Yajra\DataTables\DataTables;
use Illuminate\Support\Facades\Validator;
use Exception;

class TaskController extends Controller
{
    protected $assignmentService;

    public function __construct(WorkAssignmentService $assignmentService)
    {
        $this->assignmentService = $assignmentService;
    }

    public function index(Request $request)
    {
        $user = auth()->user();

        if ($request->ajax()) {
            $query = Tasks::with(['project', 'milestone_assigned', 'team', 'activePrimaryAssignee.user', 'subtasks']);

            WorkHierarchyService::applyTaskScope($query, $user);

            if ($request->filled('project_id')) {
                $projId = $request->project_id;
                try {
                    $projId = decrypt($projId);
                } catch (\Exception $e) {}
                $query->where('project_id', $projId);
            }
            if ($request->filled('milestone_id')) {
                $query->where('milestone', $request->milestone_id);
            }
            if ($request->filled('team_id')) {
                $query->where('team_id', $request->team_id);
            }
            if ($request->filled('status')) {
                $query->where('status', $request->status);
            }
            if ($request->filled('priority')) {
                $query->where('priority', $request->priority);
            }
            if ($request->filled('is_subtask')) {
                if ($request->is_subtask == '1') {
                    $query->whereNotNull('parent_task_id');
                } elseif ($request->is_subtask == '0') {
                    $query->whereNull('parent_task_id');
                }
            }

            if ($request->filled('assigned_to')) {
                $assigneeUserId = $request->assigned_to;
                $query->where(function ($q) use ($assigneeUserId) {
                    $q->where('assigned_to', $assigneeUserId)
                      ->orWhereHas('activeAssignees', function ($aq) use ($assigneeUserId) {
                          $aq->where('user_id', $assigneeUserId);
                      });
                });
            }

            if ($request->filled('overdue') && $request->overdue == '1') {
                $query->whereNotIn('status', ['completed', 'verified', 'closed'])
                      ->whereNotNull('due_date')
                      ->where('due_date', '<', date('Y-m-d'));
            }

            return DataTables::of($query)
                ->addIndexColumn()
                ->addColumn('title_code', function ($row) {
                    $prefix = $row->isSubtask() ? '<span class="text-muted me-1">↳</span>' : '';
                    $code = $row->task_code ? '<span class="badge bg-light text-secondary border me-1">' . e($row->task_code) . '</span>' : '';
                    $subCount = $row->subtasks->count() > 0 ? ' <span class="badge bg-soft-info text-info rounded-pill ms-1">' . $row->subtasks->count() . ' subtasks</span>' : '';
                    return '<div class="d-flex flex-column">' .
                           '<a href="' . route('admin.work_management.tasks.show', encrypt($row->id)) . '" class="fw-bold text-dark text-decoration-none">' . $prefix . $code . e($row->title) . $subCount . '</a>' .
                           '<small class="text-muted">' . e($row->project->title ?? 'No Project') . ' &bull; ' . e($row->milestone_assigned->title ?? 'No Milestone') . '</small>' .
                           '</div>';
                })
                ->addColumn('assignee', function ($row) {
                    $primary = $row->activePrimaryAssignee;
                    $assignerName = $row->assigner_name;
                    $assignerInfo = ($assignerName && $assignerName !== 'System') ? '<small class="text-muted d-block mt-1" style="font-size: 11px;"><i class="fas fa-user-check text-secondary me-1"></i>By: ' . e($assignerName) . '</small>' : '';

                    if ($primary) {
                        return '<div><span class="badge bg-light text-dark border px-2 py-1"><i class="fas fa-user me-1 text-primary"></i>' . e($primary->display_name) . '</span>' . $assignerInfo . '</div>';
                    } elseif ($row->assigned_to) {
                        $staff = Admin::find($row->assigned_to);
                        return $staff ? '<div><span class="badge bg-light text-dark border px-2 py-1"><i class="fas fa-user me-1 text-primary"></i>' . e($staff->name) . '</span>' . $assignerInfo . '</div>' : '<span class="text-muted small">Unassigned</span>';
                    }
                    return '<span class="text-muted small">Unassigned</span>';
                })
                ->addColumn('team_badge', function ($row) {
                    return $row->team ? '<span class="badge bg-soft-primary text-primary">' . e($row->team->name) . '</span>' : '<span class="text-muted small">-</span>';
                })
                ->addColumn('priority_badge', function ($row) {
                    return $row->getPriorityBadge();
                })
                ->addColumn('due_date_formatted', function ($row) {
                    if (!$row->due_date) return '<span class="text-muted small">No Deadline</span>';
                    $isOverdue = $row->due_date < date('Y-m-d') && !in_array($row->status, ['completed', 'verified', 'closed']);
                    $text = date('M d, Y', strtotime($row->due_date));
                    return $isOverdue ? '<span class="text-danger fw-bold"><i class="fas fa-exclamation-circle me-1"></i>' . $text . '</span>' : '<span class="small text-muted">' . $text . '</span>';
                })
                ->addColumn('status_badge', function ($row) {
                    return $row->getStatusBadge();
                })
                ->addColumn('action', function ($row) {
                    $btn = '<div class="btn-group">';
                    $btn .= '<a href="' . route('admin.work_management.tasks.show', encrypt($row->id)) . '" class="btn btn-sm btn-soft-info" title="View"><i class="fas fa-eye"></i></a>';
                    $btn .= '<a href="' . route('admin.work_management.tasks.edit', encrypt($row->id)) . '" class="btn btn-sm btn-soft-primary ms-1" title="Edit"><i class="fas fa-edit"></i></a>';
                    $btn .= '<form method="POST" action="' . route('admin.work_management.tasks.destroy', encrypt($row->id)) . '" class="ms-1 delete-form" onsubmit="return confirm(\'Delete this task?\')">
                                ' . csrf_field() . '
                                ' . method_field('DELETE') . '
                                <button type="submit" class="btn btn-sm btn-soft-danger"><i class="fas fa-trash"></i></button>
                            </form>';
                    $btn .= '</div>';
                    return $btn;
                })
                ->rawColumns(['title_code', 'assignee', 'team_badge', 'priority_badge', 'due_date_formatted', 'status_badge', 'action'])
                // send only the table's columns: the loaded staff rows would otherwise carry salary, address, date of birth
                ->only(['DT_RowIndex', 'id', 'title_code', 'assignee', 'team_badge', 'priority_badge', 'due_date_formatted', 'status_badge', 'action'])
                ->make(true);
        }

        $projectQuery = Project::where('status', 'active');
        WorkHierarchyService::applyProjectScope($projectQuery, $user);
        $projects = $projectQuery->get();

        $teamQuery = Team::where('status', 'active');
        WorkHierarchyService::applyTeamScope($teamQuery, $user);
        $teams = $teamQuery->get();

        $staff = WorkHierarchyService::getVisibleStaffQuery($user)->get();
        $selectedProjectId = $request->project_id;
        if ($selectedProjectId) {
            try {
                $selectedProjectId = decrypt($selectedProjectId);
            } catch (\Exception $e) {}
        }

        return view('admin.work_management.tasks.index', compact('projects', 'teams', 'staff', 'selectedProjectId'));
    }

    public function create(Request $request)
    {
        $user = auth()->user();
        $selectedProjectId = $request->project_id ? WorkAccess::project($request->project_id)->id : null;

        $parentTask = $request->parent_task_id ? WorkAccess::task($request->parent_task_id) : null;
        if ($parentTask) {
            $selectedProjectId = $parentTask->project_id;
        }

        $projectQuery = Project::where('status', 'active');
        WorkHierarchyService::applyProjectScope($projectQuery, $user);
        $projects = $projectQuery->get();

        $teamQuery = Team::where('status', 'active');
        WorkHierarchyService::applyTeamScope($teamQuery, $user);
        $teams = $teamQuery->get();

        $staff = WorkHierarchyService::getVisibleStaffQuery($user)->get();
        $externalOrgs = ExternalOrganization::where('status', 'active')->get();
        $externalTeams = ExternalTeam::where('status', 'active')->get();
        $externalContacts = ExternalContact::where('status', 'active')->get();

        $initialProjectId = old('project_id', $selectedProjectId);
        $milestones = ($initialProjectId && $projects->contains('id', (int) $initialProjectId)) ? Milestone::where('project_id', $initialProjectId)->get() : collect();

        return view('admin.work_management.tasks.create', compact(
            'projects', 'teams', 'staff', 'externalOrgs', 'externalTeams', 'externalContacts', 'selectedProjectId', 'parentTask', 'milestones'
        ));
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'project_id' => 'required',
            'priority' => 'required|in:' . implode(',', WorkAccess::PRIORITIES),
            'status' => 'required|in:' . implode(',', WorkAccess::TASK_STATUSES),
            'start_date' => 'nullable|date',
            'due_date' => 'nullable|date|after_or_equal:start_date',
            'repeat_frequency' => 'nullable|in:daily,weekly,monthly',
            'repeat_interval' => 'nullable|integer|min:1|max:30',
            'repeat_days' => 'nullable|array',
            'repeat_days.*' => 'integer|min:1|max:7',
            'repeat_until' => 'nullable|date|after_or_equal:today',
        ]);

        if ($validator->fails()) {
            return redirect()->back()->with('error', $validator->errors()->first())->withInput();
        }
        // a new task can't start out verified / closed / sent back (that is a reviewer's step), except by an admin
        if (in_array($request->status, WorkAccess::REVIEW_STATUSES, true) && !WorkHierarchyService::isSuperAdmin()) {
            return redirect()->back()->with('error', 'A new task can\'t start as Verified or Closed. Please pick another status.')->withInput();
        }

        // only into a project (and under a parent task) this person may see
        $project = WorkAccess::project($request->project_id);
        if ($request->filled('parent_task_id')) {
            $parent = WorkAccess::task($request->parent_task_id);
            $request->merge(['parent_task_id' => $parent->id, 'project_id' => $parent->project_id]);
        } else {
            $request->merge(['project_id' => $project->id]);
        }

        try {
            // only the form's own fields; who created it, verified it etc. is set here, never taken from the form
            $data = $request->only(WorkAccess::TASK_FIELDS);
            $data['organization_id'] = auth()->user()->organization_id ?? null;
            $data['created_by'] = auth()->id();
            $data['staff_id'] = auth()->id();

            // Auto task code
            if (empty($data['task_code'])) {
                $prefix = !empty($data['parent_task_id']) ? 'SUB' : 'TSK';
                $data['task_code'] = WorkAccess::nextCode(Tasks::class, 'task_code', $prefix . '-' . date('ym') . '-');
            }

            $task = Tasks::create($data);

            // Assign work if specified
            if ($request->filled('assignee_type') && $request->filled('assignee_id') && WorkAccess::canAssignTo($request->assignee_type, $request->assignee_id)) {
                $this->assignmentService->assign(
                    $task->id,
                    $request->assignee_type,
                    $request->assignee_id,
                    'Assignee',
                    true,
                    $task->due_date,
                    auth()->id()
                );
            }

            // Handle multiple uploaded files / photos (allowed types only)
            [$uploadedCount, $skipped] = $this->saveAttachments($request->file('attachments'), $task);

            ProjectMetricsService::updateProjectMetrics($task->project_id);
            \App\Services\WorkManagement\RecurringTaskService::saveFromRequest($task, $request);

            $attachNote = $uploadedCount > 0 ? " with {$uploadedCount} attachment(s)" : "";
            TaskActivityLog::log(
                'created',
                ($task->isSubtask() ? "Subtask '{$task->title}'" : "Task '{$task->title}'") . " created{$attachNote} by " . auth()->user()->name,
                $task->id,
                $task->project_id,
                $task->milestone
            );

            if ($task->isSubtask()) {
                return redirect()->route('admin.work_management.tasks.show', encrypt($task->parent_task_id))->with('success', 'Subtask created successfully.' . WorkAccess::skippedNote($skipped));
            }

            return redirect()->route('admin.work_management.tasks.show', encrypt($task->id))->with('success', 'Task created successfully.' . WorkAccess::skippedNote($skipped));
        } catch (Exception $e) {
            return redirect()->back()->with('error', 'Error: ' . $e->getMessage())->withInput();
        }
    }

    public function show($id)
    {
        $id = WorkAccess::task($id)->id;
        $task = Tasks::with([
            'project.department', 'project.team', 'milestone_assigned', 'team.leader', 'parentTask',
            'creator', 'assigned_by',
            'subtasks.activePrimaryAssignee.user', 'subtasks.team',
            'activeAssignees.user', 'activeAssignees.team', 'activeAssignees.externalContact', 'activeAssignees.externalTeam', 'activeAssignees.assigner',
            'activePrimaryAssignee.assigner',
            'delegations.delegator', 'delegations.targetUser', 'delegations.targetTeam',
            'dependencies.prerequisiteTask', 'checklists.completedBy',
            'timeEntries.user', 'attachments.uploader', 'comments.user', 'comments.replies.user', 'activityLogs.actor'
        ])->findOrFail($id);

        $allStaff = WorkHierarchyService::getVisibleStaffQuery()->get();
        $teamQuery = Team::where('status', 'active');
        WorkHierarchyService::applyTeamScope($teamQuery);
        $allTeams = $teamQuery->get();
        $canPerformAction = $task->canUserPerformAction(auth()->id());

        $existingDepTaskIds = $task->dependencies()->pluck('depends_on_task_id')->toArray();
        $existingDepTaskIds[] = $task->id;

        $availablePrerequisiteTasks = Tasks::where('project_id', $task->project_id)
            ->whereNotIn('id', $existingDepTaskIds)
            ->whereNotIn('status', ['archived'])
            ->orderBy('id', 'desc')
            ->get();

        return view('admin.work_management.tasks.show', compact('task', 'allStaff', 'allTeams', 'canPerformAction', 'availablePrerequisiteTasks'));
    }

    public function edit($id)
    {
        $user = auth()->user();
        $id = WorkAccess::task($id)->id;
        $task = Tasks::with('attachments.uploader')->findOrFail($id);

        $projectQuery = Project::where('status', 'active');
        WorkHierarchyService::applyProjectScope($projectQuery, $user);
        $projects = $projectQuery->get();

        $teamQuery = Team::where('status', 'active');
        WorkHierarchyService::applyTeamScope($teamQuery, $user);
        $teams = $teamQuery->get();

        $staff = WorkHierarchyService::getVisibleStaffQuery($user)->get();
        $milestones = Milestone::where('project_id', $task->project_id)->get();

        return view('admin.work_management.tasks.edit', compact('task', 'projects', 'teams', 'staff', 'milestones'));
    }

    public function update(Request $request, $id)
    {
        $task = WorkAccess::task($id);

        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'project_id' => 'required',
            'priority' => 'required|in:' . implode(',', WorkAccess::PRIORITIES),
            'status' => 'required|in:' . implode(',', WorkAccess::TASK_STATUSES),
            'due_date' => 'nullable|date|after_or_equal:start_date',
            'repeat_frequency' => 'nullable|in:daily,weekly,monthly',
            'repeat_interval' => 'nullable|integer|min:1|max:30',
            'repeat_days' => 'nullable|array',
            'repeat_days.*' => 'integer|min:1|max:7',
            'repeat_until' => 'nullable|date|after_or_equal:today',
            'actual_hours' => 'nullable|numeric|min:0|max:100000',
        ]);

        if ($validator->fails()) {
            return redirect()->back()->with('error', $validator->errors()->first())->withInput();
        }
        // verified / closed / sent back: only a reviewer, never the person doing the task
        if ($request->status !== $task->status && in_array($request->status, WorkAccess::REVIEW_STATUSES, true) && !WorkAccess::canReview($task)) {
            return redirect()->back()->with('error', 'Only a reviewer (the task creator, a manager or an admin) can set this status, not the person doing the task.')->withInput();
        }

        // moving the task: only into a project this person may see
        if ((int) $request->project_id !== (int) $task->project_id) {
            $request->merge(['project_id' => WorkAccess::project($request->project_id)->id]);
        }

        try {
            $data = $request->only(array_merge(WorkAccess::TASK_FIELDS, ['actual_hours']));
            unset($data['parent_task_id']); // a task isn't moved under another task from this form
            $oldStatus = $task->status;
            $task->update($data);

            // Handle multiple uploaded files / photos on update (allowed types only)
            [$uploadedCount, $skipped] = $this->saveAttachments($request->file('attachments'), $task);

            if ($oldStatus != $task->status) {
                if ($task->status == 'completed') $task->completed_at = now();
                if ($task->status == 'verified') { $task->verified_at = now(); $task->verified_by = auth()->id(); }
                if ($task->status == 'closed') { $task->closed_at = now(); $task->closed_by = auth()->id(); }
                $task->save();
                \App\Support\WorkManagement\WorkNotify::statusChanged($task, (string) $oldStatus, (string) $task->status);
            }

            ProjectMetricsService::updateProjectMetrics($task->project_id);
            \App\Services\WorkManagement\RecurringTaskService::saveFromRequest($task, $request);

            $attachNote = $uploadedCount > 0 ? " with {$uploadedCount} new attachment(s)" : "";
            TaskActivityLog::log(
                'updated',
                "Task '{$task->title}' details updated{$attachNote} by " . auth()->user()->name,
                $task->id,
                $task->project_id,
                $task->milestone
            );

            return redirect()->route('admin.work_management.tasks.show', encrypt($task->id))->with('success', 'Task updated successfully.' . WorkAccess::skippedNote($skipped));
        } catch (Exception $e) {
            return redirect()->back()->with('error', 'Error: ' . $e->getMessage())->withInput();
        }
    }

    public function destroy($id)
    {
        $task = WorkAccess::task($id);
        $projectId = $task->project_id;
        $parentId = $task->parent_task_id;

        // subtasks go with their task (they used to stay behind with no parent); links to it are removed
        $subIds = Tasks::where('parent_task_id', $task->id)->pluck('id')->all();
        Tasks::whereIn('id', $subIds)->get()->each->delete();
        TaskDependency::whereIn('depends_on_task_id', array_merge([$task->id], $subIds))->delete();
        $task->delete();
        TaskActivityLog::log('deleted', ($parentId ? 'Subtask' : 'Task') . " '{$task->title}'" . ($subIds ? ' and ' . count($subIds) . ' subtask(s)' : '') . ' deleted by ' . auth()->user()->name, $task->id, $projectId);

        ProjectMetricsService::updateProjectMetrics($projectId);

        if ($parentId) {
            return redirect()->route('admin.work_management.tasks.show', encrypt($parentId))->with('success', 'Subtask deleted');
        }

        return redirect()->route('admin.work_management.tasks.index')->with('success', 'Task deleted');
    }

    /**
     * Change Status with Strict Single-Assignee and Dependency checks
     */
    public function changeStatus(Request $request)
    {
        $task = WorkAccess::task($request->task_id);
        $userId = auth()->id();

        if (!in_array($request->status, WorkAccess::TASK_STATUSES, true)) {
            return response()->json(['status' => 0, 'message' => 'Unknown status.'], 422);
        }
        $isReview = in_array($request->status, WorkAccess::REVIEW_STATUSES, true);

        // 0. Verified / Closed / Changes requested: a reviewer's step, never the person doing the task
        if ($isReview && !WorkAccess::canReview($task)) {
            return response()->json([
                'status' => 0,
                'message' => 'Only a reviewer (the task creator, a manager or an admin) can mark this task ' . str_replace('_', ' ', $request->status) . '. Please set it to Completed or Under Review instead.'
            ], 403);
        }

        // 1. Single-Assignee Custody check (a reviewer may still verify / close / send back):
        if (!$isReview && !$task->canUserPerformAction($userId)) {
            return response()->json([
                'status' => 0,
                'message' => 'Action denied: You are not the active assignee for this subtask/task.'
            ], 403);
        }

        // 2. Dependency check (Finish-to-Start):
        if (in_array($request->status, ['in_progress', 'completed', 'verified', 'closed'])) {
            $uncompletedDeps = $task->dependencies()->whereHas('prerequisiteTask', function ($q) {
                $q->whereNotIn('status', ['completed', 'verified', 'closed']);
            })->with('prerequisiteTask')->get();

            if ($uncompletedDeps->count() > 0) {
                $prereqTitles = $uncompletedDeps->pluck('prerequisiteTask.title')->implode(', ');
                return response()->json([
                    'status' => 0,
                    'message' => "Cannot transition status: Prerequisite task(s) [{$prereqTitles}] must be completed first."
                ], 422);
            }
        }

        $oldStatus = $task->status;
        $newStatus = $request->status;
        $task->status = $newStatus;

        if ($newStatus == 'completed') $task->completed_at = now();
        if ($newStatus == 'verified') {
            $task->verified_by = $userId;
            $task->verified_at = now();
        }
        if ($newStatus == 'closed') { $task->closed_at = now(); $task->closed_by = $userId; }

        $task->save();
        ProjectMetricsService::updateProjectMetrics($task->project_id);
        \App\Support\WorkManagement\WorkNotify::statusChanged($task, (string) $oldStatus, (string) $newStatus);

        TaskActivityLog::log(
            'status_changed',
            "Status changed from '{$oldStatus}' to '{$newStatus}' by " . auth()->user()->name,
            $task->id,
            $task->project_id,
            $task->milestone,
            $oldStatus,
            $newStatus
        );

        return response()->json([
            'status' => 1,
            'message' => 'Status updated successfully',
            'badge' => $task->getStatusBadge()
        ]);
    }

    /**
     * Subtask Reassignment: Transfers custody & locks previous assignee
     */
    public function reassign(Request $request)
    {
        $request->validate([
            'subtask_id' => 'required',
            'user_id' => 'required',
        ]);

        $subtaskId = WorkAccess::task($request->subtask_id)->id;
        $newUserId = $request->user_id;
        if (!WorkAccess::canAssignTo('internal_user', $newUserId) || ($request->filled('team_id') && !WorkAccess::canAssignTo('internal_team', $request->team_id))) {
            return response()->json(['status' => 0, 'message' => 'You can only give work to staff and teams you manage or work with.'], 403);
        }
        $newTeamId = $request->team_id ?? null;
        $reason = $request->reason ?? null;

        $newAssignee = $this->assignmentService->reassignSubtask($subtaskId, $newUserId, $newTeamId, $reason);

        return response()->json([
            'status' => 1,
            'message' => 'Subtask reassigned successfully. Previous assignee custody has been revoked.',
            'assignee_name' => $newAssignee->display_name
        ]);
    }

    /**
     * Delegate Task across teams
     */
    public function delegate(Request $request)
    {
        $request->validate([
            'task_id' => 'required',
            'to_type' => 'required',
            'to_id' => 'required',
        ]);

        $taskId = WorkAccess::task($request->task_id)->id;
        if (!WorkAccess::canAssignTo($request->to_type, $request->to_id)) {
            return response()->json(['status' => 0, 'message' => 'You can only delegate to staff and teams you manage or work with.'], 403);
        }
        // the task page sends user / team; the service expects internal_user / internal_team (before, the person was never recorded)
        $toType = ['user' => 'internal_user', 'team' => 'internal_team'][$request->to_type] ?? $request->to_type;
        $this->assignmentService->delegate($taskId, $toType, (int) $request->to_id, $request->remarks);

        return response()->json([
            'status' => 1,
            'message' => 'Task delegated successfully.'
        ]);
    }

    /**
     * Kanban Board View
     */
    public function kanban(Request $request)
    {
        $user = auth()->user();
        $projectId = null;
        if ($request->filled('project_id')) {
            try {
                $projectId = is_numeric($request->project_id) ? $request->project_id : decrypt($request->project_id);
            } catch (\Exception $e) {
                $projectId = null;
            }
        }

        $projectQuery = Project::where('status', 'active');
        WorkHierarchyService::applyProjectScope($projectQuery, $user);
        $projects = $projectQuery->get();

        $query = Tasks::with(['project', 'team', 'activePrimaryAssignee.user']);
        WorkHierarchyService::applyTaskScope($query, $user);

        if ($projectId) {
            $query->where('project_id', $projectId);
        }

        $allTasks = $query->get();

        $columns = [
            'backlog' => ['title' => 'Backlog', 'badge' => 'bg-secondary', 'tasks' => $allTasks->where('status', 'backlog')],
            'not_started' => ['title' => 'Not Started', 'badge' => 'bg-secondary', 'tasks' => $allTasks->where('status', 'not_started')],
            'in_progress' => ['title' => 'In Progress', 'badge' => 'bg-primary', 'tasks' => $allTasks->whereIn('status', ['in_progress', 'accepted'])],
            'under_review' => ['title' => 'Under Review', 'badge' => 'bg-warning text-dark', 'tasks' => $allTasks->where('status', 'under_review')],
            'completed' => ['title' => 'Completed', 'badge' => 'bg-success', 'tasks' => $allTasks->where('status', 'completed')],
            'verified' => ['title' => 'Verified & Closed', 'badge' => 'bg-dark', 'tasks' => $allTasks->whereIn('status', ['verified', 'closed'])],
        ];

        return view('admin.work_management.tasks.kanban', compact('columns', 'projects', 'projectId'));
    }

    // Checklists operations
    public function addChecklist(Request $request)
    {
        $request->validate([
            'task_id' => 'required',
            'title' => 'required|string|max:255',
        ]);

        $task = WorkAccess::task($request->task_id);
        WorkAccess::mustAct($task);

        $checklist = TaskChecklist::create([
            'task_id' => $task->id,
            'title' => $request->title,
            'sort_order' => TaskChecklist::where('task_id', $task->id)->count() + 1,
        ]);

        return response()->json(['status' => 1, 'checklist' => $checklist]);
    }

    public function toggleChecklist(Request $request)
    {
        $checklist = TaskChecklist::findOrFail($request->checklist_id);
        WorkAccess::mustAct(WorkAccess::task($checklist->task_id));
        $checklist->is_completed = !$checklist->is_completed;
        $checklist->completed_by = $checklist->is_completed ? auth()->id() : null;
        $checklist->completed_at = $checklist->is_completed ? now() : null;
        $checklist->save();

        return response()->json(['status' => 1, 'is_completed' => $checklist->is_completed]);
    }

    public function deleteChecklist($id)
    {
        $checklist = TaskChecklist::findOrFail(WorkAccess::id($id));
        WorkAccess::mustAct(WorkAccess::task($checklist->task_id));
        $checklist->delete();
        return response()->json(['status' => 1]);
    }

    // Time Tracking operations
    public function addTimeEntry(Request $request)
    {
        $request->validate([
            'task_id' => 'required',
            'duration_minutes' => 'required|integer|min:1|max:720',
            'description' => 'nullable|string|max:1000',
        ], ['duration_minutes.max' => 'One time entry can be at most 720 minutes (12 hours).']);

        $task = WorkAccess::task($request->task_id);
        WorkAccess::mustAct($task);

        // at most 16 hours a day per person, across all tasks
        $today = TaskTimeEntry::where('user_id', auth()->id())->whereDate('created_at', today())->sum('duration_minutes');
        if ($today + (int) $request->duration_minutes > 960) {
            return response()->json(['status' => 0, 'message' => 'You have already logged ' . round($today / 60, 1) . ' hours today. A day can have at most 16 hours.'], 422);
        }

        $entry = TaskTimeEntry::create([
            'task_id' => $task->id,
            'user_id' => auth()->id(),
            'duration_minutes' => $request->duration_minutes,
            'description' => $request->description,
            'started_at' => now(),
            'ended_at' => now(),
        ]);

        // Update task actual hours
        $totalMins = $task->timeEntries()->sum('duration_minutes');
        $task->actual_hours = round($totalMins / 60, 2);
        $task->save();

        return response()->json(['status' => 1, 'entry' => $entry]);
    }

    /** Remove a time entry: your own, or any as admin; the task's hours are recounted. */
    public function deleteTimeEntry($id)
    {
        $entry = TaskTimeEntry::findOrFail(WorkAccess::id($id));
        $task = WorkAccess::task($entry->task_id);
        if ((int) $entry->user_id !== (int) auth()->id() && !WorkHierarchyService::isSuperAdmin()) {
            return response()->json(['status' => 0, 'message' => 'You can only remove time you logged yourself.'], 403);
        }
        $mins = $entry->duration_minutes;
        $entry->delete();
        $task->actual_hours = round($task->timeEntries()->sum('duration_minutes') / 60, 2);
        $task->save();
        TaskActivityLog::log('updated', "Time entry of {$mins} min removed by " . auth()->user()->name, $task->id, $task->project_id, $task->milestone);
        return response()->json(['status' => 1]);
    }

    // Attachment operations
    public function addAttachment(Request $request)
    {
        $request->validate([
            'task_id' => 'required',
        ]);

        $task = WorkAccess::task($request->task_id);
        WorkAccess::mustAct($task);

        $files = [];
        if ($request->hasFile('files')) {
            $files = $request->file('files');
        } elseif ($request->hasFile('file')) {
            $files = [$request->file('file')];
        } elseif ($request->hasFile('attachments')) {
            $files = $request->file('attachments');
        }

        if (empty($files)) {
            return response()->json(['status' => 0, 'message' => 'No files provided.'], 422);
        }

        if (!is_array($files)) {
            $files = [$files];
        }

        $createdAttachments = [];
        $skipped = 0;
        foreach ($files as $file) {
            $saved = WorkAccess::store($file, 'uploads/tasks/attachments');
            if (!$saved) { $skipped++; continue; }

            $att = TaskAttachment::create([
                'task_id' => $task->id,
                'uploaded_by' => auth()->id(),
                'file_name' => $saved['name'],
                'file_path' => $saved['path'],
                'file_type' => $saved['ext'],
                'file_size' => $saved['size'],
            ]);

            $att->load('uploader:' . implode(',', WorkAccess::STAFF_COLUMNS));
            $createdAttachments[] = $att;
        }

        if (!$createdAttachments) {
            return response()->json(['status' => 0, 'message' => 'This file type is not allowed. Please upload a document, image, zip, mp3 or mp4 up to 20 MB.'], 422);
        }

        TaskActivityLog::log(
            'file_uploaded',
            count($createdAttachments) . " attachment(s) uploaded by " . auth()->user()->name,
            $task->id,
            $task->project_id,
            $task->milestone
        );

        return response()->json([
            'status' => 1,
            'message' => count($createdAttachments) . ' file(s) uploaded successfully.' . WorkAccess::skippedNote($skipped),
            'attachment' => $createdAttachments[0] ?? null,
            'attachments' => $createdAttachments
        ]);
    }

    public function deleteAttachment($id)
    {
        $attachment = TaskAttachment::findOrFail(WorkAccess::id($id));
        $task = WorkAccess::task($attachment->task_id);

        $user = auth()->user();
        $isAuthorized = ($attachment->uploaded_by == auth()->id())
            || WorkHierarchyService::isSuperAdmin($user)
            || ($task && ($task->created_by == $user->id || $task->staff_id == $user->id));

        if (!$isAuthorized) {
            return response()->json(['status' => 0, 'message' => 'Unauthorized to delete this file.'], 403);
        }

        $fullPath = public_path($attachment->file_path);
        if (file_exists($fullPath) && is_file($fullPath)) {
            @unlink($fullPath);
        }

        $fileName = $attachment->file_name;
        $attachment->delete();

        if ($task) {
            TaskActivityLog::log(
                'file_deleted',
                "Attachment '{$fileName}' removed by " . auth()->user()->name,
                $task->id,
                $task->project_id,
                $task->milestone
            );
        }

        return response()->json(['status' => 1, 'message' => 'Attachment deleted successfully.']);
    }

    // Dynamic Cascader AJAX
    public function getProjectData(Request $request)
    {
        // a project this person may see; staff and teams limited to the ones they may assign, names only
        $project = WorkAccess::project($request->project_id);

        $milestones = Milestone::where('project_id', $project->id)->get(['id', 'title', 'project_id', 'status']);
        $teamQuery = Team::where('status', 'active');
        WorkHierarchyService::applyTeamScope($teamQuery);
        $teams = $teamQuery->get(['id', 'name']);
        $staff = WorkHierarchyService::getVisibleStaffQuery()->get(['id', 'name', 'email']);

        return response()->json([
            'status' => 1,
            'milestones' => $milestones,
            'teams' => $teams,
            'staff' => $staff,
        ]);
    }

    // Task Prerequisite / Dependency operations
    public function addDependency(Request $request)
    {
        $request->validate([
            'task_id' => 'required',
            'depends_on_task_id' => 'required',
            'dependency_type' => 'nullable|in:finish_to_start,start_to_start,finish_to_finish',
        ]);

        $taskId = WorkAccess::task($request->task_id)->id;
        $dependsOnTaskId = WorkAccess::task($request->depends_on_task_id)->id;

        if ($taskId == $dependsOnTaskId) {
            return response()->json(['status' => 0, 'message' => 'A task cannot depend on itself.'], 422);
        }

        // Circular dependency check: does dependsOnTaskId already depend on taskId, directly or through a chain
        // (A waits for B, B waits for C: C may not wait for A, or all three are stuck forever)?
        $circular = false;
        $seen = [];
        $queue = [(int) $dependsOnTaskId];
        while ($queue && !$circular && count($seen) < 5000) {
            $current = array_shift($queue);
            if (isset($seen[$current])) continue;
            $seen[$current] = true;
            foreach (TaskDependency::where('task_id', $current)->pluck('depends_on_task_id') as $next) {
                if ((int) $next === (int) $taskId) { $circular = true; break; }
                $queue[] = (int) $next;
            }
        }
        if ($circular) {
            return response()->json(['status' => 0, 'message' => 'Cannot create circular dependency between these tasks.'], 422);
        }

        $dep = TaskDependency::firstOrCreate([
            'task_id' => $taskId,
            'depends_on_task_id' => $dependsOnTaskId,
        ], [
            'dependency_type' => $request->dependency_type ?: 'finish_to_start',
        ]);

        $task = Tasks::find($taskId);
        $prereqTask = Tasks::find($dependsOnTaskId);

        if ($task && $prereqTask) {
            TaskActivityLog::log(
                'updated',
                "Linked Prerequisite Task '{$prereqTask->title}' (" . ucfirst(str_replace('_', ' ', $dep->dependency_type)) . ") to Task '{$task->title}'",
                $task->id,
                $task->project_id,
                $task->milestone
            );
        }

        return response()->json([
            'status' => 1,
            'message' => 'Prerequisite task linked successfully.',
            'dependency' => $dep
        ]);
    }

    public function deleteDependency($id)
    {
        $dep = TaskDependency::findOrFail(WorkAccess::id($id));
        $taskId = WorkAccess::task($dep->task_id)->id;
        $prereq = Tasks::find($dep->depends_on_task_id);
        $dep->delete();

        if ($prereq) {
            TaskActivityLog::log(
                'updated',
                "Removed Prerequisite Task dependency: '{$prereq->title}'",
                $taskId
            );
        }

        return response()->json([
            'status' => 1,
            'message' => 'Prerequisite task dependency removed successfully.'
        ]);
    }

    /**
     * Save the files of a task form (allowed types only).
     * @return array{0:int,1:int} [saved, skipped]
     */
    private function saveAttachments($files, Tasks $task): array
    {
        if (!$files) return [0, 0];
        $files = is_array($files) ? $files : [$files];
        $saved = 0; $skipped = 0;
        foreach ($files as $file) {
            $s = WorkAccess::store($file, 'uploads/tasks/attachments');
            if (!$s) { $skipped++; continue; }
            TaskAttachment::create([
                'task_id' => $task->id,
                'uploaded_by' => auth()->id(),
                'file_name' => $s['name'],
                'file_path' => $s['path'],
                'file_type' => $s['ext'],
                'file_size' => $s['size'],
            ]);
            $saved++;
        }
        return [$saved, $skipped];
    }
}
