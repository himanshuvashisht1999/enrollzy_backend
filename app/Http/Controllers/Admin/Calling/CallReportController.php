<?php

namespace App\Http\Controllers\Admin\Calling;

use App\Http\Controllers\Controller;
use App\Support\Calling\DailyCallReport;
use Carbon\Carbon;
use Illuminate\Http\Request;

/**
 * 2 Dec 2026 (owner): daily calls report inside the CRM (no e-mail).
 * submit: one click, any caller (CRM dashboard / Calling App) keeps today's numbers.
 * show: the submitted reports of a day, for the report accounts (the e-mails in DailyCallReport) and admins.
 */
class CallReportController extends Controller
{
    public function submit(Request $request)
    {
        [$ok, $msg] = DailyCallReport::submit($request->user());
        if ($request->expectsJson()) return response()->json(['ok' => $ok, 'message' => $msg], $ok ? 200 : 422);
        return back()->with($ok ? 'success' : 'error', $msg);
    }

    public function show(Request $request)
    {
        $me = $request->user();
        abort_unless(DailyCallReport::isRecipient($me) || \App\Support\Leads\LeadAccess::isTop($me), 403, 'The calls reports go to the report accounts only.');
        $day = preg_match('/^\d{4}-\d{2}-\d{2}$/', (string) $request->input('date')) ? Carbon::parse($request->input('date')) : Carbon::today();
        if ($day->isFuture()) $day = Carbon::today();
        return view('admin.calling.reports', ['inbox' => DailyCallReport::inbox($day)]);
    }
}
