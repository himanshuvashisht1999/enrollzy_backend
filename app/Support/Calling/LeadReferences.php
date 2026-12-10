<?php

namespace App\Support\Calling;

use App\Models\Admin;
use App\Support\Leads\LeadAccess;
use App\Support\Phone;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/**
 * Student references (30 Nov 2026, owner). On a call a student gives a reference: name + number (required), D.o.b,
 * email, place, graduation course + college, course interested in (optional). The referred person becomes a normal lead
 * (users row, source "Reference", assigned to the caller who saved it) or, when the number is already in the CRM, the
 * reference is linked to that student (never two students with one number).
 *
 * Commission: when the referred student takes admission, an admin marks the reference "Admitted" at a university +
 * course and sets the commission (at most the cap of that course, else of that university: referral_commission_caps).
 * "Send to Accounts" makes a draft supplier bill (Accounts > Bills) for the student who referred (a vendor of type
 * "Student referral"); Accounts posts and pays it there, and the reference shows Paid when the bill is paid.
 */
class LeadReferences
{
    public const STATUS = ['open' => 'Open', 'admitted' => 'Admitted', 'not_eligible' => 'Not eligible'];

    public static function ready(): bool
    {
        return Schema::hasTable('lead_references');
    }

    /** who may set admissions, commissions and caps */
    public static function canManage($u): bool
    {
        return $u && LeadAccess::isTop($u);
    }

    /** staff ids whose references this person sees (caller: own; team lead / manager: team; admin: null = all) */
    public static function scopeIds(Admin $u): ?array
    {
        if (LeadAccess::isTop($u)) return null;
        return rescue(fn () => app(\App\Support\CallingApp\MobileData::class)->scope($u), [$u->id], false) ?: [$u->id];
    }

    /** clean the form values; returns [data, error|null] */
    public static function clean(array $in): array
    {
        $t = fn ($k, $n = 255) => ($v = trim(strip_tags((string) ($in[$k] ?? '')))) !== '' ? mb_substr(preg_replace('/\s+/', ' ', $v), 0, $n) : null;
        $name = $t('name');
        if (!$name) return [null, 'Please enter the name.'];
        $ten = Phone::ten($in['phone'] ?? '');
        if (!$ten) return [null, 'Please enter a valid 10-digit mobile number.'];
        $email = $t('email');
        if ($email && !filter_var($email, FILTER_VALIDATE_EMAIL)) return [null, 'The email does not look right.'];
        $dob = null;
        if ($t('dob')) {
            $dob = rescue(fn () => Carbon::parse($t('dob'))->format('Y-m-d'), null, false);
            if (!$dob || $dob > now()->format('Y-m-d') || $dob < '1940-01-01') return [null, 'The date of birth does not look right.'];
        }
        return [[
            // "PREM KUMAR" / "prem kumar" -> "Prem Kumar"; mixed case as typed
            'name' => (mb_strtoupper($name) === $name || mb_strtolower($name) === $name) ? Str::title(mb_strtolower($name)) : $name,
            'phone10' => $ten, 'dob' => $dob, 'email' => $email ? mb_strtolower($email) : null, 'place' => $t('place'),
            'grad_course' => $t('grad_course'), 'grad_college' => $t('grad_college'), 'course_interest' => $t('course_interest'),
            'note' => $t('note', 500),
        ], null];
    }

