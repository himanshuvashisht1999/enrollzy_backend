package com.enrollzy.calling;

import android.annotation.SuppressLint;
import android.content.ContentResolver;
import android.content.ContentUris;
import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.provider.CallLog;
import android.provider.MediaStore;
import android.telephony.SmsManager;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Reports new calls from the phone's call log to the CRM. The CRM keeps only calls with students (a personal number
 * is dropped there and never stored). Students' calls are then removed from the phone's call history when numbers are
 * hidden, missed-call SMS are sent if switched on, and the phone's own recordings are uploaded (standard mode).
 */
public final class CallSync {
    private CallSync() {}

    /** first run after pairing: start from the newest call, so older history never leaves the phone */
    @SuppressLint("MissingPermission")
    public static void baseline(Context c) {
        Prefs p = new Prefs(c);
        if (p.lastCallId() >= 0) return;
        long max = 0;
        try (Cursor cur = c.getContentResolver().query(CallLog.Calls.CONTENT_URI, new String[]{CallLog.Calls._ID}, null, null, CallLog.Calls._ID + " DESC")) {
            if (cur != null && cur.moveToFirst()) max = cur.getLong(0);
        } catch (SecurityException ignored) {
            return; // call log permission missing: try again later
        }
        p.lastCallId(max);
    }

    public static synchronized String run(Context c) {
        Prefs p = new Prefs(c);
        if (!p.paired()) return "not paired";
        baseline(c);
        if (p.lastCallId() < 0) return "call log permission missing";
        ContentResolver cr = c.getContentResolver();
        List<Sims.Sim> sims = Sims.list(c);
        JSONObject pending = p.pending();
        JSONArray calls = new JSONArray();
        Map<String, long[]> meta = new HashMap<>(); // key -> {rowId, start, duration}
        Map<String, String> numbers = new HashMap<>(); // key -> number
        long maxId = p.lastCallId();
        String[] cols = {CallLog.Calls._ID, CallLog.Calls.NUMBER, CallLog.Calls.TYPE, CallLog.Calls.DATE, CallLog.Calls.DURATION, CallLog.Calls.PHONE_ACCOUNT_ID};
        try (Cursor cur = cr.query(CallLog.Calls.CONTENT_URI, cols, CallLog.Calls._ID + ">?", new String[]{String.valueOf(p.lastCallId())}, CallLog.Calls._ID + " ASC")) {
            while (cur != null && cur.moveToNext() && calls.length() < 150) {
                long id = cur.getLong(0);
                maxId = Math.max(maxId, id);
                String number = cur.getString(1);
                String dir = direction(cur.getInt(2));
                if (dir == null || number == null || number.trim().isEmpty()) continue;
                long start = cur.getLong(3);
                long dur = cur.getLong(4);
                String key = "cl" + id + "_" + start;
                JSONObject o = new JSONObject()
                        .put("key", key).put("phone", number).put("direction", dir)
                        .put("started_at", start).put("duration", dur);
                int slot = Sims.slotForAccountId(sims, cur.getString(5));
                if (slot >= 0) {
                    o.put("sim_slot", slot);
                    Sims.Sim s = Sims.bySlot(sims, slot);
                    if (s != null && !s.label.isEmpty()) o.put("sim_label", s.label.length() > 40 ? s.label.substring(0, 40) : s.label);
                }
                String ten = Phone.ten(number);
                JSONObject pend = ten == null ? null : pending.optJSONObject(ten);
                if (pend != null && "outgoing".equals(dir) && Math.abs(start - pend.optLong("t")) < 180_000) {
                    o.put("request_id", pend.optLong("req"));
                    pending.remove(ten);
                }
                calls.put(o);
                meta.put(key, new long[]{id, start, dur});
                numbers.put(key, number);
            }
        } catch (SecurityException e) {
            return "call log permission missing";
        } catch (Exception e) {
            return "call log: " + e.getMessage();
        }
        // forget old pending requests (call never happened)
        JSONArray names = pending.names();
        for (int i = 0; names != null && i < names.length(); i++) {
            JSONObject o = pending.optJSONObject(names.optString(i));
            if (o == null || System.currentTimeMillis() - o.optLong("t") > 600_000) pending.remove(names.optString(i));
        }
        p.pending(pending);

        if (calls.length() > 0) {
            try {
                Api.Resp r = Api.post(c, "calls", new JSONObject().put("calls", calls));
                if (r.code == 401) { p.unpair(); return "unlinked by the CRM"; }
                if (!r.ok()) return r.error();
                JSONArray leadKeys = r.json.optJSONArray("lead_keys");
                if (r.json.optJSONObject("today") != null) p.today(r.json.optJSONObject("today"));
                JSONArray uploads = p.uploads();
                for (int i = 0; leadKeys != null && i < leadKeys.length(); i++) {
                    long[] m = meta.get(leadKeys.optString(i));
                    if (m == null) continue;
                    if (p.hideNumbers()) {
                        try { cr.delete(CallLog.Calls.CONTENT_URI, CallLog.Calls._ID + "=?", new String[]{String.valueOf(m[0])}); }
                        catch (Exception ignored) { } // WRITE_CALL_LOG missing: the CRM still has the call
                    }
                    if (p.uploadRecordings() && m[2] > 0) {
                        uploads.put(new JSONObject().put("key", leadKeys.optString(i)).put("start", m[1]).put("dur", m[2]).put("tries", 0)
                                .put("phone", numbers.get(leadKeys.optString(i))));
                    }
                }
                p.uploads(uploads);
                sendSms(c, sims, r.json.optJSONArray("sms"));
            } catch (Exception e) {
                return "network: " + e.getMessage(); // lastCallId not moved: the same calls are sent again next time
            }
        }
        p.lastCallId(maxId);
        uploadRecordings(c);
        return "ok";
    }

