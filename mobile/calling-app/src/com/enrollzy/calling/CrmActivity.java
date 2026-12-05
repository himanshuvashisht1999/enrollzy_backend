package com.enrollzy.calling;

import android.Manifest;
import android.annotation.SuppressLint;
import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.Color;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.telephony.TelephonyManager;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.webkit.CookieManager;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import org.json.JSONObject;

/**
 * The app's main screen: the CRM's phone pages (/admin/m) - role-based home, leads, status after each call, calls.
 * Staff sign in with their own CRM login here. A Call tap dials at once from the phone's SIM (window.EzApp.call), and
 * when the call ends this screen opens that student's status form. Only the CRM's own pages open inside the app;
 * screenshots are blocked.
 */
public class CrmActivity extends Activity {
    private WebView web;
    private ProgressBar bar;
    private View offline;
    private volatile String crmHost = "";
    private volatile String currentHost = "";
    private final Handler ui = new Handler(Looper.getMainLooper());
    private ValueCallback<Uri[]> fileCallback;
    private static final int REQ_FILE = 7311;

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == REQ_FILE) {
            if (fileCallback != null) fileCallback.onReceiveValue(WebChromeClient.FileChooserParams.parseResult(resultCode, data));
            fileCallback = null;
            return;
        }
        super.onActivityResult(requestCode, resultCode, data);
    }

    @SuppressLint({"SetJavaScriptEnabled", "AddJavascriptInterface"})
    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
        getWindow().setStatusBarColor(Color.parseColor("#0B4EBD"));
        Prefs p = new Prefs(this);
        crmHost = Uri.parse(p.url()).getHost();

        FrameLayout root = new FrameLayout(this);
        web = new WebView(this);
        root.addView(web, new FrameLayout.LayoutParams(-1, -1));
        bar = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
        bar.setMax(100);
        root.addView(bar, new FrameLayout.LayoutParams(-1, 8, Gravity.TOP));
        offline = offlineView();
        root.addView(offline, new FrameLayout.LayoutParams(-1, -1));
        offline.setVisibility(View.GONE);
        setContentView(root);
        // 2 Dec 2026: Android 15 draws apps edge to edge (target SDK 35): the phone's own navigation bar (and the keyboard)
        // then covered the bottom of the page, so the CRM's bottom menu was hidden. Keep the page above them.
        root.setOnApplyWindowInsetsListener((v, insets) -> {
            int left, right, bottom;
            if (android.os.Build.VERSION.SDK_INT >= 30) {
                android.graphics.Insets i = insets.getInsets(android.view.WindowInsets.Type.systemBars()
                        | android.view.WindowInsets.Type.displayCutout() | android.view.WindowInsets.Type.ime());
                left = i.left; right = i.right; bottom = i.bottom;
            } else {
                left = insets.getSystemWindowInsetLeft(); right = insets.getSystemWindowInsetRight(); bottom = insets.getSystemWindowInsetBottom();
            }
            v.setPadding(left, 0, right, bottom);
            return insets;
        });

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setMediaPlaybackRequiresUserGesture(true);
        s.setUserAgentString(s.getUserAgentString() + " EnrollzyCalling/" + BuildInfo.VERSION);
        CookieManager.getInstance().setAcceptCookie(true);
        web.addJavascriptInterface(new Bridge(), "EzApp");
        web.setWebChromeClient(new WebChromeClient() {
            // 3 Dec 2026: file inputs (escalation attachments) open the phone's picker; without this they did nothing
            @Override public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> cb, FileChooserParams params) {
                if (fileCallback != null) fileCallback.onReceiveValue(null);
                fileCallback = cb;
                try {
                    Intent pick = params.createIntent();
                    pick.setType("*/*");
                    pick.putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"image/*", "application/pdf", "application/msword",
                            "application/vnd.openxmlformats-officedocument.wordprocessingml.document", "application/vnd.ms-excel",
                            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "text/csv", "text/plain"});
                    startActivityForResult(pick, REQ_FILE);
                    return true;
                } catch (Exception e) {
                    fileCallback = null;
                    return false;
                }
            }
            @Override public void onProgressChanged(WebView v, int pct) {
                bar.setProgress(pct);
                bar.setVisibility(pct >= 100 ? View.GONE : View.VISIBLE);
            }
        });
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest req) {
                Uri u = req.getUrl();
                if ("https".equals(u.getScheme()) && crmHost != null && crmHost.equalsIgnoreCase(u.getHost())) return false;
                // anything else (other sites, tel:, mailto:) opens outside the app
                try { startActivity(new Intent(Intent.ACTION_VIEW, u)); } catch (Exception ignored) { }
                return true;
            }
            @Override public void onPageStarted(WebView v, String url, Bitmap favicon) {
                currentHost = Uri.parse(url).getHost() == null ? "" : Uri.parse(url).getHost();
            }
            @Override public void onPageFinished(WebView v, String url) {
                CookieManager.getInstance().flush();
            }
            @Override public void onReceivedError(WebView v, WebResourceRequest req, WebResourceError err) {
                if (req.isForMainFrame()) offline.setVisibility(View.VISIBLE);
            }
        });
        if (b != null) web.restoreState(b); else web.loadUrl(p.url() + "/admin/m");
        startCalls();
    }

    /** keep "Take calls" running while the app is used (laptop rings, call reports, number cover) */
    private void startCalls() {
        Prefs p = new Prefs(this);
        boolean ok = checkSelfPermission(Manifest.permission.CALL_PHONE) == PackageManager.PERMISSION_GRANTED
                && checkSelfPermission(Manifest.permission.READ_CALL_LOG) == PackageManager.PERMISSION_GRANTED
                && checkSelfPermission(Manifest.permission.READ_PHONE_STATE) == PackageManager.PERMISSION_GRANTED;
        if (!ok) {
            startActivity(new Intent(this, MainActivity.class).putExtra("settings", true));
            return;
        }
        if (!p.taking()) p.taking(true);
        CallSync.baseline(this);
        if (!CallService.running) CallService.start(this);
    }

    private boolean resumed;
    private int afterCallTries;

    @Override
    protected void onResume() {
        super.onResume();
        resumed = true;
        afterCallTries = 0;
        openStatusAfterCall();
    }

    @Override
    protected void onPause() {
        resumed = false;
        super.onPause();
    }

    /**
     * Back from a call started here: open the student's status form. 2 Dec 2026: the phone can report the call as
     * still active for a moment after this screen comes back, so keep checking every second for up to 30 seconds
     * (before, the form was skipped and the next student showed).
     */
    private void openStatusAfterCall() {
        long cid = Dialer.lastCustomerId;
        if (!resumed || cid <= 0 || System.currentTimeMillis() - Dialer.lastDialAt >= 3 * 3600_000L) return;
        TelephonyManager tm = getSystemService(TelephonyManager.class);
        @SuppressWarnings("deprecation") boolean idle = tm == null || tm.getCallState() == TelephonyManager.CALL_STATE_IDLE;
        if (idle) {
            Dialer.lastCustomerId = 0;
            web.loadUrl(new Prefs(this).url() + "/admin/m/status/" + cid + "?after_call=1&must=1");
        } else if (++afterCallTries <= 30) {
            ui.postDelayed(this::openStatusAfterCall, 1000);
        }
    }

    @Override
    protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        web.saveState(out);
    }

    @Override
    public void onBackPressed() {
        if (offline.getVisibility() == View.VISIBLE) { offline.setVisibility(View.GONE); return; }
        if (web.canGoBack()) web.goBack(); else super.onBackPressed();
    }

    private View offlineView() {
        LinearLayout v = new LinearLayout(this);
        v.setOrientation(LinearLayout.VERTICAL);
        v.setGravity(Gravity.CENTER);
        v.setBackgroundColor(Color.parseColor("#F4F7FB"));
        v.setPadding(60, 60, 60, 60);
        TextView t = new TextView(this);
        t.setText("No internet");
        t.setTextSize(22);
        t.setTextColor(Color.parseColor("#0D1B2A"));
        t.setGravity(Gravity.CENTER);
        TextView m = new TextView(this);
        m.setText("The CRM could not be reached. Check Wi-Fi or mobile data.");
        m.setGravity(Gravity.CENTER);
        m.setPadding(0, 16, 0, 32);
        Button r = new Button(this);
        r.setText("Try again");
        r.setOnClickListener(x -> { offline.setVisibility(View.GONE); web.reload(); });
        v.addView(t); v.addView(m); v.addView(r);
        v.setClickable(true);
        return v;
    }

    private void js(String fn, String msg, String kind) {
        String q = JSONObject.quote(msg);
        ui.post(() -> web.evaluateJavascript("window." + fn + " && window." + fn + "(" + q + ",'" + kind + "')", null));
    }

    /** call window.fn(result) with a JSON object */
    private void jsObj(String fn, JSONObject o) {
        String s = o.toString();
        ui.post(() -> web.evaluateJavascript("window." + fn + " && window." + fn + "(" + s + ")", null));
    }

    private static JSONObject result(boolean ok, String message) {
        JSONObject o = new JSONObject();
        try { o.put("ok", ok).put("message", message); } catch (Exception ignored) { }
        return o;
    }

    // 1 Dec 2026: attendance - location permission first, then the proof, then the CRM decides
    private static final int REQ_LOCATION = 41;
    private Runnable afterLocationPermission;
    private String locationDeniedCallback;

    private void withLocation(String callback, Runnable go) {
        if (Attendance.allowed(this)) { go.run(); return; }
        afterLocationPermission = go;
        locationDeniedCallback = callback;
        ui.post(() -> requestPermissions(new String[]{Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION}, REQ_LOCATION));
    }

    @Override
    public void onRequestPermissionsResult(int code, String[] perms, int[] results) {
        super.onRequestPermissionsResult(code, perms, results);
        if (code != REQ_LOCATION) return;
        Runnable go = afterLocationPermission;
        afterLocationPermission = null;
        if (Attendance.allowed(this) && go != null) go.run();
        else if (locationDeniedCallback != null) jsObj(locationDeniedCallback, result(false, "Allow Location for the Enrollzy Calling app (phone Settings > Apps > Enrollzy Calling > Permissions) to mark attendance."));
    }

    private void punch(String action, JSONObject extra) {
        boolean needsProof = "in".equals(action) || "out".equals(action);
        Runnable send = () -> {
            Attendance.Done after = (proof, problem) -> new Thread(() -> {
                try {
                    if ("in".equals(action) && problem != null && !proof.has("bssid")) { jsObj("ezAttendanceDone", result(false, problem)); return; }
                    JSONObject body = new JSONObject(proof.toString()).put("action", action);
                    if (extra.has("crm_admin_id")) body.put("crm_admin_id", extra.optLong("crm_admin_id"));
                    if (!extra.optString("break_for").isEmpty()) body.put("break_for", extra.optString("break_for"));
                    Api.Resp r = Api.post(CrmActivity.this, "attendance/punch", body);
                    if (r.code == 401) { jsObj("ezAttendanceDone", result(false, "This phone is not linked any more. Open More > Phone settings.")); return; }
                    jsObj("ezAttendanceDone", r.json != null ? r.json : result(false, r.error()));
                } catch (Exception e) {
                    jsObj("ezAttendanceDone", result(false, "No internet: attendance was not saved."));
                }
            }).start();
            if (needsProof) Attendance.gather(CrmActivity.this, after);
            else after.proof(new JSONObject(), null);
        };
        if (needsProof) withLocation("ezAttendanceDone", send); else send.run();
    }

    private void officeSetup(String officeId) {
        withLocation("ezOfficeSetupDone", () -> Attendance.gather(CrmActivity.this, (proof, problem) -> new Thread(() -> {
            try {
                JSONObject body = new JSONObject(proof.toString());
                if (officeId != null && !officeId.isEmpty()) body.put("office_id", officeId);
                Api.Resp r = Api.post(CrmActivity.this, "attendance/office-setup", body);
                jsObj("ezOfficeSetupDone", r.json != null ? r.json : result(false, r.error()));
            } catch (Exception e) {
                jsObj("ezOfficeSetupDone", result(false, "No internet: the office was not saved."));
            }
        }).start()));
    }

    /** window.EzApp: works only on the CRM's own pages */
    private final class Bridge {
        private boolean trusted() {
            return crmHost != null && crmHost.equalsIgnoreCase(currentHost);
        }

        @JavascriptInterface
        public void call(String customerId, String name) {
            if (!trusted()) return;
            long cid;
            try { cid = Long.parseLong(customerId); } catch (NumberFormatException e) { return; }
            new Thread(() -> {
                try {
                    Api.Resp r = Api.post(CrmActivity.this, "dial", new JSONObject().put("customer_id", cid));
                    if (r.code == 401) { js("ezAppMessage", "This phone is not linked any more. Open More > Phone settings.", "bad"); return; }
                    if (!r.ok() || !r.json.optBoolean("ok")) { js("ezAppMessage", r.error(), "bad"); return; }
                    Prefs p = new Prefs(CrmActivity.this);
                    if (r.json.optJSONObject("today") != null) p.today(r.json.optJSONObject("today"));
                    String err = Dialer.dial(CrmActivity.this, r.json.optLong("request_id"), cid, r.json.optString("phone"),
                            r.json.optString("name", name), why -> js("ezAppMessage", why, "bad"));
                    if (err != null) {
                        js("ezAppMessage", err, "bad");
                        try { Api.post(CrmActivity.this, "requests/" + r.json.optLong("request_id") + "/result", new JSONObject().put("status", "refused").put("note", err)); } catch (Exception ignored) { }
                    }
                } catch (Exception e) {
                    js("ezAppMessage", "No internet: the call was not started.", "bad");
                }
            }).start();
        }

        @JavascriptInterface
        public void openSettings() {
            if (!trusted()) return;
            ui.post(() -> startActivity(new Intent(CrmActivity.this, MainActivity.class).putExtra("settings", true)));
        }

        /** 1.7 (5 Dec 2026): bottom menu "Dialer" - back to the call screen during a call, else the keypad */
        @JavascriptInterface
        public void openDialer() {
            if (!trusted()) return;
            ui.post(() -> {
                boolean onCall = EzInCallService.current() != null;
                Intent i = new Intent(CrmActivity.this, onCall ? InCallActivity.class : DialerActivity.class);
                if (onCall) i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);
                startActivity(i);
            });
        }

        /** 1.7: a call is ringing, being dialled, on or on hold (the menu then shows "Back to call") */
        @JavascriptInterface
        public boolean inCall() {
            return trusted() && EzInCallService.current() != null;
        }

        @JavascriptInterface
        public String version() {
            return BuildInfo.VERSION;
        }

        /** 1 Dec 2026: action = in | out | break_start | break_end; extra = {"crm_admin_id":..,"break_for":".."}; answer to window.ezAttendanceDone */
        @JavascriptInterface
        public void attendance(String action, String extraJson) {
            if (!trusted()) return;
            if (!"in".equals(action) && !"out".equals(action) && !"break_start".equals(action) && !"break_end".equals(action)) return;
            JSONObject extra;
            try { extra = new JSONObject(extraJson == null || extraJson.isEmpty() ? "{}" : extraJson); } catch (Exception e) { extra = new JSONObject(); }
            punch(action, extra);
        }

        /** admins: save this place and the connected Wi-Fi as the office; answer to window.ezOfficeSetupDone */
        @JavascriptInterface
        public void officeSetup(String officeId) {
            if (!trusted()) return;
            CrmActivity.this.officeSetup(officeId);
        }
    }
}
