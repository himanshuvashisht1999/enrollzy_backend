package com.enrollzy.calling;

import android.content.Context;
import android.content.SharedPreferences;

import org.json.JSONArray;
import org.json.JSONObject;

/** Everything the app keeps on the phone: CRM address, device token, settings from the CRM, sync position. */
public final class Prefs {
    public static final String DEFAULT_URL = "https://crm.enrollzy.com";
    private final SharedPreferences p;

    public Prefs(Context c) {
        p = c.getApplicationContext().getSharedPreferences("ez_calling", Context.MODE_PRIVATE);
    }

    public String url() { return p.getString("url", DEFAULT_URL); }
    public void url(String v) { p.edit().putString("url", v.replaceAll("/+$", "")).apply(); }

    public String token() { return p.getString("token", ""); }
    public boolean paired() { return token().length() == 64; }
    public void pair(String token, String staff) { p.edit().putString("token", token).putString("staff", staff).apply(); }
    public void unpair() {
        p.edit().remove("token").remove("staff").putBoolean("taking", false).remove("config").remove("pending").remove("uploads").apply();
    }

    public String staff() { return p.getString("staff", ""); }
    public void staff(String v) { p.edit().putString("staff", v).apply(); }

    /** "Take calls" switch */
    public boolean taking() { return p.getBoolean("taking", false); }
    public void taking(boolean v) { p.edit().putBoolean("taking", v).apply(); }

    /** last CRM config (limits, secure mode ...) */
    public JSONObject config() { return obj("config"); }
    public void config(JSONObject v) { p.edit().putString("config", v.toString()).apply(); }
    public int simLimit() { return config().optInt("sim_daily_limit", 100); }
    public boolean secureMode() { return config().optBoolean("secure_mode", false); }
    public boolean hideNumbers() { return config().optBoolean("hide_numbers", false); }
    public boolean uploadRecordings() { return config().optBoolean("upload_recordings", false); }
    public boolean deleteRecordings() { return config().optBoolean("delete_recordings", false); }

    /** today's outgoing calls per SIM slot, as last told by the CRM: {"0":12,"1":3} */
    public JSONObject today() { return obj("today"); }
    public void today(JSONObject v) { p.edit().putString("today", v.toString()).apply(); }

    /** call log position: only calls newer than this are reported (history before pairing never leaves the phone) */
    public long lastCallId() { return p.getLong("last_call_id", -1); }
    public void lastCallId(long v) { p.edit().putLong("last_call_id", v).apply(); }

    /** calls the app placed for a CRM request: number -> {req, t, name} (to link the call log row to the request) */
    public JSONObject pending() { return obj("pending"); }
    public void pending(JSONObject v) { p.edit().putString("pending", v.toString()).apply(); }

    /** recordings still to upload: [{key, start, dur, tries}] */
    public JSONArray uploads() {
        try { return new JSONArray(p.getString("uploads", "[]")); } catch (Exception e) { return new JSONArray(); }
    }
    public void uploads(JSONArray v) { p.edit().putString("uploads", v.toString()).apply(); }

    public String lastError() { return p.getString("last_error", ""); }
    public void lastError(String v) { p.edit().putString("last_error", v).putLong("last_error_at", System.currentTimeMillis()).apply(); }
    public long lastOk() { return p.getLong("last_ok", 0); }
    public void lastOk(long v) { p.edit().putLong("last_ok", v).apply(); }

    private JSONObject obj(String k) {
        try { return new JSONObject(p.getString(k, "{}")); } catch (Exception e) { return new JSONObject(); }
    }
}
