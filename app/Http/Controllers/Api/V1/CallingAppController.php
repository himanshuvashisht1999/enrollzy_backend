<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\CallingDevice;
use App\Models\CallRequest;
use App\Models\LeadAssignment;
use App\Models\PhoneCall;
use App\Support\CallingApp\CallingApp;
use App\Support\Phone;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

/**
 * /api/v1/calling-app: the Enrollzy Calling App (Android) talks to the CRM here (29 Nov 2026).
 * pair -> device token; heartbeat (every few seconds while "take calls" is on) -> config + the next "ring on my phone"
 * request; calls -> the call facts from the phone; recording -> the phone's own recording of a call (standard mode).
 * Personal calls are never kept: an incoming / missed call is stored only when the number belongs to a student.
 */
class CallingAppController extends Controller
{
    public function pair(Request $request)
    {
        $data = $request->validate([
            'code' => 'required|string|max:12',
            'device_name' => 'nullable|string|max:100',
            'app_version' => 'nullable|string|max:20',
        ]);
        abort_unless(CallingApp::ready(), 503);
        $adminId = CallingApp::takePairCode($data['code']);
        $admin = $adminId ? \App\Models\Admin::find($adminId) : null;
        if (!$admin) {
            return response()->json(['error' => 'That code is wrong or has expired. Make a new one in CRM > Calling App.'], 422);
        }
        [$plain, $hash] = CallingApp::newToken();
        $device = CallingDevice::create([
            'admin_id' => $admin->id,
            'name' => $data['device_name'] ?? 'Android phone',
            'token_hash' => $hash,
            'app_version' => $data['app_version'] ?? null,
            'last_seen_at' => now(),
        ]);

        return response()->json(['token' => $plain, 'device_id' => $device->id, 'staff' => $admin->name, 'config' => CallingApp::appConfig($admin)]);
    }

    /** every few seconds while the app takes calls: report SIMs, get config, today's counts and the next request */
    public function heartbeat(Request $request)
    {
        /** @var CallingDevice $device */
        $device = $request->attributes->get('calling_device');
        $admin = $request->attributes->get('calling_admin');
        $data = $request->validate([
            'sims' => 'nullable|array|max:4',
            'sims.*.slot' => 'required|integer|min:0|max:3',
            'sims.*.label' => 'nullable|string|max:40',
            'app_version' => 'nullable|string|max:20',
            'busy' => 'nullable|boolean', // a call is in progress on the phone: hand out nothing now
        ]);
        if (array_key_exists('sims', $data) || !empty($data['app_version'])) {
            $device->forceFill(array_filter([
                'sims' => $data['sims'] ?? $device->sims,
                'app_version' => $data['app_version'] ?? $device->app_version,
            ], fn ($v) => $v !== null))->saveQuietly();
        }

        CallingApp::expireOld();
        $next = null;
        if (!$request->boolean('busy')) DB::transaction(function () use ($admin, $device, &$next) {
            // 30 Nov 2026: an SMS job (Send details) goes only to app 1.1+; an older app would treat it as a call
            $smsOk = version_compare((string) $device->app_version, \App\Support\CallingApp\Shares::APP_MIN, '>=');
            $req = CallRequest::where('admin_id', $admin->id)->where('status', 'pending')
                ->when(!$smsOk && \Illuminate\Support\Facades\Schema::hasColumn('call_requests', 'kind'), fn ($q) => $q->where('kind', 'call'))
                ->orderBy('id')->lockForUpdate()->first();
            if (!$req) return;
            $phone = CallingApp::numberOf((int) $req->customer_id);
            if (!$phone) {
                $req->update(['status' => 'refused', 'note' => 'This student has no valid 10-digit mobile number.']);
                return;
            }
            $req->update(['status' => 'picked', 'device_id' => $device->id, 'picked_at' => now()]);
            $name = DB::table('users')->where('id', $req->customer_id)->value('name');
            $next = ['id' => $req->id, 'kind' => $req->kind ?? 'call', 'text' => ($req->kind ?? 'call') === 'sms' ? (string) $req->payload : null,
                'customer_id' => (int) $req->customer_id, 'name' => $name ?: 'Student', 'phone' => $phone,
                'attempts_today' => CallingApp::attemptsToday((int) $req->customer_id)];
        });

        return response()->json([
            'staff' => $admin->name,
            'config' => CallingApp::appConfig($admin),
            'today' => (object) CallingApp::todayBySim($device->id),
            'request' => $next,
        ]);
    }

