package com.enrollzy.calling;

import android.annotation.SuppressLint;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.app.role.RoleManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.IBinder;
import android.os.Looper;
import android.telecom.TelecomManager;
import android.telephony.PhoneStateListener;
import android.telephony.TelephonyManager;

import org.json.JSONObject;

import java.util.List;

/**
 * "Take calls" (foreground service): every 3 seconds tells the CRM the phone is ready and picks up "Ring on my phone"
 * requests; dials them from the SIM with the fewest calls today (under the daily limit); reports calls every 15 s and
 * right after each call; covers the number on the phone's call screen in standard mode when numbers are hidden.
 */
public class CallService extends Service {
    private static final String CHANNEL = "taking_calls";
    private static final int NOTE_ID = 7;
    public static volatile String status = "Starting…";
    public static volatile boolean running;

    private HandlerThread thread;
    private Handler work;
    private final Handler main = new Handler(Looper.getMainLooper());
    private TelephonyManager tel;
    private PhoneStateListener listener;
    private volatile int callState = TelephonyManager.CALL_STATE_IDLE;
    private long lastSync;
    private long lastAppDial;

    public static void start(Context c) {
        Intent i = new Intent(c, CallService.class);
        if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i); else c.startService(i);
    }

    public static void stop(Context c) {
        c.stopService(new Intent(c, CallService.class));
    }

    @Override public IBinder onBind(Intent intent) { return null; }

    @Override
    public void onCreate() {
        super.onCreate();
        NotificationManager nm = getSystemService(NotificationManager.class);
        nm.createNotificationChannel(new NotificationChannel(CHANNEL, "Taking calls", NotificationManager.IMPORTANCE_LOW));
        Notification n = note("Ready for calls from the CRM");
        if (Build.VERSION.SDK_INT >= 34) startForeground(NOTE_ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
        else startForeground(NOTE_ID, n);
        thread = new HandlerThread("ez-calls");
        thread.start();
        work = new Handler(thread.getLooper());
        running = true;
        listenCalls();
        work.post(loop);
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        return START_STICKY;
    }

    @Override
    public void onDestroy() {
        running = false;
        status = "Stopped";
        if (tel != null && listener != null) tel.listen(listener, PhoneStateListener.LISTEN_NONE);
        if (work != null) work.removeCallbacksAndMessages(null);
        if (thread != null) thread.quitSafely();
        Cover.hide(this);
        super.onDestroy();
    }

    private Notification note(String text) {
        PendingIntent open = PendingIntent.getActivity(this, 0, new Intent(this, MainActivity.class), PendingIntent.FLAG_IMMUTABLE);
        return new Notification.Builder(this, CHANNEL)
                .setSmallIcon(android.R.drawable.stat_sys_phone_call)
                .setContentTitle("Enrollzy Calling")
                .setContentText(text)
                .setContentIntent(open)
                .setOngoing(true)
                .build();
    }

    private void updateNote(String text) {
        status = text;
        getSystemService(NotificationManager.class).notify(NOTE_ID, note(text));
    }

    private final Runnable loop = new Runnable() {
        @Override public void run() {
            Prefs p = new Prefs(CallService.this);
            if (!p.paired() || !p.taking()) { stopSelf(); return; }
            try {
                heartbeat(p);
            } catch (Exception e) {
                status = "No internet: retrying…";
                p.lastError("heartbeat: " + e.getMessage());
            }
            if (System.currentTimeMillis() - lastSync > 15_000 && callState == TelephonyManager.CALL_STATE_IDLE) {
                lastSync = System.currentTimeMillis();
                String r = CallSync.run(CallService.this);
                if (!"ok".equals(r)) p.lastError("sync: " + r);
            }
            if (running) work.postDelayed(this, 3000);
        }
    };

    private void heartbeat(Prefs p) throws Exception {
        List<Sims.Sim> sims = Sims.list(this);
        JSONObject body = new JSONObject()
                .put("sims", Sims.toJson(sims))
                .put("app_version", BuildInfo.VERSION)
                .put("busy", callState != TelephonyManager.CALL_STATE_IDLE);
        Api.Resp r = Api.post(this, "heartbeat", body);
        if (r.code == 401) { p.unpair(); updateNote("Unlinked by the CRM. Pair again."); stopSelf(); return; }
        if (!r.ok()) { status = r.error(); return; }
        p.lastOk(System.currentTimeMillis());
        if (r.json.optJSONObject("config") != null) p.config(r.json.optJSONObject("config"));
        if (r.json.optJSONObject("today") != null) p.today(r.json.optJSONObject("today"));
        p.staff(r.json.optString("staff", p.staff()));
        if (!status.startsWith("Calling")) status = "Ready · " + p.staff();
        JSONObject req = r.json.optJSONObject("request");
        if (req != null) {
            if ("sms".equals(req.optString("kind"))) sendSms(sims, req); // 1.1: "Send details" SMS
            else dial(p, sims, req);
        }
    }

    /** 1.1: a "Send details" job - text the student's page link from this phone's SIM (the number never shows) */
    @SuppressLint("MissingPermission")
    private void sendSms(List<Sims.Sim> sims, JSONObject req) {
        long id = req.optLong("id");
        String phone = req.optString("phone");
        String text = req.optString("text");
        if (text.isEmpty() || phone.isEmpty()) { refuse(id, "Nothing to send."); return; }
        if (checkSelfPermission(android.Manifest.permission.SEND_SMS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
            refuse(id, "SMS permission is off for Enrollzy Calling (open the app > Allow).");
            return;
        }
        Sims.Sim sim = Sims.pick(sims, new Prefs(this).today(), Integer.MAX_VALUE);
        try {
            android.telephony.SmsManager sm;
            if (Build.VERSION.SDK_INT >= 31) {
                sm = getSystemService(android.telephony.SmsManager.class);
                if (sim != null) sm = sm.createForSubscriptionId(sim.subId);
            } else {
                sm = sim != null ? android.telephony.SmsManager.getSmsManagerForSubscriptionId(sim.subId) : android.telephony.SmsManager.getDefault();
            }
            java.util.ArrayList<String> parts = sm.divideMessage(text);
            if (parts.size() > 1) sm.sendMultipartTextMessage(phone, null, parts, null, null);
            else sm.sendTextMessage(phone, null, text, null, null);
            updateNote("Details SMS sent to " + req.optString("name", "student"));
            try { Api.post(this, "requests/" + id + "/result", new JSONObject().put("status", "done")); } catch (Exception ignored) { }
        } catch (Exception e) {
            refuse(id, "The phone could not send the SMS: " + e.getMessage());
        }
    }

    /** a "Ring on my phone" request from the CRM (laptop or phone browser) */
    private void dial(Prefs p, List<Sims.Sim> sims, JSONObject req) {
        long id = req.optLong("id");
        String name = req.optString("name", "Student");
        lastAppDial = System.currentTimeMillis();
        String err = Dialer.dial(this, id, req.optLong("customer_id"), req.optString("phone"), name, why -> work.post(() -> refuse(id, why)));
        if (err != null) refuse(id, err);
        else updateNote("Calling " + name);
    }

    private void refuse(long id, String why) {
        status = why;
        try { Api.post(this, "requests/" + id + "/result", new JSONObject().put("status", "refused").put("note", why)); } catch (Exception ignored) { }
    }

    public static boolean isDefaultDialer(Context c) {
        if (Build.VERSION.SDK_INT >= 29) {
            RoleManager rm = c.getSystemService(RoleManager.class);
            return rm != null && rm.isRoleHeld(RoleManager.ROLE_DIALER);
        }
        TelecomManager tm = c.getSystemService(TelecomManager.class);
        return tm != null && c.getPackageName().equals(tm.getDefaultDialerPackage());
    }

    /** call state: cover / uncover the phone's call screen, report the call when it ends */
    @SuppressWarnings("deprecation")
    private void listenCalls() {
        tel = getSystemService(TelephonyManager.class);
        listener = new PhoneStateListener() {
            @Override public void onCallStateChanged(int state, String number) {
                int before = callState;
                callState = state;
                Prefs p = new Prefs(CallService.this);
                boolean cover = !p.secureMode() && p.hideNumbers();
                if (state == TelephonyManager.CALL_STATE_RINGING && cover && number != null && !number.isEmpty()) {
                    // a student calling back: cover the number with their name (personal calls are left alone)
                    Cover.show(CallService.this, "Incoming call", "Checking…");
                    work.post(() -> {
                        try {
                            Api.Resp r = Api.post(CallService.this, "lookup", new JSONObject().put("phone", number));
                            if (r.ok() && r.json.optBoolean("lead")) Cover.update(r.json.optString("name"), "Student calling");
                            else Cover.hide(CallService.this);
                        } catch (Exception e) {
                            Cover.update("Incoming call", "Number hidden");
                        }
                    });
                } else if (state == TelephonyManager.CALL_STATE_OFFHOOK) {
                    if (cover) Cover.connected();
                } else if (state == TelephonyManager.CALL_STATE_IDLE && before != TelephonyManager.CALL_STATE_IDLE) {
                    Cover.hide(CallService.this);
                    updateNote("Ready · " + p.staff());
                    work.postDelayed(() -> { lastSync = System.currentTimeMillis(); CallSync.run(CallService.this); }, 4000);
                }
            }
        };
        try {
            tel.listen(listener, PhoneStateListener.LISTEN_CALL_STATE);
        } catch (SecurityException ignored) { }
    }
}