    /**
     * save a reference given by $referrerId; returns [ok, message, referenceId]. The new lead is assigned to the caller.
     */
    public static function save(int $referrerId, array $in, Admin $by): array
    {
        [$d, $err] = self::clean($in);
        if ($err) return [false, $err, null];
        $referrer = DB::table('users')->where('id', $referrerId)->whereNull('deleted_at')->first();
        if (!$referrer) return [false, 'Student not found.', null];
        if (Phone::ten($referrer->phone ?? '') === $d['phone10'] || Phone::ten($referrer->mobile ?? '') === $d['phone10']) {
            return [false, 'That is the same student\'s own number.', null];
        }
        if (DB::table('lead_references')->where('referrer_id', $referrerId)->where('phone10', $d['phone10'])->exists()) {
            return [false, 'This reference is already saved for this student.', null];
        }

        return DB::transaction(function () use ($d, $referrer, $by) {
            $existing = Phone::owner($d['phone10']);
            $customerId = $existing->id ?? null;
            $msg = '';
            if (!$existing) {
                $customerId = self::createLead($d, $referrer, $by);
                $msg = 'Reference saved and added to your leads.';
            } else {
                $staff = DB::table('lead_assignments as la')->leftJoin('admin as a', 'a.id', '=', 'la.staff_id')
                    ->where('la.customer_id', $customerId)->orderByDesc('la.id')->value('a.name');
                $msg = 'Reference saved. This number is already in the CRM (' . ($existing->name ?: 'student') . ($staff ? ', with ' . $staff : '') . '), so no new lead was made.';
            }
            $id = DB::table('lead_references')->insertGetId($d + [
                'referrer_id' => $referrer->id, 'customer_id' => $customerId, 'was_existing' => $existing ? 1 : 0,
                'added_by' => $by->id, 'status' => 'open', 'commission_status' => 'none', 'created_at' => now(), 'updated_at' => now(),
            ]);
            self::log($referrer->id, $by->id, 'reference_given', 'Gave a reference: ' . $d['name'] . ($existing ? ' (already in the CRM)' : ''), ['reference_id' => $id, 'customer_id' => $customerId]);
            if ($customerId) {
                self::log($customerId, $by->id, 'reference_received', 'Referred by ' . trim((string) $referrer->name) . ' (customer #' . $referrer->id . ')', ['reference_id' => $id, 'referrer_id' => $referrer->id]);
            }
            return [true, $msg, $id];
        });
    }

    /** the referred person as a new student (same fields the CRM's Add customer form fills) + an enquiry in the Lead Hub */
    private static function createLead(array $d, object $referrer, Admin $by): int
    {
        $cols = array_flip(Schema::getColumnListing('users'));
        $row = array_intersect_key([
            'name' => $d['name'], 'phone' => $d['phone10'], 'mobile' => $d['phone10'], 'email' => $d['email'],
            'dob' => $d['dob'], 'city' => $d['place'], 'current_course_text' => $d['grad_course'], 'current_university_text' => $d['grad_college'],
            'interested_in_course' => $d['course_interest'], 'source' => 'Reference',
            'referred_by' => mb_substr(trim((string) $referrer->name) . ' (#' . $referrer->id . ')', 0, 255),
            // 2 Dec 2026: no category copied from the student who referred (it showed e.g. "BSC Passout 2026" on an MBA lead)
            'category_id' => null, 'lead_quality_id' => null,
            'organization_id' => $by->organization_id ?? ($referrer->organization_id ?? null),
            'role' => 'user', 'status' => 'active', 'remarks' => $d['note'], 'created_at' => now(), 'updated_at' => now(),
        ], $cols);
        $customerId = DB::table('users')->insertGetId($row);
        DB::table('lead_assignments')->insert(['customer_id' => $customerId, 'staff_id' => $by->id, 'assigned_by' => $by->id, 'is_reassigned' => 0, 'created_at' => now(), 'updated_at' => now()]);
        self::log($customerId, $by->id, 'assigned', 'Lead assigned to ' . $by->name . ' (reference from ' . trim((string) $referrer->name) . ')', ['new_staff_id' => $by->id]);

        // the Lead Hub lists every lead that came in (source "Student reference")
        if (Schema::hasColumn('leads', 'source') && Schema::hasColumn('leads', 'customer_id')) {
            $lead = array_intersect_key([
                'name' => $d['name'], 'email' => (string) ($d['email'] ?? ''), 'phone' => $d['phone10'], 'phone10' => $d['phone10'],
                'subject' => 'Reference from ' . trim((string) $referrer->name), 'type' => 'Student',
                'message' => trim(implode("\n", array_filter([
                    $d['course_interest'] ? 'Course interested in: ' . $d['course_interest'] : null,
                    $d['grad_course'] || $d['grad_college'] ? 'Graduation: ' . trim($d['grad_course'] . ($d['grad_college'] ? ' - ' . $d['grad_college'] : '')) : null,
                    $d['place'] ? 'Place: ' . $d['place'] : null, $d['note'],
                ]))), 'status' => 'new', 'source' => 'reference', 'customer_id' => $customerId, 'lead_pool_id' => null,
                'is_new_student' => 1, 'created_at' => now(), 'updated_at' => now(),
            ], array_flip(Schema::getColumnListing('leads')));
            DB::table('leads')->insert($lead);
        }
        return $customerId;
    }

