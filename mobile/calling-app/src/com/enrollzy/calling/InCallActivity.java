package com.enrollzy.calling;

import android.app.Activity;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.telecom.Call;
import android.telecom.CallAudioState;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.GridLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.util.Locale;

/**
 * Secure mode call screen. A student's call shows the student's name only (from the CRM); a personal call shows the
 * number as usual. Screenshots and screen recording are blocked on this screen.
 */
public class InCallActivity extends Activity {
    /** the call screen is in front (the call alert then stays quiet instead of popping up) */
    static volatile boolean visible;
    private final Handler ui = new Handler(Looper.getMainLooper());
    private TextView who, state, timer;
    private Button answer, end, mute, speaker, hold, keys;
    private GridLayout pad;
    private long connectedAt;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE | WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        setShowWhenLocked(true);
        setTurnScreenOn(true);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER_HORIZONTAL);
        root.setBackgroundColor(Color.parseColor("#0F172A"));
        root.setPadding(40, 120, 40, 60);
        root.addView(text("ENROLLZY CALL", 13, "#D4AF37", true));
        who = text("…", 28, "#FFFFFF", true);
        state = text("", 16, "#CBD5E1", false);
        timer = text("", 20, "#FFFFFF", false);
        root.addView(who); root.addView(state); root.addView(timer);

        pad = new GridLayout(this);
        pad.setColumnCount(3);
        pad.setVisibility(View.GONE);
        for (String k : new String[]{"1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"}) {
            Button d = button(k, "#1E293B");
            d.setOnClickListener(v -> {
                Call c = EzInCallService.current();
                if (c != null) { c.playDtmfTone(k.charAt(0)); ui.postDelayed(c::stopDtmfTone, 200); }
            });
            pad.addView(d);
        }
        root.addView(pad);

        LinearLayout row1 = row();
        mute = button("Mute", "#334155");
        speaker = button("Speaker", "#334155");
        hold = button("Hold", "#334155");
        keys = button("Keypad", "#334155");
        row1.addView(mute); row1.addView(speaker); row1.addView(hold); row1.addView(keys);
        root.addView(row1);
        LinearLayout row2 = row();
        answer = button("Answer", "#16A34A");
        end = button("End", "#DC2626");
        row2.addView(answer); row2.addView(end);
        root.addView(row2);
        setContentView(root);

        answer.setOnClickListener(v -> { Call c = EzInCallService.ringing(); if (c != null) c.answer(0); });
        end.setOnClickListener(v -> {
            Call c = EzInCallService.current();
            if (c == null) { finish(); return; }
            if (c.getState() == Call.STATE_RINGING) c.reject(false, null); else c.disconnect();
        });
        mute.setOnClickListener(v -> {
            EzInCallService s = EzInCallService.instance;
            if (s != null && s.getCallAudioState() != null) s.setMuted(!s.getCallAudioState().isMuted());
        });
        speaker.setOnClickListener(v -> {
            EzInCallService s = EzInCallService.instance;
            if (s == null || s.getCallAudioState() == null) return;
            boolean on = s.getCallAudioState().getRoute() == CallAudioState.ROUTE_SPEAKER;
            s.setAudioRoute(on ? CallAudioState.ROUTE_WIRED_OR_EARPIECE : CallAudioState.ROUTE_SPEAKER);
        });
        hold.setOnClickListener(v -> {
            Call c = EzInCallService.current();
            if (c == null) return;
            if (c.getState() == Call.STATE_HOLDING) c.unhold(); else c.hold();
        });
        keys.setOnClickListener(v -> pad.setVisibility(pad.getVisibility() == View.VISIBLE ? View.GONE : View.VISIBLE));
        handle(getIntent());
    }

    @Override
    protected void onNewIntent(android.content.Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        handle(intent);
    }

    /** Answer tapped in the call alert: answer the ringing call (another call is put on hold by Android) */
    private void handle(android.content.Intent intent) {
        if (intent != null && CallAlert.ACTION_ANSWER.equals(intent.getAction())) {
            Call r = EzInCallService.ringing();
            if (r != null) r.answer(0);
            intent.setAction(null);
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        visible = true;
        EzInCallService.onChange = () -> ui.post(this::refresh);
        CallAlert.update(this);
        refresh();
        ui.post(tick);
    }

    @Override
    protected void onPause() {
        super.onPause();
        visible = false;
        EzInCallService.onChange = null;
        ui.removeCallbacks(tick);
        CallAlert.update(this);                  // left the call screen: the call alert (Hang up) pops up again
    }

    private final Runnable tick = new Runnable() {
        @Override public void run() {
            if (connectedAt > 0) {
                long s = (SystemClock.elapsedRealtime() - connectedAt) / 1000;
                timer.setText(String.format(Locale.ROOT, "%02d:%02d", s / 60, s % 60));
            }
            ui.postDelayed(this, 1000);
        }
    };

    private void refresh() {
        Call c = EzInCallService.current();
        if (c == null || c.getState() == Call.STATE_DISCONNECTED) { finish(); return; }
        who.setText(CallerName.of(this, c));
        int st = c.getState();
        boolean ringing = st == Call.STATE_RINGING;
        answer.setVisibility(ringing ? View.VISIBLE : View.GONE);
        end.setText(ringing ? "Decline" : "End");
        state.setText(ringing ? "Incoming call" : st == Call.STATE_DIALING || st == Call.STATE_CONNECTING ? "Calling…"
                : st == Call.STATE_HOLDING ? "On hold" : st == Call.STATE_ACTIVE ? "On call" : "");
        if (st == Call.STATE_ACTIVE && connectedAt == 0) connectedAt = SystemClock.elapsedRealtime();
        EzInCallService s = EzInCallService.instance;
        if (s != null && s.getCallAudioState() != null) {
            mute.setText(s.getCallAudioState().isMuted() ? "Unmute" : "Mute");
            speaker.setText(s.getCallAudioState().getRoute() == CallAudioState.ROUTE_SPEAKER ? "Earpiece" : "Speaker");
        }
        hold.setText(st == Call.STATE_HOLDING ? "Resume" : "Hold");
    }

    private TextView text(String s, int sp, String color, boolean bold) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(sp);
        t.setTextColor(Color.parseColor(color));
        t.setGravity(Gravity.CENTER);
        if (bold) t.setTypeface(Typeface.DEFAULT_BOLD);
        t.setPadding(0, 8, 0, 8);
        return t;
    }

    private LinearLayout row() {
        LinearLayout r = new LinearLayout(this);
        r.setGravity(Gravity.CENTER);
        r.setPadding(0, 30, 0, 0);
        return r;
    }

    private Button button(String label, String color) {
        Button bt = new Button(this);
        bt.setText(label);
        bt.setTextColor(Color.WHITE);
        bt.setAllCaps(false);
        GradientDrawable bg = new GradientDrawable();
        bg.setColor(Color.parseColor(color));
        bg.setCornerRadius(40);
        bt.setBackground(bg);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        lp.setMargins(12, 8, 12, 8);
        bt.setLayoutParams(lp);
        bt.setMinWidth(180);
        return bt;
    }
}
