package com.enrollzy.calling;

import android.Manifest;
import android.annotation.SuppressLint;
import android.content.Context;
import android.content.pm.PackageManager;
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.net.wifi.WifiInfo;
import android.net.wifi.WifiManager;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/**
 * 1 Dec 2026: proof for an attendance punch - the phone's location (with Android's "mock location" flag, so fake-GPS apps
 * are refused by the CRM) and the Wi-Fi router the phone is connected to (BSSID). The CRM decides whether that is the office.
 */
public final class Attendance {
    public interface Done { void proof(JSONObject proof, String problem); }

    private static final long WAIT_MS = 12000;      // look for a good fix this long
    private static final float GOOD_M = 40f;        // stop early once a fix is this accurate

    private Attendance() {}

    public static boolean allowed(Context c) {
        return c.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED;
    }

    @SuppressLint("MissingPermission")
    public static void gather(Context c, Done done) {
        Context app = c.getApplicationContext();
        JSONObject p = new JSONObject();
        try {
            WifiManager wm = app.getSystemService(WifiManager.class);
            if (wm != null && wm.isWifiEnabled()) {
                @SuppressWarnings("deprecation") WifiInfo wi = wm.getConnectionInfo();
                if (wi != null) {
                    String b = wi.getBSSID();
                    if (b != null && !"02:00:00:00:00:00".equals(b)) p.put("bssid", b);
                    String s = wi.getSSID();
                    if (s != null && !s.contains("unknown ssid")) p.put("ssid", s.replace("\"", ""));
                }
            }
        } catch (Exception ignored) { }

        LocationManager lm = app.getSystemService(LocationManager.class);
        boolean on = lm != null && (Build.VERSION.SDK_INT < 28 || lm.isLocationEnabled());
        if (!on || !allowed(app)) {
            done.proof(p, !allowed(app) ? "Allow Location for the Enrollzy Calling app to mark attendance." : "Turn on Location (GPS) to mark attendance.");
            return;
        }
        List<String> providers = new ArrayList<>();
        if (lm.isProviderEnabled(LocationManager.GPS_PROVIDER)) providers.add(LocationManager.GPS_PROVIDER);
        if (lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) providers.add(LocationManager.NETWORK_PROVIDER);
        final Location[] best = {null};
        // a fresh last-known fix to start from (under 2 minutes old)
        for (String pr : providers) {
            try {
                Location l = lm.getLastKnownLocation(pr);
                if (l != null && System.currentTimeMillis() - l.getTime() < 120_000 && better(l, best[0])) best[0] = l;
            } catch (Exception ignored) { }
        }
        final Handler h = new Handler(Looper.getMainLooper());
        final boolean[] finished = {false};
        final List<LocationListener> listeners = new ArrayList<>();
        final Runnable finish = () -> {
            if (finished[0]) return;
            finished[0] = true;
            for (LocationListener ll : listeners) { try { lm.removeUpdates(ll); } catch (Exception ignored) { } }
            try {
                if (best[0] != null) {
                    Location l = best[0];
                    p.put("lat", l.getLatitude());
                    p.put("lng", l.getLongitude());
                    if (l.hasAccuracy()) p.put("accuracy", Math.round(l.getAccuracy()));
                    @SuppressWarnings("deprecation") boolean mock = Build.VERSION.SDK_INT >= 31 ? l.isMock() : l.isFromMockProvider();
                    p.put("mock", mock);
                }
            } catch (Exception ignored) { }
            done.proof(p, null);
        };
        if (providers.isEmpty()) { finish.run(); return; }
        h.post(() -> {
            for (String pr : providers) {
                LocationListener ll = new LocationListener() {
                    @Override public void onLocationChanged(Location l) {
                        if (better(l, best[0])) best[0] = l;
                        if (best[0] != null && best[0].hasAccuracy() && best[0].getAccuracy() <= GOOD_M) finish.run();
                    }
                    @Override public void onStatusChanged(String s, int i, Bundle b) { }
                    @Override public void onProviderEnabled(String s) { }
                    @Override public void onProviderDisabled(String s) { }
                };
                listeners.add(ll);
                try { lm.requestLocationUpdates(pr, 1000, 0, ll, Looper.getMainLooper()); } catch (Exception ignored) { }
            }
        });
        h.postDelayed(finish, WAIT_MS);
    }

    private static boolean better(Location a, Location b) {
        if (a == null) return false;
        if (b == null) return true;
        if (!a.hasAccuracy()) return false;
        if (!b.hasAccuracy()) return true;
        return a.getAccuracy() <= b.getAccuracy();
    }
}
