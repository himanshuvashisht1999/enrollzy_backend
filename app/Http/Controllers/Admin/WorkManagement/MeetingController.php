<?php

namespace App\Http\Controllers\Admin\WorkManagement;

use App\Http\Controllers\Controller;
use App\Models\Meeting;
use App\Models\MeetingParticipant;
use App\Models\Project;
use App\Models\Admin;
use App\Models\Tasks;
use App\Models\TaskActivityLog;
use App\Services\WorkManagement\WorkHierarchyService;
use App\Support\WorkManagement\WorkAccess;
use Illuminate\Http\Request;
use Yajra\DataTables\DataTables;
use Illuminate\Support\Facades\Validator;
use Exception;

class MeetingController extends Controller
{
    public function index(Request $request)
    {
        $user = auth()->user();

        if ($request->ajax()) {
            $query = Meeting::with(['project', 'creator', 'participants.user']);

            WorkHierarchyService::applyMeetingScope($query, $user);

            if ($request->filled('project_id')) {
                $query->where('project_id', $request->project_id);
            }

            return DataTables::of($query)
                ->addIndexColumn()
                ->addColumn('title_meeting', function ($row) {
                    return '<div class="d-flex flex-column">' .
                           '<a href="' . route('admin.work_management.meetings.show', encrypt($row->id)) . '" class="fw-bold text-dark text-decoration-none">' . e($row->title) . '</a>' .
                           '<small class="text-muted">' . e($row->project->title ?? 'General Meeting') . '</small>' .
                           '</div>';
                })
                ->addColumn('datetime', function ($row) {
                    return '<div class="small fw-semibold">' . date('M d, Y', strtotime($row->meeting_date)) . '</div>' .
                           '<small class="text-muted">' . date('h:i A', strtotime($row->start_time)) . ($row->end_time ? ' - ' . date('h:i A', strtotime($row->end_time)) : '') . '</small>';
                })
                ->addColumn('meeting_type_badge', function ($row) {
                    return '<span class="badge bg-soft-info text-info text-capitalize">' . e($row->meeting_type) . '</span>';
                })
                ->addColumn('participants_count', function ($row) {
                    return '<span class="badge bg-light text-dark border rounded-pill px-3">' . $row->participants->count() . ' participants</span>';
                })
                ->addColumn('status', function ($row) {
                    return GetStatusBadge($row->status);
                })
                ->addColumn('action', function ($row) {
                    $btn = '<div class="btn-group">';
                    $btn .= '<a href="' . route('admin.work_management.meetings.show', encrypt($row->id)) . '" class="btn btn-sm btn-soft-info"><i class="fas fa-eye"></i></a>';
                    $btn .= '<form method="POST" action="' . route('admin.work_management.meetings.destroy', encrypt($row->id)) . '" class="ms-1 delete-form" onsubmit="return confirm(\'Delete this meeting?\')">
                                ' . csrf_field() . '
                                ' . method_field('DELETE') . '
                                <button type="submit" class="btn btn-sm btn-soft-danger"><i class="fas fa-trash"></i></button>
                            </form>';
                    $btn .= '</div>';
                    return $btn;
                })
                ->rawColumns(['title_meeting', 'datetime', 'meeting_type_badge', 'participants_count', 'status', 'action'])
                ->only(['DT_RowIndex', 'id', 'title_meeting', 'datetime', 'meeting_type_badge', 'participants_count', 'status', 'action'])
                ->make(true);
        }

        $projectQuery = Project::where('status', 'active');
        WorkHierarchyService::applyProjectScope($projectQuery, $user);
        $projects = $projectQuery->get();

        return view('admin.work_management.meetings.index', compact('projects'));
    }

