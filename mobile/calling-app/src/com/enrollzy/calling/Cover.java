package com.enrollzy.calling;

import android.content.Context;
import android.graphics.Color;
import android.graphics.PixelFormat;
import android.graphics.Typeface;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.provider.Settings;
import android.util.DisplayMetrics;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * Standard mode with "hide numbers" on: the phone's own dialer runs the call (so its recorder works) and this opaque
 * panel covers the top of the call screen, where the dialer shows the name and number. The bottom part with the
 * end / speaker / mute buttons stays free. Needs "Display over other apps".
 */
public final class Cover {
    private static View view;
    private static TextView timer;
    private static long since;
    private static final Handler ui = new Handler(Looper.getMainLooper());

    private Cover() {}

    public static boolean allowed(Context c) {
        return Settings.canDrawOverlays(c);
    }

    public static void show(Context c, String name, String status) {
        ui.post(() -> {
            if (!allowed(c)) return;
            if (view != null) { update(name, status); return; }
            Context app = c.getApplicationContext();
            WindowManager wm = app.getSystemService(WindowManager.class);
            DisplayMetrics dm = app.getResources().getDisplayMetrics();
            LinearLayout box = new LinearLayout(app);
            box.setOrientation(LinearLayout.VERTICAL);
            box.setGravity(Gravity.CENTER);
            box.setBackgroundColor(Color.parseColor("#0F172A"));
            int pad = (int) (24 * dm.density);
            box.setPadding(pad, pad * 2, pad, pad);
            TextView brand = text(app, "ENROLLZY CALL", 13, "#D4AF37", true);
            TextView who = text(app, name, 26, "#FFFFFF", true);
            who.setTag("name");
            TextView st = text(app, status, 15, "#CBD5E1", false);
            st.setTag("status");
            timer = text(app, "", 18, "#FFFFFF", false);
            TextView note = text(app, "Number hidden by Enrollzy", 12, "#94A3B8", false);
            box.addView(brand); box.addView(who); box.addView(st); box.addView(timer); box.addView(note);
            WindowManager.LayoutParams lp = new WindowManager.LayoutParams(
                    WindowManager.LayoutParams.MATCH_PARENT, (int) (dm.heightPixels * 0.42f),
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE | WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN
                            | WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL | WindowManager.LayoutParams.FLAG_SECURE,
                    PixelFormat.OPAQUE);
            lp.gravity = Gravity.TOP;
            try {
                wm.addView(box, lp);
                view = box;
                since = 0;
                tick();
            } catch (Exception ignored) { }
        });
    }

    /** call connected: start the timer */
    public static void connected() {
        ui.post(() -> { if (since == 0) since = SystemClock.elapsedRealtime(); update(null, "On call"); });
    }

    public static void update(String name, String status) {
        if (view == null) return;
        if (name != null) ((TextView) view.findViewWithTag("name")).setText(name);
        if (status != null) ((TextView) view.findViewWithTag("status")).setText(status);
    }

    public static void hide(Context c) {
        ui.post(() -> {
            if (view == null) return;
            try { c.getApplicationContext().getSystemService(WindowManager.class).removeView(view); } catch (Exception ignored) { }
            view = null;
            timer = null;
        });
    }

    private static void tick() {
        if (view == null) return;
        if (since > 0 && timer != null) {
            long s = (SystemClock.elapsedRealtime() - since) / 1000;
            timer.setText(String.format(java.util.Locale.ROOT, "%02d:%02d", s / 60, s % 60));
        }
        ui.postDelayed(Cover::tick, 1000);
    }

    private static TextView text(Context c, String s, int sp, String color, boolean bold) {
        TextView t = new TextView(c);
        t.setText(s);
        t.setTextSize(sp);
        t.setTextColor(Color.parseColor(color));
        t.setGravity(Gravity.CENTER);
        if (bold) t.setTypeface(Typeface.DEFAULT_BOLD);
        t.setPadding(0, 6, 0, 6);
        return t;
    }
}
