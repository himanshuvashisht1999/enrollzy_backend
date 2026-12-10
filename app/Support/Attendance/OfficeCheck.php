<?php

namespace App\Support\Attendance;

use App\Support\Leads\LeadAccess;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * 1 Dec 2026 (owner): punch-in only at the office. A punch passes when ANY of these holds:
 *  - the phone is connected to an office Wi-Fi router (BSSID set on the office) - hardest to fake;
 *  - the phone's location is within the office radius (fake-GPS / mock locations are refused);
 *  - the request comes from the office internet (public IP set on the office) - laptops.
 * Staff in "attendance_anywhere" (field staff) may punch in anywhere. Switched off = old behaviour (no check).
 */
final class OfficeCheck
{
    public const MAX_ACCURACY_M = 200;   // a location fix worse than this is not trusted

    public static function ready(): bool
    {
        return Schema::hasTable('attendance_offices') && Schema::hasColumn('attendance', 'check_in_method');
    }

    public static function setting(string $key, string $default = ''): string
    {
        $v = DB::table('lead_hub_settings')->where('key', 'attendance_' . $key)->value('value');
        return $v === null ? $default : (string) $v;
    }

    public static function enabled(): bool
    {
        return self::ready() && self::setting('office_check', '0') === '1';
    }

    /** laptop punch-in when the check is on: office_ip (only from the office internet) | off (app only) */
    public static function webRule(): string
    {
        return in_array($r = self::setting('web_rule', 'office_ip'), ['office_ip', 'off'], true) ? $r : 'office_ip';
    }

    public static function anywhereIds(): array
    {
        return array_values(array_filter(array_map('intval', explode(',', self::setting('anywhere', '')))));
    }

    public static function mayPunchAnywhere($admin): bool
    {
        return $admin && in_array((int) $admin->id, self::anywhereIds(), true);
    }

    public static function offices()
    {
        return self::ready() ? DB::table('attendance_offices')->where('is_active', 1)->orderBy('name')->get() : collect();
    }

    public static function lines(?string $v): array
    {
        return array_values(array_filter(array_map(fn ($x) => strtolower(trim($x)), preg_split('/[\s,;]+/', (string) $v))));
    }

    /** metres between two points */
    public static function distance(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $r = 6371000;
        $dLat = deg2rad($lat2 - $lat1); $dLng = deg2rad($lng2 - $lng1);
        $a = sin($dLat / 2) ** 2 + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;
        return 2 * $r * asin(min(1, sqrt($a)));
    }

    public static function normalBssid(?string $b): ?string
    {
        $b = strtolower(trim((string) $b));
        return preg_match('/^([0-9a-f]{2}:){5}[0-9a-f]{2}$/', $b) && $b !== '02:00:00:00:00:00' ? $b : null;
    }

    /**
     * Is this punch at an office? $proof: lat, lng, accuracy (m), mock (bool), bssid, ssid; $ip = request IP.
     * Returns ['ok' => bool, 'method' => location|wifi|office_ip|anywhere|not_checked, 'office' => row|null, 'distance' => int|null, 'message' => string]
     */
    public static function verify($admin, array $proof, ?string $ip, bool $isApp): array
    {
        $res = ['ok' => true, 'method' => 'not_checked', 'office' => null, 'distance' => null, 'message' => ''];
        if (!self::enabled()) return $res;
        if (self::mayPunchAnywhere($admin)) return ['method' => 'anywhere'] + $res;

        $offices = self::offices();
        if ($offices->isEmpty()) return ['ok' => false, 'message' => 'No office is set up yet. Ask an admin to add the office in CRM > Calling App > Attendance rules.'] + $res;

        $bssid = self::normalBssid($proof['bssid'] ?? null);
        $ip = trim((string) $ip);
        $lat = isset($proof['lat']) && is_numeric($proof['lat']) ? (float) $proof['lat'] : null;
        $lng = isset($proof['lng']) && is_numeric($proof['lng']) ? (float) $proof['lng'] : null;
        $acc = isset($proof['accuracy']) && is_numeric($proof['accuracy']) ? (float) $proof['accuracy'] : null;

        // 1. office Wi-Fi
        if ($bssid) foreach ($offices as $o) if (in_array($bssid, self::lines($o->wifi_bssids), true)) return ['method' => 'wifi', 'office' => $o] + $res;
        // 2. office internet
        if ($ip !== '') foreach ($offices as $o) if (in_array(strtolower($ip), self::lines($o->office_ips), true)) return ['method' => 'office_ip', 'office' => $o] + $res;
        // laptops have no location: only the office internet counts
        if (!$isApp) return ['ok' => false, 'message' => 'Punch in from the Enrollzy Calling app at the office, or from the office internet.'] + $res;
        // 3. location
        if (!empty($proof['mock'])) return ['ok' => false, 'message' => 'A fake-location app is on. Turn it off and try again.'] + $res;
        if ($lat === null || $lng === null) return ['ok' => false, 'message' => 'Your location could not be read. Turn on Location (GPS) and try again, or connect to the office Wi-Fi.'] + $res;
        if ($acc !== null && $acc > self::MAX_ACCURACY_M) return ['ok' => false, 'message' => 'Your location is not accurate enough (about ' . (int) $acc . ' m). Turn on GPS, step near a window, or connect to the office Wi-Fi.'] + $res;
        $best = null; $bestD = null;
        foreach ($offices as $o) {
            if ($o->latitude === null || $o->longitude === null) continue;
            $d = self::distance($lat, $lng, (float) $o->latitude, (float) $o->longitude);
            if ($bestD === null || $d < $bestD) { $best = $o; $bestD = $d; }
        }
        if (!$best) return ['ok' => false, 'message' => 'The office location is not set yet. Connect to the office Wi-Fi, or ask an admin to set the office pin.'] + $res;
        // allow for the phone's own uncertainty, up to 50 m
        $slack = min(50, (float) ($acc ?? 0));
        if ($bestD - $slack <= (int) $best->radius_m) return ['method' => 'location', 'office' => $best, 'distance' => (int) round($bestD)] + $res;
        $far = $bestD >= 1000 ? round($bestD / 1000, 1) . ' km' : (int) round($bestD) . ' m';
        return ['ok' => false, 'office' => $best, 'distance' => (int) round($bestD), 'message' => "You are {$far} from {$best->name}. Punch in when you reach the office (or connect to the office Wi-Fi)."] + $res;
    }

    public static function methodLabel(?string $m): string
    {
        return match ($m) {
            'wifi' => 'Office Wi-Fi', 'location' => 'Office location', 'office_ip' => 'Office internet', 'anywhere' => 'Allowed anywhere',
            'not_checked' => 'Not checked', 'outside' => 'Outside the office', default => '-',
        };
    }

    public static function canManage($u): bool
    {
        return $u && LeadAccess::isTop($u);
    }
}
