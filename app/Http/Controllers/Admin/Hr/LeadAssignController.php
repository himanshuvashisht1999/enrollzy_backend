<?php

namespace App\Http\Controllers\Admin\Hr;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Support\Leads\LeadAccess;
use App\Models\CustomerCategory;
use App\Models\CallingStatus;
use App\Models\Admin;
use App\Models\Customer;
use App\Models\LeadAssignment;
use Illuminate\Support\Facades\DB;

class LeadAssignController extends Controller
{
    private function isTopLevelUser($user)
    {
        if (!$user) return false;
        return in_array(strtolower($user->role ?? ''), ['superadmin', 'admin'])
            || ($user->is_admin ?? false)
            || (method_exists($user, 'isSuperAdmin') && $user->isSuperAdmin())
            || (method_exists($user, 'hasRole') && ($user->hasRole('superadmin') || $user->hasRole('admin')));
    }

    /**
     * 28 Nov 2026 (Lead Hub): only students of the chosen lead pool (default "Existing students", i.e. what this page always showed),
     * and only pools the signed-in user has (App\Support\Leads\LeadAccess). Website sign-ups no longer mix into the fresh leads.
     */
    private function applyPool($query, Request $request, $user): void
    {
        if (!LeadAccess::ready()) return;
        $poolId = (int) ($request->lead_pool_id ?: LeadAccess::existingId());
        $allowed = LeadAccess::allowedPoolIds($user);
        if ($allowed !== null && !in_array($poolId, $allowed, true)) $poolId = 0; // not theirs: nothing
        LeadAccess::wherePools($query, [$poolId]);
    }

    private function getAssignableStaffs($user)
    {
        $userRoleName = $user->role ?? '';
        $userRole = \Spatie\Permission\Models\Role::where('name', $userRoleName)->first();

        $allowedRoleNames = [];
        if ($userRole) {
            $allowedRoleIds = \App\Models\RoleAssignRule::where('role_id', $userRole->id)->pluck('can_assign_to_role_id');
            $allowedRoleNames = \Spatie\Permission\Models\Role::whereIn('id', $allowedRoleIds)->pluck('name')->toArray();
        }

        if ($this->isTopLevelUser($user)) {
            // Superadmin / Admin can assign to all staffs with allowed roles
            $staffQuery = Admin::where('status', 1)->where('id', '!=', $user->id);

            if (!empty($allowedRoleNames)) {
                $staffQuery->whereIn('role', $allowedRoleNames);
            }

            // never an admin: admins only monitor calling and have no calling queue
            return $staffQuery->get()->reject(fn ($s) => $s->isAdminRole())->values();
        } else {
            // Manager: only subordinates reporting to this manager matching allowed roles
            if (empty($allowedRoleNames)) {
                return collect();
            }

            return Admin::where('status', 1)
                ->whereIn('role', $allowedRoleNames)
                ->where('manager_id', $user->id)
                ->get()->reject(fn ($s) => $s->isAdminRole())->values();
        }
    }

