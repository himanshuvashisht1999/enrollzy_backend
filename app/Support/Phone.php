<?php

namespace App\Support;

use Illuminate\Support\Facades\DB;

/**
 * One phone format everywhere (28 Nov 2026, Lead Hub): the 10-digit Indian mobile, e.g. 9876543210.
 * The website (App\Support\Phone there) uses the same rules, so a number typed as "+91 98765-43210", "098765 43210"
 * or "919876543210" is stored once, as 9876543210, and finds the same student everywhere.
 */
final class Phone
{
    /** The 10-digit mobile, or null when it is not a valid Indian mobile number. */
    public static function ten($raw): ?string
    {
        $d = preg_replace('/\D/', '', (string) $raw);
        if (strlen($d) === 12 && str_starts_with($d, '91')) $d = substr($d, 2);
        elseif (strlen($d) === 13 && str_starts_with($d, '091')) $d = substr($d, 3);
        elseif (strlen($d) === 11 && $d[0] === '0') $d = substr($d, 1);
        return preg_match('/^[6-9]\d{9}$/', $d) ? $d : null;
    }

    /** For imports: the 10-digit mobile when valid, else just the digits (old behaviour, nothing is thrown away). */
    public static function clean($raw): ?string
    {
        $ten = self::ten($raw);
        if ($ten) return $ten;
        $d = preg_replace('/\D/', '', (string) $raw);
        return $d !== '' ? $d : null;
    }

    /** Ways the same number may still be written in older rows (until every row is in the 10-digit form). */
    public static function variants(string $ten): array
    {
        return [$ten, '+91' . $ten, '91' . $ten, '0' . $ten, '+91 ' . $ten, '+91-' . $ten];
    }

    /** The student (users row) that already has this number, oldest first; null when nobody has it. */
    public static function owner(string $ten, ?int $exceptId = null): ?object
    {
        $v = self::variants($ten);
        return DB::table('users')->whereNull('deleted_at')
            ->where(fn ($q) => $q->whereIn('mobile', $v)->orWhereIn('phone', $v))
            ->when($exceptId, fn ($q) => $q->where('id', '<>', $exceptId))
            ->orderBy('id')->first(['id', 'name', 'mobile', 'phone', 'lead_pool_id']);
    }
}