    /** the app's own CRM screen: "Call" tapped - check the rules and give the number so the phone dials at once */
    public function dial(Request $request)
    {
        $device = $request->attributes->get('calling_device');
        $admin = $request->attributes->get('calling_admin');
        $cid = (int) $request->validate(['customer_id' => 'required|integer|min:1'])['customer_id'];
        [$ok, $msg] = CallingApp::canRing($admin, $cid);
        if (!$ok) return response()->json(['ok' => false, 'message' => $msg], 422);
        $phone = CallingApp::numberOf($cid);
        if (!$phone) return response()->json(['ok' => false, 'message' => 'This student has no valid 10-digit mobile number.'], 422);
        if ($err = CallingApp::claimLead($admin, $cid)) return response()->json(['ok' => false, 'message' => $err], 422);
        CallRequest::where('admin_id', $admin->id)->where('status', 'pending')->update(['status' => 'expired', 'note' => 'Replaced by a call from the app.', 'updated_at' => now()]);
        // 2 Dec 2026: payload 'app' = started inside the app, so the app asks for this call's status before the next student
        $req = CallRequest::create(['admin_id' => $admin->id, 'customer_id' => $cid, 'device_id' => $device->id, 'status' => 'picked', 'picked_at' => now(), 'payload' => 'app']);

        return response()->json(['ok' => true, 'request_id' => $req->id, 'phone' => $phone,
            'name' => DB::table('users')->where('id', $cid)->value('name') ?: 'Student', 'today' => (object) CallingApp::todayBySim($device->id)]);
    }

    /** secure mode: whose number is calling? A student's name, or nothing for a personal call (the number is not kept) */
    public function lookup(Request $request)
    {
        $data = $request->validate(['phone' => 'required|string|max:30']);
        $row = CallingApp::customerFor($data['phone']);

        return response()->json(['lead' => (bool) $row, 'name' => $row->name ?? null]);
    }

    /** the app could not dial a picked request (SIM limit reached, no SIM, permission missing) */
    public function requestResult(Request $request, int $id)
    {
        $device = $request->attributes->get('calling_device');
        $data = $request->validate(['status' => 'required|in:done,refused', 'note' => 'nullable|string|max:160']);
        CallRequest::where('id', $id)->where('device_id', $device->id)->update(['status' => $data['status'], 'note' => $data['note'] ?? null, 'updated_at' => now()]);

        return response()->json(['ok' => true]);
    }

