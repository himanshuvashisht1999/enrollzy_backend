package com.enrollzy.calling;

import android.content.Context;
import android.net.Uri;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;

/** The CRM's /api/v1/calling-app endpoints over HTTPS, with the device token. */
public final class Api {
    public static final class Resp {
        public final int code;
        public final JSONObject json;
        Resp(int code, JSONObject json) { this.code = code; this.json = json; }
        public boolean ok() { return code >= 200 && code < 300; }
        public String error() {
            if (json == null) return "No answer from the CRM (" + code + ")";
            String m = json.optString("error", json.optString("message", ""));
            return m.isEmpty() ? "CRM error " + code : m;
        }
    }

    private Api() {}

    private static HttpURLConnection open(Context c, String path, String contentType) throws IOException {
        Prefs prefs = new Prefs(c);
        HttpURLConnection h = (HttpURLConnection) new URL(prefs.url() + "/api/v1/calling-app/" + path).openConnection();
        h.setConnectTimeout(10000);
        h.setReadTimeout(20000);
        h.setRequestMethod("POST");
        h.setDoOutput(true);
        h.setRequestProperty("Accept", "application/json");
        h.setRequestProperty("User-Agent", "EnrollzyCalling/" + BuildInfo.VERSION);
        if (contentType != null) h.setRequestProperty("Content-Type", contentType);
        if (prefs.paired()) h.setRequestProperty("Authorization", "Bearer " + prefs.token());
        return h;
    }

    public static Resp post(Context c, String path, JSONObject body) throws IOException {
        HttpURLConnection h = open(c, path, "application/json; charset=utf-8");
        try {
            try (OutputStream o = h.getOutputStream()) {
                o.write((body == null ? "{}" : body.toString()).getBytes(StandardCharsets.UTF_8));
            }
            return read(h);
        } finally {
            h.disconnect();
        }
    }

    /** multipart upload of a recording (content:// Uri from MediaStore) */
    public static Resp upload(Context c, String key, Uri file, String name, String mime) throws IOException {
        String b = "----ez" + System.nanoTime();
        HttpURLConnection h = open(c, "recording", "multipart/form-data; boundary=" + b);
        h.setChunkedStreamingMode(64 * 1024);
        try {
            try (OutputStream o = h.getOutputStream(); InputStream in = c.getContentResolver().openInputStream(file)) {
                if (in == null) throw new IOException("recording not readable");
                String head = "--" + b + "\r\nContent-Disposition: form-data; name=\"key\"\r\n\r\n" + key + "\r\n"
                        + "--" + b + "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"" + name.replace("\"", "") + "\"\r\n"
                        + "Content-Type: " + (mime == null ? "application/octet-stream" : mime) + "\r\n\r\n";
                o.write(head.getBytes(StandardCharsets.UTF_8));
                byte[] buf = new byte[32 * 1024];
                int n;
                while ((n = in.read(buf)) > 0) o.write(buf, 0, n);
                o.write(("\r\n--" + b + "--\r\n").getBytes(StandardCharsets.UTF_8));
            }
            return read(h);
        } finally {
            h.disconnect();
        }
    }

    private static Resp read(HttpURLConnection h) throws IOException {
        int code = h.getResponseCode();
        InputStream in = code >= 400 ? h.getErrorStream() : h.getInputStream();
        String text = "";
        if (in != null) {
            ByteArrayOutputStream bo = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) bo.write(buf, 0, n);
            in.close();
            text = bo.toString("UTF-8");
        }
        JSONObject j = null;
        try { j = new JSONObject(text); } catch (Exception ignored) { }
        return new Resp(code, j);
    }
}
