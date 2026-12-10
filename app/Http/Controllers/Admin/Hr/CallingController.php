<?php

namespace App\Http\Controllers\Admin\Hr;

use App\Http\Controllers\Controller;
use App\Models\CallingHistory;
use App\Models\CallingStatus;
use App\Models\CallingAction;
use App\Models\Customer;
use App\Models\Course;
use App\Models\Organisation;
use App\Models\CallingManualUser;
use App\Models\CallingHistoryLog;
use Illuminate\Http\Request;
use Yajra\DataTables\DataTables;
use Illuminate\Support\Facades\Validator;
use Carbon\Carbon;
use App\Models\CustomerCategory;
use App\Models\WhatsappTemplate;
use Maatwebsite\Excel\Facades\Excel;
use App\Imports\CallingHistoryImport;
use App\Exports\CallingHistorySampleExport;

class CallingController extends Controller
{
    public function reassign(Request $request)
    {
        $request->validate([
            'customer_id' => 'required',
            'staff_id' => 'required'
        ]);
        if ($this->isAdminStaff($request->staff_id)) {
            return response()->json(['status' => 0, 'message' => self::NO_ADMIN_LEADS]);
        }
        // 28 Nov 2026 (Lead Hub): only to staff who have this student's lead pool
        if (\App\Support\Leads\LeadAccess::notAllowedFor((int) $request->staff_id, [(int) $request->customer_id])) {
            return response()->json(['status' => 0, 'message' => \App\Support\Leads\LeadAccess::refusal((int) $request->staff_id, [(int) $request->customer_id])]);
        }

        $this->reassignLead($request->customer_id, $request->staff_id, auth()->user());

        return response()->json(['status' => 1, 'message' => 'Lead reassigned successfully!']);
    }

    private const NO_ADMIN_LEADS = 'Leads cannot be assigned to an admin. Choose a team lead or telecaller.';

    /** list order on the calling dashboard: today's follow-ups always on top, then overdue, reassigned, new, later follow-ups */
    private const FOLLOW_PRIORITY = ['due_today' => 1, 'overdue' => 2, 'reassigned' => 3, 'new' => 4, 'upcoming' => 5];

    /** admins only monitor calling: no lead is ever assigned to someone with the admin role */
    private function isAdminStaff($staffId): bool
    {
        $staff = \App\Models\Admin::find($staffId);
        return $staff && $staff->isAdminRole();
    }

    /** Calling dashboard, Team Assigned Leads tab: an admin moves the ticked leads to one staff member. */
    public function bulkReassign(Request $request)
    {
        $user = auth()->user();
        if (!$this->isTopLevelUser($user)) {
            return response()->json(['status' => 0, 'message' => 'Only an admin can reassign leads in bulk.'], 403);
        }
        $request->validate([
            'staff_id' => 'required|integer',
            'customer_ids' => 'required|array|min:1|max:2000',
            'customer_ids.*' => 'integer',
        ]);
        $staff = \App\Models\Admin::where('id', $request->staff_id)->where('status', 1)
            ->when($user->organization_id, fn ($q) => $q->where('organization_id', $user->organization_id))->first();
        if (!$staff) {
            return response()->json(['status' => 0, 'message' => 'Choose an active staff member.']);
        }
        if ($staff->isAdminRole()) {
            return response()->json(['status' => 0, 'message' => self::NO_ADMIN_LEADS]);
        }
        // 28 Nov 2026 (Lead Hub): only to staff who have these students' lead pools
        if ($bad = \App\Support\Leads\LeadAccess::notAllowedFor((int) $staff->id, array_map('intval', $request->customer_ids))) {
            return response()->json(['status' => 0, 'message' => count($bad) . ' of the ticked leads: ' . \App\Support\Leads\LeadAccess::refusal((int) $staff->id, $bad)]);
        }

        $moved = 0;
        $same = 0;
        \Illuminate\Support\Facades\DB::transaction(function () use ($request, $staff, $user, &$moved, &$same) {
            foreach (array_unique(array_map('intval', $request->customer_ids)) as $customerId) {
                $current = \App\Models\LeadAssignment::where('customer_id', $customerId)->orderBy('id', 'desc')->first();
                if ($current && $current->staff_id == $staff->id) {
                    // already theirs (e.g. picked from Completed Calls): send it back to their calling queue
                    $current->forceFill(['assigned_by' => $user->id, 'is_reassigned' => 1, 'created_at' => now(), 'updated_at' => now()])->save();
                    \App\Models\LeadActivityLog::create([
                        'customer_id' => $customerId,
                        'admin_id' => $user->id,
                        'action_type' => 'requeued',
                        'description' => 'Sent back to the calling queue of staff ID ' . $staff->id,
                        'properties' => ['staff_id' => $staff->id],
                    ]);
                    $same++;
                    continue;
                }
                $this->reassignLead($customerId, $staff->id, $user);
                $moved++;
            }
        });

        $parts = [];
        if ($moved) $parts[] = $moved . ' ' . ($moved === 1 ? 'lead' : 'leads') . ' reassigned to ' . $staff->name;
        if ($same) $parts[] = $same . ' already with ' . $staff->name . ' sent back to their calling queue';
        return response()->json(['status' => 1, 'message' => ucfirst(implode('; ', $parts)) . '.']);
    }

    /** move a lead to a staff member (latest assignment updated, older duplicates removed, activity logged).
     *  4 Dec 2026: the steps live in App\Support\Calling\LeadAssign::move, shared with the Lead Hub assign button. */
    private function reassignLead($customerId, $staffId, $user): void
    {
        \App\Support\Calling\LeadAssign::move((int) $customerId, (int) $staffId, $user);
    }

    public function bulkAssign(Request $request)
    {
        $request->validate([
            'staff_id' => 'required',
            'queue_customer_ids' => 'required',
        ]);
        if ($this->isAdminStaff($request->staff_id)) {
            return redirect()->back()->with('error', self::NO_ADMIN_LEADS);
        }

        $customerIds = json_decode($request->queue_customer_ids, true);
        if (!is_array($customerIds) || empty($customerIds)) {
            return redirect()->back()->with('error', 'No leads found in the queue.');
        }

        if ($request->select_all != 1) {
            $request->validate([
                'start_number' => 'required|integer|min:1',
                'end_number' => 'required|integer|gte:start_number'
            ]);

            $skip = $request->start_number - 1;
            $take = $request->end_number - $request->start_number + 1;
            $customerIds = array_slice($customerIds, $skip, $take);
        }

        if (empty($customerIds)) {
            return redirect()->back()->with('error', 'No leads selected for assignment.');
        }
        // 28 Nov 2026 (Lead Hub): only to staff who have these students' lead pools
        if ($bad = \App\Support\Leads\LeadAccess::notAllowedFor((int) $request->staff_id, array_map('intval', $customerIds))) {
            return redirect()->back()->with('error', count($bad) . ' of these leads: ' . \App\Support\Leads\LeadAccess::refusal((int) $request->staff_id, $bad));
        }

        $user = auth()->user();
        $now = now();
        $assignedCount = 0;
        $skippedCount = 0;

        foreach ($customerIds as $customerId) {
            // the lead's current (newest) assignment: one per lead (unique customer_id)
            $existingAssignment = \App\Models\LeadAssignment::where('customer_id', $customerId)->orderBy('id', 'desc')->first();
            $hasPastCallingHistory = \App\Models\CallingHistory::where('user_id', $customerId)->exists();

            if ($existingAssignment) {
                if ($existingAssignment->staff_id == $request->staff_id) {
                    $skippedCount++;
                } else {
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
                $isReassigned = $hasPastCallingHistory ? 1 : 0;
                \App\Models\LeadAssignment::create([
                    'customer_id' => $customerId,
                    'staff_id' => $request->staff_id,
                    'assigned_by' => $user->id,
                    'is_reassigned' => $isReassigned,
                    'created_at' => $now,
                    'updated_at' => $now
                ]);

                \App\Models\LeadActivityLog::create([
                    'customer_id' => $customerId,
                    'admin_id' => $user->id,
                    'action_type' => $isReassigned ? 'reassigned' : 'assigned',
                    'description' => 'Lead assigned to staff ID ' . $request->staff_id . ($isReassigned ? ' (Reassigned / Previously Contacted)' : ''),
                    'properties' => ['new_staff_id' => $request->staff_id]
                ]);
                $assignedCount++;
            }
        }

        if (!empty($customerIds)) {
            \App\Models\Admin::whereIn('unlocked_lead_id', $customerIds)->update(['unlocked_lead_id' => null]);
        }

        $msg = "Successfully assigned $assignedCount leads.";
        if ($skippedCount > 0) {
            $msg .= " ($skippedCount skipped because they were already assigned to this staff.)";
        }

        return redirect()->back()->with('success', $msg);
    }

    public function unlockNumber(Request $request)
    {
        $customerId = $request->customer_id;
        $user = auth()->user();
        // 29 Nov 2026: CRM > Calling App > "Hide numbers from callers": callers ring from the app instead of seeing the number
        if (\App\Support\CallingApp\CallingApp::laptopHidesNumbers($user)) { // 2 Dec 2026: also anyone with a linked phone
            return response()->json(['status' => 0, 'message' => 'Numbers are hidden. Use "Ring on my phone": your phone dials the student.']);
        }
        
        if ($user->unlocked_lead_id && $user->unlocked_lead_id != $customerId) {
            // Check if the previously unlocked lead is still assigned to this user and uncontacted
            $prevAssignment = \App\Models\LeadAssignment::where('customer_id', $user->unlocked_lead_id)
                ->where('staff_id', $user->id)
                ->orderBy('id', 'desc')
                ->first();

            $hasCallingHistorySinceAssignment = false;
            if ($prevAssignment) {
                $hasCallingHistorySinceAssignment = \App\Models\CallingHistory::where('user_id', $user->unlocked_lead_id)
                    ->where('created_at', '>=', $prevAssignment->updated_at)
                    ->exists();
            }

            // If the previously unlocked lead is no longer assigned to this user or has already been updated, auto-clear it
            if (!$prevAssignment || $hasCallingHistorySinceAssignment) {
                $user->unlocked_lead_id = null;
                $user->save();
            } else {
                return response()->json([
                    'status' => 0,
                    'message' => 'You must update the status of the previously unlocked lead before viewing another number.'
                ]);
            }
        }
        
        $customer = \App\Models\Customer::find($customerId);
        
        $user->unlocked_lead_id = $customerId;
        $user->save();
        
        return response()->json([
            'status' => 1,
            'phone' => $customer ? $customer->phone : ''
        ]);
    }

    private function isTopLevelUser($user)
    {
        if (!$user) return false;
        return in_array(strtolower($user->role ?? ''), ['superadmin', 'admin']) 
            || ($user->is_admin ?? false) 
            || (method_exists($user, 'isSuperAdmin') && $user->isSuperAdmin())
            || (method_exists($user, 'hasRole') && ($user->hasRole('superadmin') || $user->hasRole('admin')));
    }

    private function getSubordinateStaffIds($staffId, $organization_id = null)
    {
        $allSubIds = [];
        $directSubIds = \App\Models\Admin::where('manager_id', $staffId)
            ->when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })
            ->where('status', 1)
            ->pluck('id')
            ->toArray();

        foreach ($directSubIds as $subId) {
            $allSubIds[] = $subId;
            $allSubIds = array_merge($allSubIds, $this->getSubordinateStaffIds($subId, $organization_id));
        }

