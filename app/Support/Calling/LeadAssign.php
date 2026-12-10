<?php

namespace App\Support\Calling;

use App\Models\Admin;
use App\Models\CallingHistory;
use App\Models\LeadActivityLog;
use App\Models\LeadAssignment;
use App\Support\Leads\LeadAccess;
use Illuminate\Support\Collection;

/**
 * Giving a student (lead) to a staff member, and who may do it / see it (4 Dec 2026, owner: assign from the Lead Hub).
 *  - move():          the same steps the calling dashboard always used (latest assignment updated, older duplicates removed,
 *                     activity logged, a number unlocked by someone else released). CallingController::reassignLead uses it.
 *  - team():          everyone below a staff member in the reporting line (admin.manager_id), any depth.
 *  - isManager():     admin / super admin, or anyone with people reporting to them.
 *  - assignableStaff: who a manager may give leads to (admins: any active non-admin staff; managers: themselves + their team).
 *  - canSeeHistory(): admins, the caller the lead is assigned to, and that caller's managers (an unassigned lead: any manager
 *                     with access to its lead pool).
 */
class LeadAssign
{
    private static array $team = [];

    public static function move(int $customerId, int $staffId, $user): void
    {
        $existing = LeadAssignment::where('customer_id', $customerId)->orderBy('id', 'desc')->first();

        if ($existing) {
            $oldStaffId = $existing->staff_id;
            $hasPastCalls = CallingHistory::where('user_id', $customerId)->exists();
            $isReassigned = $hasPastCalls || ($oldStaffId != $user->id) || ($existing->is_reassigned == 1);

            $existing->staff_id = $staffId;
            $existing->assigned_by = $user->id;
            $existing->is_reassigned = $isReassigned ? 1 : 0;
            $existing->created_at = now();
            $existing->updated_at = now();
            $existing->save();

            // one assignment per student: remove older duplicates
            LeadAssignment::where('customer_id', $customerId)->where('id', '!=', $existing->id)->delete();

            LeadActivityLog::create($isReassigned ? [
                'customer_id' => $customerId, 'admin_id' => $user->id, 'action_type' => 'reassigned',
                'description' => 'Lead reassigned to staff ID ' . $staffId . ' from staff ID ' . $oldStaffId,
                'properties' => ['old_staff_id' => $oldStaffId, 'new_staff_id' => $staffId],
            ] : [
                'customer_id' => $customerId, 'admin_id' => $user->id, 'action_type' => 'assigned',
                'description' => 'Lead assigned to staff ID ' . $staffId,
                'properties' => ['new_staff_id' => $staffId],
            ]);
        } else {
            $isReassigned = CallingHistory::where('user_id', $customerId)->exists() ? 1 : 0;
            LeadAssignment::create(['customer_id' => $customerId, 'staff_id' => $staffId, 'assigned_by' => $user->id, 'is_reassigned' => $isReassigned]);
            LeadActivityLog::create([
                'customer_id' => $customerId, 'admin_id' => $user->id, 'action_type' => $isReassigned ? 'reassigned' : 'assigned',
                'description' => 'Lead assigned to staff ID ' . $staffId . ($isReassigned ? ' (Reassigned / Previously Contacted)' : ''),
                'properties' => ['new_staff_id' => $staffId],
            ]);
        }

        Admin::where('unlocked_lead_id', $customerId)->update(['unlocked_lead_id' => null]);
    }

    /** Staff ids below $staffId in the reporting line (admin.manager_id), any depth; active staff only. */
    public static function team(int $staffId): array
    {
        if (isset(self::$team[$staffId])) return self::$team[$staffId];
        $all = [];
        $queue = [$staffId];
        while ($queue) {
            $ids = self::active(Admin::whereIn('manager_id', $queue))->pluck('id')->map(fn ($v) => (int) $v)->all();
            $queue = array_values(array_diff($ids, $all, [$staffId]));
            $all = array_merge($all, $queue);
        }
        return self::$team[$staffId] = array_values(array_unique($all));
    }

    public static function isManager($admin): bool
    {
        if (!$admin) return false;
        return LeadAccess::isTop($admin) || count(self::team((int) $admin->id)) > 0;
    }

    /** Who $me may give leads to, by name. */
    public static function assignableStaff($me): Collection
    {
        if (!self::isManager($me)) return collect();
        $q = self::active(Admin::query())->orderBy('name');
        if ($me->organization_id ?? null) $q->where(fn ($w) => $w->whereNull('organization_id')->orWhere('organization_id', $me->organization_id));
        if (!LeadAccess::isTop($me)) $q->whereIn('id', array_merge([(int) $me->id], self::team((int) $me->id)));
        return $q->get()->reject(fn ($a) => $a->isAdminRole())->values();
    }

    /** May $me move this lead (now with $currentStaffId, or with nobody)? Admins: any; managers: unassigned, their own or their team's. */
    public static function canMove($me, ?int $currentStaffId): bool
    {
        if (LeadAccess::isTop($me)) return true;
        if (!self::isManager($me)) return false;
        return !$currentStaffId || $currentStaffId === (int) $me->id || in_array($currentStaffId, self::team((int) $me->id), true);
    }

    public static function canSeeHistory($me, int $customerId, ?int $assignedStaffId): bool
    {
        if (!$me) return false;
        if (LeadAccess::isTop($me)) return true;
        if ($assignedStaffId) {
            return $assignedStaffId === (int) $me->id || in_array($assignedStaffId, self::team((int) $me->id), true);
        }
        return self::isManager($me) && LeadAccess::canSee($me, $customerId);
    }

    /** Active staff ("active", 1 or no status recorded). */
    private static function active($query)
    {
        return $query->where(fn ($w) => $w->whereNull('status')->orWhereIn('status', ['active', '1', 1]));
    }
}
