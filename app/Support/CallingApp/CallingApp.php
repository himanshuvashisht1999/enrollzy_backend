<?php

namespace App\Support\CallingApp;

use App\Models\Admin;
use App\Models\CallingDevice;
use App\Models\CallRequest;
use App\Models\LeadAssignment;
use App\Models\PhoneCall;
use App\Support\Leads\LeadAccess;
use App\Support\Phone;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * 29 Nov 2026: Enrollzy Calling App (Android) - shared rules for the CRM pages and the app's API.
 * Calls go out from the caller's own SIM. The CRM never sends the student's number to the laptop: the app gets it,
 * dials it, and (in secure mode) shows only the student's name.
 */
class CallingApp
{
    public const DEFAULTS = [
        'calling_app_sim_daily_limit' => '100',     // calls a day from one SIM (safety margin, not a TRAI number)
        'calling_app_lead_daily_attempts' => '3',   // tries a day on the same student
        'calling_app_upload_recordings' => '1',     // standard mode: upload the phone's own recording
        'calling_app_delete_recordings' => '1',     // then delete it from the phone (its file name shows the number)
        'calling_app_secure_mode' => '0',           // the app becomes the phone's dialer: numbers fully hidden, no recordings
        'calling_app_hide_numbers' => '0',          // callers (not admins) can't unlock numbers in the CRM
        'calling_app_missed_sms' => '0',            // SMS from the SIM to a student whose call was missed
        'calling_app_missed_sms_text' => 'Hi, we missed your call to Enrollzy. We will call you back shortly.',
        // 30 Nov 2026: Send details
        'calling_app_share_whatsapp' => '8288006777',  // WhatsApp number on the student's details page
        'calling_app_share_days' => '30',             // days a details link keeps working
        'calling_app_sms_daily_limit' => '80',        // details SMS a day per caller
        'calling_app_punch_to' => '',                 // 30 Nov 2026: who gets "Punch lead" requests (empty = Manpreet)
    ];

    public const REQUEST_TTL = 90; // seconds a "ring on my phone" click waits for the app
    public const LATEST_APP = '1.5'; // phones on an older app see an "Update the Calling app" notice (1.3 status form after every call; 1.4 bottom menu on Android 15; 3 Dec 2026: 1.5 attach files)

    /** staff login switched on (the admin table stores "active" here; older rows may use 1) */
    public static function isActiveStaff($admin): bool
    {
        if (!$admin) return false;
        $st = $admin->status ?? null;
        return $st === null || in_array(strtolower(trim((string) $st)), ['1', 'active'], true);
    }

    public static function ready(): bool
    {
        return Cache::remember('calling_app_ready', 300, fn () => Schema::hasTable('phone_calls') && Schema::hasTable('calling_devices'));
    }

    /** settings as strings, defaults filled in */
    public static function settings(): array
    {
        $saved = Schema::hasTable('lead_hub_settings')
            ? DB::table('lead_hub_settings')->where('key', 'like', 'calling_app_%')->pluck('value', 'key')->all() : [];
        return array_merge(self::DEFAULTS, array_intersect_key($saved, self::DEFAULTS));
    }

    public static function setting(string $key): string
    {
        return (string) (self::settings()['calling_app_' . $key] ?? '');
    }

    public static function saveSettings(array $values): void
    {
        foreach (self::DEFAULTS as $k => $default) {
            if (array_key_exists($k, $values)) {
                DB::table('lead_hub_settings')->updateOrInsert(['key' => $k], ['value' => (string) $values[$k], 'updated_at' => now()]);
            }
        }
    }

    /** what the app needs to know (limits, mode) */
    public static function appConfig($admin = null): array
    {
        $s = self::settings();
        // 30 Nov 2026 (owner): calling managers and admins see numbers, so their own phones run in standard mode
        if ($admin && self::canSeeNumbers($admin)) {
            $s['calling_app_secure_mode'] = '0';
            $s['calling_app_hide_numbers'] = '0';
        }
        return [
            'sim_daily_limit' => max(1, (int) $s['calling_app_sim_daily_limit']),
            'lead_daily_attempts' => max(1, (int) $s['calling_app_lead_daily_attempts']),
            'upload_recordings' => $s['calling_app_upload_recordings'] === '1' && $s['calling_app_secure_mode'] !== '1',
            'delete_recordings' => $s['calling_app_upload_recordings'] === '1' && $s['calling_app_secure_mode'] !== '1' && $s['calling_app_delete_recordings'] === '1',
            'secure_mode' => $s['calling_app_secure_mode'] === '1',
            'missed_sms' => $s['calling_app_missed_sms'] === '1',
            // remove students' calls from the phone's own call history once reported (numbers out of sight)
            'hide_numbers' => $s['calling_app_hide_numbers'] === '1' || $s['calling_app_secure_mode'] === '1',
        ];
    }

    /** admins / super admins and (30 Nov 2026, owner) calling managers always see students' numbers */
    public static function canSeeNumbers($admin): bool
    {
        return $admin && (LeadAccess::isTop($admin) || in_array((string) $admin->role, \App\Support\Calling\CommandCenter::TEAMLEAD_ROLES, true));
    }

    /** callers may not see numbers in the CRM (admins and calling managers always can) */
    public static function numbersHiddenFor($admin): bool
    {
        return self::ready() && self::setting('hide_numbers') === '1' && !self::canSeeNumbers($admin);
    }

