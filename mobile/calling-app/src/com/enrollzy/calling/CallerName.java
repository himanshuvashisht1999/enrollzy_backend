package com.enrollzy.calling;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;

import org.json.JSONObject;

import java.util.HashMap;
import java.util.Map;

/**
 * What to show for a caller, on the call screen and in the call alert: a student's name (never the digits), a personal
 * number as it is, "Checking…" while the CRM is asked. Shared so both places hide a student's number the same way.
 */
final class CallerName {
    private static final Map<String, String> names = new HashMap<>(); // number -> student name ("" = personal, null = unknown)

    private CallerName() {}

    static String display(Context c, String number) {
        String ten = Phone.ten(number);
        if (ten == null) return number.isEmpty() ? "Private number" : number;
        JSONObject pend = new Prefs(c).pending().optJSONObject(ten);
        if (pend != null) return pend.optString("name", "Student");
        synchronized (names) {
            if (names.containsKey(ten)) {
                String n = names.get(ten);
                return n == null ? "Caller (number hidden)" : n.isEmpty() ? number : n;
            }
            names.put(ten, null);
        }
        Context app = c.getApplicationContext();
        new Thread(() -> {
            String result;
            try {
                Api.Resp r = Api.post(app, "lookup", new JSONObject().put("phone", ten));
                result = r.ok() ? (r.json.optBoolean("lead") ? r.json.optString("name", "Student") : "") : null;
            } catch (Exception e) {
                result = null; // offline: keep the number hidden
            }
            synchronized (names) { names.put(ten, result); }
            new Handler(Looper.getMainLooper()).post(EzInCallService::changed); // redraw the screen and the alert
        }).start();
        return "Checking…";
    }

    static String of(Context c, android.telecom.Call call) {
        String number = call.getDetails().getHandle() == null ? "" : call.getDetails().getHandle().getSchemeSpecificPart();
        return display(c, number);
    }
}
