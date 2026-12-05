package com.enrollzy.calling;

/** Indian mobile numbers as 10 digits (same rule as the CRM's App\Support\Phone::ten). */
public final class Phone {
    private Phone() {}

    public static String ten(String raw) {
        if (raw == null) return null;
        String d = raw.replaceAll("\\D", "");
        if (d.length() == 12 && d.startsWith("91")) d = d.substring(2);
        else if (d.length() == 11 && d.startsWith("0")) d = d.substring(1);
        return d.matches("[6-9]\\d{9}") ? d : null;
    }

    /** 98XXXXX210 */
    public static String mask(String raw) {
        String t = ten(raw);
        if (t == null) return "Hidden number";
        return t.substring(0, 2) + "XXXXX" + t.substring(7);
    }
}
