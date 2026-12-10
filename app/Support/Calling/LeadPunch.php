<?php

namespace App\Support\Calling;

use App\Models\Admin;
use App\Support\Leads\LeadAccess;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * "Punch lead" (30 Nov 2026, owner): from the call form (laptop or phone app) a caller asks the punch person (setting
 * calling_app_punch_to, default Manpreet) to punch the lead at a university. The request lives in the CRM (table
 * lead_punches): the punch person sees it in the bell, on CRM > Calling App > Punch requests and in the phone app, with
 * the ready-made message. The caller never sees the student's number; they see "Punch requested / Punched".
 */
class LeadPunch
{
    public static function ready(): bool
    {
        return Schema::hasTable('lead_punches');
    }

    /** who punches leads: the setting, else the first active staff member called Manpreet */
    public static function punchTo(): ?Admin
    {
        $id = (int) DB::table('lead_hub_settings')->where('key', 'calling_app_punch_to')->value('value');
        $a = $id ? Admin::find($id) : null;
        return $a ?: Admin::where('name', 'like', 'Manpreet%')->orderBy('id')->first();
    }

    /** the punch person and admins handle punch requests */
    public static function canHandle($u): bool
    {
        if (!$u || !self::ready()) return false;
        $to = self::punchTo();
        return ($to && (int) $to->id === (int) $u->id) || LeadAccess::isTop($u);
    }

    /** the university to punch at: the button's own field, else the form's university, else the student's saved one */
    public static function university(Request $r, $customer): string
    {
        $name = function ($v) {
            if ($v === null || $v === '' || $v === 'Not decided yet') return '';
            return is_numeric($v) ? (string) DB::table('organisations')->where('id', $v)->value('name') : trim((string) $v);
        };
        if (trim((string) $r->input('punch_at')) !== '') return mb_substr(trim(strip_tags((string) $r->input('punch_at'))), 0, 200);
        if ($r->filled('university_input')) return $name($r->input('university_input'));
        $ids = $customer->interested_in_ids ?? null;
        $ids = is_string($ids) ? json_decode($ids, true) : $ids;
        return $name(is_array($ids) ? ($ids[0] ?? null) : $ids);
    }

    /**
     * after the call is saved (CallingController::store): make the punch request. Returns the note for the save message.
     * One open request per student and university.
     */
    public static function create(Request $r, $customer, Admin $caller, ?int $historyId): string
    {
        $uni = self::university($r, $customer);
        $to = self::punchTo();
        $open = DB::table('lead_punches')->where('customer_id', $customer->id)->where('status', 'open')->where('university', $uni)->exists();
        if ($open) return 'punch already requested';

        $course = $r->filled('course_input') ? $r->input('course_input') : ($customer->interested_in_course ?? null);
        if (is_numeric($course)) $course = DB::table('courses')->where('id', $course)->value('name');
        if ($course === 'Not decided yet') $course = '';
        $dob = $customer->dob ? rescue(fn () => Carbon::parse($customer->dob)->format('d-m-Y'), (string) $customer->dob, false) : '';
        $first = $to ? (preg_split('/\s+/', trim($to->name))[0] ?? $to->name) : 'Team';
        $phone = \App\Support\Phone::ten($customer->phone ?? '') ?? \App\Support\Phone::ten($customer->mobile ?? '') ?? (string) ($customer->phone ?? '');
        $message = implode("\n", [
            "@{$first} Kindly punch this lead at {$uni}",
            'Name- ' . trim((string) $customer->name),
            'Num- ' . $phone,
            'D.o.b- ' . $dob,
            'Email- ' . trim((string) $customer->email),
            'City- ' . trim((string) $customer->city),
            'Course interested in- ' . trim((string) $course),
            'Experience- ' . trim(preg_replace('/\s+/', ' ', strip_tags((string) $r->input('remark')))),
        ]);

        DB::table('lead_punches')->insert([
            'customer_id' => $customer->id, 'calling_history_id' => $historyId, 'requested_by' => $caller->id,
            'punch_to' => $to->id ?? null, 'university' => $uni, 'message' => $message, 'status' => 'open',
            'created_at' => now(), 'updated_at' => now(),
        ]);
        \App\Models\LeadActivityLog::create([
            'customer_id' => $customer->id, 'admin_id' => $caller->id, 'action_type' => 'punch_requested',
            'description' => 'Asked ' . ($to->name ?? 'the team') . ' to punch the lead at ' . $uni, 'properties' => ['university' => $uni],
        ]);
        return 'punch request sent to ' . ($to->name ?? 'the team');
    }

