<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Support\Attendance\OfficeCheck;
use App\Support\Attendance\Punch;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * 1 Dec 2026 (owner): attendance from the Enrollzy Calling app (version 1.2). The phone sends its location (with the
 * Android "mock location" flag) and the connected Wi-Fi router; the CRM decides (OfficeCheck). Calls come with the
 * phone's device token (CallingDeviceAuth), so a laptop cannot send a made-up location for someone.
 */
class AttendanceAppController extends Controller
{
    private function proof(Request $r): array
    {
        return [
            'lat' => $r->input('lat'), 'lng' => $r->input('lng'), 'accuracy' => $r->input('accuracy'),
            'mock' => filter_var($r->input('mock'), FILTER_VALIDATE_BOOLEAN), 'bssid' => $r->input('bssid'), 'ssid' => $r->input('ssid'),
        ];
    }

    /** the CRM login on the phone must be the person the phone is linked to */
    private function sameUser(Request $r, $admin): ?string
    {
        $crm = (int) $r->input('crm_admin_id');
        return $crm && $crm !== (int) $admin->id ? 'This phone is linked to ' . $admin->name . '. Attendance can be marked only for that person.' : null;
    }

    public static function state($admin): array
    {
        $t = Punch::today($admin->id);
        $office = $t['open'] && OfficeCheck::ready() && $t['open']->check_in_office_id ? DB::table('attendance_offices')->where('id', $t['open']->check_in_office_id)->value('name') : null;
        return [
            'punched_in' => (bool) $t['open'], 'since' => $t['open'] ? Carbon::parse($t['open']->check_in)->format('g:i A') : null,
            'office' => $office, 'method' => $t['open'] && OfficeCheck::ready() ? OfficeCheck::methodLabel($t['open']->check_in_method) : null,
            'on_break' => (bool) $t['break'], 'break_type' => $t['break']->type ?? null, 'punched_out' => $t['punched_out'],
            'office_check' => OfficeCheck::enabled(), 'anywhere' => OfficeCheck::mayPunchAnywhere($admin),
        ];
    }

    public function status(Request $request)
    {
        $admin = $request->attributes->get('calling_admin');
        return response()->json(['ok' => true, 'state' => self::state($admin)]);
    }

    public function punch(Request $request)
    {
        $admin = $request->attributes->get('calling_admin');
        $device = $request->attributes->get('calling_device');
        $d = $request->validate([
            'action' => 'required|in:in,out,break_start,break_end', 'lat' => 'nullable|numeric|between:-90,90', 'lng' => 'nullable|numeric|between:-180,180',
            'accuracy' => 'nullable|numeric|min:0', 'mock' => 'nullable', 'bssid' => 'nullable|string|max:40', 'ssid' => 'nullable|string|max:80',
            'comment' => 'nullable|string|max:500', 'break_for' => 'nullable|string|max:30', 'crm_admin_id' => 'nullable|integer',
        ]);
        if ($err = $this->sameUser($request, $admin)) return response()->json(['ok' => false, 'message' => $err, 'state' => self::state($admin)], 422);
        $proof = $this->proof($request);
        [$ok, $msg] = match ($d['action']) {
            'in' => array_slice(Punch::in($admin, ['work_from' => 'office', 'comment' => $d['comment'] ?? null], $proof, $request->ip(), 'app', $device->id ?? null), 0, 2),
            'out' => ($t = Punch::today($admin->id))['open'] ? Punch::out($admin, $t['open'], ['comment' => $d['comment'] ?? null], $proof, $request->ip(), 'app') : [false, 'You are not punched in.'],
            'break_start' => Punch::breakStart($admin, $d['break_for'] ?? 'tea'),
            'break_end' => Punch::breakEnd($admin),
        };
        return response()->json(['ok' => $ok, 'message' => $msg, 'state' => self::state($admin)], $ok ? 200 : 422);
    }

    /** an admin standing in the office saves its pin and Wi-Fi router from the phone */
    public function officeSetup(Request $request)
    {
        $admin = $request->attributes->get('calling_admin');
        abort_unless(OfficeCheck::ready(), 404);
        if (!OfficeCheck::canManage($admin)) return response()->json(['ok' => false, 'message' => 'Only admins can set the office.'], 403);
        $d = $request->validate([
            'office_id' => 'nullable|integer', 'name' => 'nullable|string|max:120', 'lat' => 'nullable|numeric|between:-90,90', 'lng' => 'nullable|numeric|between:-180,180',
            'accuracy' => 'nullable|numeric|min:0', 'mock' => 'nullable', 'bssid' => 'nullable|string|max:40', 'ssid' => 'nullable|string|max:80',
        ]);
        if (filter_var($request->input('mock'), FILTER_VALIDATE_BOOLEAN)) return response()->json(['ok' => false, 'message' => 'A fake-location app is on. Turn it off first.'], 422);
        $bssid = OfficeCheck::normalBssid($d['bssid'] ?? null);
        $hasLoc = isset($d['lat'], $d['lng']) && (!isset($d['accuracy']) || $d['accuracy'] <= 100);
        if (!$bssid && !$hasLoc) return response()->json(['ok' => false, 'message' => 'Neither an accurate location (within 100 m) nor an office Wi-Fi connection was found. Turn on GPS and connect to the office Wi-Fi, then try again.'], 422);

        $o = !empty($d['office_id']) ? DB::table('attendance_offices')->where('id', $d['office_id'])->first() : DB::table('attendance_offices')->where('is_active', 1)->orderBy('id')->first();
        $row = ['is_active' => 1, 'updated_by' => $admin->id, 'updated_at' => now()];
        if ($hasLoc) $row += ['latitude' => round((float) $d['lat'], 7), 'longitude' => round((float) $d['lng'], 7)];
        if ($bssid) {
            $list = OfficeCheck::lines($o->wifi_bssids ?? '');
            if (!in_array($bssid, $list, true)) $list[] = $bssid;
            $row['wifi_bssids'] = implode("\n", $list);
            $ssid = trim((string) ($d['ssid'] ?? ''), " \"");
            if ($ssid !== '' && $ssid !== '<unknown ssid>') {
                $names = array_filter(array_map('trim', explode("\n", (string) ($o->wifi_names ?? ''))));
                if (!in_array($ssid, $names, true)) $names[] = $ssid;
                $row['wifi_names'] = implode("\n", $names);
            }
        }
        if ($o) DB::table('attendance_offices')->where('id', $o->id)->update($row);
        else DB::table('attendance_offices')->insert($row + ['name' => trim((string) ($d['name'] ?? '')) ?: 'Head Office', 'radius_m' => 150, 'created_at' => now()]);
        $name = $o->name ?? (trim((string) ($d['name'] ?? '')) ?: 'Head Office');
        return response()->json(['ok' => true, 'message' => 'Saved for ' . $name . ': ' . implode(' and ', array_filter([$hasLoc ? 'office location (±' . (int) ($d['accuracy'] ?? 0) . ' m)' : null, $bssid ? 'Wi-Fi router ' . $bssid : null])) . '. Switch the check on in CRM > Calling App > Attendance rules.']);
    }
}