    private static function log(int $customerId, int $adminId, string $type, string $text, array $props = []): void
    {
        rescue(fn () => \App\Models\LeadActivityLog::create(['customer_id' => $customerId, 'admin_id' => $adminId, 'action_type' => $type, 'description' => $text, 'properties' => $props]), null, false);
    }

    // ------------------------------------------------------------------ lists

    public static function base()
    {
        return DB::table('lead_references as r')
            ->leftJoin('users as s', 's.id', '=', 'r.referrer_id')
            ->leftJoin('admin as a', 'a.id', '=', 'r.added_by')
            ->leftJoin('organisations as o', 'o.id', '=', 'r.admitted_org_id')
            ->leftJoin('organisation_courses as oc', 'oc.id', '=', 'r.admitted_course_id')
            ->leftJoin('courses as c', 'c.id', '=', 'oc.course_id')
            ->leftJoin('vendor_bills as b', 'b.id', '=', 'r.vendor_bill_id')
            ->select(['r.*', 's.name as referrer_name', 'a.name as staff_name', 'o.name as org_name', 'oc.academic_unit_name', 'c.name as course_name',
                'b.bill_number', 'b.status as bill_status', 'b.payment_status as bill_payment', 'b.deleted_at as bill_deleted'])
            ->selectRaw('(SELECT cs.name FROM calling_histories h JOIN calling_status cs ON cs.id = h.reason WHERE h.user_id = r.customer_id ORDER BY h.id DESC LIMIT 1) AS last_status');
    }

    /** references given by a student (lead page) */
    public static function givenBy(int $customerId)
    {
        return self::ready() ? self::base()->where('r.referrer_id', $customerId)->orderByDesc('r.id')->limit(20)->get() : collect();
    }

    /** who referred this student */
    public static function referredBy(int $customerId)
    {
        return self::ready() ? self::base()->where('r.customer_id', $customerId)->orderBy('r.id')->get() : collect();
    }

    /** a commission state everyone understands */
    public static function commissionLabel(object $r): array
    {
        if ($r->status === 'not_eligible') return ['Not eligible', 'grey'];
        if ($r->commission_status === 'billed' && $r->vendor_bill_id && !$r->bill_deleted && $r->bill_status !== 'cancelled') {
            return match ($r->bill_payment) {
                'paid' => ['Paid', 'ok'], 'partially_paid' => ['Part paid', 'warn'],
                default => [$r->bill_status === 'posted' ? 'Bill posted, to pay' : 'Sent to Accounts', 'brand'],
            };
        }
        if ($r->commission_status === 'billed') return ['Bill cancelled in Accounts', 'bad'];
        if ($r->status === 'admitted') return ['Commission pending', 'warn'];
        return ['No admission yet', 'grey'];
    }

    public static function courseTitle(object $r): string
    {
        return ($r->academic_unit_name ?? null) || ($r->course_name ?? null)
            ? \App\Support\CallingApp\Shares::courseTitle($r->academic_unit_name ?? null, $r->course_name ?? null) : '';
    }

    // ------------------------------------------------------------------ commission

    /** the maximum commission for a course of a university: the course's own cap, else the university's, else null */
    public static function capFor(?int $orgId, ?int $courseId): ?float
    {
        if (!$orgId || !Schema::hasTable('referral_commission_caps')) return null;
        $caps = DB::table('referral_commission_caps')->where('organisation_id', $orgId)->whereIn('course_id', array_filter([0, (int) $courseId], fn ($v) => $v !== null))->pluck('max_amount', 'course_id');
        if ($courseId && isset($caps[$courseId])) return (float) $caps[$courseId];
        return isset($caps[0]) ? (float) $caps[0] : null;
    }