    public function create()
    {
        $user = auth()->user();
        $projectQuery = Project::where('status', 'active');
        WorkHierarchyService::applyProjectScope($projectQuery, $user);
        $projects = $projectQuery->get();

        $staff = WorkHierarchyService::getVisibleStaffQuery($user)->get();
        return view('admin.work_management.meetings.create', compact('projects', 'staff'));
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), self::RULES);

        if ($validator->fails()) {
            return redirect()->back()->with('error', $validator->errors()->first())->withInput();
        }

        try {
            $data = self::meetingData($request);
            $data['organization_id'] = auth()->user()->organization_id ?? null;
            $data['created_by'] = auth()->id();
            $data['status'] = $data['status'] ?? 'scheduled';

            $meeting = Meeting::create($data);
            self::syncParticipants($meeting, (array) $request->input('participant_ids', []));

            return redirect()->route('admin.work_management.meetings.show', encrypt($meeting->id))->with('success', 'Meeting scheduled successfully');
        } catch (Exception $e) {
            return redirect()->back()->with('error', 'Error: ' . $e->getMessage())->withInput();
        }
    }

    public function show($id)
    {
        $id = WorkAccess::meeting($id)->id;
        $meeting = Meeting::with(['project', 'creator', 'participants.user'])->findOrFail($id);
        $allStaff = WorkHierarchyService::getVisibleStaffQuery()->get();

        return view('admin.work_management.meetings.show', compact('meeting', 'allStaff'));
    }

    public function edit($id)
    {
        $meeting = WorkAccess::meeting($id)->load('participants');
        $user = auth()->user();
        $projectQuery = Project::where('status', 'active');
        WorkHierarchyService::applyProjectScope($projectQuery, $user);
        $projects = $projectQuery->get();
        $staff = WorkHierarchyService::getVisibleStaffQuery($user)->get();
        $selected = $meeting->participants->pluck('user_id')->map(fn ($v) => (int) $v)->all();

        return view('admin.work_management.meetings.edit', compact('meeting', 'projects', 'staff', 'selected'));
    }

    public function update(Request $request, $id)
    {
        $meeting = WorkAccess::meeting($id);

        $validator = Validator::make($request->all(), self::RULES + ['status' => 'nullable|in:' . implode(',', self::STATUSES)]);
        if ($validator->fails()) {
            return redirect()->back()->with('error', $validator->errors()->first())->withInput();
        }

        $meeting->update(self::meetingData($request));
        self::syncParticipants($meeting, (array) $request->input('participant_ids', []));

        TaskActivityLog::log('updated', "Meeting '{$meeting->title}' updated by " . auth()->user()->name, null, $meeting->project_id);

        return redirect()->route('admin.work_management.meetings.show', encrypt($meeting->id))->with('success', 'Meeting updated');
    }

    private const STATUSES = ['scheduled', 'completed', 'cancelled'];

    private const RULES = [
        'title' => 'required|string|max:255',
        'meeting_date' => 'required|date',
        'start_time' => 'required',
        'end_time' => 'nullable|after:start_time',
        'meeting_url' => ['nullable', 'url', 'regex:~^https?://~i', 'max:500'],
        'agenda' => 'nullable|string|max:10000',
        'minutes' => 'nullable|string|max:20000',
    ];

    /** Form fields -> table columns (the form says agenda / minutes / meeting_url). */
    private static function meetingData(Request $request): array
    {
        $data = $request->only(['project_id', 'title', 'meeting_date', 'start_time', 'end_time', 'meeting_type', 'location', 'status']);
        if ($request->has('agenda')) $data['description'] = $request->input('agenda');
        if ($request->has('minutes')) $data['minutes_of_meeting'] = $request->input('minutes');
        if ($request->has('meeting_url')) $data['meeting_link'] = $request->input('meeting_url');
        if (!empty($data['project_id'])) {
            $data['project_id'] = WorkAccess::project($data['project_id'])->id; // only a project this person may see
        } else {
            $data['project_id'] = null;
        }
        return $data;
    }

    /** Participants: only staff this person may pick; keeps the answers of people who stay. */
    private static function syncParticipants(Meeting $meeting, array $ids): void
    {
        $allowed = WorkHierarchyService::getVisibleStaffQuery()->pluck('id')->map(fn ($v) => (int) $v)->all();
        $ids = array_values(array_intersect(array_map('intval', $ids), $allowed));
        MeetingParticipant::where('meeting_id', $meeting->id)->whereNotIn('user_id', $ids ?: [0])->delete();
        $have = MeetingParticipant::where('meeting_id', $meeting->id)->pluck('user_id')->map(fn ($v) => (int) $v)->all();
        foreach (array_diff($ids, $have) as $uid) {
            MeetingParticipant::create(['meeting_id' => $meeting->id, 'user_id' => $uid, 'response' => 'pending']);
        }
    }

    public function destroy($id)
    {
        $meeting = WorkAccess::meeting($id);
        $meeting->delete();
        return redirect()->route('admin.work_management.meetings.index')->with('success', 'Meeting deleted');
    }

    public function convertDecisionToTask(Request $request)
    {
        $request->validate([
            'meeting_id' => 'required',
            'title' => 'required|string|max:255',
            'priority' => 'nullable|in:' . implode(',', WorkAccess::PRIORITIES),
            'due_date' => 'nullable|date',
        ]);

        $meeting = WorkAccess::meeting($request->meeting_id);
        // a task needs a project: before, a meeting without one dropped the task into whichever project came first
        if (!$meeting->project_id) {
            $msg = 'This meeting is not linked to a project. Edit the meeting and pick its project first.';
            return $request->expectsJson() ? response()->json(['status' => 0, 'message' => $msg], 422) : redirect()->back()->with('error', $msg);
        }

        $task = Tasks::create([
            'organization_id' => $meeting->organization_id,
            'project_id' => $meeting->project_id,
            'task_code' => WorkAccess::nextCode(Tasks::class, 'task_code', 'TSK-' . date('ym') . '-'),
            'title' => $request->title,
            'description' => "Created from Decision in Meeting: '{$meeting->title}'\n" . ($request->description ?? ''),
            'priority' => $request->priority ?? 'medium',
            'status' => 'not_started',
            'due_date' => $request->due_date,
            // only someone this person may assign work to
            'assigned_to' => ($request->filled('assigned_to') && WorkHierarchyService::getVisibleStaffQuery()->whereKey((int) $request->assigned_to)->exists()) ? (int) $request->assigned_to : null,
            'created_by' => auth()->id(),
            'staff_id' => auth()->id(),
        ]);

        TaskActivityLog::log(
            'created',
            "Task '{$task->title}' created from Meeting decision '{$meeting->title}'",
            $task->id,
            $task->project_id
        );

        $url = route('admin.work_management.tasks.show', encrypt($task->id));
        \App\Support\WorkManagement\WorkNotify::assigned($task, $task->assigned_to ? [(int) $task->assigned_to] : []);
        // the meeting page posts a normal form: go to the new task (JSON only for scripts)
        return $request->expectsJson()
            ? response()->json(['status' => 1, 'message' => 'Task generated from meeting decision successfully!', 'task_url' => $url])
            : redirect($url)->with('success', 'Task created from the meeting decision.');
    }
}
