<?php

namespace App\Support\WorkManagement;

use App\Models\Meeting;
use App\Models\Milestone;
use App\Models\Project;
use App\Models\Tasks;
use App\Models\Team;
use App\Services\WorkManagement\WorkHierarchyService;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Gate;

/**
 * Work Management: who may open which record, and safe file uploads.
 * Every single-record action looks the record up through the same team / reporting-line scope the lists use,
 * so typing another id into the address gives "not found" instead of someone else's work.
 */
class WorkAccess
{
    /** Staff columns that may be sent to the browser (never salary, date of birth, address, documents...). */
    public const STAFF_COLUMNS = ['id', 'name', 'email', 'role', 'profile_image', 'department_id', 'designation_id', 'manager_id', 'organization_id', 'status'];

    /** File types staff may attach to tasks, comments and project documents. */
    public const FILE_TYPES = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'csv', 'ppt', 'pptx', 'txt', 'rtf', 'odt', 'ods', 'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'zip', 'mp4', 'mp3'];

    public const MAX_FILE_KB = 20480;

    /** Task statuses the pages offer; anything else is refused. */
    public const TASK_STATUSES = ['backlog', 'not_started', 'assigned', 'accepted', 'in_progress', 'under_review', 'changes_requested', 'completed', 'verified', 'closed', 'on_hold'];

    /** Statuses only a reviewer may set (never the person doing the task). */
    public const REVIEW_STATUSES = ['verified', 'closed', 'changes_requested'];

    public const PRIORITIES = ['low', 'medium', 'high', 'urgent', 'critical'];

    /** Form fields each form may save (everything else, like created_by or verified_by, is set by the system). */
    public const TASK_FIELDS = ['title', 'description', 'project_id', 'milestone', 'team_id', 'parent_task_id', 'priority', 'status', 'start_date', 'due_date', 'estimated_hours', 'task_code'];
    public const PROJECT_FIELDS = ['title', 'code', 'department_id', 'team_id', 'owner_id', 'lead_user_id', 'category_id', 'price', 'budget', 'start_date', 'due_date', 'target_end_date', 'lead_source_id', 'client_id', 'description', 'status', 'health_status', 'risk_level',
        // not columns today (dropped by Eloquent), kept so the forms behave as before
        'project_code', 'project_type', 'project_type_id', 'priority', 'color', 'name'];
    public const MILESTONE_FIELDS = ['project_id', 'team_id', 'owner_id', 'lead_user_id', 'sequence', 'weight_percentage', 'title', 'description', 'status', 'start_date', 'due_date', 'target_end_date', 'price', 'is_billable'];
    public const TEAM_FIELDS = ['department_id', 'parent_id', 'name', 'code', 'team_leader_id', 'description', 'status'];
    public const PARTNER_FIELDS = ['name', 'organization_type', 'contact_person', 'email', 'phone', 'address', 'website', 'notes', 'status', 'description'];
    public const MEETING_FIELDS = ['project_id', 'title', 'description', 'meeting_date', 'start_time', 'end_time', 'meeting_type', 'meeting_link', 'location', 'status', 'minutes_of_meeting', 'agenda', 'meeting_url'];

    /**
     * Next free code like TSK-2611-0010: numbered from the highest id (deleted rows included, so a number is never
     * reused) and checked against existing codes, instead of "how many rows are there" (which repeated after deletes).
     */
    public static function nextCode(string $modelClass, string $column, string $prefix, int $pad = 4): string
    {
        $q = $modelClass::query();
        if (method_exists($modelClass, 'withTrashed')) $q = $modelClass::withTrashed();
        $n = ((int) $q->max('id')) + 1;
        for ($i = 0; $i < 50; $i++, $n++) {
            $code = $prefix . str_pad((string) $n, $pad, '0', STR_PAD_LEFT);
            $check = method_exists($modelClass, 'withTrashed') ? $modelClass::withTrashed() : $modelClass::query();
            if (!$check->where($column, $code)->exists()) return $code;
        }
        return $prefix . strtoupper(bin2hex(random_bytes(3)));
    }

    /** May the signed-in person give work to this person / team / partner? */
    public static function canAssignTo(?string $type, $id): bool
    {
        $id = (int) $id;
        if ($id <= 0) return false;
        switch ($type) {
            case 'internal_user':
            case 'user':
                return WorkHierarchyService::getVisibleStaffQuery()->whereKey($id)->exists();
            case 'internal_team':
            case 'team':
                $q = Team::query();
                WorkHierarchyService::applyTeamScope($q);
                return $q->whereKey($id)->exists();
            case 'external_contact':
                return \App\Models\ExternalContact::whereKey($id)->exists();
            case 'external_team':
                return \App\Models\ExternalTeam::whereKey($id)->exists();
        }
        return false;
    }