    /** mark admitted (or change it) with the commission; returns error|null */
    public static function admit(int $id, int $orgId, ?int $courseId, ?float $amount, Admin $by): ?string
    {
        $r = DB::table('lead_references')->where('id', $id)->first();
        if (!$r) return 'Reference not found.';
        if ($r->commission_status === 'billed') return 'The commission is already in Accounts. Cancel that bill first.';
        if (!DB::table('organisations')->where('id', $orgId)->exists()) return 'Pick the university.';
        if ($courseId && !DB::table('organisation_courses')->where('id', $courseId)->where('organisation_id', $orgId)->exists()) return 'That course is not of this university.';
        $cap = self::capFor($orgId, $courseId);
        if ($amount !== null && $amount < 0) return 'The commission cannot be below 0.';
        if ($amount !== null && $cap !== null && $amount > $cap + 0.001) return 'The commission is above the cap for this course (Rs ' . number_format($cap) . ').';
        DB::table('lead_references')->where('id', $id)->update([
            'status' => 'admitted', 'admitted_org_id' => $orgId, 'admitted_course_id' => $courseId, 'admitted_at' => $r->admitted_at ?: now(),
            'commission_cap' => $cap, 'commission_amount' => $amount, 'commission_status' => $amount ? 'pending' : 'none',
            'decided_by' => $by->id, 'decided_at' => now(), 'updated_at' => now(),
        ]);
        self::log($r->referrer_id, $by->id, 'reference_admitted', 'Reference ' . $r->name . ' took admission' . ($amount ? '; commission Rs ' . number_format($amount) : ''), ['reference_id' => $id]);
        return null;
    }

    public static function notEligible(int $id, Admin $by): ?string
    {
        $r = DB::table('lead_references')->where('id', $id)->first();
        if (!$r) return 'Reference not found.';
        if ($r->commission_status === 'billed') return 'The commission is already in Accounts. Cancel that bill first.';
        DB::table('lead_references')->where('id', $id)->update(['status' => 'not_eligible', 'commission_status' => 'cancelled', 'decided_by' => $by->id, 'decided_at' => now(), 'updated_at' => now()]);
        return null;
    }

    public static function reopen(int $id, Admin $by): ?string
    {
        $r = DB::table('lead_references')->where('id', $id)->first();
        if (!$r) return 'Reference not found.';
        if ($r->commission_status === 'billed' && $r->vendor_bill_id && DB::table('vendor_bills')->where('id', $r->vendor_bill_id)->whereNull('deleted_at')->where('status', '<>', 'cancelled')->exists()) {
            return 'The commission bill is still in Accounts. Cancel or delete it there first.';
        }
        DB::table('lead_references')->where('id', $id)->update(['status' => 'open', 'admitted_org_id' => null, 'admitted_course_id' => null, 'admitted_at' => null,
            'commission_cap' => null, 'commission_amount' => null, 'commission_status' => 'none', 'vendor_bill_id' => null, 'decided_by' => $by->id, 'decided_at' => now(), 'updated_at' => now()]);
        return null;
    }

