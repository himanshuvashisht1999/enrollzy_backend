package com.enrollzy.calling;

import android.Manifest;
import android.app.Activity;
import android.app.NotificationManager;
import android.app.role.RoleManager;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.PowerManager;
import android.provider.Settings;
import android.telecom.TelecomManager;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/** Pairing screen, then the status screen: Take calls switch, SIMs used today, set-up checklist. */
public class MainActivity extends Activity {
    private final Handler ui = new Handler(Looper.getMainLooper());
    private LinearLayout root;
    private boolean pairing;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        // linked phones open straight into the CRM screen; this screen is the phone settings (More > Phone settings)
        if (new Prefs(this).paired() && !getIntent().getBooleanExtra("settings", false)) {
            startActivity(new Intent(this, CrmActivity.class));
            finish();
            return;
        }
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
        ScrollView sv = new ScrollView(this);
        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(48, 64, 48, 64);
        root.setBackgroundColor(Color.parseColor("#F1F5F9"));
        sv.addView(root);
        sv.setBackgroundColor(Color.parseColor("#F1F5F9"));
        setContentView(sv);
    }

    @Override
    protected void onResume() {
        super.onResume();
        render();
        ui.postDelayed(refresher, 2000);
    }

    @Override
    protected void onPause() {
        super.onPause();
        ui.removeCallbacks(refresher);
    }

    private final Runnable refresher = new Runnable() {
        @Override public void run() {
            if (!pairing && new Prefs(MainActivity.this).paired()) render();
            ui.postDelayed(this, 2000);
        }
    };

    private void render() {
        root.removeAllViews();
        Prefs p = new Prefs(this);
        title("Enrollzy Calling");
        if (!p.paired()) renderPairing(p); else renderStatus(p);
    }

    // ---------------- pairing ----------------
    private void renderPairing(Prefs p) {
        pairing = true;
        para("Calls to students go out from this phone's SIM and are saved on the student's record in the Enrollzy CRM.");
        para("Only calls with Enrollzy students are sent to the CRM. Personal calls are never stored.");
        label("CRM address");
        EditText url = input(p.url(), InputType.TYPE_TEXT_VARIATION_URI);
        label("Pairing code (CRM > Calling App > Get pairing code)");
        EditText code = input("", InputType.TYPE_CLASS_NUMBER);
        code.setTextSize(28);
        code.setGravity(Gravity.CENTER);
        TextView msg = para("");
        Button go = button("Link this phone", "#2563EB");
        go.setOnClickListener(v -> {
            String c = code.getText().toString().replaceAll("\\D", "");
            if (c.length() != 6) { msg.setText("Type the 6-digit code from the CRM."); return; }
            String u = url.getText().toString().trim();
            if (!u.startsWith("https://")) { msg.setText("The CRM address must start with https://"); return; }
            go.setEnabled(false);
            msg.setText("Linking…");
            p.url(u);
            new Thread(() -> {
                String err = null;
                try {
                    JSONObject body = new JSONObject().put("code", c).put("device_name", (Build.MANUFACTURER + " " + Build.MODEL).trim()).put("app_version", BuildInfo.VERSION);
                    Api.Resp r = Api.post(this, "pair", body);
                    if (r.ok() && r.json.optString("token").length() == 64) {
                        p.pair(r.json.optString("token"), r.json.optString("staff"));
                        if (r.json.optJSONObject("config") != null) p.config(r.json.optJSONObject("config"));
                        p.lastCallId(-1);
                    } else err = r.error();
                } catch (Exception e) {
                    err = "Could not reach the CRM: " + e.getMessage();
                }
                String fErr = err;
                ui.post(() -> {
                    if (fErr != null) { msg.setText(fErr); go.setEnabled(true); return; }
                    pairing = false;
                    askPermissions();
                    render();
                });
            }).start();
        });
    }

    // ---------------- status ----------------
    private void renderStatus(Prefs p) {
        pairing = false;
        JSONObject cfg = p.config();
        para("Linked to " + (p.staff().isEmpty() ? "your CRM login" : p.staff()));
        Button crm = button("Open CRM", "#0F59C7");
        crm.setOnClickListener(v -> {
            if (missingPermissions().size() > 0) { askPermissions(); return; }
            startActivity(new Intent(this, CrmActivity.class));
            finish();
        });
        LinearLayout card = card();
        Switch take = new Switch(this);
        take.setText("Take calls");
        take.setTextSize(20);
        take.setTypeface(Typeface.DEFAULT_BOLD);
        take.setChecked(p.taking() && CallService.running);
        take.setOnCheckedChangeListener((v, on) -> {
            if (on && missingPermissions().size() > 0) { askPermissions(); v.setChecked(false); return; }
            p.taking(on);
            if (on) { CallSync.baseline(this); CallService.start(this); } else CallService.stop(this);
        });
        card.addView(take);
        TextView st = new TextView(this);
        st.setText(p.taking() ? CallService.status : "Off. Switch on to get calls from the CRM.");
        st.setTextColor(Color.parseColor("#475569"));
        card.addView(st);

        label("SIMs today (limit " + p.simLimit() + " calls each)");
        List<Sims.Sim> sims = Sims.list(this);
        if (sims.isEmpty()) para("No SIM found yet. Allow Phone permission below.");
        for (Sims.Sim s : sims) {
            int n = p.today().optInt(String.valueOf(s.slot), 0);
            para("SIM " + (s.slot + 1) + (s.label.isEmpty() ? "" : " · " + s.label) + ":  " + n + " / " + p.simLimit() + (n >= p.simLimit() ? "  (limit reached)" : ""));
        }

        label("Set-up");
        List<String> miss = missingPermissions();
        check(miss.isEmpty(), "Permissions (phone, call log, SMS, notifications, audio)", "Allow", this::askPermissions);
        if (cfg.optBoolean("secure_mode")) {
            check(CallService.isDefaultDialer(this), "Secure mode: Enrollzy is the phone app (numbers fully hidden)", "Set", this::askDialerRole);
            callScreenChecks();
        } else if (cfg.optBoolean("hide_numbers")) {
            check(Cover.allowed(this), "Display over other apps (covers the number during calls)", "Allow", () ->
                    startActivity(new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:" + getPackageName()))));
        }
        PowerManager pm = getSystemService(PowerManager.class);
        check(pm.isIgnoringBatteryOptimizations(getPackageName()), "Battery: unrestricted (so calls arrive with the screen off)", "Allow", () ->
                startActivity(new Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:" + getPackageName()))));
        if (cfg.optBoolean("delete_recordings")) {
            check(CallSync.canDelete(this), "All files access (removes each recording from the phone after upload)", "Allow", () -> {
                if (Build.VERSION.SDK_INT >= 30) {
                    try {
                        startActivity(new Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION, Uri.parse("package:" + getPackageName())));
                    } catch (Exception e) {
                        startActivity(new Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION));
                    }
                } else {
                    requestPermissions(new String[]{Manifest.permission.WRITE_EXTERNAL_STORAGE}, 3);
                }
            });
        }
        if (cfg.optBoolean("upload_recordings")) {
            para("Recordings: turn on automatic call recording (all calls) in your phone's own Phone app settings. The app uploads each recording to the call in the CRM.");
        }
        if (!p.lastError().isEmpty()) {
            TextView e = para("Last problem: " + p.lastError());
            e.setTextColor(Color.parseColor("#B91C1C"));
        }
        Button sync = button("Report calls now", "#0F172A");
        sync.setOnClickListener(v -> new Thread(() -> {
            String r = CallSync.run(this);
            ui.post(() -> { new Prefs(this).lastError("ok".equals(r) ? "" : r); render(); });
        }).start());
        Button unlink = button("Unlink this phone", "#94A3B8");
        unlink.setOnClickListener(v -> { CallService.stop(this); p.unpair(); render(); });
        para("Version " + BuildInfo.VERSION);
    }

    /** 1.6: what the call screen and the call alert need, so incoming calls ring and show, and outgoing calls can be cut */
    private void callScreenChecks() {
        check(CallAlert.popsUp(this), "Call alerts pop up on the screen (Calls notifications on, Pop on screen)", "Allow", () -> {
            NotificationManager nm = getSystemService(NotificationManager.class);
            Intent i = nm != null && !nm.areNotificationsEnabled()
                    ? new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName())
                    : new Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName())
                        .putExtra(Settings.EXTRA_CHANNEL_ID, CallAlert.CH_ALERT);
            startActivity(i);
        });
        if (Build.VERSION.SDK_INT >= 34) {
            NotificationManager nm = getSystemService(NotificationManager.class);
            check(nm != null && nm.canUseFullScreenIntent(), "Full-screen calls (the call screen opens over the lock screen)", "Allow", () ->
                    startActivity(new Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, Uri.parse("package:" + getPackageName()))));
        }
        check(Cover.allowed(this), "Display over other apps (brings the call screen to the front)", "Allow", () ->
                startActivity(new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:" + getPackageName()))));
        String maker = Build.MANUFACTURER == null ? "" : Build.MANUFACTURER.toLowerCase(java.util.Locale.ROOT);
        if (maker.matches(".*(xiaomi|redmi|poco|vivo|oppo|realme|oneplus|iqoo|tecno|infinix).*")) {
            para("On this phone also open App info > Other permissions and allow \"Display pop-up windows while running in the background\" and \"Show on lock screen\", or calls may not appear on the screen.");
            Button info = button("Open App info", "#475569");
            info.setOnClickListener(v -> startActivity(new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + getPackageName()))));
        }
    }

    private List<String> wanted() {
        List<String> w = new ArrayList<>();
        w.add(Manifest.permission.CALL_PHONE);
        w.add(Manifest.permission.READ_PHONE_STATE);
        w.add(Manifest.permission.READ_PHONE_NUMBERS);
        w.add(Manifest.permission.READ_CALL_LOG);
        w.add(Manifest.permission.WRITE_CALL_LOG);
        w.add(Manifest.permission.SEND_SMS);
        if (Build.VERSION.SDK_INT >= 33) {
            w.add(Manifest.permission.POST_NOTIFICATIONS);
            w.add(Manifest.permission.READ_MEDIA_AUDIO);
        } else {
            w.add(Manifest.permission.READ_EXTERNAL_STORAGE);
        }
        return w;
    }

    private List<String> missingPermissions() {
        List<String> m = new ArrayList<>();
        for (String s : wanted()) if (checkSelfPermission(s) != PackageManager.PERMISSION_GRANTED) m.add(s);
        return m;
    }

    private void askPermissions() {
        List<String> m = missingPermissions();
        if (!m.isEmpty()) requestPermissions(m.toArray(new String[0]), 1);
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        CallSync.baseline(this);
        render();
    }

    private void askDialerRole() {
        if (Build.VERSION.SDK_INT >= 29) {
            RoleManager rm = getSystemService(RoleManager.class);
            if (rm != null && rm.isRoleAvailable(RoleManager.ROLE_DIALER)) startActivityForResult(rm.createRequestRoleIntent(RoleManager.ROLE_DIALER), 2);
        } else {
            startActivity(new Intent(TelecomManager.ACTION_CHANGE_DEFAULT_DIALER).putExtra(TelecomManager.EXTRA_CHANGE_DEFAULT_DIALER_PACKAGE_NAME, getPackageName()));
        }
    }

    // ---------------- small view helpers ----------------
    private void title(String s) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(26);
        t.setTypeface(Typeface.DEFAULT_BOLD);
        t.setTextColor(Color.parseColor("#0F172A"));
        t.setPadding(0, 0, 0, 16);
        root.addView(t);
    }

    private TextView para(String s) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(15);
        t.setTextColor(Color.parseColor("#334155"));
        t.setPadding(0, 8, 0, 8);
        root.addView(t);
        return t;
    }

    private void label(String s) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(14);
        t.setTypeface(Typeface.DEFAULT_BOLD);
        t.setTextColor(Color.parseColor("#0F172A"));
        t.setPadding(0, 28, 0, 6);
        root.addView(t);
    }

    private EditText input(String value, int type) {
        EditText e = new EditText(this);
        e.setText(value);
        e.setInputType(InputType.TYPE_CLASS_TEXT | type);
        e.setSingleLine(true);
        e.setBackgroundColor(Color.WHITE);
        e.setPadding(24, 24, 24, 24);
        root.addView(e, new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT));
        return e;
    }

    private Button button(String s, String color) {
        Button bt = new Button(this);
        bt.setText(s);
        bt.setAllCaps(false);
        bt.setTextColor(Color.WHITE);
        GradientDrawable bg = new GradientDrawable();
        bg.setColor(Color.parseColor(color));
        bg.setCornerRadius(24);
        bt.setBackground(bg);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 24, 0, 0);
        root.addView(bt, lp);
        return bt;
    }

    private LinearLayout card() {
        LinearLayout c = new LinearLayout(this);
        c.setOrientation(LinearLayout.VERTICAL);
        c.setPadding(32, 32, 32, 32);
        GradientDrawable bg = new GradientDrawable();
        bg.setColor(Color.WHITE);
        bg.setCornerRadius(28);
        c.setBackground(bg);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 16, 0, 8);
        root.addView(c, lp);
        return c;
    }

    private void check(boolean done, String text, String action, Runnable fix) {
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER_VERTICAL);
        row.setPadding(0, 6, 0, 6);
        TextView t = new TextView(this);
        t.setText((done ? "✓  " : "•  ") + text);
        t.setTextSize(15);
        t.setTextColor(Color.parseColor(done ? "#15803D" : "#B45309"));
        row.addView(t, new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f));
        if (!done) {
            Button bt = new Button(this);
            bt.setText(action);
            bt.setAllCaps(false);
            bt.setOnClickListener(v -> fix.run());
            row.addView(bt);
        }
        root.addView(row);
    }
}
