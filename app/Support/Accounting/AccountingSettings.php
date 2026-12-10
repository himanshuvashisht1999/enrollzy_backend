<?php

namespace App\Support\Accounting;

use App\Models\Accounting\Party;
use App\Models\Accounting\SalesInvoice;
use App\Models\Accounting\VendorBill;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

/**
 * Accounting settings (24 Nov 2026), kept in storage/app/private/accounting/settings.json so no database change is needed:
 * - company_state_code: the company's GST state (falls back to the first 2 digits of the GSTIN in Settings)
 * - lock_date: books locked up to and including this date (no new entries dated on or before it)
 */
class AccountingSettings
{
    private const FILE = 'accounting/settings.json';

    public const GST_STATES = [
        '01' => 'Jammu & Kashmir', '02' => 'Himachal Pradesh', '03' => 'Punjab', '04' => 'Chandigarh', '05' => 'Uttarakhand',
        '06' => 'Haryana', '07' => 'Delhi', '08' => 'Rajasthan', '09' => 'Uttar Pradesh', '10' => 'Bihar', '11' => 'Sikkim',
        '12' => 'Arunachal Pradesh', '13' => 'Nagaland', '14' => 'Manipur', '15' => 'Mizoram', '16' => 'Tripura', '17' => 'Meghalaya',
        '18' => 'Assam', '19' => 'West Bengal', '20' => 'Jharkhand', '21' => 'Odisha', '22' => 'Chhattisgarh', '23' => 'Madhya Pradesh',
        '24' => 'Gujarat', '26' => 'Dadra & Nagar Haveli and Daman & Diu', '27' => 'Maharashtra', '29' => 'Karnataka', '30' => 'Goa',
        '31' => 'Lakshadweep', '32' => 'Kerala', '33' => 'Tamil Nadu', '34' => 'Puducherry', '35' => 'Andaman & Nicobar Islands',
        '36' => 'Telangana', '37' => 'Andhra Pradesh', '38' => 'Ladakh', '97' => 'Other Territory',
    ];

    private static ?array $cache = null;

    public static function all(): array
    {
        if (self::$cache === null) {
            $raw = Storage::disk('local')->exists(self::FILE) ? Storage::disk('local')->get(self::FILE) : '';
            self::$cache = is_array($d = json_decode((string) $raw, true)) ? $d : [];
        }
        return self::$cache;
    }

    public static function save(array $values): void
    {
        $data = array_merge(self::all(), $values);
        Storage::disk('local')->put(self::FILE, json_encode($data, JSON_PRETTY_PRINT));
        self::$cache = $data;
    }

    public static function lockDate(): ?string
    {
        $d = self::all()['lock_date'] ?? null;
        return $d ?: null;
    }

    /** 28 Nov 2026: India's financial year runs 1 April - 31 March. Start of the year that contains $date. */
    public static function fyStart(?string $date = null): string
    {
        $d = \Carbon\Carbon::parse($date ?: now()->toDateString());
        return ($d->month >= 4 ? $d->year : $d->year - 1) . '-04-01';
    }

    public static function fyEnd(?string $date = null): string
    {
        return (substr(self::fyStart($date), 0, 4) + 1) . '-03-31';
    }

    /** "2026-27" for the year that contains $date. */
    public static function fyLabel(?string $date = null): string
    {
        $y = (int) substr(self::fyStart($date), 0, 4);
        return $y . '-' . substr((string) ($y + 1), 2);
    }

    /** 28 Nov 2026: first day the books cover. Billing, salary and expert records dated before it are not linked (their amounts come in as opening balances). */
    public static function booksStartDate(): ?string
    {
        $d = self::all()['books_start_date'] ?? null;
        return $d ?: null;
    }

    /** Links from other CRM modules into the books (all off until an admin switches them on in Accounting settings). */
    public static function link(string $key, $default = null)
    {
        return self::all()['links'][$key] ?? $default;
    }

    /** The company's GST state: the setting, else the first 2 digits of the GSTIN in Settings, else config. */
    public static function companyStateCode(): ?string
    {
        $code = self::all()['company_state_code'] ?? null;
        if (!$code) {
            $gstin = (string) DB::table('settings')->value('gst_number');
            $code = preg_match('/^\d{2}/', $gstin) ? substr($gstin, 0, 2) : null;
        }
        if (!$code) {
            $code = config('app.company_state_code');
        }
        return $code ? str_pad((string) $code, 2, '0', STR_PAD_LEFT) : null;
    }

    /** A party's GST state: its state code, else the first 2 digits of its GSTIN. */
    public static function partyStateCode(Party $party): ?string
    {
        $code = trim((string) $party->state_code);
        if ($code === '' && preg_match('/^\d{2}/', (string) $party->gstin)) {
            $code = substr($party->gstin, 0, 2);
        }
        return $code !== '' ? str_pad($code, 2, '0', STR_PAD_LEFT) : null;
    }

    /** Throws when a date is inside the locked period or unreasonably far away. */
    public static function assertOpenDate(?string $date, string $what = 'This entry'): void
    {
        $d = $date ? substr($date, 0, 10) : now()->toDateString();
        $lock = self::lockDate();
        if ($lock && $d <= $lock) {
            throw new \Exception("{$what} is dated {$d}, but the books are locked up to {$lock}. Ask an admin to change the lock date in Accounting settings.");
        }
        if ($d > now()->addYear()->toDateString() || $d < '2000-01-01') {
            throw new \Exception("{$what} has an unusual date ({$d}). Please check the date.");
        }
    }

    /** Mark posted invoices / bills past their due date as overdue (the status was never set before). */
    public static function markOverdue(): void
    {
        static $done = false;
        if ($done) return;
        $done = true;
        $today = now()->toDateString();
        foreach ([SalesInvoice::class, VendorBill::class] as $model) {
            $model::where('status', 'posted')->where('balance_due', '>', 0)->where('due_date', '<', $today)
                ->where('payment_status', '!=', 'overdue')->update(['payment_status' => 'overdue']);
        }
    }
}
