<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Admin;
use App\Support\Dashboard\StaffDashboards;
use Illuminate\Http\Request;

/** 10 Dec 2026: staff dashboards by department (Telecalling, Work management, HR), as tabs beside the main dashboard. */
class StaffDashboardController extends Controller
{
    public function show(Request $request, string $tab)
    {
        $u = auth()->user();
        abort_unless($u instanceof Admin, 403);
        $sd = new StaffDashboards($u);
        abort_unless($sd->allowed($tab), 403, 'This dashboard is not part of your role.');
        $range = array_key_exists((string) $request->query('range'), StaffDashboards::RANGES) ? (string) $request->query('range') : 'today';
        $d = match ($tab) {
            'telecalling' => $sd->telecalling($range),
            'work' => $sd->work($range),
            'hr' => $sd->hr(),
        };
        return view('admin.dashboard.staff', ['tab' => $tab, 'tabs' => $sd->tabs(), 'range' => $range, 'd' => $d]);
    }
}
