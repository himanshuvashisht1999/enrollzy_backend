package com.enrollzy.calling;

import android.Manifest;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.Bundle;
import android.telecom.TelecomManager;
import android.text.InputType;
import android.view.Gravity;
import android.widget.Button;
import android.widget.EditText;
import android.widget.GridLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

/** Keypad for personal calls while Enrollzy is the phone's dialer (secure mode). Also opens for tel: links. */
public class DialerActivity extends Activity {
    private EditText number;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER_HORIZONTAL);
        root.setPadding(40, 80, 40, 40);
        root.setBackgroundColor(Color.WHITE);
        TextView title = new TextView(this);
        title.setText("Phone");
        title.setTextSize(22);
        title.setTypeface(Typeface.DEFAULT_BOLD);
        title.setTextColor(Color.parseColor("#0F172A"));
        root.addView(title);
        number = new EditText(this);
        number.setInputType(InputType.TYPE_CLASS_PHONE);
        number.setTextSize(28);
        number.setGravity(Gravity.CENTER);
        Uri data = getIntent() == null ? null : getIntent().getData();
        if (data != null && "tel".equals(data.getScheme())) number.setText(data.getSchemeSpecificPart());
        root.addView(number, new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT));
        GridLayout pad = new GridLayout(this);
        pad.setColumnCount(3);
        for (String k : new String[]{"1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"}) {
            Button d = new Button(this);
            d.setText(k);
            d.setTextSize(24);
            d.setOnClickListener(v -> number.append(k));
            pad.addView(d);
        }
        root.addView(pad);
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER);
        Button del = new Button(this);
        del.setText("⌫");
        del.setOnClickListener(v -> {
            String s = number.getText().toString();
            if (!s.isEmpty()) number.setText(s.substring(0, s.length() - 1));
        });
        Button call = new Button(this);
        call.setText("Call");
        call.setTextColor(Color.WHITE);
        call.setBackgroundColor(Color.parseColor("#16A34A"));
        call.setOnClickListener(v -> placeCall());
        row.addView(del);
        row.addView(call);
        root.addView(row);
        setContentView(root);
    }

    private void placeCall() {
        String n = number.getText().toString().trim();
        if (n.isEmpty()) return;
        if (checkSelfPermission(Manifest.permission.CALL_PHONE) != PackageManager.PERMISSION_GRANTED) {
            Toast.makeText(this, "Allow Phone permission in Enrollzy Calling first.", Toast.LENGTH_LONG).show();
            return;
        }
        try {
            getSystemService(TelecomManager.class).placeCall(Uri.fromParts("tel", n, null), new Bundle());
        } catch (SecurityException e) {
            Toast.makeText(this, "Could not call: " + e.getMessage(), Toast.LENGTH_LONG).show();
        }
    }
}
