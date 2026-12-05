<?php

namespace App\Support\CallingApp;

use App\Models\Admin;
use App\Models\CallingDevice;
use App\Models\CallRequest;
use App\Models\LeadShare;
use App\Support\Leads\LeadAccess;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * 30 Nov 2026: "Send details" - the caller picks courses / scholarships / a link for a student; the CRM makes a personal
 * page (enrollzy.com/d/{code}) and asks the caller's phone (Calling App 1.1+) to text the link from its SIM. The number
 * never reaches the browser. The website shows the page and records opens and clicks (lead_share_events).
 */
class Shares
{
    public const APP_MIN = '1.1'; // first app version that can send SMS jobs

    public static function ready(): bool
    {
        return CallingApp::ready() && \Illuminate\Support\Facades\Schema::hasTable('lead_shares');
    }

    /** may this staff member send details to this student? (own leads; admins any) */
    public static function canShare(Admin $u, int $customerId): bool
    {
        if (!LeadAccess::canSee($u, $customerId)) return false;
        if (LeadAccess::isTop($u)) return true;
        return DB::table('lead_assignments')->where('customer_id', $customerId)->where('staff_id', $u->id)->exists();
    }

    /** the phone that will send the SMS, or why it can't */
    public static function sender(Admin $u): array
    {
        $device = CallingApp::activeDevice($u->id);
        if (!$device) return [null, 'Link your phone first (CRM > Calling App) - the SMS goes out from your phone.'];
        if (version_compare((string) $device->app_version, self::APP_MIN, '<')) {
            return [null, 'Update the Enrollzy Calling app on your phone (CRM > Calling App > Download the app) - version ' . self::APP_MIN . ' sends these SMS.'];
        }
        if (!$device->isOnline()) return [null, 'Your phone is offline. Open the Enrollzy Calling app.'];
        $limit = (int) CallingApp::setting('sms_daily_limit') ?: 80;
        $today = CallRequest::where('admin_id', $u->id)->where('kind', 'sms')->whereIn('status', ['pending', 'picked', 'done'])
            ->where('created_at', '>=', now()->startOfDay())->count();
        if ($today >= $limit) return [null, "You have sent {$limit} details SMS today (the daily limit)."];
        return [$device, null];
    }

    public static function newCode(): string
    {
        do { $c = Str::random(7); } while (!preg_match('/^[A-Za-z0-9]{7}$/', $c) || LeadShare::where('code', $c)->exists());
        return $c;
    }

    /** make the page and (when the phone can) queue the SMS; returns [share, smsError|null] */
    public static function create(Admin $u, int $customerId, array $items, ?string $note): array
    {
        $student = DB::table('users')->where('id', $customerId)->first(['name']);
        $first = Str::of(MobileData::nice($student->name ?? ''))->explode(' ')->first() ?: 'there';
        $sender = Str::of(MobileData::nice($u->name))->explode(' ')->first() ?: 'Enrollzy';
        $days = max(1, (int) CallingApp::setting('share_days') ?: 30);
        $share = LeadShare::create([
            'code' => self::newCode(), 'customer_id' => $customerId, 'admin_id' => $u->id,
            'items' => $items, 'note' => $note ? Str::limit(trim($note), 290, '') : null,
            'first_name' => Str::limit($first, 55, ''), 'sender_name' => Str::limit($sender, 55, ''),
            'expires_at' => now()->addDays($days),
        ]);
        [$device, $err] = self::sender($u);
        if ($device) {
            $req = CallRequest::create(['admin_id' => $u->id, 'customer_id' => $customerId, 'kind' => 'sms', 'status' => 'pending',
                'payload' => self::smsText($share)]);
            $share->update(['call_request_id' => $req->id]);
        }
        return [$share, $err];
    }

    /** 30 Nov 2026 (owner): the SMS names the organisation we call for ("Sonika from Chandigarh University"), else Enrollzy */
    public static function smsText(LeadShare $s): string
    {
        $from = trim((string) ($s->items['org_name'] ?? '')) ?: 'Enrollzy';
        return "Hi {$s->first_name}, {$s->sender_name} from {$from} here. Your course details: " . $s->url();
    }

    // ------------------------------------------------------------ 30 Nov 2026: picker by organisation (owner)