    public function index()
    {
        $user = auth()->user();
        $categories = CustomerCategory::where('parent_id', 0)->with('childrenRecursive')->get();
        $statuses = CallingStatus::where('status', 1)->get();
        $staffs = $this->getAssignableStaffs($user);

        $isTopLevel = $this->isTopLevelUser($user);

        if ($isTopLevel) {
            // Top Level: Global Pool Numbers
            $totalLeads = Customer::count();
            $totalAssigned = LeadAssignment::distinct('customer_id')->count('customer_id');
            $totalPending = max(0, $totalLeads - $totalAssigned);

            $assignmentsSummary = LeadAssignment::select('staff_id', 'created_at as batch_date', DB::raw('count(*) as total_leads'))
                ->with('staff')
                ->groupBy('staff_id', 'created_at')
                ->orderBy('created_at', 'desc')
                ->paginate(10, ['*'], 'log_page');
        } else {
            // Manager Level: Scoped to Manager's own quota / pool
            $totalPending = LeadAssignment::where('staff_id', $user->id)->count();
            $totalAssigned = LeadAssignment::where('assigned_by', $user->id)
                ->where('staff_id', '!=', $user->id)
                ->count();
            $totalLeads = $totalPending + $totalAssigned;

            $assignmentsSummary = LeadAssignment::select('staff_id', 'created_at as batch_date', DB::raw('count(*) as total_leads'))
                ->where('assigned_by', $user->id)
                ->where('staff_id', '!=', $user->id)
                ->with('staff')
                ->groupBy('staff_id', 'created_at')
                ->orderBy('created_at', 'desc')
                ->paginate(10, ['*'], 'log_page');
        }

        $staffStats = [];
        foreach ($staffs as $s) {
            $assignedCount = LeadAssignment::where('staff_id', $s->id)->count();
            
            $workedCount = 0;
            if ($assignedCount > 0) {
                $workedCount = DB::table('calling_histories')
                    ->join('lead_assignments', 'lead_assignments.customer_id', '=', 'calling_histories.user_id')
                    ->where('lead_assignments.staff_id', $s->id)
                    ->whereColumn('calling_histories.created_at', '>=', 'lead_assignments.updated_at')
                    ->distinct('calling_histories.user_id')
                    ->count('calling_histories.user_id');
            }
            
            $pendingCount = max(0, $assignedCount - $workedCount);
            
            $staffStats[$s->id] = [
                'staff' => $s,
                'assigned' => $assignedCount,
                'worked' => $workedCount,
                'pending' => $pendingCount
            ];
        }

        return view('admin.students_crm.lead_assign.index', compact(
            'categories', 'statuses', 'staffs', 'assignmentsSummary', 
            'totalLeads', 'totalAssigned', 'totalPending', 'staffStats', 'isTopLevel'
        ) + ['leadPools' => LeadAccess::poolsFor($user), 'existingPoolId' => LeadAccess::existingId()]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'staff_id' => 'required|exists:admin,id',
            'start_number' => 'required|integer|min:1',
            'end_number' => 'required|integer|gte:start_number'
        ]);

        $user = auth()->user();
        $isTopLevel = $this->isTopLevelUser($user);

        if (Admin::find($request->staff_id)?->isAdminRole()) {
            return redirect()->back()->with('error', 'Leads cannot be assigned to an admin. Choose a team lead or telecaller.');
        }

        // Verify target staff is allowed for this user based on role assign rules
        $allowedStaffs = $this->getAssignableStaffs($user);
        if (!$allowedStaffs->contains('id', $request->staff_id)) {
            return redirect()->back()->with('error', 'You do not have permission to assign leads to the selected staff member based on Role Assignment Rules.');
        }

        // 28 Nov 2026 (Lead Hub): leads of a pool go only to staff who have that pool (Lead Hub > Lead access)
        if (LeadAccess::ready()) {
            $poolId = (int) ($request->lead_pool_id ?: LeadAccess::existingId());
            $targetPools = LeadAccess::allowedPoolIds(\App\Models\Admin::find($request->staff_id));
            if ($targetPools !== null && !in_array($poolId, $targetPools, true)) {
                return redirect()->back()->with('error', (\App\Models\Admin::find($request->staff_id)->name ?? 'This staff member') . ' has no access to "'
                    . LeadAccess::poolName($poolId) . '" leads. Give access in Lead Hub > Lead access first.');
            }
        }

