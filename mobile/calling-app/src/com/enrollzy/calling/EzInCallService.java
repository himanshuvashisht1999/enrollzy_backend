package com.enrollzy.calling;

import android.content.Intent;
import android.telecom.Call;
import android.telecom.CallAudioState;
import android.telecom.InCallService;

import java.util.ArrayList;
import java.util.List;

/**
 * Secure mode: Enrollzy is the phone's dialer, so Android hands every call to this service and our own call screen
 * (InCallActivity) shows it. A student's call shows only the student's name, never the digits.
 * 1.6: every call also gets a call alert (CallAlert: ringtone, Answer / Decline, Hang up), because Android blocks
 * opening the call screen from the background - incoming calls used to be silent and invisible.
 */
public class EzInCallService extends InCallService {
    public static volatile EzInCallService instance;
    public static final List<Call> calls = new ArrayList<>();
    public static volatile Runnable onChange;

    private final Call.Callback cb = new Call.Callback() {
        @Override public void onStateChanged(Call call, int state) { changed(); }
        @Override public void onDetailsChanged(Call call, Call.Details details) { changed(); }
    };

    @Override
    public void onCreate() {
        super.onCreate();
        instance = this;
        CallAlert.channels(this);
    }

    @Override
    public void onDestroy() {
        CallAlert.cancel(this);
        instance = null;
        super.onDestroy();
    }

    @Override
    public void onCallAdded(Call call) {
        synchronized (calls) { calls.add(call); }
        call.registerCallback(cb);
        changed();                                   // ring + call alert first: works even when the screen can't open
        try {                                        // opens straight away when Android allows it (app in front, etc.)
            Intent i = new Intent(this, InCallActivity.class);
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP);
            startActivity(i);
        } catch (Exception ignored) { }
    }

    @Override
    public void onCallRemoved(Call call) {
        call.unregisterCallback(cb);
        synchronized (calls) { calls.remove(call); }
        changed();
        // report the call to the CRM a few seconds later (the call log row appears after the call)
        new android.os.Handler(getMainLooper()).postDelayed(() -> new Thread(() -> CallSync.run(getApplicationContext())).start(), 4000);
    }

    @Override
    public void onCallAudioStateChanged(CallAudioState audioState) { changed(); }

    /** the call the screen is about: a ringing call first (so Answer answers it, also during another call) */
    public static Call current() {
        Call r = ringing();
        if (r != null) return r;
        synchronized (calls) {
            for (Call c : calls) if (c.getState() != Call.STATE_DISCONNECTED) return c;
            return calls.isEmpty() ? null : calls.get(calls.size() - 1);
        }
    }

    /** an incoming call that is ringing now, or null */
    public static Call ringing() {
        synchronized (calls) {
            for (Call c : calls) if (c.getState() == Call.STATE_RINGING) return c;
        }
        return null;
    }

    /** a call being dialled, on, or on hold (not ringing, not ended), or null */
    public static Call live() {
        synchronized (calls) {
            Call held = null;
            for (Call c : calls) {
                int s = c.getState();
                if (s == Call.STATE_ACTIVE || s == Call.STATE_DIALING || s == Call.STATE_CONNECTING
                        || s == Call.STATE_SELECT_PHONE_ACCOUNT || s == Call.STATE_PULLING_CALL) return c;
                if (s == Call.STATE_HOLDING) held = c;
            }
            return held;
        }
    }

    /** redraw the call screen and the call alert (main thread) */
    public static void changed() {
        CallAlert.update(instance);
        Runnable r = onChange;
        if (r != null) r.run();
    }
}