    /** the course details a caller can tick (shown on the student's page only when the course has them) */
    public const DETAILS = [
        'fees' => 'Fees', 'duration' => 'Duration & mode', 'eligibility' => 'Eligibility', 'admission' => 'Admission process',
        'exams' => 'Entrance exams', 'seats' => 'Seats', 'curriculum' => 'Curriculum', 'placements' => 'Placements', 'career' => 'Career prospects',
    ];
    public const DEFAULT_DETAILS = ['fees', 'duration', 'eligibility', 'admission'];

    /** organisation types that have courses, University first (owner: University by default) */
    public static function orgTypes(): array
    {
        $order = [1 => 1, 2 => 2, 4 => 3, 3 => 4, 9 => 5];
        $labels = [3 => 'Coaching / Institute', 9 => 'E-learning'];
        $rows = DB::table('organisation_types as t')
            ->whereExists(fn ($q) => $q->from('organisations as o')->join('organisation_courses as oc', 'oc.organisation_id', '=', 'o.id')
                ->whereColumn('o.organisation_type_id', 't.id')->where('o.status', 1)->where('oc.status', 1))
            ->get(['t.id', 't.title']);
        return $rows->sortBy(fn ($t) => $order[$t->id] ?? 9)->map(fn ($t) => ['id' => (int) $t->id, 'title' => $labels[$t->id] ?? $t->title])->values()->all();
    }

    /** organisations of a type that have active courses (all of them; the screen filters as you type) */
    public static function orgs(int $type): array
    {
        return DB::table('organisations as o')->where('o.status', 1)->where('o.organisation_type_id', $type)
            ->whereExists(fn ($q) => $q->from('organisation_courses as oc')->whereColumn('oc.organisation_id', 'o.id')->where('oc.status', 1))
            ->orderBy('o.name')->get(['o.id', 'o.name', 'o.short_name'])
            ->map(fn ($o) => ['id' => (int) $o->id, 'name' => self::tidyName((string) $o->name), 'short' => $o->short_name])->all();
    }

    /** an organisation's campuses that have courses */
    public static function campuses(int $org): array
    {
        return DB::table('campuses as c')->join('organisation_courses as oc', 'oc.campus_id', '=', 'c.id')
            ->where('c.organisation_id', $org)->where('oc.organisation_id', $org)->where('oc.status', 1)->whereNull('c.deleted_at')
            ->groupBy('c.id', 'c.campus_name', 'c.city')->orderBy('c.campus_name')
            ->selectRaw('c.id, c.campus_name AS name, c.city, COUNT(*) AS n')->get()
            ->map(fn ($c) => ['id' => $c->id, 'name' => $c->name, 'city' => $c->city, 'n' => (int) $c->n])->all();
    }

    /** departments (of a campus) that have courses */
    public static function departments(int $org, ?string $campus): array
    {
        return DB::table('departments as d')->join('organisation_courses as oc', 'oc.department_id', '=', 'd.id')
            ->where('oc.organisation_id', $org)->where('oc.status', 1)->whereNull('d.deleted_at')
            ->when($campus, fn ($q) => $q->where('oc.campus_id', $campus))
            ->groupBy('d.id', 'd.department_name')->orderBy('d.department_name')
            ->selectRaw('d.id, d.department_name AS name, COUNT(*) AS n')->get()
            ->map(fn ($d) => ['id' => $d->id, 'name' => $d->name, 'n' => (int) $d->n])->all();
    }

    /** the courses to pick, with which details each one has */
    public static function courses(int $org, ?string $campus, ?string $dept): array
    {
        // 2 Dec 2026: courses with no campus (online programmes belong to the whole university) show under every campus
        $rows = DB::table('organisation_courses as oc')->leftJoin('courses as c', 'c.id', '=', 'oc.course_id')
            ->where('oc.organisation_id', $org)->where('oc.status', 1)
            ->when($campus, fn ($q) => $q->where(fn ($w) => $w->where('oc.campus_id', $campus)->orWhereNull('oc.campus_id')))
            ->when($dept, fn ($q) => $q->where(fn ($w) => $w->where('oc.department_id', $dept)->orWhereNull('oc.department_id')))
            ->orderBy('oc.sort_order')->orderBy('oc.academic_unit_name')->limit(800)
            ->get(['oc.*', 'c.name as course_name']);
        $seats = self::seats($rows->pluck('id')->all());
        return $rows->map(fn ($r) => [
            'id' => (int) $r->id, 'title' => self::courseTitle($r->academic_unit_name, $r->course_name),
            'fee' => self::feeLabel($r->total_fees, $r->fees), 'mode' => $r->mode, 'duration' => $r->duration,
            'online' => self::isOnline($r->mode, $r->delivery_mode ?? null, $r->course_name), // Online / Regular switch (2 Dec 2026: the website's rule)
            'has' => array_keys(array_filter(self::detailValues($r, $seats[$r->id] ?? null), fn ($v) => $v !== null && $v !== '' && $v !== [])),
        ])->all();
    }

