<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Support\Calling\LeadReferences;
use App\Support\Leads\LeadAccess;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * 30 Nov 2026 (owner): student references and referral commission. Callers save references (laptop call form, phone
 * app); everyone sees the references in their scope; admins mark admissions, set the commission (within the caps) and
 * send it to Accounts as a draft supplier bill. See App\Support\Calling\LeadReferences.
 */
class LeadReferenceController extends Controller
{
    private function ready(): void
    {
        abort_unless(LeadReferences::ready(), 404, 'Import database/db_changes_2026_11_30_lead_references.sql first.');
    }

    private function manager(): void
    {
        $this->ready();
        abort_unless(LeadReferences::canManage(auth()->user()), 403, 'Only admins set admissions and commissions.');
    }

    private function reply(Request $r, bool $ok, string $msg, array $extra = [])
    {
        if ($r->expectsJson()) return response()->json(['ok' => $ok, 'message' => $msg] + $extra, $ok ? 200 : 422);
        return back()->with($ok ? 'success' : 'error', $msg);
    }

    public function index(Request $request)
    {
        $this->ready();
        $me = auth()->user();
        $ids = LeadReferences::scopeIds($me);
        $q = LeadReferences::base()->when($ids !== null, fn ($w) => $w->whereIn('r.added_by', $ids))->orderByDesc('r.id');
        if ($t = trim((string) $request->input('q'))) {
            $ten = \App\Support\Phone::ten($t);
            $q->where(fn ($w) => $w->where('r.name', 'like', "%$t%")->orWhere('s.name', 'like', "%$t%")->when($ten, fn ($x) => $x->orWhere('r.phone10', $ten)));
        }
        if (array_key_exists((string) $request->input('status'), LeadReferences::STATUS)) $q->where('r.status', $request->input('status'));
        match ((string) $request->input('commission')) {
            'pending' => $q->where('r.status', 'admitted')->where('r.commission_status', '<>', 'billed'),
            'accounts' => $q->where('r.commission_status', 'billed')->where(fn ($w) => $w->whereNull('b.payment_status')->orWhere('b.payment_status', '<>', 'paid')),
            'paid' => $q->where('r.commission_status', 'billed')->where('b.payment_status', 'paid'),
            default => null,
        };
        if ($request->filled('staff')) $q->where('r.added_by', (int) $request->input('staff'));
        if ($request->filled('from')) $q->where('r.created_at', '>=', rescue(fn () => Carbon::parse($request->input('from'))->startOfDay(), now()->subYears(5), false));
        if ($request->filled('to')) $q->where('r.created_at', '<=', rescue(fn () => Carbon::parse($request->input('to'))->endOfDay(), now(), false));

        $totals = DB::table('lead_references as r')->leftJoin('vendor_bills as b', 'b.id', '=', 'r.vendor_bill_id')
            ->when($ids !== null, fn ($w) => $w->whereIn('r.added_by', $ids))
            ->selectRaw("COUNT(*) total, SUM(r.was_existing = 0) new_leads, SUM(r.status = 'admitted') admitted,
                SUM(CASE WHEN r.status = 'admitted' AND r.commission_status <> 'billed' THEN r.commission_amount ELSE 0 END) pending_amount,
                SUM(CASE WHEN r.commission_status = 'billed' AND b.payment_status = 'paid' THEN r.commission_amount ELSE 0 END) paid_amount,
                SUM(CASE WHEN r.commission_status = 'billed' AND (b.payment_status IS NULL OR b.payment_status <> 'paid') THEN r.commission_amount ELSE 0 END) accounts_amount")
            ->first();
        $staff = DB::table('admin')->whereIn('id', DB::table('lead_references')->when($ids !== null, fn ($w) => $w->whereIn('added_by', $ids))->distinct()->pluck('added_by'))->orderBy('name')->get(['id', 'name']);

        return view('admin.calling_app.references', [
            'rows' => $q->paginate(30)->withQueryString(), 'totals' => $totals, 'staff' => $staff,
            'canManage' => LeadReferences::canManage($me), 'f' => $request->only(['q', 'status', 'commission', 'staff', 'from', 'to']),
        ]);
    }

    /** a caller saves a reference the student gave (laptop call form / phone app) */
    public function store(Request $request, int $customer)
    {
        $this->ready();
        $me = auth()->user();
        if (!LeadAccess::canSee($me, $customer)) return $this->reply($request, false, 'You cannot add references for this student.');
        [$ok, $msg, $id] = LeadReferences::save($customer, $request->all(), $me);
        if (!$request->expectsJson() && $ok && $request->input('back') === 'mobile') {
            return redirect()->route('admin.mobile.lead', ['id' => $customer, 'saved' => 1, 'note' => $msg]);
        }
        return $this->reply($request, $ok, $msg, ['id' => $id]);
    }

    /** universities (any type) for the admission / cap pickers */
    public function orgs(Request $request)
    {
        $this->ready();
        $t = trim((string) $request->input('q'));
        $rows = DB::table('organisations')->where('status', 1)
            ->when($t !== '', fn ($q) => $q->where('name', 'like', '%' . $t . '%'))
            ->when($t === '', fn ($q) => $q->whereIn('id', DB::table('referral_commission_caps')->distinct()->pluck('organisation_id')))
            ->orderByRaw('name LIKE ? DESC', [$t . '%'])->orderBy('name')->limit(25)->get(['id', 'name']);
        return response()->json($rows->map(fn ($o) => ['id' => (int) $o->id, 'name' => \App\Support\CallingApp\Shares::tidyName($o->name)]));
    }

    /** a university's courses with their caps */
    public function courses(Request $request)
    {
        $this->ready();
        $org = (int) $request->input('org');
        $caps = DB::table('referral_commission_caps')->where('organisation_id', $org)->pluck('max_amount', 'course_id');
        $rows = DB::table('organisation_courses as oc')->leftJoin('courses as c', 'c.id', '=', 'oc.course_id')
            ->where('oc.organisation_id', $org)->where('oc.status', 1)->orderBy('oc.sort_order')->orderBy('oc.academic_unit_name')->limit(800)
            ->get(['oc.id', 'oc.academic_unit_name', 'c.name as course_name', 'oc.mode']);
        return response()->json([
            'org_cap' => isset($caps[0]) ? (float) $caps[0] : null,
            'courses' => $rows->map(fn ($r) => ['id' => (int) $r->id, 'title' => \App\Support\CallingApp\Shares::courseTitle($r->academic_unit_name, $r->course_name),
                'mode' => $r->mode, 'cap' => LeadReferences::capFor($org, (int) $r->id), 'own_cap' => isset($caps[$r->id]) ? (float) $caps[$r->id] : null])->values(),
        ]);
    }

    public function admit(Request $request, int $reference)
    {
        $this->manager();
        $d = $request->validate(['org_id' => 'required|integer', 'course_id' => 'nullable|integer', 'amount' => 'nullable|numeric|min:0|max:10000000']);
        $err = LeadReferences::admit($reference, (int) $d['org_id'], !empty($d['course_id']) ? (int) $d['course_id'] : null, isset($d['amount']) && $d['amount'] !== '' ? (float) $d['amount'] : null, auth()->user());
        return $this->reply($request, !$err, $err ?: 'Saved as admitted.');
    }

    public function notEligible(Request $request, int $reference)
    {
        $this->manager();
        $err = LeadReferences::notEligible($reference, auth()->user());
        return $this->reply($request, !$err, $err ?: 'Marked not eligible for commission.');
    }

    public function reopen(Request $request, int $reference)
    {
        $this->manager();
        $err = LeadReferences::reopen($reference, auth()->user());
        return $this->reply($request, !$err, $err ?: 'Reference open again.');
    }

    public function bill(Request $request, int $reference)
    {
        $this->manager();
        [$billId, $err] = LeadReferences::sendToAccounts($reference, auth()->user());
        if ($err) return $this->reply($request, false, $err);
        return $this->reply($request, true, 'Draft bill made in Accounts. Accounts checks it (TDS if needed), posts and pays it.',
            ['bill_url' => route('admin.accounting.bills.show', $billId)]);
    }

    /** University- and course-wise maximum commission */
    public function caps(Request $request)
    {
        $this->manager();
        $org = $request->filled('org') ? DB::table('organisations')->where('id', (int) $request->input('org'))->first(['id', 'name']) : null;
        $list = DB::table('referral_commission_caps as k')->join('organisations as o', 'o.id', '=', 'k.organisation_id')
            ->groupBy('k.organisation_id', 'o.name')->orderBy('o.name')
            ->selectRaw('k.organisation_id, o.name, MAX(CASE WHEN k.course_id = 0 THEN k.max_amount END) org_cap, SUM(k.course_id <> 0) course_caps, MAX(k.updated_at) updated_at')->get();
        return view('admin.calling_app.commission_caps', ['org' => $org, 'list' => $list]);
    }

    public function saveCaps(Request $request)
    {
        $this->manager();
        $d = $request->validate(['org_id' => 'required|integer|exists:organisations,id', 'caps' => 'array', 'caps.*' => 'nullable|numeric|min:0|max:10000000']);
        $org = (int) $d['org_id'];
        $valid = DB::table('organisation_courses')->where('organisation_id', $org)->pluck('id')->map(fn ($v) => (int) $v)->flip();
        $n = 0;
        DB::transaction(function () use ($d, $org, $valid, &$n) {
            foreach ($d['caps'] ?? [] as $course => $amount) {
                $course = (int) $course;
                if ($course !== 0 && !isset($valid[$course])) continue;
                $key = ['organisation_id' => $org, 'course_id' => $course];
                if ($amount === null || $amount === '') {
                    $n += DB::table('referral_commission_caps')->where($key)->delete();
                    continue;
                }
                $old = DB::table('referral_commission_caps')->where($key)->value('max_amount');
                if ($old !== null && (float) $old === (float) $amount) continue;
                DB::table('referral_commission_caps')->updateOrInsert($key, ['max_amount' => round((float) $amount, 2), 'updated_by' => auth()->id(), 'updated_at' => now()] + ($old === null ? ['created_at' => now()] : []));
                $n++;
            }
        });
        return redirect()->route('admin.calling-app.commission-caps', ['org' => $org])->with('success', $n ? "Saved ({$n} change" . ($n > 1 ? 's' : '') . ').' : 'Nothing changed.');
    }
}
