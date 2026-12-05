package com.enrollzy.calling;

import android.annotation.SuppressLint;
import android.content.Context;
import android.os.Build;
import android.telecom.PhoneAccountHandle;
import android.telecom.TelecomManager;
import android.telephony.SubscriptionInfo;
import android.telephony.SubscriptionManager;
import android.telephony.TelephonyManager;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;

/** The phone's SIMs: slot, carrier name, and the calling account used to dial from that SIM. */
public final class Sims {
    public static final class Sim {
        public int slot;
        public int subId;
        public String label;
        public PhoneAccountHandle handle;
    }

    private Sims() {}

    @SuppressLint("MissingPermission")
    public static List<Sim> list(Context c) {
        List<Sim> out = new ArrayList<>();
        try {
            SubscriptionManager sm = c.getSystemService(SubscriptionManager.class);
            TelecomManager tm = c.getSystemService(TelecomManager.class);
            TelephonyManager tel = c.getSystemService(TelephonyManager.class);
            List<SubscriptionInfo> subs = sm == null ? null : sm.getActiveSubscriptionInfoList();
            List<PhoneAccountHandle> handles = tm == null ? new ArrayList<>() : tm.getCallCapablePhoneAccounts();
            if (subs == null) return out;
            for (SubscriptionInfo si : subs) {
                Sim s = new Sim();
                s.slot = si.getSimSlotIndex();
                s.subId = si.getSubscriptionId();
                CharSequence name = si.getCarrierName() != null ? si.getCarrierName() : si.getDisplayName();
                s.label = name == null ? "" : name.toString();
                for (PhoneAccountHandle h : handles) {
                    if (matches(tel, h, s.subId)) { s.handle = h; break; }
                }
                out.add(s);
            }
            // older phones: accounts can't be matched by id, fall back to the order
            for (int i = 0; i < out.size(); i++) {
                if (out.get(i).handle == null && handles.size() == out.size()) out.get(i).handle = handles.get(i);
            }
        } catch (SecurityException ignored) {
            // phone permission not granted yet
        }
        return out;
    }

    private static boolean matches(TelephonyManager tel, PhoneAccountHandle h, int subId) {
        try {
            if (Build.VERSION.SDK_INT >= 30 && tel != null && tel.getSubscriptionId(h) == subId) return true;
        } catch (Exception ignored) { }
        String id = h.getId();
        return id != null && id.equals(String.valueOf(subId));
    }

    /** slot of a call log row (PHONE_ACCOUNT_ID), or -1 */
    public static int slotForAccountId(List<Sim> sims, String accountId) {
        if (accountId == null) return -1;
        for (Sim s : sims) {
            if (s.handle != null && accountId.equals(s.handle.getId())) return s.slot;
            if (accountId.equals(String.valueOf(s.subId))) return s.slot;
        }
        return sims.size() == 1 ? sims.get(0).slot : -1;
    }

    public static Sim bySlot(List<Sim> sims, int slot) {
        for (Sim s : sims) if (s.slot == slot) return s;
        return null;
    }

    /** the SIM to use now: under today's limit, fewest calls today; null when every SIM is at the limit */
    public static Sim pick(List<Sim> sims, JSONObject today, int limit) {
        Sim best = null;
        int bestN = Integer.MAX_VALUE;
        for (Sim s : sims) {
            int n = today.optInt(String.valueOf(s.slot), 0);
            if (n < limit && n < bestN) { best = s; bestN = n; }
        }
        return best;
    }

    public static JSONArray toJson(List<Sim> sims) {
        JSONArray a = new JSONArray();
        for (Sim s : sims) {
            try {
                a.put(new JSONObject().put("slot", s.slot).put("label", s.label.length() > 40 ? s.label.substring(0, 40) : s.label));
            } catch (Exception ignored) { }
        }
        return a;
    }
}
