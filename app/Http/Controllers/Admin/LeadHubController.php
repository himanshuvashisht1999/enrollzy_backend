<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Admin;
use App\Support\Calling\LeadAssign;
use App\Support\Leads\LeadAccess;
use App\Support\Leads\LeadHubData;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * CRM > Lead Hub (28 Nov 2026; plan LEAD_HUB_PLAN_2026_11_28.md).
 *  - index:   every enquiry (website forms, sign-ups, bookings, alerts; later Meta / Google / surveys / WhatsApp), newest first,
 *             with counts (today, not called, overdue, contacted, no mobile) and filters; only the pools given to the staff member.
 *  - student: one timeline per student: enquiries, bookings, assignments, calls.
 *  - access:  which staff see which pools, who gets new leads automatically, overdue minutes, institution sharing.
 *  - pulse:   the new-lead bell in the top bar (polled every minute).
 * The calling screens are unchanged: students reach callers through Lead Assign / automatic hand-out as before.
 */
class LeadHubController extends Controller
{
    public function index(Request $request)
    {
        abort_unless(LeadAccess::ready(), 404, 'Import database/db_changes_2026_11_28_lead_hub.sql first.');
        $me = auth()->user();
        $filters = $request->only(['q', 'source', 'pool', 'status', 'from', 'to', 'campaign', 'assigned']);
        $base = LeadHubData::query($me, $filters);
        $counts = LeadHubData::counts($me, $filters);
        $leads = (clone $base)->paginate(25)->withQueryString();
        LeadHubData::decorate($leads->getCollection(), $me);

        return view('admin.lead_hub.index', [
            'leads' => $leads, 'counts' => $counts, 'filters' => $filters,
            'pools' => LeadAccess::poolsFor($me), 'sources' => LeadHubData::SOURCES,
            'overdue' => LeadHubData::overdueMinutes(),
            // 4 Dec 2026 (owner): admins and managers assign from here (managers: to themselves and their team)
            'assignTo' => LeadAssign::assignableStaff($me), 'isManager' => LeadAssign::isManager($me),
        ]);
    }

    /** 4 Dec 2026 (owner): give the ticked students to one staff member, from the Lead Hub. Same steps as the calling dashboard. */
    public function assign(Request $request)
    {
        abort_unless(LeadAccess::ready(), 404);
        $me = auth()->user();
        if (!LeadAssign::isManager($me)) return back()->with('error', 'Only admins and managers can assign leads.');
        $data = $request->validate([
            'staff_id' => 'required|integer',
            'customer_ids' => 'required|array|min:1|max:500',
            'customer_ids.*' => 'integer',
        ], ['customer_ids.required' => 'Tick at least one lead first.']);

        $staff = LeadAssign::assignableStaff($me)->firstWhere('id', (int) $data['staff_id']);
        if (!$staff) return back()->with('error', 'Choose a team member you manage (leads are never given to an admin).');

        $ids = array_values(array_unique(array_map('intval', $data['customer_ids'])));
        $current = DB::table('lead_assignments')->whereIn('customer_id', $ids)->orderBy('id')->pluck('staff_id', 'customer_id');
        $ids = array_values(array_filter($ids, fn ($id) => LeadAccess::canSee($me, $id)));
        $notYours = array_values(array_filter($ids, fn ($id) => !LeadAssign::canMove($me, isset($current[$id]) ? (int) $current[$id] : null)));
        if ($notYours) return back()->with('error', count($notYours) . ' of the ticked leads belong to another team. Ask an admin to move them.');
        if (!$ids) return back()->with('error', 'None of the ticked leads can be assigned from your account.');
        if ($bad = LeadAccess::notAllowedFor((int) $staff->id, $ids)) {
            return back()->with('error', count($bad) . ' of the ticked leads: ' . LeadAccess::refusal((int) $staff->id, $bad));
        }

        $moved = 0;
        $same = 0;
        DB::transaction(function () use ($ids, $current, $staff, $me, &$moved, &$same) {
            foreach ($ids as $id) {
                if (isset($current[$id]) && (int) $current[$id] === (int) $staff->id) { $same++; continue; }
                LeadAssign::move($id, (int) $staff->id, $me);
                $moved++;
            }
        });
        $msg = $moved ? $moved . ' ' . ($moved === 1 ? 'lead' : 'leads') . ' assigned to ' . $staff->name . '.' : 'Nothing to move.';
        if ($same) $msg .= ' ' . $same . ' already with ' . $staff->name . '.';
        return back()->with('success', $msg);
    }

