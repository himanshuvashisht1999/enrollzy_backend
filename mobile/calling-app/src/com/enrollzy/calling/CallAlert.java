package com.enrollzy.calling;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Person;
import android.content.Context;
import android.content.Intent;
import android.graphics.drawable.Icon;
import android.media.AudioAttributes;
import android.media.AudioManager;
import android.media.Ringtone;
import android.media.RingtoneManager;
import android.net.Uri;
import android.os.Build;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.provider.Settings;
import android.telecom.Call;

/**
 * 1.6 (5 Dec 2026): the call alert in secure mode. Android does not let an app open its call screen from the background
 * (and the app told Android it rings by itself), so incoming calls were silent and invisible until they became missed
 * calls, and outgoing calls had no screen to hang up from. Now, for every call:
 *  - ringing: the phone's ringtone + vibration (following the ringer switch) and a full-screen call alert with
 *    Answer / Decline (the call screen opens over the lock screen; on an unlocked phone the alert pops up on top);
 *  - dialling / on call / on hold: an ongoing call alert with Hang up; tapping it opens the call screen.
 */
final class CallAlert {
    static final String CH_ALERT = "calls_alert";   // pops up on screen
    static final String CH_QUIET = "calls_quiet";   // while our call screen is already in front
    private static final int ID = 2001;
    static final String ACTION_ANSWER = "com.enrollzy.calling.ANSWER";

    private static Ringtone tone;
    private static Vibrator vibrator;
    private static boolean ringing;

    private CallAlert() {}

