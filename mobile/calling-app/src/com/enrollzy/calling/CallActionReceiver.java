package com.enrollzy.calling;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.telecom.Call;

/** Decline / Hang up buttons of the call alert (CallAlert). Answer opens the call screen instead (InCallActivity). */
public class CallActionReceiver extends BroadcastReceiver {
    static final String DECLINE = "com.enrollzy.calling.DECLINE";
    static final String HANG_UP = "com.enrollzy.calling.HANG_UP";

    @Override
    public void onReceive(Context context, Intent intent) {
        String a = intent.getAction();
        if (DECLINE.equals(a)) {
            Call c = EzInCallService.ringing();
            if (c != null) c.reject(false, null);
        } else if (HANG_UP.equals(a)) {
            Call c = EzInCallService.live();
            if (c != null) c.disconnect();
        }
        EzInCallService.changed();
    }
}