        return DB::transaction(function() use ($request, $user, $isTopLevel) {
            $query = Customer::query();
            $this->applyPool($query, $request, $user);

            if ($request->filled('category_id')) {
                $query->where('category_id', $request->category_id);
            }

            if ($request->filled('call_status_id')) {
                if ($request->call_status_id === 'all') {
                    $customerIdsWithStatus = DB::table('calling_histories')
                        ->whereNotNull('reason')
                        ->where('reason', '<>', '')
                        ->pluck('user_id');
                } else {
                    $customerIdsWithStatus = DB::table('calling_histories')
                        ->where('reason', $request->call_status_id)
                        ->pluck('user_id');
                }
                $query->whereIn('id', $customerIdsWithStatus);
            }

            if ($isTopLevel) {
                // Top Level: pull from truly unassigned fresh leads if no call status specified
                if (!$request->filled('call_status_id')) {
                    $query->whereNotExists(function($q) {
                        $q->select(DB::raw(1))
                          ->from('lead_assignments')
                          ->whereColumn('lead_assignments.customer_id', 'users.id');
                    })->whereNotExists(function($q) {
                        $q->select(DB::raw(1))
                          ->from('calling_histories')
                          ->whereColumn('calling_histories.user_id', 'users.id');
                    });
                }
            } else {
                // Manager: pull strictly from leads currently assigned to this manager
                $myAvailableCustomerIds = LeadAssignment::where('staff_id', $user->id)->pluck('customer_id')->toArray();
                $query->whereIn('id', $myAvailableCustomerIds);
            }

            $skip = $request->start_number - 1;
            $take = $request->end_number - $request->start_number + 1;

            $customers = $query->orderBy('id', 'asc')->skip($skip)->take($take)->lockForUpdate()->pluck('id');

            if ($customers->isEmpty()) {
                return redirect()->back()->with('error', 'No leads found for the given criteria in your available pool.');
            }

            $assignedCount = 0;
            $skipped = 0;
            $now = now();

            foreach ($customers as $customerId) {
                // the lead's current (newest) assignment: one per lead (unique customer_id)
                $existingAssignment = LeadAssignment::where('customer_id', $customerId)->orderBy('id', 'desc')->first();
                $hasPastCallingHistory = \App\Models\CallingHistory::where('user_id', $customerId)->exists();

                if ($existingAssignment) {
                    if ($existingAssignment->staff_id == $request->staff_id) {
                        $skipped++;
                    } else {
                        // Reassign / Delegate lead
                        $oldStaffId = $existingAssignment->staff_id;
                        $isReassigned = $hasPastCallingHistory || ($oldStaffId != $user->id) || ($existingAssignment->is_reassigned == 1);

                        $existingAssignment->staff_id = $request->staff_id;
                        $existingAssignment->assigned_by = $user->id;
                        $existingAssignment->is_reassigned = $isReassigned ? 1 : 0;
                        $existingAssignment->created_at = $now;
                        $existingAssignment->updated_at = $now;
                        $existingAssignment->save();

                        if ($isReassigned) {
                            \App\Models\LeadActivityLog::create([
                                'customer_id' => $customerId,
                                'admin_id' => $user->id,
                                'action_type' => 'reassigned',
                                'description' => 'Lead reassigned to staff ID ' . $request->staff_id . ' from staff ID ' . $oldStaffId,
                                'properties' => ['old_staff_id' => $oldStaffId, 'new_staff_id' => $request->staff_id]
                            ]);
                        } else {
                            \App\Models\LeadActivityLog::create([
                                'customer_id' => $customerId,
                                'admin_id' => $user->id,
                                'action_type' => 'assigned',
                                'description' => 'Lead assigned to staff ID ' . $request->staff_id,
                                'properties' => ['new_staff_id' => $request->staff_id]
                            ]);
                        }
                        $assignedCount++;
                    }
                } else {
                    // Create new assignment - guaranteed unique per customer
                    $isReassigned = $hasPastCallingHistory ? 1 : 0;
                    LeadAssignment::create([
                        'customer_id' => $customerId,
                        'staff_id' => $request->staff_id,
                        'assigned_by' => $user->id,
                        'is_reassigned' => $isReassigned,
                        'created_at' => $now,
                        'updated_at' => $now,
                    ]);

                    \App\Models\LeadActivityLog::create([
                        'customer_id' => $customerId,
                        'admin_id' => $user->id,
                        'action_type' => $isReassigned ? 'reassigned' : 'assigned',
                        'description' => 'Lead assigned to staff ID ' . $request->staff_id . ($isReassigned ? ' (Reassigned / Previously Contacted)' : ' (Fresh Lead)'),
                        'properties' => ['new_staff_id' => $request->staff_id]
                    ]);
                    $assignedCount++;
                }
            }

            if ($customers->isNotEmpty()) {
                \App\Models\Admin::whereIn('unlocked_lead_id', $customers->toArray())->update(['unlocked_lead_id' => null]);
            }

            $msg = "Successfully assigned {$assignedCount} leads to the selected staff member.";
            if ($skipped > 0) {
                $msg .= " ({$skipped} skipped because they were already assigned to this staff.)";
            }

            return redirect()->back()->with('success', $msg);
        });
    }

    public function show(Request $request, $staff_id)
    {
        $staff = Admin::findOrFail($staff_id);
        
        $query = LeadAssignment::with('customer')->where('staff_id', $staff_id);

        if ($request->has('batch')) {
            $query->where('created_at', $request->query('batch'));
        }

        $assignments = $query->latest()->paginate(20);

        return view('admin.students_crm.lead_assign.show', compact('staff', 'assignments'));
    }

    public function getFilteredCounts(Request $request)
    {
        $user = auth()->user();
        $isTopLevel = $this->isTopLevelUser($user);
        
        $query = Customer::query();
        $this->applyPool($query, $request, $user);

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->filled('call_status_id')) {
            if ($request->call_status_id === 'all') {
                $query->whereExists(function($q) {
                    $q->select(DB::raw(1))
                      ->from('calling_histories')
                      ->whereColumn('calling_histories.user_id', 'users.id')
                      ->whereNotNull('reason')
                      ->where('reason', '<>', '');
                });
            } else {
                $query->whereExists(function($q) use ($request) {
                    $q->select(DB::raw(1))
                      ->from('calling_histories')
                      ->whereColumn('calling_histories.user_id', 'users.id')
                      ->where('reason', $request->call_status_id);
                });
            }
        }

        if ($isTopLevel) {
            $totalLeads = (clone $query)->count();

            $totalAssigned = (clone $query)->whereExists(function($q) {
                $q->select(DB::raw(1))
                  ->from('lead_assignments')
                  ->whereColumn('lead_assignments.customer_id', 'users.id');
            })->count();

            if ($request->filled('call_status_id')) {
                $totalPending = $totalLeads;
            } else {
                $totalFresh = (clone $query)->whereNotExists(function($q) {
                    $q->select(DB::raw(1))
                      ->from('lead_assignments')
                      ->whereColumn('lead_assignments.customer_id', 'users.id');
                })->whereNotExists(function($q) {
                    $q->select(DB::raw(1))
                      ->from('calling_histories')
                      ->whereColumn('calling_histories.user_id', 'users.id');
                })->count();
                $totalPending = $totalFresh;
            }
        } else {
            // Manager: count within manager's assigned leads
            $totalPending = (clone $query)->whereExists(function($q) use ($user) {
                $q->select(DB::raw(1))
                  ->from('lead_assignments')
                  ->whereColumn('lead_assignments.customer_id', 'users.id')
                  ->where('lead_assignments.staff_id', $user->id);
            })->count();

            $totalAssigned = (clone $query)->whereExists(function($q) use ($user) {
                $q->select(DB::raw(1))
                  ->from('lead_assignments')
                  ->whereColumn('lead_assignments.customer_id', 'users.id')
                  ->where('lead_assignments.assigned_by', $user->id)
                  ->where('lead_assignments.staff_id', '!=', $user->id);
            })->count();

            $totalLeads = $totalPending + $totalAssigned;
        }

        return response()->json([
            'total' => $totalLeads,
            'assigned' => $totalAssigned,
            'pending' => $totalPending
        ]);
    }

    public function getBatchDetails(Request $request)
    {
        $request->validate([
            'staff_id' => 'required',
            'batch_date' => 'required',
            'page' => 'nullable|integer|min:1'
        ]);

        $perPage = 20;

        $paginatedAssignments = LeadAssignment::with(['customer.category'])
            ->where('staff_id', $request->staff_id)
            ->where('created_at', $request->batch_date)
            ->paginate($perPage);

        $leads = collect($paginatedAssignments->items())->map(function($a) {
            return [
                'id' => $a->customer->id ?? '',
                'name' => $a->customer->name ?? 'Unknown',
                'phone' => $a->customer->phone ?? 'N/A',
                'city' => $a->customer->city ?? 'N/A',
                'category' => $a->customer->category->name ?? 'N/A'
            ];
        });

        return response()->json([
            'status' => 1,
            'leads' => $leads,
            'pagination' => [
                'current_page' => $paginatedAssignments->currentPage(),
                'last_page' => $paginatedAssignments->lastPage(),
                'total' => $paginatedAssignments->total(),
                'per_page' => $paginatedAssignments->perPage(),
                'has_more' => $paginatedAssignments->hasMorePages()
            ]
        ]);
    }

    public function revokeBatch(Request $request)
    {
        $request->validate([
            'staff_id' => 'required',
            'batch_date' => 'required'
        ]);

        $assignments = LeadAssignment::where('staff_id', $request->staff_id)
            ->where('created_at', $request->batch_date);

        $count = $assignments->count();
        
        if ($count > 0) {
            $assignments->delete();
            return response()->json(['status' => 1, 'message' => "Successfully revoked $count lead assignments."]);
        }

        return response()->json(['status' => 0, 'message' => "No matching assignments found to revoke."]);
    }
}