    /** Is the signed-in person the one doing this task (active assignee or legacy assigned_to)? */
    public static function isDoer(Tasks $task, $user = null): bool
    {
        $user = $user ?: auth()->user();
        if (!$user) return false;
        $uid = (int) $user->id;
        if (in_array((string) $uid, array_map('trim', explode(',', (string) $task->assigned_to)), true)) return true;
        return $task->activeAssignees()->where('user_id', $uid)->exists();
    }

    /**
     * May the signed-in person verify, close or send back this task?
     * Admins always; otherwise someone who is NOT doing it: the creator, the project owner, a manager of the doer,
     * or a holder of the tasks-edit permission.
     */
    public static function canReview(Tasks $task, $user = null): bool
    {
        $user = $user ?: auth()->user();
        if (!$user) return false;
        if (WorkHierarchyService::isSuperAdmin($user)) return true;
        if (self::isDoer($task, $user)) return false;
        $uid = (int) $user->id;
        if ((int) $task->created_by === $uid) return true;
        if ($task->project && ((int) $task->project->owner_id === $uid || (int) $task->project->created_by === $uid)) return true;
        $doers = $task->activeAssignees()->whereNotNull('user_id')->pluck('user_id')->map(fn ($v) => (int) $v)->all();
        foreach (array_filter(explode(',', (string) $task->assigned_to)) as $a) $doers[] = (int) $a;
        $reports = array_diff(WorkHierarchyService::getSubordinateUserIds($user), [$uid]);
        if ($doers && array_intersect($doers, $reports)) return true;
        return Gate::forUser($user)->any(['work-management-tasks-edit']);
    }

    /** An id from the address or a form: encrypted or a plain number. Anything else is "not found". */
    public static function id($raw): int
    {
        if (is_int($raw) || (is_string($raw) && ctype_digit($raw))) {
            return (int) $raw;
        }
        try {
            $id = decrypt($raw);
        } catch (\Throwable $e) {
            abort(404);
        }
        if (!is_numeric($id)) abort(404);
        return (int) $id;
    }

    public static function task($raw): Tasks
    {
        $q = Tasks::query();
        WorkHierarchyService::applyTaskScope($q, auth()->user());
        return $q->findOrFail(self::id($raw));
    }

    public static function project($raw): Project
    {
        $q = Project::query();
        WorkHierarchyService::applyProjectScope($q, auth()->user());
        return $q->findOrFail(self::id($raw));
    }

    public static function milestone($raw): Milestone
    {
        $q = Milestone::query();
        WorkHierarchyService::applyMilestoneScope($q, auth()->user());
        return $q->findOrFail(self::id($raw));
    }

    public static function team($raw): Team
    {
        $q = Team::query();
        WorkHierarchyService::applyTeamScope($q, auth()->user());
        return $q->findOrFail(self::id($raw));
    }

    public static function meeting($raw): Meeting
    {
        $q = Meeting::query();
        WorkHierarchyService::applyMeetingScope($q, auth()->user());
        return $q->findOrFail(self::id($raw));
    }

    /** May the signed-in person work on this task (tick checklists, log time, attach files)? */
    public static function canAct(Tasks $task): bool
    {
        $user = auth()->user();
        return $user && ($task->canUserPerformAction($user->id, $user) || Gate::forUser($user)->any(['work-management-tasks-edit']));
    }

    /** Stop with 403 when the signed-in person may not work on this task. */
    public static function mustAct(Tasks $task): void
    {
        if (!self::canAct($task)) {
            abort(response()->json(['status' => 0, 'message' => 'Only the person working on this task (or a manager) can do this.'], 403));
        }
    }

    public static function allowedFile(?UploadedFile $file): bool
    {
        if (!$file || !$file->isValid()) return false;
        $ext = strtolower($file->getClientOriginalExtension());
        return in_array($ext, self::FILE_TYPES, true) && $file->getSize() <= self::MAX_FILE_KB * 1024;
    }

    /**
     * Save an upload under public/<dir> with a random name and its (allowed) extension.
     * Returns null for a file type or size that is not allowed.
     *
     * @return array{name:string,path:string,ext:string,size:int}|null
     */
    public static function store(?UploadedFile $file, string $dir): ?array
    {
        if (!self::allowedFile($file)) return null;
        $ext = strtolower($file->getClientOriginalExtension());
        $size = (int) $file->getSize();
        $name = mb_substr($file->getClientOriginalName(), 0, 200);
        $dest = public_path($dir);
        if (!is_dir($dest)) mkdir($dest, 0755, true);
        $safe = date('YmdHis') . '_' . bin2hex(random_bytes(8)) . '.' . $ext;
        $file->move($dest, $safe);
        return ['name' => $name, 'path' => trim($dir, '/') . '/' . $safe, 'ext' => $ext, 'size' => $size];
    }

    /** Short note for skipped files. */
    public static function skippedNote(int $skipped): string
    {
        return $skipped > 0 ? " {$skipped} file(s) were skipped: only documents, images, zip, mp3/mp4 up to 20 MB are allowed." : '';
    }
}
