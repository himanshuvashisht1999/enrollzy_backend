package com.enrollzy.calling;

import android.annotation.SuppressLint;
import android.content.Context;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.telecom.TelecomManager;

import org.json.JSONObject;

import java.util.List;

/**
 * Dials a student from the right SIM, for both ways of calling: a "Ring on my phone" request picked up by CallService,
 * and a Call tap in the app's own CRM screen. Checks the mode (secure / cover), picks the SIM with the fewest calls
 * today under the limit, remembers the CRM request so the call log row can be linked to it, then dials.
 */
public final class Dialer {
    public interface Done { void failed(String why); }

    /** the student the app last dialled from its CRM screen (to open their status form after the call) */
    public static volatile long lastCustomerId;
    public static volatile long lastDialAt;

    private Dialer() {}

    /** returns an error to show, or null when dialling has started */
    @SuppressLint("MissingPermission")
    public static String dial(Context c, long requestId, long customerId, String phone, String name, Done onFail) {
        Prefs p = new Prefs(c);
        List<Sims.Sim> sims = Sims.list(c);
        if (sims.isEmpty()) return "No SIM found on the phone (or Phone permission is off).";
        if (p.secureMode() && !CallService.isDefaultDialer(c)) return "Secure mode is on: make Enrollzy the phone app first (More > Phone settings).";
        if (!p.secureMode() && p.hideNumbers() && !Cover.allowed(c)) return "Allow \"Display over other apps\" for Enrollzy Calling (More > Phone settings), so the number can be covered.";
        Sims.Sim sim = Sims.pick(sims, p.today(), p.simLimit());
        if (sim == null) return "Every SIM on this phone has reached today's limit of " + p.simLimit() + " calls.";
        try {
            JSONObject pend = p.pending();
            pend.put(phone, new JSONObject().put("req", requestId).put("t", System.currentTimeMillis()).put("name", name));
            p.pending(pend);
            JSONObject today = p.today();
            today.put(String.valueOf(sim.slot), today.optInt(String.valueOf(sim.slot), 0) + 1); // until the CRM confirms
            p.today(today);
        } catch (Exception ignored) { }
        lastCustomerId = customerId;
        lastDialAt = System.currentTimeMillis();
        if (!p.secureMode() && p.hideNumbers()) Cover.show(c, name, "Calling from SIM " + (sim.slot + 1) + "…");
        new Handler(Looper.getMainLooper()).post(() -> {
            try {
                Bundle extras = new Bundle();
                if (sim.handle != null) extras.putParcelable(TelecomManager.EXTRA_PHONE_ACCOUNT_HANDLE, sim.handle);
                c.getSystemService(TelecomManager.class).placeCall(Uri.fromParts("tel", phone, null), extras);
            } catch (SecurityException e) {
                Cover.hide(c);
                lastCustomerId = 0;
                if (onFail != null) onFail.failed("Phone permission is off for Enrollzy Calling.");
            }
        });
        return null;
    }
}
