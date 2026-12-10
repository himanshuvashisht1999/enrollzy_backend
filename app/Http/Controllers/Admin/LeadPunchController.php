<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Support\Calling\LeadPunch;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * Punch requests (30 Nov 2026): CRM > Calling App > Punch requests. The punch person (setting, default Manpreet) and
 * admins see each request with its ready-made message (copy), and mark it punched. Callers see their own requests and
 * whether they are punched (no message: it holds the number). The bell asks pulse() every minute.
 */
class LeadPunchController extends Controller
{
    private function ready(): void
    {
        abort_unless(LeadPunch::ready(), 404, 'Import database/db_changes_2026_11_30_lead_punches.sql first.');
    }

    public function index(Request $request)
    {
        $this->ready();
        $me = auth()->user();
        if (!LeadPunch::canHandle($me)) {
            return view('admin.calling_app.punches_mine', ['rows' => LeadPunch::mine($me->id), 'to' => LeadPunch::punchTo()]);
        }
        $status = $request->input('status') === 'done' ? 'done' : 'open';
        return view('admin.calling_app.punches', [
            'status' => $status, 'rows' => LeadPunch::list($status),
            'openCount' => DB::table('lead_punches')->where('status', 'open')->count(),
            'to' => LeadPunch::punchTo(),
        ]);
    }

    public function done(Request $request, int $punch)
    {
        $this->ready();
        abort_unless(LeadPunch::canHandle(auth()->user()), 403, 'Only ' . (LeadPunch::punchTo()->name ?? 'the punch person') . ' and admins mark leads punched.');
        $ok = LeadPunch::markDone($punch, auth()->user(), $request->input('note'));
        if ($request->expectsJson()) return response()->json(['ok' => $ok]);
        return back()->with($ok ? 'success' : 'error', $ok ? 'Marked as punched. The caller can see it.' : 'This request was already closed.');
    }

    /**
     * the bell: the punch person / admins get open requests; a caller gets their requests punched in the last 3 days
     * (the page remembers the last one seen, so each "Punched" pops up once)
     */
    public function pulse()
    {
        $me = auth()->user();
        if (LeadPunch::canHandle($me)) {
            $open = DB::table('lead_punches as p')->leftJoin('users as c', 'c.id', '=', 'p.customer_id')->leftJoin('admin as a', 'a.id', '=', 'p.requested_by')
                ->where('p.status', 'open')->orderByDesc('p.id')->limit(6)->get(['p.id', 'p.university', 'p.created_at', 'c.name as student', 'a.name as caller']);
            return response()->json([
                'on' => true, 'mode' => 'handle',
                'count' => DB::table('lead_punches')->where('status', 'open')->count(),
                'max_id' => (int) ($open->first()->id ?? 0),
                'url' => route('admin.calling-app.punches'),
                'latest' => $open->map(fn ($r) => ['name' => $r->student, 'what' => 'Punch at ' . $r->university . ' · by ' . $r->caller,
                    'ago' => \Carbon\Carbon::parse($r->created_at)->diffForHumans()])->all(),
            ])->header('Cache-Control', 'no-store, private');
        }
        if (!LeadPunch::hasRequests($me)) return response()->json(['on' => false]);
        $done = DB::table('lead_punches as p')->leftJoin('users as c', 'c.id', '=', 'p.customer_id')->leftJoin('admin as d', 'd.id', '=', 'p.done_by')
            ->where('p.requested_by', $me->id)->where('p.status', 'done')->where('p.done_at', '>=', now()->subDays(3))
            ->orderByDesc('p.done_at')->limit(6)->get(['p.id', 'p.university', 'p.done_at', 'p.done_note', 'c.name as student', 'd.name as done_name']);
        return response()->json([
            'on' => true, 'mode' => 'mine',
            'count' => $done->count(),
            'waiting' => DB::table('lead_punches')->where('requested_by', $me->id)->where('status', 'open')->count(),
            'max_id' => (int) ($done->max('id') ?? 0),
            'url' => route('admin.calling-app.punches'),
            'latest' => $done->map(fn ($r) => ['id' => (int) $r->id, 'name' => $r->student, 'what' => 'Punched at ' . $r->university . ' by ' . $r->done_name . ($r->done_note ? ' · ' . $r->done_note : ''),
                'ago' => \Carbon\Carbon::parse($r->done_at)->diffForHumans()])->all(),
        ])->header('Cache-Control', 'no-store, private');
    }
}