    private static String direction(int type) {
        switch (type) {
            case CallLog.Calls.OUTGOING_TYPE: return "outgoing";
            case CallLog.Calls.INCOMING_TYPE: return "incoming";
            case CallLog.Calls.MISSED_TYPE: return "missed";
            case CallLog.Calls.REJECTED_TYPE: return "rejected";
            default: return null; // voicemail, blocked, answered elsewhere
        }
    }

    @SuppressLint("MissingPermission")
    private static void sendSms(Context c, List<Sims.Sim> sims, JSONArray list) {
        for (int i = 0; list != null && i < list.length(); i++) {
            JSONObject o = list.optJSONObject(i);
            if (o == null) continue;
            try {
                SmsManager sm;
                Sims.Sim s = o.has("sim_slot") && !o.isNull("sim_slot") ? Sims.bySlot(sims, o.optInt("sim_slot")) : null;
                if (Build.VERSION.SDK_INT >= 31) {
                    sm = c.getSystemService(SmsManager.class);
                    if (s != null) sm = sm.createForSubscriptionId(s.subId);
                } else {
                    sm = s != null ? SmsManager.getSmsManagerForSubscriptionId(s.subId) : SmsManager.getDefault();
                }
                String text = o.optString("text");
                if (text.length() > 160) sm.sendMultipartTextMessage(o.optString("phone"), null, sm.divideMessage(text), null, null);
                else sm.sendTextMessage(o.optString("phone"), null, text, null, null);
            } catch (Exception ignored) { } // SMS permission off or no balance
        }
    }

    /**
     * Find the phone's own recording of each call (saved by the phone's dialer) and upload it. When the CRM says
     * "delete recordings from the phone", the file is removed once the CRM has it - but only a file that clearly is this
     * call's recording (call-recording name or folder, plus the student's number in the name or a matching length).
     */
    private static void uploadRecordings(Context c) {
        Prefs p = new Prefs(c);
        JSONArray list = p.uploads();
        if (list.length() == 0) return;
        JSONArray keep = new JSONArray();
        for (int i = 0; i < list.length(); i++) {
            JSONObject o = list.optJSONObject(i);
            if (o == null) continue;
            try {
                if (o.optBoolean("uploaded")) {
                    // uploaded earlier; deleting waits for "All files access" (tried for a day)
                    if (p.deleteRecordings() && !delete(c, Uri.parse(o.optString("uri")), o.optString("path")) && young(o, 24 * 3600_000L)) keep.put(o);
                    continue;
                }
                if (!p.uploadRecordings()) continue;
                Rec f = findRecording(c, o.optLong("start"), o.optLong("dur"), o.optString("phone"));
                if (f != null) {
                    Api.Resp r = Api.upload(c, o.optString("key"), f.uri, f.name, f.mime);
                    if (r.ok()) {
                        if (p.deleteRecordings() && f.sure && !delete(c, f.uri, f.path)) {
                            keep.put(o.put("uploaded", true).put("uri", f.uri.toString()).put("path", f.path == null ? "" : f.path));
                        }
                        continue;
                    }
                    if (r.code == 404 || r.code == 403 || r.code == 422) continue; // never possible: leave the file alone
                }
            } catch (Exception ignored) { }
            int tries = o.optInt("tries") + 1;
            // the phone may finish writing the file a little after the call; give up after ~15 minutes
            if (tries < 60 && young(o, 15 * 60_000L + o.optLong("dur") * 1000)) {
                try { keep.put(o.put("tries", tries)); } catch (Exception ignored) { }
            }
        }
        p.uploads(keep);
    }