    static void channels(Context c) {
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm == null || nm.getNotificationChannel(CH_ALERT) != null) return;
        NotificationChannel alert = new NotificationChannel(CH_ALERT, "Calls", NotificationManager.IMPORTANCE_HIGH);
        alert.setDescription("Incoming and outgoing calls (pops up on the screen)");
        alert.setSound(null, null);                  // the app plays the ringtone itself
        alert.enableVibration(false);                // ... and vibrates itself
        alert.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC);
        alert.setBypassDnd(false);
        nm.createNotificationChannel(alert);
        NotificationChannel quiet = new NotificationChannel(CH_QUIET, "Call in progress", NotificationManager.IMPORTANCE_LOW);
        quiet.setSound(null, null);
        quiet.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC);
        nm.createNotificationChannel(quiet);
    }

    /** true when the call alert channel is allowed to pop up (the user or the phone maker may have turned it down) */
    static boolean popsUp(Context c) {
        channels(c);
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        NotificationChannel ch = nm == null ? null : nm.getNotificationChannel(CH_ALERT);
        return ch != null && ch.getImportance() >= NotificationManager.IMPORTANCE_HIGH && nm.areNotificationsEnabled();
    }

    /** called on the main thread whenever a call is added, changes state or goes away */
    static synchronized void update(Context c) {
        if (c == null) return;
        Call ring = EzInCallService.ringing();
        Call live = EzInCallService.live();
        try {
            if (ring != null) {
                startRinging(c, live != null);
                post(c, ring, true);
            } else {
                stopRinging();
                if (live != null) post(c, live, false); else cancel(c);
            }
        } catch (Exception e) {
            new Prefs(c).lastError("Call alert: " + e.getMessage());
        }
    }

    static synchronized void cancel(Context c) {
        stopRinging();
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm != null) nm.cancel(ID);
    }

    private static void post(Context c, Call call, boolean incoming) {
        channels(c);
        String name = CallerName.of(c, call);
        int st = call.getState();
        String text = incoming ? (EzInCallService.live() != null ? "Incoming call (waiting)" : "Incoming call")
                : st == Call.STATE_DIALING || st == Call.STATE_CONNECTING ? "Calling…"
                : st == Call.STATE_HOLDING ? "On hold" : "On call";
        int flags = PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE;
        Intent screen = new Intent(c, InCallActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        PendingIntent open = PendingIntent.getActivity(c, 1, screen, flags);
        PendingIntent answer = PendingIntent.getActivity(c, 2, new Intent(screen).setAction(ACTION_ANSWER), flags);
        PendingIntent decline = PendingIntent.getBroadcast(c, 3,
                new Intent(c, CallActionReceiver.class).setAction(CallActionReceiver.DECLINE), flags);
        PendingIntent hangUp = PendingIntent.getBroadcast(c, 4,
                new Intent(c, CallActionReceiver.class).setAction(CallActionReceiver.HANG_UP), flags);

        boolean quiet = !incoming && InCallActivity.visible;
        Notification.Builder b = new Notification.Builder(c, quiet ? CH_QUIET : CH_ALERT)
                .setSmallIcon(incoming ? android.R.drawable.sym_call_incoming : android.R.drawable.sym_call_outgoing)
                .setContentTitle(name)
                .setContentText(text)
                .setCategory(Notification.CATEGORY_CALL)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setOngoing(true)
                .setOnlyAlertOnce(!incoming)
                .setContentIntent(open)
                .setFullScreenIntent(open, true);
        long connected = call.getDetails().getConnectTimeMillis();
        if (st == Call.STATE_ACTIVE && connected > 0) b.setWhen(connected).setUsesChronometer(true).setShowWhen(true);
        if (Build.VERSION.SDK_INT >= 31) {
            Person who = new Person.Builder().setName(name).setImportant(true).build();
            b.setStyle(incoming ? Notification.CallStyle.forIncomingCall(who, decline, answer)
                    : Notification.CallStyle.forOngoingCall(who, hangUp));
        } else if (incoming) {
            b.addAction(new Notification.Action.Builder(Icon.createWithResource(c, android.R.drawable.sym_call_missed), "Decline", decline).build());
            b.addAction(new Notification.Action.Builder(Icon.createWithResource(c, android.R.drawable.sym_call_incoming), "Answer", answer).build());
        } else {
            b.addAction(new Notification.Action.Builder(Icon.createWithResource(c, android.R.drawable.sym_call_missed), "Hang up", hangUp).build());
        }
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm != null) nm.notify(ID, b.build());
    }

    /** ringtone + vibration, following the ringer switch; during another call only a short buzz (call waiting) */
    private static void startRinging(Context c, boolean waiting) {
        if (ringing) return;
        ringing = true;
        AudioManager am = c.getSystemService(AudioManager.class);
        int mode = am == null ? AudioManager.RINGER_MODE_NORMAL : am.getRingerMode();
        AudioAttributes attrs = new AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build();
        vibrator = c.getSystemService(Vibrator.class);
        if (waiting) {
            if (vibrator != null && mode != AudioManager.RINGER_MODE_SILENT) vibrator.vibrate(VibrationEffect.createWaveform(new long[]{0, 300, 200, 300}, -1), attrs);
            return;
        }
        if (mode == AudioManager.RINGER_MODE_NORMAL) {
            try {
                Uri uri = RingtoneManager.getActualDefaultRingtoneUri(c, RingtoneManager.TYPE_RINGTONE);
                tone = RingtoneManager.getRingtone(c, uri != null ? uri : Settings.System.DEFAULT_RINGTONE_URI);
                if (tone == null) tone = RingtoneManager.getRingtone(c, Settings.System.DEFAULT_RINGTONE_URI);
                if (tone != null) {
                    tone.setAudioAttributes(attrs);
                    if (Build.VERSION.SDK_INT >= 28) tone.setLooping(true);
                    tone.play();
                }
            } catch (Exception e) {
                tone = null;
            }
        }
        if (vibrator != null && mode != AudioManager.RINGER_MODE_SILENT) {
            vibrator.vibrate(VibrationEffect.createWaveform(new long[]{0, 900, 700}, 0), attrs);
        }
    }

    private static void stopRinging() {
        if (!ringing) return;
        ringing = false;
        try { if (tone != null) tone.stop(); } catch (Exception ignored) { }
        try { if (vibrator != null) vibrator.cancel(); } catch (Exception ignored) { }
        tone = null;
    }
}