    /** call facts from the phone's call log; returns which calls to remove from the phone and SMS to send */
    public function calls(Request $request)
    {
        /** @var CallingDevice $device */
        $device = $request->attributes->get('calling_device');
        $admin = $request->attributes->get('calling_admin');
        $data = $request->validate([
            'calls' => 'required|array|max:200',
            'calls.*.key' => 'required|string|max:64',
            'calls.*.phone' => 'required|string|max:30',
            'calls.*.direction' => 'required|in:outgoing,incoming,missed,rejected',
            'calls.*.started_at' => 'required|integer|min:1000000000000',
            'calls.*.duration' => 'nullable|integer|min:0|max:86400',
            'calls.*.sim_slot' => 'nullable|integer|min:0|max:3',
            'calls.*.sim_label' => 'nullable|string|max:40',
            'calls.*.request_id' => 'nullable|integer',
        ]);
        $cfg = CallingApp::appConfig($admin);
        $stored = 0;
        $leadKeys = [];
        $sms = [];
        foreach ($data['calls'] as $c) {
            $req = !empty($c['request_id']) ? CallRequest::where('id', $c['request_id'])->where('device_id', $device->id)->first() : null;
            $customerId = $req ? (int) $req->customer_id : (int) (CallingApp::customerFor($c['phone'])->id ?? 0);
            if (!$customerId) {
                // a personal / unknown number: the call is not kept. 2 Dec 2026: only a count for the daily report
                // (the phone's call id, direction, time and length; never the number)
                if (\App\Support\Calling\DailyCallReport::ready()) {
                    rescue(fn () => DB::table('calling_unknown_calls')->insertOrIgnore(['device_id' => $device->id, 'admin_id' => $admin->id,
                        'device_call_key' => $c['key'], 'direction' => $c['direction'],
                        'started_at' => Carbon::createFromTimestampMs($c['started_at'])->setTimezone(config('app.timezone')),
                        'duration_sec' => (int) ($c['duration'] ?? 0), 'created_at' => now()]), null, false);
                }
                continue;
            }
            $leadKeys[] = $c['key'];
            $started = Carbon::createFromTimestampMs($c['started_at'])->setTimezone(config('app.timezone'));
            $call = PhoneCall::firstOrCreate(
                ['device_id' => $device->id, 'device_call_key' => $c['key']],
                [
                    'admin_id' => $admin->id,
                    'customer_id' => $customerId,
                    'call_request_id' => $req->id ?? null,
                    'phone' => Phone::ten($c['phone']) ?? substr(preg_replace('/\D/', '', $c['phone']), -15),
                    'direction' => $c['direction'],
                    'sim_slot' => $c['sim_slot'] ?? null,
                    'sim_label' => $c['sim_label'] ?? null,
                    'started_at' => $started,
                    'duration_sec' => (int) ($c['duration'] ?? 0),
                ]
            );
            if (!$call->wasRecentlyCreated) continue;
            $stored++;
            if ($req && $req->status === 'picked') {
                $req->update(['status' => 'done']);
            }
            // (30 Nov 2026: a student's call no longer touches lead_assignments.updated_at. That is the assignment time the
            // calling dashboard counts from, so it made called leads look new again. Missed calls show in "Called you".)
            if ($cfg['missed_sms'] && in_array($c['direction'], ['missed', 'rejected'], true) && $started->isToday()) {
                $alreadyToday = PhoneCall::where('customer_id', $customerId)->whereIn('direction', ['missed', 'rejected'])
                    ->where('started_at', '>=', now()->startOfDay())->where('id', '<>', $call->id)->exists();
                if (!$alreadyToday) {
                    $sms[] = ['phone' => $call->phone, 'text' => CallingApp::setting('missed_sms_text'), 'sim_slot' => $call->sim_slot];
                    // 1 Dec 2026: kept for the app's SMS list (Calls > SMS); the phone sends it right after this answer
                    rescue(fn () => CallRequest::create(['admin_id' => $admin->id, 'customer_id' => $customerId, 'device_id' => $device->id,
                        'kind' => 'auto_sms', 'status' => 'done', 'payload' => CallingApp::setting('missed_sms_text'),
                        'note' => 'Sent automatically after a missed call']), null, false);
                }
            }
        }

        return response()->json(['stored' => $stored, 'lead_keys' => $leadKeys, 'sms' => $sms, 'today' => (object) CallingApp::todayBySim($device->id)]);
    }

    /** the phone's own recording of a call (standard mode only) */
    public function recording(Request $request)
    {
        $device = $request->attributes->get('calling_device');
        abort_unless(CallingApp::appConfig($request->attributes->get('calling_admin'))['upload_recordings'], 403);
        $request->validate([
            'key' => 'required|string|max:64',
            'file' => 'required|file|max:30720|mimes:m4a,mp3,amr,aac,ogg,oga,wav,3gp,opus,mp4,webm',
        ]);
        $call = PhoneCall::where('device_id', $device->id)->where('device_call_key', $request->input('key'))->first();
        if (!$call) {
            return response()->json(['error' => 'unknown call'], 404);
        }
        if ($call->recording_path) {
            return response()->json(['ok' => true, 'already' => true]);
        }
        $file = $request->file('file');
        $ext = strtolower($file->getClientOriginalExtension() ?: 'm4a');
        $path = $file->storeAs('call-recordings/' . $call->started_at->format('Y-m'), $call->id . '_' . bin2hex(random_bytes(4)) . '.' . $ext, 'local');
        $call->update(['recording_path' => $path, 'recording_size' => $file->getSize()]);

        return response()->json(['ok' => true]);
    }
}