    private static boolean young(JSONObject o, long ms) {
        return System.currentTimeMillis() - o.optLong("start") < ms;
    }

    /** can the app delete other apps' files? (Android 11+: "All files access"; older: storage permission) */
    public static boolean canDelete(Context c) {
        if (Build.VERSION.SDK_INT >= 30) return android.os.Environment.isExternalStorageManager();
        return c.checkSelfPermission(android.Manifest.permission.WRITE_EXTERNAL_STORAGE) == android.content.pm.PackageManager.PERMISSION_GRANTED;
    }

    private static boolean delete(Context c, Uri uri, String path) {
        if (!canDelete(c)) return false;
        try {
            if (c.getContentResolver().delete(uri, null, null) > 0) return true;
        } catch (Exception ignored) { }
        try {
            if (path != null && !path.isEmpty()) {
                java.io.File f = new java.io.File(path);
                if (!f.exists() || f.delete()) {
                    try { c.getContentResolver().delete(uri, null, null); } catch (Exception ignored) { }
                    return true;
                }
            }
        } catch (Exception ignored) { }
        return false;
    }

    private static final class Rec {
        Uri uri;
        String name;
        String mime;
        String path;
        boolean sure;
    }

    /** an audio file saved during / just after the call; "sure" = safe to delete after upload */
    @SuppressWarnings("deprecation")
    private static Rec findRecording(Context c, long startMs, long durSec, String phone) {
        long from = startMs / 1000 - 15;
        long to = startMs / 1000 + durSec + 240;
        Uri base = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI;
        String[] cols = {MediaStore.Audio.Media._ID, MediaStore.Audio.Media.DISPLAY_NAME, MediaStore.Audio.Media.MIME_TYPE,
                MediaStore.Audio.Media.DATE_ADDED, MediaStore.Audio.Media.DURATION, MediaStore.Audio.Media.DATA};
        String ten = Phone.ten(phone);
        Rec best = null;
        int bestScore = -1;
        try (Cursor cur = c.getContentResolver().query(base, cols, MediaStore.Audio.Media.DATE_ADDED + " BETWEEN ? AND ?",
                new String[]{String.valueOf(from), String.valueOf(to)}, MediaStore.Audio.Media.DATE_ADDED + " ASC")) {
            while (cur != null && cur.moveToNext()) {
                String name = cur.getString(1) == null ? "" : cur.getString(1);
                String path = cur.getString(5);
                long lenMs = cur.getLong(4);
                String n = name.toLowerCase(Locale.ROOT);
                String where = (path == null ? "" : path).toLowerCase(Locale.ROOT);
                boolean recName = n.contains("call") || n.contains("rec") || where.contains("call") || where.contains("record");
                boolean numberInName = ten != null && name.replaceAll("\\D", "").contains(ten);
                boolean sameLength = durSec > 0 && lenMs > 0 && Math.abs(lenMs / 1000 - durSec) <= 5;
                int score = (n.contains("call") ? 3 : 0) + (n.contains("rec") ? 2 : 0) + (sameLength ? 4 : 0) + (numberInName ? 5 : 0);
                if (score > bestScore) {
                    bestScore = score;
                    best = new Rec();
                    best.uri = ContentUris.withAppendedId(base, cur.getLong(0));
                    best.name = name;
                    best.mime = cur.getString(2);
                    best.path = path;
                    best.sure = recName && (numberInName || sameLength);
                }
            }
        } catch (Exception ignored) {
            return null;
        }
        return bestScore >= 3 ? best : null; // only files that clearly look like this call's recording
    }
}