    /** approved seats per course (entity_approvals, entity_type course) */
    public static function seats(array $courseIds): array
    {
        if (!$courseIds || !\Illuminate\Support\Facades\Schema::hasTable('entity_approvals')) return [];
        return DB::table('entity_approvals')->where('entity_type', 'course')->whereIn('entity_id', $courseIds)->whereNotNull('sanctioned_intake')
            ->whereNull('deleted_at')->orderByDesc('academic_year')->get(['entity_id', 'sanctioned_intake'])
            ->unique('entity_id')->pluck('sanctioned_intake', 'entity_id')->all();
    }

    /** a course's value for each detail (null = not available); the website shows the same fields */
    public static function detailValues(object $r, $seats = null): array
    {
        $txt = fn ($v) => ($t = trim(strip_tags((string) $v))) !== '' ? $t : null;
        $exams = json_decode((string) ($r->entrance_exam_ids ?? ''), true);
        return [
            'fees' => ($r->total_fees ?? 0) > 0 || $txt($r->fees ?? null) || $txt($r->fees_structure ?? null) ? 1 : null,
            'duration' => ($r->duration ?? '') !== '' || ($r->mode ?? '') !== '' ? 1 : null,
            'eligibility' => $txt($r->eligibility ?? null),
            'admission' => $txt($r->admission_process ?? null),
            'exams' => (is_array($exams) && $exams) || !empty($r->entrance_exam_id) || $txt($r->entrance_exam_category ?? null) ? 1 : null,
            'seats' => $seats,
            'curriculum' => $txt($r->curriculum ?? null),
            'placements' => $txt($r->placement_details ?? null),
            'career' => $txt($r->career_prospects ?? null),
        ];
    }

    /** the name the SMS and page use: the full name, or the short one when the full one is very long */
    public static function orgName(int $org): ?string
    {
        $o = DB::table('organisations')->where('id', $org)->first(['name', 'short_name']);
        if (!$o) return null;
        return self::tidyName(mb_strlen((string) $o->name) > 45 && trim((string) $o->short_name) !== '' ? trim($o->short_name) : trim((string) $o->name));
    }

    /** tidy capitals: "Chandigarh university" -> "Chandigarh University" (acronyms like IIT stay) */
    public static function tidyName(string $name): string
    {
        $name = MobileData::nice($name);
        return preg_replace_callback('/\b(\p{Ll})(\p{L}*)/u', fn ($m) => in_array($m[0], ['of', 'and', 'for', 'the', 'in', 'at', 'de'], true) ? $m[0] : mb_strtoupper($m[1]) . $m[2], $name);
    }

    /** where the picker starts: the organisation from the student's last call / programme of interest */
    public static function startOrg(int $customerId): ?object
    {
        $h = DB::table('calling_histories')->where('user_id', $customerId)->whereNotNull('university_id')->orderByDesc('id')->value('university_id');
        $u = DB::table('users')->where('id', $customerId)->value('interested_in_ids');
        $ids = array_filter(array_merge([$h], (array) json_decode((string) $u, true)), fn ($v) => is_numeric($v));
        foreach ($ids as $id) {
            $o = DB::table('organisations')->where('id', (int) $id)->where('status', 1)->first(['id', 'name', 'organisation_type_id']);
            if ($o && DB::table('organisation_courses')->where('organisation_id', $o->id)->where('status', 1)->exists()) return $o;
        }
        return null;
    }

