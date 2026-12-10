<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Admin;
use App\Models\CallingDevice;
use App\Models\CallRequest;
use App\Models\PhoneCall;
use App\Support\CallingApp\CallingApp;
use App\Support\Leads\LeadAccess;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/**
 * CRM > Calling App (29 Nov 2026): pair a phone, "Ring on my phone", the calls the phones reported, recordings and
 * the app's settings (admins). The student's number is never sent to the browser for callers: the phone gets it.
 */
class CallingAppController extends Controller
{
    public const APK = 'calling-app/enrollzy-calling.apk'; // storage/app/private

    private function ready(): void
    {
        abort_unless(CallingApp::ready(), 404, 'Import database/db_changes_2026_11_29_calling_app.sql first.');
    }

    public function index()
    {
        $this->ready();
        $me = auth()->user();
        $top = LeadAccess::isTop($me);
        $myDevices = CallingDevice::where('admin_id', $me->id)->whereNull('revoked_at')->orderByDesc('last_seen_at')->get();
        $devices = $top ? CallingDevice::with('staff:id,name')->whereNull('revoked_at')->orderByDesc('last_seen_at')->get() : collect();
        $today = [];
        foreach ($devices->concat($myDevices)->unique('id') as $d) {
            $today[$d->id] = CallingApp::todayBySim($d->id);
        }
        $stats = PhoneCall::where('started_at', '>=', now()->startOfDay())
            ->when(!$top, fn ($q) => $q->where('admin_id', $me->id))
            ->selectRaw("SUM(direction = 'outgoing') AS made, SUM(direction = 'outgoing' AND duration_sec > 0) AS connected,
                         SUM(direction IN ('missed','rejected')) AS missed, SUM(duration_sec) AS talk")->first();

        return view('admin.calling_app.index', [
            'top' => $top,
            'myDevices' => $myDevices,
            'devices' => $devices,
            'today' => $today,
            'stats' => $stats,
            'settings' => CallingApp::settings(),
            'config' => CallingApp::appConfig(),
            'apkReady' => Storage::disk('local')->exists(self::APK),
            'apkUpdated' => Storage::disk('local')->exists(self::APK) ? \Carbon\Carbon::createFromTimestamp(Storage::disk('local')->lastModified(self::APK)) : null,
        ]);
    }

    /** a 6-digit code to type into the app (valid 10 minutes) */
    public function pairCode()
    {
        $this->ready();
        return response()->json(['code' => CallingApp::newPairCode(auth()->id()), 'minutes' => 10]);
    }

    public function revoke(CallingDevice $device)
    {
        $this->ready();
        $me = auth()->user();
        abort_unless($device->admin_id === $me->id || LeadAccess::isTop($me), 403);
        $device->update(['revoked_at' => now()]);

        return back()->with('success', 'Phone unlinked. It can no longer make or report calls until it is paired again.');
    }

    /** admins only: limits, secure mode, hide numbers, missed-call SMS */
    public function saveSettings(Request $request)
    {
        $this->ready();
        abort_unless(LeadAccess::isTop(auth()->user()), 403);
        $data = $request->validate([
            'sim_daily_limit' => 'required|integer|min:1|max:500',
            'lead_daily_attempts' => 'required|integer|min:1|max:20',
            'missed_sms_text' => 'nullable|string|max:300',
            'share_whatsapp' => ['nullable', 'regex:/^[6-9]\d{9}$/'],
            'share_days' => 'nullable|integer|min:1|max:365',
            'sms_daily_limit' => 'nullable|integer|min:1|max:300',
            'punch_to' => 'nullable|integer|exists:admin,id',
        ], ['share_whatsapp.regex' => 'The WhatsApp number must be a 10-digit Indian mobile number.']);
        CallingApp::saveSettings([
            'calling_app_sim_daily_limit' => $data['sim_daily_limit'],
            'calling_app_lead_daily_attempts' => $data['lead_daily_attempts'],
            'calling_app_upload_recordings' => $request->boolean('upload_recordings') ? '1' : '0',
            'calling_app_delete_recordings' => $request->boolean('delete_recordings') ? '1' : '0',
            'calling_app_secure_mode' => $request->boolean('secure_mode') ? '1' : '0',
            'calling_app_hide_numbers' => $request->boolean('hide_numbers') ? '1' : '0',
            'calling_app_missed_sms' => $request->boolean('missed_sms') ? '1' : '0',
            'calling_app_missed_sms_text' => trim((string) ($data['missed_sms_text'] ?? '')) ?: CallingApp::DEFAULTS['calling_app_missed_sms_text'],
            'calling_app_share_whatsapp' => $data['share_whatsapp'] ?? '',
            'calling_app_share_days' => (string) ($data['share_days'] ?? 30),
            'calling_app_sms_daily_limit' => (string) ($data['sms_daily_limit'] ?? 80),
            'calling_app_punch_to' => (string) ($data['punch_to'] ?? ''),
        ]);

        return back()->with('success', 'Calling App settings saved. Phones pick them up within a few seconds.');
    }

    /** "Ring on my phone": the paired phone dials this student from its SIM */
    public function ring(Request $request)
    {
        $this->ready();
        $data = $request->validate(['customer_id' => 'required|integer|min:1']);
        /** @var Admin $me */
        $me = auth()->user();
        $cid = (int) $data['customer_id'];
        $device = CallingApp::activeDevice($me->id);
        if (!$device) {
            return response()->json(['ok' => false, 'message' => 'Pair your phone first: CRM > Calling App.'], 422);
        }
        if (!$device->isOnline()) {
            return response()->json(['ok' => false, 'message' => 'Your phone is offline. Open the Enrollzy Calling App and switch on "Take calls".'], 422);
        }
        [$ok, $msg] = CallingApp::canRing($me, $cid);
        if (!$ok) {
            return response()->json(['ok' => false, 'message' => $msg], 422);
        }
        if (!CallingApp::numberOf($cid)) {
            return response()->json(['ok' => false, 'message' => 'This student has no valid 10-digit mobile number.'], 422);
        }
        if ($err = CallingApp::claimLead($me, $cid)) {
            return response()->json(['ok' => false, 'message' => $err], 422);
        }
        // one waiting request per caller: a new click replaces an older one that the phone has not picked yet
        CallRequest::where('admin_id', $me->id)->where('status', 'pending')->update(['status' => 'expired', 'note' => 'Replaced by a newer ring.', 'updated_at' => now()]);
        $req = CallRequest::create(['admin_id' => $me->id, 'customer_id' => $cid, 'status' => 'pending']);

        return response()->json(['ok' => true, 'id' => $req->id, 'message' => 'Ringing on your phone…']);
    }

    /** the browser asks how its ring went (picked by the phone, refused, expired) */
    public function ringStatus(CallRequest $callRequest)
    {
        abort_unless($callRequest->admin_id === auth()->id(), 403);
        CallingApp::expireOld();
        $callRequest->refresh();

        return response()->json(['status' => $callRequest->status, 'note' => $callRequest->note]);
    }

    /** calls the phones reported: callers see their own, admins everyone's */
    public function calls(Request $request)
    {
        $this->ready();
        $me = auth()->user();
        $top = LeadAccess::isTop($me);
        $q = PhoneCall::with(['customer:id,name', 'staff:id,name'])->orderByDesc('started_at');
        if (!$top) {
            $q->where('admin_id', $me->id);
        } elseif ($request->filled('staff')) {
            $q->where('admin_id', (int) $request->input('staff'));
        }
        if (in_array($request->input('type'), ['outgoing', 'incoming', 'missed'], true)) {
            $request->input('type') === 'missed' ? $q->whereIn('direction', ['missed', 'rejected']) : $q->where('direction', $request->input('type'));
        }
        if ($request->filled('date')) {
            $q->whereDate('started_at', $request->input('date'));
        }
        $calls = $q->paginate(30)->withQueryString();
        $staff = $top ? Admin::whereIn('status', [1, '1', 'active'])->orderBy('name')->get(['id', 'name']) : collect();

        return view('admin.calling_app.calls', [
            'calls' => $calls, 'top' => $top, 'staff' => $staff,
            'showNumbers' => !CallingApp::numbersHiddenFor($me),
        ]);
    }

    /** play a recording (the caller who made it, or an admin) */
    public function recording(PhoneCall $call)
    {
        $me = auth()->user();
        // 30 Nov 2026: team leads may also play their team's recordings
        abort_unless($call->admin_id === $me->id || LeadAccess::isTop($me)
            || in_array((int) $call->admin_id, app(\App\Support\CallingApp\MobileData::class)->scope($me), true), 403);
        abort_unless($call->recording_path && Storage::disk('local')->exists($call->recording_path), 404);

        return Storage::disk('local')->response($call->recording_path, null, ['Cache-Control' => 'private, no-store']);
    }

    /** the app's install file (staff only, never a public link) */
    public function download()
    {
        abort_unless(Storage::disk('local')->exists(self::APK), 404, 'The app file has not been uploaded yet.');

        return Storage::disk('local')->download(self::APK, 'Enrollzy-Calling.apk', ['Content-Type' => 'application/vnd.android.package-archive']);
    }
}
