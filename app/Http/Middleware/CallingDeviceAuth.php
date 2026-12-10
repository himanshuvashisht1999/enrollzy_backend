<?php

namespace App\Http\Middleware;

use App\Models\Admin;
use App\Models\CallingDevice;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * 29 Nov 2026: Enrollzy Calling App API. The app sends "Authorization: Bearer <device token>" (given once when the phone
 * is paired with a 6-digit code from CRM > Calling App). The token is checked by its SHA-256 hash; a revoked phone or
 * a staff login that is switched off gets 401, and the app goes back to its pairing screen.
 */
class CallingDeviceAuth
{
    public function handle(Request $request, Closure $next): Response
    {
        $token = (string) $request->bearerToken();
        if (strlen($token) !== 64 || !ctype_xdigit($token)) {
            return response()->json(['error' => 'not_paired'], 401);
        }
        $device = CallingDevice::where('token_hash', hash('sha256', $token))->whereNull('revoked_at')->first();
        $admin = $device ? Admin::find($device->admin_id) : null;
        if (!$device || !$admin || !\App\Support\CallingApp\CallingApp::isActiveStaff($admin)) {
            return response()->json(['error' => 'not_paired'], 401);
        }
        // last seen: at most one write every 20 seconds per phone
        if (!$device->last_seen_at || $device->last_seen_at->lt(now()->subSeconds(20))) {
            $device->forceFill(['last_seen_at' => now()])->saveQuietly();
        }
        $request->attributes->set('calling_device', $device);
        $request->attributes->set('calling_admin', $admin);

        return $next($request);
    }
}
