<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Support\Attendance\OfficeCheck;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * 1 Dec 2026 (owner): CRM > Calling App > Attendance rules. Admins set the offices (map pin + radius, office Wi-Fi router
 * IDs, office internet IPs), switch the office check on/off, choose the laptop rule and who may punch in anywhere,
 * and see today's punches with how each one was checked.
 */
class AttendanceRulesController extends Controller
{
    private function admin(): void
    {
        abort_unless(OfficeCheck::ready(), 404, 'Import database/db_changes_2026_12_01_attendance_office_check.sql first.');
        abort_unless(OfficeCheck::canManage(auth()->user()), 403, 'Only admins change attendance rules.');
    }

    public function index(Request $request)
    {
        $this->admin();
        $offices = DB::table('attendance_offices')->orderByDesc('is_active')->orderBy('name')->get();
        $staff = DB::table('admin')->whereIn(DB::raw('LOWER(CAST(status AS CHAR))'), ['1', 'active'])->orderBy('name')->get(['id', 'name', 'role']);
        $today = DB::table('attendance as t')->leftJoin('admin as a', 'a.id', '=', 't.staff_id')->leftJoin('attendance_offices as o', 'o.id', '=', 't.check_in_office_id')
            ->whereDate('t.date', today())->orderByDesc('t.check_in')->limit(200)
            ->get(['t.*', 'a.name as staff_name', 'o.name as office_name']);
        return view('admin.calling_app.attendance_rules', [
            'offices' => $offices, 'staff' => $staff, 'today' => $today,
            'enabled' => OfficeCheck::setting('office_check', '0') === '1', 'webRule' => OfficeCheck::webRule(), 'anywhere' => OfficeCheck::anywhereIds(),
            'myIp' => $request->ip(), 'edit' => $request->filled('office') ? $offices->firstWhere('id', (int) $request->input('office')) : null,
        ]);
    }

    public function saveSettings(Request $request)
    {
        $this->admin();
        $d = $request->validate(['office_check' => 'nullable|in:0,1', 'web_rule' => 'required|in:office_ip,off', 'anywhere' => 'nullable|array', 'anywhere.*' => 'integer']);
        if (($d['office_check'] ?? '0') === '1' && !DB::table('attendance_offices')->where('is_active', 1)
            ->where(fn ($q) => $q->whereNotNull('latitude')->orWhereNotNull('wifi_bssids')->orWhereNotNull('office_ips'))->exists()) {
            return back()->with('error', 'Add at least one office (with its location, Wi-Fi or internet IP) before switching the check on.');
        }
        foreach (['office_check' => $d['office_check'] ?? '0', 'web_rule' => $d['web_rule'], 'anywhere' => implode(',', array_unique(array_map('intval', $d['anywhere'] ?? [])))] as $k => $v) {
            DB::table('lead_hub_settings')->updateOrInsert(['key' => 'attendance_' . $k], ['value' => (string) $v, 'updated_at' => now()]);
        }
        return back()->with('success', ($d['office_check'] ?? '0') === '1' ? 'Saved. Punch-in is now checked against the office.' : 'Saved. The office check is off (punch-in works as before).');
    }

    public function saveOffice(Request $request)
    {
        $this->admin();
        $d = $request->validate([
            'id' => 'nullable|integer', 'name' => 'required|string|max:120', 'latitude' => 'nullable|numeric|between:-90,90', 'longitude' => 'nullable|numeric|between:-180,180',
            'radius_m' => 'required|integer|min:30|max:2000', 'wifi_bssids' => 'nullable|string|max:2000', 'wifi_names' => 'nullable|string|max:1000', 'office_ips' => 'nullable|string|max:1000',
        ]);
        if (($d['latitude'] === null) !== ($d['longitude'] === null)) return back()->withInput()->with('error', 'Give both latitude and longitude (or neither).');
        $bss = []; $bad = [];
        foreach (OfficeCheck::lines($d['wifi_bssids'] ?? '') as $b) { $n = OfficeCheck::normalBssid(str_replace('-', ':', $b)); $n ? $bss[] = $n : $bad[] = $b; }
        if ($bad) return back()->withInput()->with('error', 'These Wi-Fi router IDs do not look right: ' . implode(', ', $bad) . ' (format aa:bb:cc:dd:ee:ff).');
        $ips = []; foreach (OfficeCheck::lines($d['office_ips'] ?? '') as $ip) { if (!filter_var($ip, FILTER_VALIDATE_IP)) return back()->withInput()->with('error', "Not an IP address: {$ip}"); $ips[] = $ip; }
        $row = ['name' => trim($d['name']), 'latitude' => $d['latitude'], 'longitude' => $d['longitude'], 'radius_m' => (int) $d['radius_m'],
            'wifi_bssids' => $bss ? implode("\n", array_unique($bss)) : null, 'wifi_names' => trim((string) ($d['wifi_names'] ?? '')) ?: null,
            'office_ips' => $ips ? implode("\n", array_unique($ips)) : null, 'is_active' => 1, 'updated_by' => auth()->id(), 'updated_at' => now()];
        if (!empty($d['id'])) DB::table('attendance_offices')->where('id', $d['id'])->update($row);
        else DB::table('attendance_offices')->insert($row + ['created_at' => now()]);
        return redirect()->route('admin.calling-app.attendance-rules')->with('success', 'Office saved.');
    }

    public function removeOffice(int $office)
    {
        $this->admin();
        DB::table('attendance_offices')->where('id', $office)->update(['is_active' => 0, 'updated_by' => auth()->id(), 'updated_at' => now()]);
        return back()->with('success', 'Office removed from the check.');
    }
}