    /** course search for the picker: title, university, fee */
    public static function searchCourses(string $q, array $orgIds = [], int $limit = 20): array
    {
        $q = trim($q);
        $rows = DB::table('organisation_courses as oc')
            ->join('organisations as o', 'o.id', '=', 'oc.organisation_id')
            ->leftJoin('courses as c', 'c.id', '=', 'oc.course_id')
            ->where('oc.status', 1)->where('o.status', 1)
            ->when($orgIds, fn ($w) => $w->whereIn('oc.organisation_id', $orgIds))
            ->when($q !== '', function ($w) use ($q) {
                foreach (preg_split('/\s+/', $q) as $word) {
                    $w->where(fn ($x) => $x->where('o.name', 'like', "%{$word}%")->orWhere('o.short_name', 'like', "%{$word}%")
                        ->orWhere('c.name', 'like', "%{$word}%")->orWhere('oc.academic_unit_name', 'like', "%{$word}%"));
                }
            })
            ->orderByRaw('oc.total_fees IS NULL')->orderBy('o.name')
            ->limit($limit)
            ->get(['oc.id', 'oc.academic_unit_name', 'c.name as course', 'o.name as org', 'oc.total_fees', 'oc.fees', 'oc.mode']);
        return $rows->map(fn ($r) => [
            'id' => (int) $r->id,
            'title' => self::courseTitle($r->academic_unit_name, $r->course),
            'org' => $r->org,
            'fee' => self::feeLabel($r->total_fees, $r->fees),
            'mode' => $r->mode,
        ])->all();
    }

    public static function searchScholarships(string $q, int $limit = 10): array
    {
        return DB::table('scholarships')->where('status', 1)
            ->when(trim($q) !== '', fn ($w) => $w->where(fn ($x) => $x->where('title', 'like', '%' . trim($q) . '%')->orWhere('short_name', 'like', '%' . trim($q) . '%')))
            ->orderByDesc('featured')->orderBy('title')->limit($limit)
            ->get(['id', 'title', 'max_amount', 'amount_prefix', 'amount_suffix'])
            ->map(fn ($s) => ['id' => (int) $s->id, 'title' => $s->title,
                'amount' => $s->max_amount ? trim(($s->amount_prefix ?: '₹') . ' ' . $s->max_amount . ' ' . ($s->amount_suffix ?? '')) : null])->all();
    }

    /** courses to suggest: the university / course from this student's last call, and what they were interested in */
    public static function suggestions(int $customerId): array
    {
        $h = DB::table('calling_histories')->where('user_id', $customerId)->whereNotNull('university_id')->orderByDesc('id')->first(['university_id', 'course_id']);
        $u = DB::table('users')->where('id', $customerId)->first(['interested_in_ids']);
        $orgs = array_filter(array_merge([$h->university_id ?? null], (array) json_decode((string) ($u->interested_in_ids ?? '[]'), true)), fn ($v) => is_numeric($v));
        if (!$orgs) return [];
        $list = self::searchCourses('', array_map('intval', array_unique($orgs)), 8);
        if (!empty($h->course_id)) {
            $match = DB::table('organisation_courses')->where('organisation_id', $h->university_id)->where('course_id', $h->course_id)->pluck('id')->map(fn ($i) => (int) $i)->all();
            usort($list, fn ($a, $b) => in_array($b['id'], $match, true) <=> in_array($a['id'], $match, true));
        }
        return $list;
    }

    public static function courseTitle(?string $unit, ?string $course): string
    {
        return trim((string) ($unit ?: $course)) ?: 'Course';
    }

    /** 2 Dec 2026: fully online? Same rule as the website (enrollzy_frontend App\Support\Online\OnlineData::isOnline) */
    public static function isOnline(?string $mode, ?string $delivery, ?string $courseName): bool
    {
        if (preg_match('/^\s*(100%\s*)?online\b/i', (string) $mode) || preg_match('/^\s*(100%\s*)?online\b/i', (string) $delivery)) return true;
        $m = trim(($mode ?? '') . ' ' . ($delivery ?? ''));
        if (preg_match('/blended|hybrid|distance|\bodl\b|campus|residential|modular/i', $m)) return false;
        return (bool) preg_match('/online/i', $m . ' ' . ($courseName ?? ''));
    }

    public static function feeLabel($total, $text): ?string
    {
        if ($total && (float) $total > 0) return '₹' . self::inr((float) $total);
        $t = trim(strip_tags((string) $text));
        return $t !== '' ? Str::limit($t, 40) : null;
    }

    /** Indian digit grouping: 199000 -> 1,99,000 */
    public static function inr(float $n): string
    {
        $s = (string) (int) round($n);
        if (strlen($s) <= 3) return $s;
        $last = substr($s, -3);
        $rest = substr($s, 0, -3);
        return preg_replace('/\B(?=(\d{2})+(?!\d))/', ',', $rest) . ',' . $last;
    }

    /** the student's shares with what they did, newest first (for the timeline) */
    public static function forLead(int $customerId)
    {
        return self::ready() ? LeadShare::with(['events', 'staff:id,name', 'request:id,status,note'])->where('customer_id', $customerId)->orderByDesc('id')->limit(10)->get() : collect();
    }
}