    /**
     * Accounts payable: the student who referred becomes a vendor ("Student referral") and gets a DRAFT supplier bill
     * for the commission (expense account "Commission ..."). Accounts checks it, adds TDS if needed, posts and pays it.
     * Returns [billId|null, error|null].
     */
    public static function sendToAccounts(int $id, Admin $by): array
    {
        $r = self::base()->where('r.id', $id)->first();
        if (!$r) return [null, 'Reference not found.'];
        if ($r->status !== 'admitted' || !$r->commission_amount || $r->commission_amount <= 0) return [null, 'Mark it admitted with a commission amount first.'];
        if ($r->commission_status === 'billed' && $r->vendor_bill_id && !$r->bill_deleted && $r->bill_status !== 'cancelled') return [null, 'Already in Accounts as ' . $r->bill_number . '.'];
        if (!Schema::hasTable('vendor_bills') || !Schema::hasTable('parties')) return [null, 'Accounts is not set up.'];
        $student = DB::table('users')->where('id', $r->referrer_id)->first();
        if (!$student) return [null, 'The student who referred is not in the CRM any more.'];

        $billId = DB::transaction(function () use ($r, $student, $by) {
            $ten = Phone::ten($student->phone ?? '') ?? Phone::ten($student->mobile ?? '');
            $typeId = Schema::hasTable('vendor_types') ? DB::table('vendor_types')->where('name', 'Student referral')->value('id') : null;
            $party = $r->party_id ? \App\Models\Accounting\Party::find($r->party_id) : null;
            if (!$party && $ten) $party = \App\Models\Accounting\Party::where('is_vendor', true)->where('phone', $ten)->first();
            if (!$party) {
                $party = \App\Models\Accounting\Party::create(array_filter([
                    'organization_id' => $by->organization_id ?? null, 'party_type' => 'vendor', 'vendor_type_id' => $typeId,
                    'name' => \App\Support\CallingApp\MobileData::nice(trim((string) $student->name)) ?: 'Student #' . $student->id, 'phone' => $ten, 'email' => $student->email ?: null,
                    'state' => $student->state ?: null, 'is_vendor' => true, 'status' => 'active',
                ], fn ($v) => $v !== null));
            }
            $amount = round((float) $r->commission_amount, 2);
            $account = DB::table('chart_of_accounts')->where('account_type', 'expense')->where('is_active', 1)
                ->where(fn ($q) => $q->where('name', 'like', '%referral%')->orWhere('name', 'like', '%commission%'))->orderBy('account_code')->value('id');
            $number = app(\App\Services\Accounting\AccountingEngineService::class)->generateNumber('BILL', 'vendor_bills', 'bill_number');
            $what = self::courseTitle($r) ?: 'admission';
            $bill = \App\Models\Accounting\VendorBill::create([
                'bill_number' => $number, 'vendor_bill_ref' => 'REF-' . $r->id, 'party_id' => $party->id,
                'bill_date' => now()->toDateString(), 'due_date' => now()->addDays(15)->toDateString(),
                'subtotal' => $amount, 'cgst_amount' => 0, 'sgst_amount' => 0, 'igst_amount' => 0, 'total_tax' => 0,
                'tds_rate_id' => null, 'tds_rate' => 0, 'tds_amount' => 0, 'total_amount' => $amount, 'net_payable' => $amount,
                'paid_amount' => 0, 'balance_due' => $amount, 'payment_status' => 'unpaid', 'status' => 'draft',
                'notes' => 'Referral commission (CRM reference #' . $r->id . '): ' . $r->name . ' took admission at ' . ($r->org_name ?: 'the university') . ' - ' . $what . '. Added by ' . ($r->staff_name ?: 'staff') . '.',
                'created_by' => $by->id,
            ]);
            $bill->items()->create([
                'item_name' => 'Referral commission - ' . $r->name, 'description' => trim(($r->org_name ?: '') . ' · ' . $what, ' ·'),
                'hsn_sac' => null, 'quantity' => 1, 'unit_price' => $amount, 'taxable_amount' => $amount, 'tax_rate_id' => null, 'gst_rate' => 0,
                'cgst_amount' => 0, 'sgst_amount' => 0, 'igst_amount' => 0, 'total_amount' => $amount, 'expense_account_id' => $account,
            ]);
            DB::table('lead_references')->where('id', $r->id)->update(['commission_status' => 'billed', 'party_id' => $party->id, 'vendor_bill_id' => $bill->id, 'decided_by' => $by->id, 'decided_at' => now(), 'updated_at' => now()]);
            self::log($r->referrer_id, $by->id, 'reference_commission', 'Referral commission Rs ' . number_format($amount) . ' sent to Accounts (' . $number . ')', ['reference_id' => $r->id, 'vendor_bill_id' => $bill->id]);
            return $bill->id;
        });
        return [$billId, null];
    }
}
