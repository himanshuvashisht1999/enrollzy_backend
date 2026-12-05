package com.enrollzy.calling;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** After the phone restarts, switch "Take calls" back on if it was on. */
public class BootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent i) {
        if (!Intent.ACTION_BOOT_COMPLETED.equals(i.getAction())) return;
        Prefs p = new Prefs(c);
        if (p.paired() && p.taking()) {
            try { CallService.start(c); } catch (Exception ignored) { }
        }
    }
}