    /**
     * 2 Dec 2026 (owner): "number should not be visible on laptop". On the laptop calling screens nobody with a linked phone
     * (everyone who can use Ring on my phone) sees a student's full number, whatever their role; callers stay hidden as before.
     */
    public static function laptopHidesNumbers($admin): bool
    {
        if (!$admin) return false;
        return self::numbersHiddenFor($admin) || (self::ready() && (bool) (request()->attributes->get('ez_has_phone_' . $admin->id)
            ?? tap((bool) self::activeDevice((int) $admin->id), fn ($v) => request()->attributes->set('ez_has_phone_' . $admin->id, $v))));
    }

    /** 98XXXXX321 */
    public static function mask(?string $phone): string
    {
        $p = (string) $phone;
        return strlen($p) >= 6 ? substr($p, 0, 2) . 'XXXXX' . substr($p, -3) : ($p === '' ? '' : 'XXXXX');
    }

    /** outgoing calls per SIM slot today for this device */
    public static function todayBySim(int $deviceId): array
    {
        return PhoneCall::where('device_id', $deviceId)->where('direction', 'outgoing')
            ->where('started_at', '>=', now()->startOfDay())
            ->selectRaw('COALESCE(sim_slot, 0) AS slot, COUNT(*) AS n')->groupBy('slot')
            ->pluck('n', 'slot')->map(fn ($n) => (int) $n)->all();
    }

    /** calls made today to this student by anyone (the per-student daily limit) */
    public static function attemptsToday(int $customerId): int
    {
        return PhoneCall::where('customer_id', $customerId)->where('direction', 'outgoing')
            ->where('started_at', '>=', now()->startOfDay())->count();
    }

    /** May this staff member ring this student? [ok, message] */
    public static function canRing(Admin $admin, int $customerId): array
    {
        if (!LeadAccess::canSee($admin, $customerId)) {
            return [false, 'This student is in a lead pool you have no access to.'];
        }
        $assigned = LeadAssignment::where('customer_id', $customerId)->where('staff_id', $admin->id)->exists();
        if (!$assigned && !LeadAccess::isTop($admin)) {
            return [false, 'This student is not assigned to you.'];
        }
        $limit = self::appConfig()['lead_daily_attempts'];
        if (self::attemptsToday($customerId) >= $limit) {
            return [false, "This student has already been called {$limit} times today. Try again tomorrow."];
        }
        return [true, ''];
    }

    /**
     * Same rule as the calling dashboard's "unlock number": a caller works one student at a time and must save that
     * student's call status before ringing another. Returns an error message, or null and marks this student as theirs.
     */
    public static function claimLead(Admin $admin, int $customerId): ?string
    {
        if ($admin->unlocked_lead_id && (int) $admin->unlocked_lead_id !== $customerId) {
            $prev = LeadAssignment::where('customer_id', $admin->unlocked_lead_id)->where('staff_id', $admin->id)->orderByDesc('id')->first();
            $updated = $prev && \App\Models\CallingHistory::where('user_id', $admin->unlocked_lead_id)->where('created_at', '>=', $prev->updated_at)->exists();
            if ($prev && !$updated) {
                return 'Save the call status of the previous student first, then ring the next one.';
            }
        }
        if ((int) $admin->unlocked_lead_id !== $customerId) {
            $admin->unlocked_lead_id = $customerId;
            $admin->save();
        }
        return null;
    }

    /** the student's 10-digit number, or null */
    public static function numberOf(int $customerId): ?string
    {
        $row = DB::table('users')->where('id', $customerId)->first(['mobile', 'phone']);
        if (!$row) return null;
        return Phone::ten($row->mobile) ?? Phone::ten($row->phone);
    }

    /** the student (users row) whose number this is; null when none */
    public static function customerFor(string $raw): ?object
    {
        $ten = Phone::ten($raw);
        if (!$ten) return null;
        $v = Phone::variants($ten);
        return DB::table('users')->whereNull('deleted_at')
            ->where(fn ($q) => $q->whereIn('mobile', $v)->orWhereIn('phone', $v))
            ->orderBy('id')->first(['id', 'name']);
    }

    /** expire "ring" clicks nobody's phone picked up */
    public static function expireOld(): void
    {
        CallRequest::where('status', 'pending')->where('created_at', '<', now()->subSeconds(self::REQUEST_TTL))
            ->update(['status' => 'expired', 'note' => 'The phone did not pick it up in time (app closed or no internet).', 'updated_at' => now()]);
    }

    public static function activeDevice(int $adminId): ?CallingDevice
    {
        return CallingDevice::where('admin_id', $adminId)->whereNull('revoked_at')->orderByDesc('last_seen_at')->first();
    }

    /** a new device token: returns the plain token once; only its hash is stored */
    public static function newToken(): array
    {
        $plain = bin2hex(random_bytes(32));
        return [$plain, hash('sha256', $plain)];
    }

    /** a 6-digit pairing code valid for 10 minutes */
    public static function newPairCode(int $adminId): string
    {
        do {
            $code = (string) random_int(100000, 999999);
        } while (Cache::has('calling_pair_' . $code));
        Cache::put('calling_pair_' . $code, $adminId, now()->addMinutes(10));
        return $code;
    }

    public static function takePairCode(string $code): ?int
    {
        $code = preg_replace('/\D/', '', $code);
        $adminId = Cache::pull('calling_pair_' . $code);
        return $adminId ? (int) $adminId : null;
    }
}