        return array_values(array_unique($allSubIds));
    }

    public function dashboard(Request $request)
    {
        $user = auth()->user();
        $organization_id = $user->organization_id;
        $staff_id = $user->id;
        $isTopLevel = $this->isTopLevelUser($user);

        if ($isTopLevel) {
            $staffs = \App\Models\Admin::where('status', 1)
                ->when($organization_id, function($q) use ($organization_id) {
                    $q->where('organization_id', $organization_id);
                })
                ->get();
        } else {
            $allowedRoleIds = \App\Models\RoleAssignRule::whereHas('role', function($q) use ($user) {
                $q->where('name', $user->role);
            })->pluck('can_assign_to_role_id');
            $allowedRoleNames = \Spatie\Permission\Models\Role::whereIn('id', $allowedRoleIds)->pluck('name')->toArray();

            $subordinateIds = $this->getSubordinateStaffIds($staff_id, $organization_id);

            $staffs = \App\Models\Admin::where('status', 1)
                ->when($organization_id, function($q) use ($organization_id) {
                    $q->where('organization_id', $organization_id);
                })
                ->where(function($q) use ($allowedRoleNames, $subordinateIds, $user) {
                    $q->whereIn('id', $subordinateIds)
                      ->orWhere(function($subQ) use ($allowedRoleNames, $user) {
                          if (!empty($allowedRoleNames)) {
                              $subQ->whereIn('role', $allowedRoleNames)->where('manager_id', $user->id);
                          } else {
                              $subQ->where('manager_id', $user->id);
                          }
                      });
                })
                ->get();
        }

        $query_staff_id = $staff_id;
        $is_filtering_subordinate = false;
        $is_viewing_all = false;
        $target_staff_ids = [];

        // an admin has no leads of their own: their dashboard counts the whole team unless they pick one person
        $reqStaffId = $request->input('staff_id');
        if ($isTopLevel && (!$reqStaffId || $reqStaffId == $staff_id)) {
            $reqStaffId = 'all';
        }

        if ($reqStaffId) {
            if ($reqStaffId == 'all') {
                $is_viewing_all = true;
                $query_staff_ids = array_merge([$staff_id], $staffs->pluck('id')->toArray());
            } elseif ($reqStaffId == $staff_id || $staffs->contains('id', $reqStaffId)) {
                $query_staff_id = $reqStaffId;
                if ($reqStaffId != $staff_id) {
                    $is_filtering_subordinate = true;
                    $subOfTarget = $this->getSubordinateStaffIds($query_staff_id, $organization_id);
                    $target_staff_ids = array_merge([$query_staff_id], $subOfTarget);
                    $query_staff_ids = [$query_staff_id];
                }
            }
        }

        if (!isset($query_staff_ids)) {
            $query_staff_ids = [$query_staff_id];
        }
        if (empty($target_staff_ids)) {
            $target_staff_ids = $query_staff_ids;
        }

        $defaultEndDate = now()->format('Y-m-d');
        $sevenDaysAgo = now()->subDays(7);
        $defaultStartDate = $sevenDaysAgo->isSameMonth(now())
            ? $sevenDaysAgo->format('Y-m-d')
            : now()->startOfMonth()->format('Y-m-d');

        $startDate = $request->input('start_date', $defaultStartDate);
        $endDate = $request->input('end_date', $defaultEndDate);
        // the range may run up to three months (the date pickers enforce the same)
        try {
            $rangeEnd = \Carbon\Carbon::parse($startDate)->addMonthsNoOverflow(3)->subDay()->format('Y-m-d');
            if ($endDate > $rangeEnd) $endDate = $rangeEnd;
            if ($endDate < $startDate) $endDate = $startDate;
        } catch (\Throwable $e) {
            $startDate = $defaultStartDate;
            $endDate = $defaultEndDate;
        }

        $currentMonth = \Carbon\Carbon::parse($startDate)->format('F');
        $currentYear = \Carbon\Carbon::parse($startDate)->format('Y');

        // Filters
        $customerFilterQuery = \App\Models\Customer::select('id')
            ->when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            });
        $hasCustomerFilter = false;

        if ($request->filled('category')) {
            $customerFilterQuery->where('category_id', $request->category);
            $hasCustomerFilter = true;
        }
        if ($request->filled('country')) {
            $customerFilterQuery->where('country', $request->country);
            $hasCustomerFilter = true;
        }
        if ($request->filled('state')) {
            $customerFilterQuery->where('state', $request->state);
            $hasCustomerFilter = true;
        }
        if ($request->filled('city')) {
            $customerFilterQuery->where('city', $request->city);
            $hasCustomerFilter = true;
        }
        if ($request->filled('filter_name')) {
            $searchTerm = trim($request->filter_name);
            $customerFilterQuery->where(function($q) use ($searchTerm) {
                $q->where('name', 'LIKE', '%' . $searchTerm . '%')
                  ->orWhere('phone', 'LIKE', '%' . $searchTerm . '%')
                  ->orWhere('id', $searchTerm);
            });
            $hasCustomerFilter = true;
        }
        if ($request->filled('filter_phone')) {
            $customerFilterQuery->where('phone', 'LIKE', '%' . $request->filter_phone . '%');
            $hasCustomerFilter = true;
        }
        if ($request->filled('session_id')) {
            $customerFilterQuery->whereJsonContains('session_ids', (string)$request->session_id);
            $hasCustomerFilter = true;
        }
        // 2 Dec 2026: "Referred only": students saved as a reference by a student (lead_references)
        if ($request->boolean('referred') && \Illuminate\Support\Facades\Schema::hasTable('lead_references')) {
            $customerFilterQuery->whereIn('id', \Illuminate\Support\Facades\DB::table('lead_references')->whereNotNull('customer_id')->select('customer_id'));
            $hasCustomerFilter = true;
        }
        // "Important only": the leads marked important on the call form (App\Support\Calling\LeadFlags)
        if ($request->boolean('important')) {
            $customerFilterQuery->whereIn('id', \Illuminate\Support\Facades\DB::table('important_leads')->select('customer_id'));
            $hasCustomerFilter = true;
        }

        $filteredCustomerIds = [];
        if ($hasCustomerFilter) {
            $filteredCustomerIds = $customerFilterQuery->pluck('id')->toArray();
        }

        // 1. Leads assigned in date range
        $assignedTodayQuery = \App\Models\LeadAssignment::whereIn('staff_id', $query_staff_ids)
            ->whereDate('updated_at', '>=', $startDate)
            ->whereDate('updated_at', '<=', $endDate);
            
        if ($hasCustomerFilter) {
            $assignedTodayQuery->whereIn('customer_id', $filteredCustomerIds);
        }

        $assignedToday = $assignedTodayQuery->pluck('customer_id')->toArray();
        $leadsAssignedTodayCount = count($assignedToday);

        // 2. Leads pending in queue (assigned in date range but no calling history since assignment)
        $workedOnCustomerIds = \App\Models\CallingHistory::join('lead_assignments', function($join) {
                $join->on('calling_histories.user_id', '=', 'lead_assignments.customer_id')
                     ->whereColumn('calling_histories.created_at', '>=', 'lead_assignments.updated_at');
            })
            ->whereIn('lead_assignments.staff_id', $query_staff_ids)
            ->whereIn('calling_histories.user_id', $assignedToday)
            ->pluck('calling_histories.user_id')
            ->toArray();
        
        $pendingInQueueCount = $leadsAssignedTodayCount - count(array_unique($workedOnCustomerIds));

        // 3. Follow-ups due in date range & Overdue
        // Find customers whose LATEST calling history on their current assignment has date_required
        $latestHistoriesSub = \Illuminate\Support\Facades\DB::table('calling_histories')
            ->join('lead_assignments', function($join) {
                $join->on('calling_histories.user_id', '=', 'lead_assignments.customer_id')
                     ->whereColumn('calling_histories.created_at', '>=', 'lead_assignments.updated_at');
            })
            ->select(\Illuminate\Support\Facades\DB::raw('MAX(calling_histories.id) as id'))
            ->whereIn('lead_assignments.staff_id', $query_staff_ids);
            
        if ($hasCustomerFilter) {
            $latestHistoriesSub->whereIn('calling_histories.user_id', $filteredCustomerIds);
        }

        $latestHistoriesSub = $latestHistoriesSub->groupBy('calling_histories.user_id');

        $latestHistoriesIds = $latestHistoriesSub->pluck('id')->toArray();

        // (an admin only needs the counts: no queue rows, so no student records)
        $latestHistoriesQuery = \App\Models\CallingHistory::with($isTopLevel ? ['calling_status', 'staff'] : ['customer', 'calling_status', 'staff'])
            ->whereIn('id', $latestHistoriesIds);

        if ($request->filled('call_status_id')) {
            if ($request->call_status_id === 'all') {
                $latestHistoriesQuery->whereNotNull('reason');
            } elseif (in_array($request->call_status_id, ['new', 'unattempted', 'reassigned'])) {
                $latestHistoriesQuery->whereRaw('1 = 0');
            } else {
                $latestHistoriesQuery->where('reason', $request->call_status_id);
            }
        }

        $latestHistories = $latestHistoriesQuery->get();
        
        $followUpsDueToday = $latestHistories->filter(function($h) use ($startDate, $endDate) {
            return $h->date_required >= $startDate && $h->date_required <= $endDate;
        });
        $followUpsDueTodayCount = $followUpsDueToday->count();

        $overdueFollowUps = $latestHistories->filter(function($h) use ($startDate) {
            return !empty($h->date_required) && $h->date_required < $startDate;
        });

        // 4. Admissions in date range
        $admissionStatus = \App\Models\CallingStatus::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })
            ->where('name', 'like', '%Admission%')
            ->first();
            
        $admissionsThisMonthCount = 0;
        if ($admissionStatus) {
            $admissionsThisMonthCount = \App\Models\CallingHistory::join('lead_assignments', function($join) {
                    $join->on('calling_histories.user_id', '=', 'lead_assignments.customer_id')
                         ->whereColumn('calling_histories.created_at', '>=', 'lead_assignments.updated_at');
                })
                ->whereIn('lead_assignments.staff_id', $query_staff_ids)
                ->where('calling_histories.reason', $admissionStatus->id)
                ->whereDate('calling_histories.created_at', '>=', $startDate)
                ->whereDate('calling_histories.created_at', '<=', $endDate)
                ->count();
        }

        // Target for the start date's month
        $admissionsTarget = \App\Models\TargetLead::whereIn('staff_id', $query_staff_ids)
            ->where('year', $currentYear)
            ->where('month', $currentMonth)
            ->sum('month_target_admissions');
            
        $targetProgress = 0;
        if ($admissionsTarget > 0) {
            $targetProgress = round(($admissionsThisMonthCount / $admissionsTarget) * 100);
            if ($targetProgress > 100) $targetProgress = 100;
        }

        // --- TEAM METRICS ---
        if ($isTopLevel) {
            if ($is_filtering_subordinate) {
                $subordinates = \App\Models\Admin::where('manager_id', $query_staff_id)->where('status', 1)->get();
                if ($subordinates->isEmpty()) {
                    $subordinates = \App\Models\Admin::where('id', $query_staff_id)->where('status', 1)->get();
                }
            } else {
                $subordinates = $staffs->where('id', '!=', $staff_id)->values();
            }
        } else {
            $subordinates = \App\Models\Admin::where('manager_id', $query_staff_id)->where('status', 1)->get();
            if ($subordinates->isEmpty() && !$is_filtering_subordinate) {
                $mySubIds = $this->getSubordinateStaffIds($staff_id, $organization_id);
                $subordinates = \App\Models\Admin::whereIn('id', $mySubIds)->where('status', 1)->get();
            }
        }

        $hasSubordinates = $subordinates->count() > 0;
        
        $teamLeadsDelegated = 0;
        $teamAdmissionsCount = 0;
        $teamMetrics = [];
        
        if ($hasSubordinates) {
            $subordinateIds = $subordinates->pluck('id')->toArray();
            
            // Total leads assigned to these team members in this date range
            $teamLeadsDelegatedQuery = \App\Models\LeadAssignment::whereIn('staff_id', $subordinateIds)
                ->whereDate('updated_at', '>=', $startDate)
                ->whereDate('updated_at', '<=', $endDate);
                
            if ($hasCustomerFilter) {
                $teamLeadsDelegatedQuery->whereIn('customer_id', $filteredCustomerIds);
            }
            $teamLeadsDelegated = $teamLeadsDelegatedQuery->count();
                
            if ($admissionStatus) {
                $teamAdmQuery = \App\Models\CallingHistory::join('lead_assignments', function($join) {
                        $join->on('calling_histories.user_id', '=', 'lead_assignments.customer_id')
                             ->whereColumn('calling_histories.created_at', '>=', 'lead_assignments.updated_at');
                    })
                    ->whereIn('lead_assignments.staff_id', $subordinateIds)
                    ->where('calling_histories.reason', $admissionStatus->id)
                    ->whereDate('calling_histories.created_at', '>=', $startDate)
                    ->whereDate('calling_histories.created_at', '<=', $endDate);
                if ($hasCustomerFilter) {
                    $teamAdmQuery->whereIn('calling_histories.user_id', $filteredCustomerIds);
                }
                $teamAdmissionsCount = $teamAdmQuery->count();
            }
            
            // Roll up team admissions into target progress when viewing own/manager dashboard
            if (!$is_viewing_all && !$is_filtering_subordinate) {
                $admissionsThisMonthCount += $teamAdmissionsCount;
                if ($admissionsTarget > 0) {
                    $targetProgress = round(($admissionsThisMonthCount / $admissionsTarget) * 100);
                    if ($targetProgress > 100) $targetProgress = 100;
                }
            }
            
            // Build subordinate leaderboard (not needed by the phone app's lists)
            foreach ($request->attributes->get('ez_lists') ? [] : $subordinates as $sub) {
                $subAssignedQuery = \App\Models\LeadAssignment::where('staff_id', $sub->id)
                    ->whereDate('updated_at', '>=', $startDate)
                    ->whereDate('updated_at', '<=', $endDate);

                if ($hasCustomerFilter) {
                    $subAssignedQuery->whereIn('customer_id', $filteredCustomerIds);
                }
                $subAssignedCustomers = $subAssignedQuery->pluck('customer_id')->toArray();
                
                $subLeadsCount = count($subAssignedCustomers);

                // How many of these has been worked on since assignment?
                $subWorkedOnCustomers = \App\Models\CallingHistory::join('lead_assignments', function($join) {
                        $join->on('calling_histories.user_id', '=', 'lead_assignments.customer_id')
                             ->whereColumn('calling_histories.created_at', '>=', 'lead_assignments.updated_at');
                    })
                    ->where('lead_assignments.staff_id', $sub->id)
                    ->whereIn('calling_histories.user_id', $subAssignedCustomers)
                    ->pluck('calling_histories.user_id')->toArray();
                $subWorkedOnCount = count(array_unique($subWorkedOnCustomers));
                
                // Pending means Assigned - Worked On
                $subPendingCount = max(0, $subLeadsCount - $subWorkedOnCount);

                // Follow ups due in this date range for this sub since assignment
                $subLatestSub = \Illuminate\Support\Facades\DB::table('calling_histories')
                    ->join('lead_assignments', function($join) {
                        $join->on('calling_histories.user_id', '=', 'lead_assignments.customer_id')
                             ->whereColumn('calling_histories.created_at', '>=', 'lead_assignments.updated_at');
                    })
                    ->select(\Illuminate\Support\Facades\DB::raw('MAX(calling_histories.id) as id'))
                    ->where('lead_assignments.staff_id', $sub->id)
                    ->groupBy('calling_histories.user_id');
                
                $subLatestIds = $subLatestSub->pluck('id')->toArray();
                
                $subFollowUpsDue = \App\Models\CallingHistory::whereIn('id', $subLatestIds)
                    ->where('date_required', '>=', $startDate)
                    ->where('date_required', '<=', $endDate)
                    ->count();
                    
                $subAdmissions = 0;
                if ($admissionStatus) {
                    $subAdmissions = \App\Models\CallingHistory::whereIn('id', $subLatestIds)
                        ->where('reason', $admissionStatus->id)
                        ->whereDate('created_at', '>=', $startDate)
                        ->whereDate('created_at', '<=', $endDate)
                        ->count();
                }
                
                $teamMetrics[] = [
                    'name' => $sub->name,
                    'role' => $sub->role,
                    'leads_assigned' => $subLeadsCount,
                    'leads_worked' => $subWorkedOnCount,
                    'leads_pending' => $subPendingCount,
                    'followups_due' => $subFollowUpsDue,
                    'admissions' => $subAdmissions
                ];
            }
        }
        // --- END TEAM METRICS ---

        // a follow-up date against the range, as the queue counts them: before it overdue, in it due, after it upcoming
        $followType = function ($date) use ($startDate, $endDate) {
            if (empty($date)) return null;
            $d = substr((string) $date, 0, 10);
            return $d < $startDate ? 'overdue' : ($d <= $endDate ? 'due_today' : 'upcoming');
        };

        // admins have no calling queue (their boxes above count the whole team): build no queue rows for them
        if ($isTopLevel) {
            $overdueFollowUps = collect();
            $followUpsDueToday = collect();
        }

        // Build the Queue List
        $queue = collect();
        
        foreach ($overdueFollowUps as $history) {
            if($history->customer) {
                $calledToday = $history->created_at ? \Carbon\Carbon::parse($history->created_at)->isToday() : false;
                $queue->push([
                    'type' => 'overdue',
                    'customer' => $history->customer,
                    'history' => $history,
                    'sort_date' => $history->date_required,
                    'called_today' => $calledToday,
                    'last_called_at' => $history->created_at ? $history->created_at->toDateTimeString() : null,
                ]);
            }
        }
        
        foreach ($followUpsDueToday as $history) {
            if($history->customer) {
                $calledToday = $history->created_at ? \Carbon\Carbon::parse($history->created_at)->isToday() : false;
                $queue->push([
                    'type' => 'due_today',
                    'customer' => $history->customer,
                    'history' => $history,
                    'sort_date' => $history->date_required,
                    'called_today' => $calledToday,
                    'last_called_at' => $history->created_at ? $history->created_at->toDateTimeString() : null,
                ]);
            }
        }
        
        $unattemptedIds = $isTopLevel ? [] : array_diff($assignedToday, $workedOnCustomerIds);
        // 2 Dec 2026 (owner): the Calling App (and the "Referred only" filter) list EVERY assigned lead not called yet after the
        // follow-ups, whatever the assignment date (the date range otherwise hid leads assigned more than 7 days ago)
        if (!$isTopLevel && ($request->attributes->get('ez_all_pending') || $request->boolean('referred'))) {
            $pendingAll = \Illuminate\Support\Facades\DB::table('lead_assignments as la')->whereIn('la.staff_id', $query_staff_ids)
                ->whereNotExists(fn ($q) => $q->from('lead_assignments as l2')->whereColumn('l2.customer_id', 'la.customer_id')->whereColumn('l2.id', '>', 'la.id'))
                ->whereNotExists(fn ($q) => $q->from('calling_histories as h')->whereColumn('h.user_id', 'la.customer_id')->whereColumn('h.created_at', '>=', 'la.updated_at'))
                ->when($hasCustomerFilter, fn ($q) => $q->whereIn('la.customer_id', $filteredCustomerIds ?: [0]))
                ->pluck('la.customer_id')->all();
            $unattemptedIds = array_values(array_unique(array_merge($unattemptedIds, array_diff($pendingAll, $workedOnCustomerIds))));
        }
        if ($request->filled('call_status_id') && !in_array($request->call_status_id, ['new', 'unattempted', 'reassigned'])) {
            $unattemptedIds = [];
        }

        // Fetch assignments lookup for accurate assignment timestamps
        $allQueueCustomerIds = array_unique(array_merge(
            $overdueFollowUps->pluck('user_id')->toArray(),
            $followUpsDueToday->pluck('user_id')->toArray(),
            $unattemptedIds
        ));

        $assignmentsLookup = \App\Models\LeadAssignment::with('assigner')->whereIn('staff_id', $query_staff_ids)
            ->whereIn('customer_id', $allQueueCustomerIds)
            ->orderBy('id', 'desc')
            ->get()
            ->unique('customer_id')
            ->keyBy('customer_id');

        if (!empty($unattemptedIds)) {
            $unattemptedCustomers = \App\Models\Customer::whereIn('id', $unattemptedIds)->get()->keyBy('id');
            $unattemptedPastHistories = \App\Models\CallingHistory::with(['calling_status', 'staff'])
                ->whereIn('user_id', $unattemptedIds)
                ->orderBy('id', 'desc')
                ->get()
                ->groupBy('user_id');

            foreach ($unattemptedIds as $cid) {
                if (isset($unattemptedCustomers[$cid])) {
                    $asgn = $assignmentsLookup->get($cid);
                    $pastHistories = $unattemptedPastHistories->get($cid);
                    $hasPastHistory = ($pastHistories && $pastHistories->isNotEmpty());
                    $latestPastHistory = $hasPastHistory ? $pastHistories->first() : null;

                    $isReassigned = ($asgn ? (bool)$asgn->is_reassigned : false) || $hasPastHistory;

                    if ($request->filled('call_status_id')) {
                        if ($request->call_status_id === 'new' && $isReassigned) {
                            continue;
                        }
                        if ($request->call_status_id === 'reassigned' && !$isReassigned) {
                            continue;
                        }
                    }

                    // a reassigned lead keeps its follow-up: due in the range or overdue, it sits with the follow-ups
                    $follow = $latestPastHistory ? $followType($latestPastHistory->date_required) : null;
                    $keepsFollowUp = in_array($follow, ['due_today', 'overdue'], true);
                    $queue->push([
                        'type' => $keepsFollowUp ? $follow : ($isReassigned ? 'reassigned' : 'new'),
                        'was_reassigned' => $keepsFollowUp && $isReassigned,
                        'customer' => $unattemptedCustomers[$cid],
                        'history' => $latestPastHistory,
                        'has_past_history' => $hasPastHistory,
                        'sort_date' => $keepsFollowUp ? $latestPastHistory->date_required : ($asgn ? $asgn->updated_at : $startDate),
                        'assignment_id' => $asgn ? $asgn->id : $cid,
                        'called_today' => false,
                        'last_called_at' => null,
                    ]);
                }
            }
        }
        
        // Sort queue: Priority (Due Today -> Overdue -> Reassigned Leads -> New Leads); today's follow-ups always on top
        // Follow-up order requirement:
        // 1. Due Today (uncontacted today - pending initial call today)
        // 2. Due Today (contacted today & snoozed for today, e.g. "call back in 30 mins" - moved to bottom of its group, sorted ascending so newly called goes to the very bottom)
        // 3. Overdue (uncontacted today)
        // 4. Overdue (contacted today)
        // 5. Reassigned Leads (unattempted)
        // 6. New Leads (unattempted)
        $queue = $queue->sort(function($a, $b) {
            $typePriority = self::FOLLOW_PRIORITY;
            $pA = $typePriority[$a['type']] ?? 5;
            $pB = $typePriority[$b['type']] ?? 5;

            if ($pA !== $pB) {
                return $pA <=> $pB;
            }

            // For follow-ups (overdue and due_today):
            if (in_array($a['type'], ['overdue', 'due_today'])) {
                $calledTodayA = !empty($a['called_today']) ? 1 : 0;
                $calledTodayB = !empty($b['called_today']) ? 1 : 0;

                // Uncalled today (0) comes BEFORE called today (1)
                if ($calledTodayA !== $calledTodayB) {
                    return $calledTodayA <=> $calledTodayB;
                }

                // If both were called today (e.g. snoozed for half an hour):
                // Sort ascending by last_called_at so the one called earlier is dialed first,
                // and the one JUST updated/called is pushed to the bottom of the follow-ups list.
                if ($calledTodayA === 1) {
                    $timeA = $a['last_called_at'] ?? '';
                    $timeB = $b['last_called_at'] ?? '';
                    if ($timeA !== $timeB) {
                        return $timeA <=> $timeB; // Ascending: oldest call today first, newest call today at bottom
                    }
                } else {
                    // Both are pending / uncalled today:
                    // Sort by sort_date (earliest required date first) or assignment timestamp / id
                    $dateA = $a['sort_date'] ?? '';
                    $dateB = $b['sort_date'] ?? '';
                    if ($dateA !== $dateB) {
                        return $dateA <=> $dateB; // Earliest follow-up date first
                    }
                }
            } else {
                // For Reassigned and New leads: newest assignment first
                $dateA = $a['sort_date'] ?? '';
                $dateB = $b['sort_date'] ?? '';

                if ($dateA != $dateB) {
                    return $dateB <=> $dateA; // Newest first
                }
            }

            $idA = $a['assignment_id'] ?? $a['customer']->id;
            $idB = $b['assignment_id'] ?? $b['customer']->id;

            return $idB <=> $idA;
        })->values();

        $latestAssignmentsIds = \Illuminate\Support\Facades\DB::table('lead_assignments')
            ->select(\Illuminate\Support\Facades\DB::raw('MAX(id) as id'))
            ->groupBy('customer_id')
            ->pluck('id')->toArray();

        $delegatedQuery = \App\Models\LeadAssignment::with(['staff', 'assigner'])   // the student is loaded after the list is cut (below)
            ->whereIn('id', $latestAssignmentsIds)
            ->whereDate('updated_at', '>=', $startDate)
            ->whereDate('updated_at', '<=', $endDate)
            ->orderBy('updated_at', 'desc')
            ->orderBy('id', 'desc');

        if ($isTopLevel) {
            // admins have no calling queue of their own, so leads sitting with them show here too (to reassign)
            if ($is_filtering_subordinate) {
                $delegatedQuery->whereIn('staff_id', $target_staff_ids);
            }
        } else {
            $mySubIds = $this->getSubordinateStaffIds($staff_id, $organization_id);
            if ($is_filtering_subordinate) {
                $delegatedQuery->whereIn('staff_id', $target_staff_ids);
            } else {
                $delegatedQuery->where(function($q) use ($staff_id, $mySubIds) {
                    $q->where('assigned_by', $staff_id)
                      ->orWhereIn('staff_id', $mySubIds);
                })->where('staff_id', '!=', $staff_id);
            }
        }

        if ($hasCustomerFilter) {
            $delegatedQuery->whereIn('customer_id', $filteredCustomerIds);
        }

        $delegatedLeads = $delegatedQuery->orderBy('updated_at', 'desc')->get();

        // Filter out leads that have already been worked on since the latest assignment
        $delegatedLeadsCustomerIds = $delegatedLeads->pluck('customer_id')->toArray();
        $histories = \App\Models\CallingHistory::whereIn('user_id', $delegatedLeadsCustomerIds)
            ->with(['calling_status', 'staff'])
            ->get()
            ->groupBy('user_id');

        $delegatedLeads = $delegatedLeads->filter(function($assignment) use ($histories) {
            $customerHistories = $histories->get($assignment->customer_id);
            if (!$customerHistories) {
                return true;
            }
            foreach ($customerHistories as $h) {
                if ($h->created_at >= $assignment->updated_at) {
                    return false;
                }
            }
            return true;
        })->values();

        foreach ($delegatedLeads as $assignment) {
            $customerHistories = $histories->get($assignment->customer_id);
            $hasAnyHistory = ($customerHistories && $customerHistories->isNotEmpty());
            $isReassigned = (bool)$assignment->is_reassigned || $hasAnyHistory;

            if (!$hasAnyHistory) {
                $assignment->lead_type = $isReassigned ? 'reassigned' : 'new';
                $assignment->latest_history = null;
            } else {
                $latestHistory = $customerHistories->sortByDesc('id')->first();
                $assignment->latest_history = $latestHistory;
                // its follow-up: overdue, due (in the range), or upcoming (later: shown with its date, not as "Due Today")
                $assignment->lead_type = ($latestHistory ? $followType($latestHistory->date_required) : null) ?? 'reassigned';
            }
        }

        // today's follow-ups on top, then overdue, reassigned, new, later follow-ups; follow-ups by date, the rest newest first
        $delegatedLeads = $delegatedLeads->sort(function ($a, $b) {
            $p = (self::FOLLOW_PRIORITY[$a->lead_type] ?? 9) <=> (self::FOLLOW_PRIORITY[$b->lead_type] ?? 9);
            if ($p) return $p;
            if (in_array($a->lead_type, ['due_today', 'overdue', 'upcoming'], true)) {
                $d = substr((string) $a->latest_history->date_required, 0, 10) <=> substr((string) $b->latest_history->date_required, 0, 10);
                if ($d) return $d;
            }
            return [strtotime((string) $b->updated_at), $b->id] <=> [strtotime((string) $a->updated_at), $a->id];
        })->values();

        if ($request->filled('call_status_id')) {
            $statusFilter = $request->call_status_id;
            $delegatedLeads = $delegatedLeads->filter(function($assignment) use ($statusFilter) {
                if ($statusFilter === 'new') {
                    return $assignment->lead_type === 'new';
                } elseif ($statusFilter === 'reassigned') {
                    return $assignment->lead_type === 'reassigned';
                } elseif ($statusFilter === 'unattempted') {
                    return in_array($assignment->lead_type, ['new', 'reassigned']);
                } elseif ($statusFilter === 'all') {
                    $lh = $assignment->latest_history;
                    return !empty($lh && $lh->reason);
                } else {
                    $lh = $assignment->latest_history;
                    return $lh && $lh->reason == $statusFilter;
                }
            })->values();
        }

        // 5. Worked Leads History Queue
        $historyQuery = \App\Models\CallingHistory::with(['calling_status', 'staff'])   // the student is loaded after the list is cut (below)
            ->whereDate('created_at', '>=', $startDate)
            ->whereDate('created_at', '<=', $endDate);
            
        if ($hasCustomerFilter) {
            $historyQuery->whereIn('user_id', $filteredCustomerIds);
        }

        if ($request->filled('call_status_id')) {
            if ($request->call_status_id === 'all') {
                $historyQuery->whereNotNull('reason');
            } elseif (in_array($request->call_status_id, ['new', 'unattempted', 'reassigned'])) {
                $historyQuery->whereRaw('1 = 0');
            } else {
                $historyQuery->where('reason', $request->call_status_id);
            }
        }
        
        // Scope history by staff role & latest active assignments
        $latestAssignmentsLookup = \App\Models\LeadAssignment::with(['assigner', 'staff'])
            ->whereIn('id', $latestAssignmentsIds)
            ->get()
            ->keyBy('customer_id');

        if ($isTopLevel) {
            if ($is_filtering_subordinate) {
                $historyQuery->whereIn('updated_by', $target_staff_ids);
            }
        } else {
            $mySubIds = $this->getSubordinateStaffIds($staff_id, $organization_id);
            if ($is_filtering_subordinate) {
                $historyQuery->whereIn('updated_by', $target_staff_ids);
            } else {
                $allowedCallerIds = array_merge([$staff_id], $mySubIds);
                $historyQuery->where(function($q) use ($staff_id, $allowedCallerIds, $latestAssignmentsLookup) {
                    $q->whereIn('updated_by', $allowedCallerIds);
                    
                    $delegatedCustomerIds = $latestAssignmentsLookup->filter(function($asgn) use ($staff_id) {
                        return $asgn->assigned_by == $staff_id;
                    })->pluck('customer_id')->toArray();

                    if (!empty($delegatedCustomerIds)) {
                        $q->orWhereIn('user_id', $delegatedCustomerIds);
                    }
                });
            }
        }
        
        $workedHistory = $historyQuery->orderBy('created_at', 'desc')->orderBy('id', 'desc')->get();

        // Strictly verify that for every history record:
        // 1. The call was logged after or on the latest assignment
        // 2. Reassigned leads move out until worked on by the newly assigned staff
        // 3. Multiple calls to the same lead show only the single latest attempt
        $workedHistory = $workedHistory->filter(function($history) use ($latestAssignmentsLookup, $staff_id, $is_filtering_subordinate, $target_staff_ids, $isTopLevel) {
            $latestAssignment = $latestAssignmentsLookup->get($history->user_id);
            if (!$latestAssignment) {
                return false;
            }

            // The call must have been made on or after the latest assignment timestamp
            if ($history->created_at < $latestAssignment->updated_at) {
                return false;
            }

            if ($isTopLevel) {
                if ($is_filtering_subordinate) {
                    return in_array($latestAssignment->staff_id, $target_staff_ids) || in_array($history->updated_by, $target_staff_ids);
                }
                return true;
            }

            if ($is_filtering_subordinate) {
                return in_array($latestAssignment->staff_id, $target_staff_ids) || in_array($history->updated_by, $target_staff_ids);
            }

            // Logged in user: either assigned to me, assigned by me, or called by my subordinate
            return ($latestAssignment->staff_id == $staff_id) || ($latestAssignment->assigned_by == $staff_id) || in_array($latestAssignment->staff_id, $target_staff_ids) || in_array($history->updated_by, $target_staff_ids);
        })->unique('user_id')->values();

        $historyAssignmentsLookup = $latestAssignmentsLookup;

        // long date ranges hold thousands of rows: the tabs count them all, the page shows the first 500 of each list and
        // "See more" (?part=queue|team|done&offset=N, answered below) adds the next 500, so the page stays within memory
        $listTotals = ['queue' => $queue->count(), 'team' => $delegatedLeads->count(), 'done' => $workedHistory->count()];
        // 30 Nov 2026: the Calling App's phone screens (App\Support\CallingApp\MobileData::crmLists) take these same three
        // lists, so the phone and the laptop always show the same leads, order and counts
        if ($request->attributes->get('ez_lists')) {
            return ['queue' => $queue, 'team' => $delegatedLeads, 'done' => $workedHistory, 'totals' => $listTotals,
                'assignments' => $assignmentsLookup, 'start' => $startDate, 'end' => $endDate, 'isTop' => $isTopLevel,
                'followUpsDue' => $followUpsDueTodayCount, 'pending' => $pendingInQueueCount];
        }
        $listLimit = 500;
        $fullLists = $request->filled('part') ? ['queue' => $queue, 'team' => $delegatedLeads, 'done' => $workedHistory] : null;
        $queue = $queue->take($listLimit)->values();
        $delegatedLeads = $delegatedLeads->take($listLimit)->values()->load('customer');
        $workedHistory = $workedHistory->take($listLimit)->values()->load('customer');

        $statuses = \App\Models\CallingStatus::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })->where('status', 1)->get();
        $actions = \App\Models\CallingAction::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })->where('status', 1)->get();
        $categories = \App\Models\CustomerCategory::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })->where('parent_id', 0)->with('childrenRecursive')->get();
        $templates = \App\Models\WhatsappTemplate::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })->get();
        // only the columns the call form's options use (all columns of every course and university ran the page out of memory)
        $universities = \App\Models\Organisation::with('campuses:id,organisation_id,campus_type_new_id,sort_order,campus_name')
            ->where('status', 1)->get(['id', 'name', 'organisation_type_id', 'campus_type_new_id']);
        $courses = \App\Models\Course::where('status', 1)->get(['id', 'name']);

        $program_levels = \App\Models\ProgramLevel::where('status', 1)->get();
        $program_types = \App\Models\ProgramType::where('status', 1)->get();
        $sessions = \App\Models\CustomerSession::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })->where('status', 1)->get();
        $school_types = \App\Models\CampusTypeNew::where('status', 1)->get();
        $course_program_types = \Illuminate\Support\Facades\DB::table('course_program_type')->get();
        $lead_qualities = \App\Models\LeadQuality::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })->where('status', 1)->get();

        $user = auth()->user();
        if ($user && $user->unlocked_lead_id) {
            $prevAssignment = \App\Models\LeadAssignment::where('customer_id', $user->unlocked_lead_id)
                ->where('staff_id', $user->id)
                ->orderBy('id', 'desc')
                ->first();

            $hasCallingHistorySinceAssignment = false;
            if ($prevAssignment) {
                $hasCallingHistorySinceAssignment = \App\Models\CallingHistory::where('user_id', $user->unlocked_lead_id)
                    ->where('created_at', '>=', $prevAssignment->updated_at)
                    ->exists();
            }

            if (!$prevAssignment || $hasCallingHistorySinceAssignment) {
                $user->unlocked_lead_id = null;
                $user->save();
            }
        }

        $unlocked_lead_id = $user ? $user->unlocked_lead_id : null;
        if ($user && \App\Support\CallingApp\CallingApp::laptopHidesNumbers($user)) $unlocked_lead_id = null; // 2 Dec 2026: no full numbers on the laptop

        // "See more": the next batch of one list's rows
        if ($fullLists) {
            $part = $request->input('part');
            abort_unless(isset($fullLists[$part]), 404);
            $offset = max(0, (int) $request->input('offset'));
            $rows = $fullLists[$part]->slice($offset, $listLimit)->values();
            if ($part !== 'queue') {
                $rows->load('customer');
            }
            return response()->json([
                'html' => view('admin.students_crm.calling._rows_' . $part, compact('rows', 'offset', 'isTopLevel', 'assignmentsLookup', 'historyAssignmentsLookup', 'unlocked_lead_id'))->render(),
                'shown' => $offset + $rows->count(),
                'total' => $listTotals[$part],
            ]);
        }

        // who leads can be (re)assigned to: never an admin (admins only monitor and have no calling queue)
        $assignableStaffs = $staffs->reject(fn ($s) => $s->isAdminRole())->values();

        $dbCountries = \App\Models\Customer::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })
            ->whereNotNull('country')
            ->where('country', '!=', '')
            ->distinct()
            ->pluck('country')
            ->toArray();

        $dbStates = \App\Models\Customer::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })
            ->whereNotNull('state')
            ->where('state', '!=', '')
            ->distinct()
            ->pluck('state')
            ->toArray();

        $dbCities = \App\Models\Customer::when($organization_id, function($q) use ($organization_id) {
                $q->where('organization_id', $organization_id);
            })
            ->whereNotNull('city')
            ->where('city', '!=', '')
            ->distinct()
            ->pluck('city')
            ->toArray();

        return view('admin.students_crm.calling.dashboard', compact(
            'leadsAssignedTodayCount',
            'pendingInQueueCount',
            'followUpsDueTodayCount',
            'admissionsThisMonthCount',
            'admissionsTarget',
            'targetProgress',
            'queue',
            'startDate',
            'endDate',
            'hasSubordinates',
            'teamLeadsDelegated',
            'teamAdmissionsCount',
            'teamMetrics',
            'unlocked_lead_id',
            'assignmentsLookup',
            'delegatedLeads',
            'workedHistory',
            'historyAssignmentsLookup',
            'query_staff_id',
            'isTopLevel', 'listTotals', 'assignableStaffs',
            'statuses', 'actions', 'categories', 'templates', 'universities', 'courses', 'staffs', 'program_levels', 'program_types', 'sessions', 'school_types', 'course_program_types', 'lead_qualities',
            'dbCountries', 'dbStates', 'dbCities'
        ));
    }

    public function getLocations(\Illuminate\Http\Request $request)
    {
        $organization_id = auth()->user()->organization_id;
        $country = $request->country;
        $state = $request->state;

        $states = \App\Models\Customer::where('organization_id', $organization_id)
            ->when($country, function($q) use ($country) {
                $q->where('country', $country);
            })
            ->whereNotNull('state')
            ->where('state', '!=', '')
            ->distinct()
            ->pluck('state')
            ->toArray();

        $cities = \App\Models\Customer::where('organization_id', $organization_id)
            ->when($country, function($q) use ($country) {
                $q->where('country', $country);
            })
            ->when($state, function($q) use ($state) {
                $q->where('state', $state);
            })
            ->whereNotNull('city')
            ->where('city', '!=', '')
            ->distinct()
            ->pluck('city')
            ->toArray();

        return response()->json([
            'status' => 1,
            'states' => array_values(array_unique(array_filter($states))),
            'cities' => array_values(array_unique(array_filter($cities)))
        ]);
    }

    public function customerHistory($id)
    {
        abort_unless(\App\Support\Leads\LeadAccess::canSee(auth()->user(), (int) $id), 403); // 28 Nov 2026 (Lead Hub): own pools only
        $customer = \App\Models\Customer::with('leadQuality')->find($id);
        
        $histories = \App\Models\CallingHistory::with([
            'calling_status', 'calling_action', 'staff',
            'university', 'course', 'programLevel', 'schoolType', 'sessionModel',
            'currentUniversity', 'currentCourse', 'currentSessionModel', 'leadQuality'
        ])
            ->where('user_id', $id)
            ->where('user_type', 'customer')
            ->orderBy('created_at', 'desc')
            ->get();
            
        $latestHistory = $histories->first();
        $hasHistory = $histories->count() > 0;
        $isReassignedLead = \App\Models\LeadAssignment::where('customer_id', $id)->where('is_reassigned', 1)->exists() || $hasHistory;

        $latestAssignment = \App\Models\LeadAssignment::where('customer_id', $id)->orderBy('id', 'desc')->first();
        $hasCallSinceAssignment = $latestAssignment && $histories->where('created_at', '>=', $latestAssignment->updated_at)->isNotEmpty();

        if ($hasCallSinceAssignment && $latestHistory && $latestHistory->calling_status) {
            $statusName = $latestHistory->calling_status->name;
            $statusBadgeHtml = "<span class='badge bg-primary bg-opacity-10 text-primary border border-primary border-opacity-25 px-2 py-1'><i class='fas fa-tag me-1'></i>{$statusName}</span>";
        } elseif ($hasHistory) {
            $prevStaffName = $latestHistory->staff ? $latestHistory->staff->name : 'Previous Caller';
            $prevStatus = $latestHistory->calling_status ? $latestHistory->calling_status->name : 'Contacted';
            $statusName = "Reassigned Lead (Last: {$prevStatus} by {$prevStaffName})";
            $statusBadgeHtml = "<span class='badge bg-warning bg-opacity-10 text-warning border border-warning border-opacity-25 px-2 py-1'><i class='fas fa-random me-1'></i>{$statusName}</span>";
        } elseif ($isReassignedLead) {
            $statusName = 'Reassigned Lead';
            $statusBadgeHtml = "<span class='badge bg-warning bg-opacity-10 text-warning border border-warning border-opacity-25 px-2 py-1'><i class='fas fa-random me-1'></i>{$statusName}</span>";
        } else {
            $statusName = 'New Lead';
            $statusBadgeHtml = "<span class='badge bg-success bg-opacity-10 text-success border border-success border-opacity-25 px-2 py-1'><i class='fas fa-sparkles me-1'></i>{$statusName}</span>";
        }
        $leadQualityName = $customer && $customer->leadQuality ? $customer->leadQuality->name : '';
        
        $nameParts = explode(' ', $customer->name ?? 'User');
        $initials = strtoupper(substr($nameParts[0] ?? 'U', 0, 1) . (isset($nameParts[1]) ? substr($nameParts[1], 0, 1) : ''));
        
        $phone = $customer->phone ?? '';
        $user = auth()->user();
        
        if($user && $user->unlocked_lead_id == $id && !\App\Support\CallingApp\CallingApp::laptopHidesNumbers($user)) {
            $displayPhone = $phone;
        } else {
            $displayPhone = strlen($phone) >= 10 ? substr($phone, 0, 2) . '••••••' . substr($phone, -2) : $phone;
        }
        $displayPhone = "+91 " . $displayPhone;
        
        $qualityBadgeHtml = '';
        if ($leadQualityName) {
            $lqUpper = strtoupper($leadQualityName);
            $bg = 'bg-danger bg-opacity-10 text-danger border border-danger border-opacity-25';
            $icon = 'fa-fire';
            if (stripos($leadQualityName, 'warm') !== false) {
                $bg = 'bg-warning bg-opacity-10 text-warning border border-warning border-opacity-25';
                $icon = 'fa-bolt';
            } elseif (stripos($leadQualityName, 'cold') !== false) {
                $bg = 'bg-info bg-opacity-10 text-info border border-info border-opacity-25';
                $icon = 'fa-snowflake';
            }
            $qualityBadgeHtml = "<span class='badge rounded-pill {$bg} fw-bold px-3 py-1.5' style='font-size: 0.75rem;'><i class='fas {$icon} me-1'></i>{$lqUpper}</span>";
        }
        
        $canEditStudent = false;
        $currentUser = auth()->user();
        if ($currentUser) {
            if ($this->isTopLevelUser($currentUser) || $currentUser->can('customer-edit') || $currentUser->can('customer-browse') || $currentUser->hasRole('superadmin')) {
                $canEditStudent = true;
            }
        }
        
        $editBtnHtml = '';
        $editUrl = '';
        if ($canEditStudent && $customer) {
            $editUrl = route('admin.customers.main.index.edit', ['index' => encrypt($customer->id), 'from' => 'calling_dashboard']);
            $editBtnHtml = "
            <a href='{$editUrl}' target='_blank' class='btn btn-sm btn-outline-primary rounded-pill px-3 py-1.5 fw-bold d-inline-flex align-items-center gap-1.5 shadow-sm' style='font-size: 0.8rem; transition: all 0.2s ease;' title='Edit Student Profile in Student Module'>
                <i class='fas fa-user-edit text-primary'></i>
                <span>Edit Profile</span>
                <i class='fas fa-external-link-alt ms-1' style='font-size: 0.68rem; opacity: 0.75;'></i>
            </a>";
        }
        
        // 3 Dec 2026 (owner): on a referred lead, who referred the student, linked to that student in the calling dashboard
        $refHtml = '';
        if ($customer && \App\Support\Calling\LeadReferences::ready()) {
            $refLinks = \App\Support\Calling\LeadReferences::referredBy((int) $customer->id)->filter(fn ($r) => $r->referrer_id)->map(function ($r) {
                $u = route('admin.students-crm.calling-dashboard.index', ['filter_name' => $r->referrer_id, 'staff_id' => 'all',
                    'start_date' => now()->subDays(89)->toDateString(), 'end_date' => now()->toDateString()]);
                return "<a href='" . e($u) . "' target='_blank' rel='noopener' class='fw-bold text-success text-decoration-underline'>" . e($r->referrer_name ?: 'Lead #' . $r->referrer_id) . "</a> <span class='text-muted'>#EZ-" . (int) $r->referrer_id . '</span>';
            })->unique()->implode(', ');
            if ($refLinks !== '') $refHtml = "<div class='mt-1 text-muted' style='font-size: 0.8rem;'><i class='fas fa-user-friends me-1 text-success'></i>Referred by {$refLinks}</div>";
        }

        $headerHtml = "
        <div class='d-flex align-items-center justify-content-between w-100 pe-2 flex-wrap gap-2'>
            <div class='d-flex align-items-center gap-3'>
                <div class='d-flex align-items-center justify-content-center fw-bold rounded-4 shadow-sm text-white flex-shrink-0' style='width: 48px; height: 48px; font-size: 1.15rem; background: linear-gradient(135deg, #3b82f6 0%, #1d4ed8 100%); letter-spacing: 0.5px;'>
                    {$initials}
                </div>
                <div>
                    <div class='d-flex align-items-center gap-2 mb-1 flex-wrap'>
                        <h5 class='fw-bold mb-0 text-dark' style='font-size: 1.2rem; letter-spacing: -0.2px;'>{$customer->name}</h5>
                        {$qualityBadgeHtml}
                    </div>
                    <div class='d-flex align-items-center gap-2 text-muted flex-wrap' style='font-size: 0.82rem;'>
                        <span class='badge bg-light text-secondary border px-2 py-1 font-monospace'>#EZ-{$customer->id}</span>
                        <span class='fw-semibold text-dark'><i class='fas fa-phone-alt me-1 text-primary'></i>{$displayPhone}</span>
                        <span class='text-muted opacity-50'>|</span>
                        {$statusBadgeHtml}
                    </div>
                    {$refHtml}
                </div>
            </div>
            <div class='d-flex align-items-center gap-2'>
                {$editBtnHtml}
            </div>
        </div>
        ";
            
        $html = '<div class="timeline-stepper position-relative pb-1">';
            
        if($histories->count() > 0) {
            foreach($histories as $h) {
                $status = $h->calling_status ? $h->calling_status->name : 'Unknown';
                $staff = $h->staff ? $h->staff->name : 'System';
                $date = $h->created_at->format('d M Y, h:i A');
                
                $staffInitials = 'S';
                if($staff !== 'System') {
                    $nameParts = explode(' ', $staff);
                    $staffInitials = strtoupper(substr($nameParts[0], 0, 1) . (isset($nameParts[1]) ? substr($nameParts[1], 0, 1) : ''));
                }

                $leadQualityName = $h->leadQuality ? $h->leadQuality->name : '';
                $leadQualityHtml = '';
                if ($leadQualityName) {
                    $leadQualityHtml = "<span class='badge bg-light text-secondary border px-1.5 py-0.5 rounded-pill ms-1' style='font-size: 0.68rem;'>{$leadQualityName}</span>";
                }

                // Semantic color & icon mapping based on status
                $statusLower = strtolower($status);
                $statusColor = '#3b82f6';
                $statusIcon = 'fa-phone-alt';
                $statusBg = 'bg-primary bg-opacity-10 text-primary border-primary border-opacity-25';

                if (str_contains($statusLower, 'hot') || str_contains($statusLower, 'interest') || str_contains($statusLower, 'admission') || str_contains($statusLower, 'token') || str_contains($statusLower, 'enroll')) {
                    $statusColor = '#10b981';
                    $statusIcon = 'fa-check-circle';
                    $statusBg = 'bg-success bg-opacity-10 text-success border-success border-opacity-25';
                } elseif (str_contains($statusLower, 'call back') || str_contains($statusLower, 'follow') || str_contains($statusLower, 'appoint') || str_contains($statusLower, 'schedul')) {
                    $statusColor = '#6366f1';
                    $statusIcon = 'fa-calendar-check';
                    $statusBg = 'bg-indigo bg-opacity-10 text-indigo border-indigo border-opacity-25';
                } elseif (str_contains($statusLower, 'warm') || str_contains($statusLower, 'ring') || str_contains($statusLower, 'busy') || str_contains($statusLower, 'no ans')) {
                    $statusColor = '#f59e0b';
                    $statusIcon = 'fa-hourglass-half';
                    $statusBg = 'bg-warning bg-opacity-10 text-warning border-warning border-opacity-25';
                } elseif (str_contains($statusLower, 'switch') || str_contains($statusLower, 'reach') || str_contains($statusLower, 'out of')) {
                    $statusColor = '#64748b';
                    $statusIcon = 'fa-phone-slash';
                    $statusBg = 'bg-secondary bg-opacity-10 text-secondary border-secondary border-opacity-25';
                } elseif (str_contains($statusLower, 'not int') || str_contains($statusLower, 'wrong') || str_contains($statusLower, 'dnd') || str_contains($statusLower, 'lost')) {
                    $statusColor = '#ef4444';
                    $statusIcon = 'fa-times-circle';
                    $statusBg = 'bg-danger bg-opacity-10 text-danger border-danger border-opacity-25';
                }
                
                $comment = '';
                if ($h->comment) {
                    $comment = "<div class='mt-2 p-2.5 rounded-3 border' style='background-color: #f8fafc; font-size: 0.83rem; color: #334155; border-left: 3px solid {$statusColor} !important;'>{$h->comment}</div>";
                }
                
                $html .= "
                <div class='timeline-item position-relative mb-3'>
                    <span class='timeline-dot position-absolute' style='background-color: {$statusColor}; box-shadow: 0 0 0 3px #ffffff, 0 0 0 5px {$statusColor}33;'>
                        <i class='fas {$statusIcon}'></i>
                    </span>
                    <div class='timeline-card p-3 bg-white rounded-3 border'>
                        <div class='d-flex justify-content-between align-items-center mb-1 flex-wrap gap-1'>
                            <div class='d-flex align-items-center gap-1.5'>
                                <span class='badge {$statusBg} border px-2 py-1 fw-bold rounded-pill' style='font-size: 0.78rem;'>{$status}</span>
                                {$leadQualityHtml}
                            </div>
                            <span class='text-muted small fw-medium' style='font-size: 0.73rem;'>
                                <i class='far fa-clock me-1 opacity-75'></i>{$date}
                            </span>
                        </div>
                        <div class='d-flex align-items-center text-muted mt-1' style='font-size: 0.77rem;'>
                            <span class='d-inline-flex align-items-center justify-content-center fw-bold rounded-circle me-1.5' style='width: 18px; height: 18px; font-size: 0.6rem; background-color: #e2e8f0; color: #334155;'>{$staffInitials}</span>
                            <span>By <strong class='text-dark'>{$staff}</strong></span>
                        </div>
                        {$comment}
                    </div>
                </div>";
            }
        } else {
            $html .= '<div class="text-center text-muted py-5"><i class="fas fa-history fs-2 opacity-25 mb-2 d-block"></i>No interaction history found yet</div>';
        }
        
        $html .= '</div>';
        
        $customerData = null;
        if ($customer) {
            // Find latest available values across histories as fallbacks
            $histWithCourse = $histories->first(function($h) { return !empty($h->course_id) || !empty($h->course_text); });
            $courseInput = $customer->interested_in_course ?: ($histWithCourse ? ($histWithCourse->course_id ?: $histWithCourse->course_text) : null);

            $histWithMode = $histories->first(function($h) { return !empty($h->course_type); });
            $courseType = $customer->mode ?: ($histWithMode ? $histWithMode->course_type : null);

            $histWithLevel = $histories->first(function($h) { return !empty($h->program_level_id) || !empty($h->program_level_text); });
            $programLevelId = $customer->program_level ?: ($histWithLevel ? ($histWithLevel->program_level_id ?: $histWithLevel->program_level_text) : null);

            $histWithSchoolType = $histories->first(function($h) { return !empty($h->school_type_id) || !empty($h->school_type_text); });
            $schoolType = $customer->school_type ?: ($histWithSchoolType ? ($histWithSchoolType->school_type_id ?: $histWithSchoolType->school_type_text) : null);

            $uniInput = null;
            if (is_array($customer->interested_in_ids)) {
                $uniInput = $customer->interested_in_ids[0] ?? null;
            } elseif (is_string($customer->interested_in_ids)) {
                $decoded = json_decode($customer->interested_in_ids, true);
                $uniInput = is_array($decoded) ? ($decoded[0] ?? null) : $customer->interested_in_ids;
            }
            if (empty($uniInput)) {
                $histWithUni = $histories->first(function($h) { return !empty($h->university_id) || !empty($h->university_text); });
                $uniInput = $histWithUni ? ($histWithUni->university_id ?: $histWithUni->university_text) : null;
            }

            $sessId = null;
            if (is_array($customer->session_ids)) {
                $sessId = $customer->session_ids[0] ?? null;
            } elseif (is_string($customer->session_ids)) {
                $decoded = json_decode($customer->session_ids, true);
                $sessId = is_array($decoded) ? ($decoded[0] ?? null) : $customer->session_ids;
            }
            if (empty($sessId)) {
                $histWithSess = $histories->first(function($h) { return !empty($h->session); });
                $sessId = $histWithSess ? $histWithSess->session : null;
            }

            $histWithCurCourse = $histories->first(function($h) { return !empty($h->current_course_id) || !empty($h->current_course_text); });
            $curCourse = ($customer->current_course_id ?: $customer->current_course_text) ?: ($histWithCurCourse ? ($histWithCurCourse->current_course_id ?: $histWithCurCourse->current_course_text) : null);

            $histWithCurUni = $histories->first(function($h) { return !empty($h->current_university_id) || !empty($h->current_university_text); });
            $curUni = ($customer->current_university_id ?: $customer->current_university_text) ?: ($histWithCurUni ? ($histWithCurUni->current_university_id ?: $histWithCurUni->current_university_text) : null);

            $histWithCurSess = $histories->first(function($h) { return !empty($h->current_session); });
            $curSess = $customer->current_session ?: ($histWithCurSess ? $histWithCurSess->current_session : null);

            $histWithCurMode = $histories->first(function($h) { return !empty($h->current_course_type); });
            $curMode = $customer->current_course_type ?: ($histWithCurMode ? $histWithCurMode->current_course_type : null);
            if (!empty($curMode) && is_numeric($curMode)) {
                $ptObj = \App\Models\ProgramType::find($curMode);
                if ($ptObj) {
                    $curMode = $ptObj->title;
                }
            }

            $customerData = [
                'email' => $customer->email,
                'city' => $customer->city,   // 30 Nov 2026: City and D.o.b on the call form
                'dob' => $customer->dob ? substr((string) $customer->dob, 0, 10) : null,
                'current_course' => $curCourse,
                'current_session' => $curSess,
                'current_university' => $curUni,
                'current_program_mode' => $curMode,
                'program_level_id' => $programLevelId,
                'school_type' => $schoolType,
                'course_input' => $courseInput,
                'course_type' => $courseType,
                'university_input' => $uniInput,
                'session_id' => $sessId,
            ];
        }

        return response()->json([
            'html' => $html,
            'headerHtml' => $headerHtml,
            'customer' => $customerData,
            'editUrl' => $editUrl
        ]);
    }

    public function index(Request $request)
    {
        $organization_id = auth()->user()->organization_id;

        $data = Customer::where('organization_id', $organization_id);

        $assigned_ids = \App\Models\LeadAssignment::where('staff_id', auth()->id())->pluck('customer_id');
        $data->whereIn('id', $assigned_ids);

        $hasFilter = $request->filled('category') || 
                     $request->filled('country') || 
                     $request->filled('state') || 
                     $request->filled('city') || 
                     $request->filled('filter_name') || 
                     $request->filled('filter_phone') || 
                     $request->filled('session_id') ||
                     $request->user_with_out_status == 1 || 
                     $request->sequence_mode == 1;

        if (!$hasFilter) {
            $data->whereRaw('1 = 0');
        } else {
            if ($request->filled('category')) {
                $data->where('category_id', $request->category);
            }
            if ($request->filled('country')) {
                $data->where('country', $request->country);
            }
            if ($request->filled('state')) {
                $data->where('state', $request->state);
            }
            if ($request->filled('city')) {
                $data->where('city', $request->city);
            }
            if ($request->filled('filter_name')) {
                $data->where('name', $request->filter_name);
            }
            if ($request->filled('filter_phone')) {
                $data->where('phone', $request->filter_phone);
            }
            if ($request->filled('session_id')) {
                // session_ids is a JSON array
                $data->whereJsonContains('session_ids', (string)$request->session_id);
            }
        }

        $historyQuery = CallingHistory::where('organization_id', $organization_id);
        
        if ($request->user_with_out_status != 1) {
            $historyQuery->where('is_done', 1);
        }
        
        $calling_ids = $historyQuery->pluck('user_id');
        $data->whereNotIn('id', $calling_ids);

        $data = $data->latest();
        
        $count = $data->count();
        $data = $data->limit(1)->get();
        
        $statuses = CallingStatus::where('organization_id', $organization_id)->where('status', 1)->get();
        $actions = CallingAction::where('organization_id', $organization_id)->where('status', 1)->get();
        $categories = CustomerCategory::where('organization_id', $organization_id)->where('parent_id', 0)->with('childrenRecursive')->get();
        $templates = WhatsappTemplate::where('organization_id', $organization_id)->get();
        
        $user_with_out_status = request('user_with_out_status', 0);
        // only the columns the call form's options use (all columns of every course and university ran the page out of memory)
        $universities = \App\Models\Organisation::with('campuses:id,organisation_id,campus_type_new_id,sort_order,campus_name')
            ->where('status', 1)->get(['id', 'name', 'organisation_type_id', 'campus_type_new_id']);
        $courses = Course::where('status', 1)->get(['id', 'name']);
        
        $staffs = \App\Models\Admin::where('status', 1)->where('organization_id', $organization_id)->get();
        
        $program_levels = \App\Models\ProgramLevel::where('status', 1)->get();
        $program_types = \App\Models\ProgramType::where('status', 1)->get();
        $sessions = \App\Models\CustomerSession::where('organization_id', $organization_id)->where('status', 1)->get();
        $school_types = \App\Models\CampusTypeNew::where('status', 1)->get();
        $course_program_types = \Illuminate\Support\Facades\DB::table('course_program_type')->get();
        
        return view('admin.students_crm.calling.index', compact('statuses', 'actions', 'categories', 'templates', 'count', 'user_with_out_status', 'data', 'universities', 'courses', 'staffs', 'program_levels', 'program_types', 'sessions', 'school_types', 'course_program_types'));
    }

    public function history(Request $request)
    {
        $user = auth()->user();
        if (!in_array($user->role, ['staff', 'Telle Caller']) && !$user->can('calling-history-browse')) {
            abort(403, 'Unauthorized action.');
        }

        if ($request->ajax()) {
            $organization_id = auth()->user()->organization_id;
            $data = CallingHistory::with(['customer', 'calling_status', 'calling_action', 'staff', 'logs.calling_action', 'logs.user'])
                ->where('organization_id', $organization_id);
                
            if (in_array(auth()->user()->role, ['staff', 'Telle Caller'])) {
                $assignedCustomerIds = \App\Models\LeadAssignment::where('staff_id', auth()->id())->pluck('customer_id')->toArray();
                $data->whereIn('user_id', $assignedCustomerIds);
            } else {
                if ($request->filled('staff_id')) {
                    $assignedCustomerIds = \App\Models\LeadAssignment::where('staff_id', $request->staff_id)->pluck('customer_id')->toArray();
                    $data->whereIn('user_id', $assignedCustomerIds);
                }
            }

            if ($request->filled('from_date') && $request->filled('to_date')) {
                $data->whereBetween('created_at', [$request->from_date . ' 00:00:00', $request->to_date . ' 23:59:59']);
            }

            if ($request->filled('reminder_date')) {
                $data->whereDate('date_required', $request->reminder_date);
            }

            if ($request->filled('call_status_id')) {
                $data->where('reason', $request->call_status_id);
            }

            if ($request->filled('call_action_id')) {
                $data->where('calling_action_id', $request->call_action_id);
            }

            if ($request->filled('filter_name')) {
                $data->where(function($q) use ($request) {
                    $q->where('user_name', 'LIKE', '%' . $request->filter_name . '%')
                      ->orWhereHas('customer', function($q2) use ($request) {
                          $q2->where('name', 'LIKE', '%' . $request->filter_name . '%');
                      });
                });
            }

            if ($request->filled('filter_phone')) {
                $data->where(function($q) use ($request) {
                    $q->where('user_phone', 'LIKE', '%' . $request->filter_phone . '%')
                      ->orWhereHas('customer', function($q2) use ($request) {
                          $q2->where('phone', 'LIKE', '%' . $request->filter_phone . '%');
                      });
                });
            }

            if ($request->filled('category') || $request->filled('country') || $request->filled('state') || $request->filled('city')) {
                $data->whereHas('customer', function($q) use ($request) {
                    if ($request->filled('category')) {
                        $q->where('category_id', $request->category);
                    }
                    if ($request->filled('country')) {
                        $q->where('country', $request->country);
                    }
                    if ($request->filled('state')) {
                        $q->where('state', $request->state);
                    }
                    if ($request->filled('city')) {
                        $q->where('city', $request->city);
                    }
                });
            }

            $data = $data->latest();
            
            $calling_actions = CallingAction::where('status', 1)->get();

            // 2 Dec 2026: no full numbers on the laptop for people who must not see them (also inside the row data)
            $hideNums = \App\Support\CallingApp\CallingApp::laptopHidesNumbers(auth()->user());
            $maskRow = function ($row) use ($hideNums) {
                $a = $row->toArray();
                if ($hideNums) {
                    $a['user_phone'] = \App\Support\CallingApp\CallingApp::mask($a['user_phone'] ?? '');
                    if (isset($a['customer']) && is_array($a['customer'])) foreach (['phone', 'mobile', 'whatsapp_number', 'alternate_phone'] as $k) if (!empty($a['customer'][$k])) $a['customer'][$k] = \App\Support\CallingApp\CallingApp::mask($a['customer'][$k]);
                }
                return $a;
            };
            return DataTables::of($data)
                ->addIndexColumn()
                ->editColumn('user_phone', fn ($row) => $hideNums ? \App\Support\CallingApp\CallingApp::mask($row->user_phone) : $row->user_phone)
                ->editColumn('customer', fn ($row) => $maskRow($row)['customer'] ?? null)
                ->addColumn('customer_info', function ($row) {
                    return $row->user_name ?? ($row->customer->name ?? 'N/A');
                })
                ->addColumn('status_info', function ($row) {
                    return $row->calling_status->name ?? 'N/A';
                })
                ->addColumn('action_info', function ($row) use ($calling_actions, $maskRow) {
                    $options = '';
                    foreach ($calling_actions as $action) {
                        $selected = $row->calling_action_id == $action->id ? 'selected' : '';
                        $options .= "<option value='{$action->id}' {$selected}>{$action->name}</option>";
                    }
                    $select = "<select class='form-select form-select-sm d-inline-block w-auto' onchange='updateStatus(this, {$row->id})'>
                                <option value=''>Select Action</option>
                                {$options}
                               </select>";
                    
                    $logsJson = htmlspecialchars(json_encode($row->logs), ENT_QUOTES, 'UTF-8');
                    $rowJson = htmlspecialchars(json_encode($maskRow($row)), ENT_QUOTES, 'UTF-8');
                    $infoIcon = "<i class='fas fa-info-circle text-primary ms-2 show-logs' style='cursor:pointer;' data-logs='{$logsJson}' data-bs-toggle='modal' data-bs-target='#logsModal' title='View Logs'></i>";
                    $viewIcon = "<i class='fas fa-eye text-success ms-2 show-details' style='cursor:pointer;' data-row='{$rowJson}' data-bs-toggle='modal' data-bs-target='#detailsModal' title='View Details'></i>";

                    return $select . $infoIcon . $viewIcon;
                })
                // who made the call, and who has the lead now when that is someone else (a lead has one owner; its
                // calls by earlier owners stay in the history)
                ->addColumn('staff_info', function ($row) use (&$owners) {
                    $owners ??= [];
                    if (!array_key_exists($row->user_id, $owners)) {
                        $owners[$row->user_id] = \App\Models\LeadAssignment::with('staff')->where('customer_id', $row->user_id)->first();
                    }
                    $owner = $owners[$row->user_id];
                    $html = e($row->staff->name ?? 'N/A');
                    if ($owner && $owner->staff_id != $row->updated_by) {
                        $html .= "<div><span class='badge bg-warning-subtle text-warning-emphasis border border-warning-subtle fw-semibold mt-1' style='font-size:0.7rem' title='The lead is with this person now'>"
                            . "<i class='fas fa-share me-1'></i>Now with " . ($owner->staff_id == auth()->id() ? 'you' : e($owner->staff->name ?? 'another staff member')) . '</span></div>';
                    }
                    return $html;
                })
                ->addColumn('call_date', function ($row) {
                    return $row->created_at->format('Y-m-d H:i');
                })
                ->rawColumns(['customer_info', 'status_info', 'action_info', 'staff_info', 'call_date'])
                ->make(true);
        }
        
        $staffs = [];
        $organization_id = auth()->user()->organization_id;
        if (!in_array(auth()->user()->role, ['staff', 'Telle Caller'])) {
            $staffs = \App\Models\Admin::where('status', 1)->where('organization_id', $organization_id)->get();
        }
        $statuses = CallingStatus::where('status', 1)->get();
        $actions = CallingAction::where('status', 1)->get();
        $categories = CustomerCategory::where('organization_id', $organization_id)->get();

        return view('admin.students_crm.calling.history', compact('staffs', 'statuses', 'actions', 'categories'));
    }

    public function updateStatus(Request $request, $id)
    {
        $user = auth()->user();
        if (!in_array($user->role, ['staff', 'Telle Caller']) && !$user->can('calling-history-edit')) {
            abort(403, 'Unauthorized action.');
        }

        $item = CallingHistory::find($id);
        if ($item) {
            $item->calling_action_id = $request->status;
            $item->save();
            
            CallingHistoryLog::create([
                'history_id' => $id,
                'log_type' => 'Updated',
                'updated_by' => auth()->user()->id,
                'status' => 'Active',
                'calling_action_id' => $request->status
            ]);

            return response()->json(['success' => true, 'message' => 'Status updated successfully.']);
        }

        return response()->json(['success' => false, 'message' => 'Item not found.'], 404);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'customer_id' => 'required',
            'status_id' => 'required',
            'action_id' => 'nullable',
            'next_call_date' => 'nullable|date',
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 0, 'message' => $validator->errors()->first()]);
        }

        $statusRecord = \App\Models\CallingStatus::find($request->status_id);
        if ($statusRecord && $statusRecord->comment_require === 'yes' && empty($request->remark)) {
            return response()->json(['status' => 0, 'message' => 'The comments field is required for this call status.']);
        }
        // 30 Nov 2026: optional City and D.o.b on the call form
        if ($request->filled('dob') && !preg_match('/^\d{4}-\d{2}-\d{2}$/', (string) $request->dob)) {
            return response()->json(['status' => 0, 'message' => 'Enter the date of birth as a date.']);
        }
        // "Punch lead": needs the university to punch at (checked before anything is saved)
        $punch = $request->boolean('punch_lead') && \App\Support\Calling\LeadPunch::ready();
        if ($punch && \App\Support\Calling\LeadPunch::university($request, Customer::find($request->customer_id)) === '') {
            return response()->json(['status' => 0, 'message' => 'Pick the university to punch this lead at (Programme of interest).']);
        }

        // 4 Dec 2026 (owner: one status update was saved many times within seconds, 14 Oct): a second click, Enter or a slow
        // network sent the same form again and every copy was saved. Now one save at a time per student and caller, and the same
        // status (with the same remark) from the same caller within 2 minutes is not saved again.
        $lockKey = 'calling-save:' . (int) $request->customer_id . ':' . (int) auth()->id();
        $lock = rescue(fn () => \Illuminate\Support\Facades\Cache::lock($lockKey, 20), null, false);
        $locked = $lock ? (bool) rescue(fn () => $lock->get(), true, false) : true;   // no lock support: rely on the 2-minute check
        if (!$locked) {
            return response()->json(['status' => 1, 'message' => 'This update is already being saved (it is saved once only).']);
        }
        try {
            $remark = trim((string) $request->remark);
            // the same status + remark within 2 minutes; with a written remark, within 2 hours (Shivali, 14 Oct: "Admission Taken,
            // MA FROM SD CLG" saved 9 times between 19:40 and 21:22). Repeat tries with no remark (busy, not answered) still save.
            $repeat = CallingHistory::where('user_id', $request->customer_id)->where('updated_by', auth()->id())
                ->where('reason', $request->status_id)->where('created_at', '>=', $remark === '' ? now()->subMinutes(2) : now()->subHours(2))
                ->where(fn ($w) => $remark === '' ? $w->whereNull('comment')->orWhere('comment', '') : $w->where('comment', $request->remark))
                ->exists();
            if ($repeat) {
                return response()->json(['status' => 1, 'message' => 'Already saved a moment ago (not saved twice).']);
            }
            return $this->saveCall($request, $statusRecord, $punch);
        } finally {
            if ($lock) rescue(fn () => $lock->release(), null, false);
        }
    }

    /** the call record itself (store() first checks it is not a repeat of the same save) */
    private function saveCall(Request $request, $statusRecord, bool $punch)
    {
        try {
            $customer = Customer::find($request->customer_id);
            $university_id = null;
            $university_text = null;
            if ($request->filled('university_input')) {
                if (is_numeric($request->university_input)) {
                    $university_id = $request->university_input;
                } else {
                    $university_text = $request->university_input;
                }
            }

            $course_id = null;
            $course_text = null;
            if ($request->filled('course_input')) {
                if (is_numeric($request->course_input)) {
                    $course_id = $request->course_input;
                } else {
                    $course_text = $request->course_input;
                }
            }

            $program_level_id = null;
            $program_level_text = null;
            if ($request->filled('program_level_id')) {
                if (is_numeric($request->program_level_id)) {
                    $program_level_id = $request->program_level_id;
                } else {
                    $program_level_text = $request->program_level_id;
                }
            }

            $school_type_id = null;
            $school_type_text = null;
            if ($request->filled('school_type')) {
                if (is_numeric($request->school_type)) {
                    $school_type_id = $request->school_type;
                } else {
                    $school_type_text = $request->school_type;
                }
            }

            $current_university_id = null;
            $current_university_text = null;
            if ($request->filled('current_university')) {
                if (is_numeric($request->current_university)) {
                    $current_university_id = $request->current_university;
                } else {
                    $current_university_text = $request->current_university;
                }
            }

            $current_course_id = null;
            $current_course_text = null;
            if ($request->filled('current_course')) {
                if (is_numeric($request->current_course)) {
                    $current_course_id = $request->current_course;
                } else {
                    $current_course_text = $request->current_course;
                }
            }

            if ($request->filled('lead_quality_id')) {
                $customer->lead_quality_id = $request->lead_quality_id;
            }

            // Sync with Customer's Current Academic Details
            if ($request->filled('current_university')) {
                if (is_numeric($request->current_university)) {
                    $customer->current_university_id = $request->current_university;
                    $customer->current_university_text = null;
                } else {
                    $customer->current_university_id = null;
                    $customer->current_university_text = $request->current_university;
                }
            }

            if ($request->filled('current_course')) {
                if (is_numeric($request->current_course)) {
                    $customer->current_course_id = $request->current_course;
                    $customer->current_course_text = null;
                } else {
                    $customer->current_course_id = null;
                    $customer->current_course_text = $request->current_course;
                }
            }

            if ($request->filled('current_program_mode')) {
                $customer->current_course_type = $request->current_program_mode;
            }
            if ($request->filled('current_session')) {
                $customer->current_session = $request->current_session;
            }

            // Sync with Customer's Program of Interest
            if ($request->filled('program_level_id')) {
                $customer->program_level = $request->program_level_id;
            }
            if ($request->filled('school_type')) {
                $customer->school_type = $request->school_type;
            }
            if ($request->filled('course_input')) {
                $customer->interested_in_course = $request->course_input;
            }
            if ($request->filled('course_type')) {
                $customer->mode = $request->course_type;
            }
            
            if ($request->filled('university_input')) {
                $customer->interested_in_ids = [$request->university_input];
            }

            if ($request->filled('session')) {
                $customer->session_ids = [$request->session];
            }

            if ($request->filled('email')) {
                $customer->email = $request->email;
            }
            if ($request->filled('city')) {
                $customer->city = mb_substr(trim(strip_tags((string) $request->city)), 0, 100);
            }
            if ($request->filled('dob')) {
                $customer->dob = $request->dob;
            }

            $customer->save();

            // Fallback history snapshot values from customer if not provided in this specific call request
            if (empty($university_id) && empty($university_text) && !empty($customer->interested_in_ids)) {
                $uVal = is_array($customer->interested_in_ids) ? ($customer->interested_in_ids[0] ?? null) : $customer->interested_in_ids;
                if ($uVal) {
                    if (is_numeric($uVal)) $university_id = $uVal;
                    else $university_text = $uVal;
                }
            }
            if (empty($program_level_id) && empty($program_level_text) && !empty($customer->program_level)) {
                if (is_numeric($customer->program_level)) $program_level_id = $customer->program_level;
                else $program_level_text = $customer->program_level;
            }
            if (empty($school_type_id) && empty($school_type_text) && !empty($customer->school_type)) {
                if (is_numeric($customer->school_type)) $school_type_id = $customer->school_type;
                else $school_type_text = $customer->school_type;
            }
            if (empty($course_id) && empty($course_text) && !empty($customer->interested_in_course)) {
                if (is_numeric($customer->interested_in_course)) $course_id = $customer->interested_in_course;
                else $course_text = $customer->interested_in_course;
            }
            $historyCourseType = $request->filled('course_type') ? $request->course_type : ($customer->mode ?? null);
            $historySession = $request->filled('session') ? $request->session : (is_array($customer->session_ids) ? ($customer->session_ids[0] ?? null) : $customer->session_ids);

            $history = CallingHistory::create([
                'user_type' => 'customer',
                'user_id' => $request->customer_id,
                'category_id' => $request->category,
                'lead_quality_id' => $request->lead_quality_id,
                'user_name' => $customer->name ?? '',
                'user_phone' => $customer->phone ?? '',
                'reason' => $request->status_id, // Legacy Status field
                'calling_action_id' => $request->action_id,
                'comment' => $request->remark,
                // Legacy Next Date field. 4 Dec 2026: only for a status that asks for a next call date (CRM > Calling Status
                // "date required"). The forms only hide the date box, so a date picked for an earlier status (e.g. "Call back",
                // then "Not Interested") was saved too and kept a closed lead in the follow-ups.
                'date_required' => ($statusRecord && $statusRecord->date_require === 'yes') ? $request->next_call_date : null,
                'university_id' => $university_id,
                'university_text' => $university_text,
                'program_level_id' => $program_level_id,
                'program_level_text' => $program_level_text,
                'school_type_id' => $school_type_id,
                'school_type_text' => $school_type_text,
                'course_id' => $course_id,
                'course_text' => $course_text,
                'course_type' => $historyCourseType,
                'session' => $historySession,
                'current_university_id' => $current_university_id,
                'current_university_text' => $current_university_text,
                'current_course_id' => $current_course_id,
                'current_course_text' => $current_course_text,
                'current_course_type' => $request->current_program_mode ?? $customer->current_course_type,
                'current_session' => $request->current_session ?? $customer->current_session,
                'meeting_date' => $request->meeting_date,
                'time_slot' => $request->time_slot,
                'meeting_link' => $request->meeting_link,
                'assign_to_staff_id' => $request->assign_to_staff_id,
                'updated_by' => auth()->id(),
                'status' => 1,
                'is_done' => 1,
                'organization_id' => auth()->user()->organization_id,
            ]);

            \App\Models\LeadActivityLog::create([
                'customer_id' => $request->customer_id,
                'admin_id' => auth()->id(),
                'action_type' => 'status_update',
                'description' => 'Updated calling status to ' . ($statusRecord->name ?? 'Unknown'),
                'properties' => ['status_id' => $request->status_id]
            ]);

            \App\Models\Admin::where('unlocked_lead_id', $request->customer_id)->update(['unlocked_lead_id' => null]);

            // escalate to the team lead / mark important (call form), and close an escalation the team lead just called
            $flags = app(\App\Support\Calling\LeadFlags::class)->afterCall($request, (int) $request->customer_id, auth()->user());
            if ($punch) {
                $flags = trim(($flags ? $flags . ', ' : '') . \App\Support\Calling\LeadPunch::create($request, $customer->fresh(), auth()->user(), $history->id ?? null), ', ');
            }

            return response()->json(['status' => 1, 'message' => 'Calling record saved successfully' . ($flags ? ' (' . $flags . ')' : '')]);
        } catch (\Exception $e) {
            return response()->json(['status' => 0, 'message' => $e->getMessage()]);
        }
    }

    public function importHistory(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'file' => 'required|mimes:xlsx,xls,csv'
        ]);

        if ($validator->fails()) {
            return response()->json(['status' => 0, 'message' => $validator->errors()->first()]);
        }

        try {
            set_time_limit(0);
            ini_set('memory_limit', '-1');
            ignore_user_abort(true);
            \Illuminate\Support\Facades\DB::disableQueryLog();

            Excel::import(new CallingHistoryImport(auth()->user()->organization_id), $request->file('file'));
            return response()->json(['status' => 1, 'message' => 'Calling history imported successfully']);
        } catch (\Exception $e) {
            return response()->json(['status' => 0, 'message' => $e->getMessage()]);
        }
    }

    public function downloadSample()
    {
        return Excel::download(new CallingHistorySampleExport, 'calling_history_sample.xlsx');
    }

    public function restart(Request $request)
    {
        $query = CallingHistory::where('updated_by', auth()->id())
            ->where('organization_id', auth()->user()->organization_id);
            
        if ($request->filled('category')) {
            $query->where('category_id', $request->category);
        }

        $query->update(['is_done' => 0]);

        return redirect()->back()->with('success', 'Restart calling Successfully');
    }

    public function getCoursesByProgramLevel(Request $request)
    {
        if ($request->ajax()) {
            $courses = Course::where('status', 1);
            if ($request->filled('program_level_id') && is_numeric($request->program_level_id)) {
                $courses->where('program_level_id', $request->program_level_id);
            }
            return response()->json($courses->get(['id', 'name']));
        }
        return response()->json([]);
    }
}