    public function export(Request $request)
    {
        abort_unless(LeadAccess::ready(), 404);
        $rows = LeadHubData::query(auth()->user(), $request->only(['q', 'source', 'pool', 'status', 'from', 'to', 'campaign', 'assigned']))->limit(5000)->get();
        LeadHubData::decorate($rows);
        $name = 'enrollzy-leads-' . date('Y-m-d-His') . '.csv';
        return response()->streamDownload(function () use ($rows) {
            $out = fopen('php://output', 'w');
            fputcsv($out, ['Ref', 'Received', 'Name', 'Mobile', 'Email', 'Form', 'Source pool', 'Subject', 'Programme', 'City', 'State', 'Page', 'First page', 'Campaign', 'Medium', 'Utm source', 'Assigned to', 'Status', 'Message']);
            foreach ($rows as $r) {
                fputcsv($out, ['ENZ-' . (10000 + $r->id), $r->created_at, $r->name, $r->phone10 ?: $r->phone, $r->email, LeadHubData::label($r->source), LeadAccess::poolName($r->lead_pool_id),
                    $r->subject, $r->programme, $r->city, $r->state, $r->page_url, $r->landing_url, $r->utm_campaign, $r->utm_medium, $r->utm_source,
                    $r->staff_name, $r->hub_status_label, preg_replace('/\s+/', ' ', (string) $r->message)]);
            }
            fclose($out);
        }, $name, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    public function student(int $customer)
    {
        abort_unless(LeadAccess::ready(), 404);
        // 4 Dec 2026 (owner): the history is for admins, the caller the lead is assigned to and that caller's managers
        $assigned = DB::table('lead_assignments')->where('customer_id', $customer)->orderByDesc('id')->value('staff_id');
        abort_unless(LeadAssign::canSeeHistory(auth()->user(), $customer, $assigned ? (int) $assigned : null), 403,
            'Only admins, the caller this lead is assigned to and their manager can see this history.');
        $student = DB::table('users')->where('id', $customer)->first();
        abort_unless($student, 404);
        return view('admin.lead_hub.student', LeadHubData::timeline($student));
    }

    /** The new-lead bell: counts and the latest leads in my pools; for callers also their students who enquired again. */
    public function pulse()
    {
        $me = auth()->user();
        if (!LeadAccess::ready() || !$me) return response()->json(['on' => false]);
        return response()->json(LeadHubData::pulse($me))->header('Cache-Control', 'no-store, private');
    }

    /** Owner rule (28 Nov 2026): Lead Access & Settings is for admin and super admin only, whatever permissions a role is given. */
    private function onlyTop(): void
    {
        abort_unless(LeadAccess::isTop(auth()->user()), 403, 'Only admin and super admin can open Lead Access & Settings.');
    }

    public function access()
    {
        $this->onlyTop();
        abort_unless(LeadAccess::ready(), 404, 'Import database/db_changes_2026_11_28_lead_hub.sql first.');
        $staff = Admin::with('roles')->where(fn ($q) => $q->whereNull('status')->orWhere('status', 'active'))->orderBy('name')->get()
            ->reject(fn ($a) => LeadAccess::isTop($a))->values();
        $rows = DB::table('lead_pool_staff')->get();
        $access = [];
        foreach ($rows as $r) $access[$r->admin_id][$r->lead_pool_id] = (int) $r->auto_assign;
        return view('admin.lead_hub.access', [
            'staff' => $staff, 'pools' => LeadAccess::pools(), 'access' => $access, 'existingId' => LeadAccess::existingId(),
            'settings' => DB::table('lead_hub_settings')->pluck('value', 'key')->all(),
            'canEdit' => auth()->user()->can('lead-access-edit'),
        ]);
    }

    public function saveAccess(Request $request)
    {
        $this->onlyTop();
        abort_unless(LeadAccess::ready(), 404);
        $data = $request->validate([
            'access' => 'array', 'access.*' => 'array', 'auto' => 'array', 'auto.*' => 'array',
            'mode' => 'array', 'mode.*' => 'in:manual,round_robin', 'active' => 'array',
            'overdue_minutes' => 'required|integer|min:5|max:1440',
            'share_with_institutions' => 'nullable|boolean',
        ]);
        $pools = LeadAccess::pools();
        $staffIds = Admin::pluck('id')->map(fn ($v) => (int) $v)->all();

        DB::transaction(function () use ($data, $pools, $staffIds, $request) {
            $keep = DB::table('lead_pool_staff')->get()->keyBy(fn ($r) => $r->lead_pool_id . ':' . $r->admin_id);
            DB::table('lead_pool_staff')->delete();
            $rows = [];
            foreach (($data['access'] ?? []) as $adminId => $poolIds) {
                if (!in_array((int) $adminId, $staffIds, true)) continue;
                foreach (array_keys($poolIds) as $poolId) {
                    if (!$pools->has((int) $poolId)) continue;
                    $old = $keep->get($poolId . ':' . $adminId);
                    $rows[] = ['lead_pool_id' => (int) $poolId, 'admin_id' => (int) $adminId,
                        'auto_assign' => !empty($data['auto'][$adminId][$poolId]) ? 1 : 0,
                        'last_assigned_at' => $old->last_assigned_at ?? null, 'created_at' => $old->created_at ?? now(), 'updated_at' => now()];
                }
            }
            foreach (array_chunk($rows, 500) as $chunk) DB::table('lead_pool_staff')->insert($chunk);
            foreach ($pools as $p) {
                DB::table('lead_pools')->where('id', $p->id)->update([
                    'assign_mode' => $data['mode'][$p->id] ?? 'manual',
                    'is_active' => isset($data['active'][$p->id]) ? 1 : 0,
                    'updated_at' => now(),
                ]);
            }
            foreach (['overdue_minutes' => (string) (int) $data['overdue_minutes'], 'share_with_institutions' => $request->boolean('share_with_institutions') ? '1' : '0'] as $k => $v) {
                DB::table('lead_hub_settings')->updateOrInsert(['key' => $k], ['value' => $v, 'updated_at' => now()]);
            }
        });
        // the website reads these settings (2-minute cache there)
        return redirect()->route('admin.lead-hub.access')->with('success', 'Lead access and settings saved.');
    }
}