    /** has this person asked for punches? (30 Nov 2026: callers follow their own requests) */
    public static function hasRequests($u): bool
    {
        return $u && self::ready() && DB::table('lead_punches')->where('requested_by', $u->id)->exists();
    }

    /** a caller's own requests, newest first (no message: it holds the student's number) */
    public static function mine(int $adminId, int $limit = 100)
    {
        return DB::table('lead_punches as p')->leftJoin('users as c', 'c.id', '=', 'p.customer_id')
            ->leftJoin('admin as t', 't.id', '=', 'p.punch_to')->leftJoin('admin as d', 'd.id', '=', 'p.done_by')
            ->where('p.requested_by', $adminId)->orderByRaw("p.status = 'open' DESC")->orderByDesc('p.updated_at')->limit($limit)
            ->get(['p.id', 'p.customer_id', 'p.university', 'p.status', 'p.created_at', 'p.done_at', 'p.done_note', 'c.name as student', 't.name as to_name', 'd.name as done_name']);
    }

    /** open requests (punch person: all; admins: all) */
    public static function list(string $status = 'open', int $limit = 200)
    {
        return DB::table('lead_punches as p')
            ->leftJoin('users as c', 'c.id', '=', 'p.customer_id')
            ->leftJoin('admin as a', 'a.id', '=', 'p.requested_by')
            ->leftJoin('admin as d', 'd.id', '=', 'p.done_by')
            ->where('p.status', $status)
            ->orderBy($status === 'open' ? 'p.id' : 'p.done_at', $status === 'open' ? 'asc' : 'desc')
            ->limit($limit)
            ->get(['p.*', 'c.name as student', 'a.name as caller', 'd.name as done_name']);
    }

    /** a student's requests, for the caller's view (no message: it holds the number) */
    public static function forLead(int $customerId)
    {
        if (!self::ready()) return collect();
        return DB::table('lead_punches as p')->leftJoin('admin as a', 'a.id', '=', 'p.punch_to')->leftJoin('admin as r', 'r.id', '=', 'p.requested_by')
            ->where('p.customer_id', $customerId)->orderByDesc('p.id')->limit(5)
            ->get(['p.id', 'p.university', 'p.status', 'p.created_at', 'p.done_at', 'p.done_note', 'a.name as to_name', 'r.name as by_name']);
    }

    public static function markDone(int $id, Admin $by, ?string $note): bool
    {
        $note = $note ? mb_substr(trim(strip_tags($note)), 0, 300) : null;
        $ok = (bool) DB::table('lead_punches')->where('id', $id)->where('status', 'open')->update([
            'status' => 'done', 'done_by' => $by->id, 'done_at' => now(), 'done_note' => $note ?: null, 'updated_at' => now(),
        ]);
        if ($ok) self::savePunchedStatus($id, $by, $note);
        return $ok;
    }

    /**
     * 30 Nov 2026 (owner): marking a request punched also saves the call status "Lead Punched" on the student (as a
     * calling history row by the punch person), so the lead shows as worked / completed everywhere, like any saved call.
     * Skipped when the status does not exist yet (db_changes_2026_11_30_lead_punched_status.sql).
     */
    public static function savePunchedStatus(int $punchId, Admin $by, ?string $note): void
    {
        $p = DB::table('lead_punches')->where('id', $punchId)->first();
        $statusId = DB::table('calling_status')->where('name', 'Lead Punched')->whereNull('deleted_at')->value('id');
        $c = $p ? \App\Models\Customer::find($p->customer_id) : null;
        if (!$p || !$statusId || !$c) return;
        $comment = 'Lead punched at ' . $p->university . ' by ' . $by->name . ($note ? ' · ' . $note : '');
        // saved on behalf of the caller who asked, so it shows in their Completed list (the dashboard lists calls by
        // the caller and their team); the comment and activity log say who punched it
        \App\Models\CallingHistory::create([
            'user_type' => 'customer', 'user_id' => $c->id, 'category_id' => $c->category_id, 'lead_quality_id' => $c->lead_quality_id,
            'user_name' => $c->name ?? '', 'user_phone' => $c->phone ?? '',
            'reason' => $statusId, 'comment' => $comment, 'date_required' => null,
            'updated_by' => $p->requested_by ?: $by->id, 'status' => 1, 'is_done' => 1, 'organization_id' => $by->organization_id,
        ]);
        \App\Models\LeadActivityLog::create([
            'customer_id' => $c->id, 'admin_id' => $by->id, 'action_type' => 'status_update',
            'description' => 'Updated calling status to Lead Punched (punch request done)', 'properties' => ['status_id' => $statusId, 'punch_id' => $punchId],
        ]);
    }
}
