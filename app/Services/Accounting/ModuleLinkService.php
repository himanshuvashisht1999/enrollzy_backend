<?php

namespace App\Services\Accounting;

use App\Models\Accounting\AccountingTransaction;
use App\Models\Accounting\BankAccount;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\Party;
use App\Support\Accounting\AccountingSettings;
use Exception;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * Brings other CRM modules into the books (28 Nov 2026, Phase 4), so Profit & Loss shows real income and costs
 * without typing anything twice:
 *  - Billing invoices   Dr Accounts Receivable (customer) / Cr income (per service) / Cr Output CGST, SGST, IGST
 *  - Billing payments   Dr bank (or TDS Receivable for a "TDS" payment) / Cr Accounts Receivable (customer)
 *  - Staff salary payouts (HR > Payroll)   Dr Staff Salaries / Cr salary bank (+ bank charges)
 *  - Paid expert sessions   Dr bank / Cr Expert Fees Payable (expert's share) / Cr Advisory & Consultation income (our share)
 *  - Expert payouts (paid)  Dr Expert Fees Payable (expert) / Cr bank
 * Each module is off until an admin switches it on in Accounting settings; records dated before the books start date are
 * left out (they belong in opening balances). The link is kept in sync: when a record changes, its entry is reversed and
 * posted again; when it is cancelled / deleted, its entry is reversed. Nothing in Billing, HR or Experts is changed.
 */
class ModuleLinkService
{
    public const MODULES = ['billing' => 'Billing invoices & payments', 'payroll' => 'Staff salary payouts (HR)', 'experts' => 'Expert sessions & expert payouts'];

    private array $accCache = [];
    private array $partyCache = [];

    public function __construct(private AccountingEngineService $engine) {}

    public function enabled(string $module): bool
    {
        return (bool) AccountingSettings::link('enabled_' . $module, false);
    }

    public function anyEnabled(): bool
    {
        return collect(array_keys(self::MODULES))->contains(fn ($m) => $this->enabled($m));
    }

    /** Run at most every 5 minutes (called when reports / the dashboard open). */
    public function runIfDue(): ?array
    {
        if (!$this->anyEnabled() || !Cache::add('accounting_links_running', 1, 300)) {
            return null;
        }
        return $this->run();
    }

    /** @return array{posted:int, reversed:int, problems:array} */
    public function run(): array
    {
        $stats = ['posted' => 0, 'reversed' => 0, 'problems' => [], 'at' => now()->toDateTimeString()];
        $items = [];
        foreach (array_keys(self::MODULES) as $m) {
            try {
                $items = array_merge($items, $this->{'items' . ucfirst($m)}($this->enabled($m)));
            } catch (\Throwable $e) {
                $stats['problems'][] = ['ref' => $m, 'label' => self::MODULES[$m], 'message' => $e->getMessage()];
            }
        }
        // removals first, then money coming in, then money going out (so a bank isn't short in between)
        usort($items, fn ($a, $b) => [$a['expected'] ? 1 : 0, $a['order'], $a['expected']['date'] ?? ''] <=> [$b['expected'] ? 1 : 0, $b['order'], $b['expected']['date'] ?? '']);
        foreach ($items as $it) {
            if (!empty($it['error'])) {
                $stats['problems'][] = ['ref' => $it['ref_type'] . ' #' . $it['ref_id'], 'label' => $it['label'], 'message' => $it['error']];
                continue;
            }
            try {
                $r = DB::transaction(fn () => $this->syncOne($it['ref_type'], $it['ref_id'], $it['expected']));
                if ($r === 'posted' || $r === 'reposted') $stats['posted']++;
                if ($r === 'reversed' || $r === 'reposted') $stats['reversed']++;
            } catch (\Throwable $e) {
                $stats['problems'][] = ['ref' => $it['ref_type'] . ' #' . $it['ref_id'], 'label' => $it['label'], 'message' => $e->getMessage()];
            }
        }
        AccountingSettings::save(['links_last_run' => array_merge($stats, ['problems' => array_slice($stats['problems'], 0, 50), 'problem_count' => count($stats['problems'])])]);
        return $stats;
    }

    // ------------------------------------------------------------------ core

    private function existing(string $refType, int $refId): ?AccountingTransaction
    {
        return AccountingTransaction::where('reference_type', $refType)->where('reference_id', $refId)
            ->where('status', 'posted')->with('journalEntries.lines')->orderByDesc('id')->first();
    }

    private function signature(string $date, array $lines): string
    {
        $rows = array_map(fn ($l) => implode('|', [(int) $l['account_id'], (int) ($l['party_id'] ?? 0), number_format((float) ($l['debit'] ?? 0), 2, '.', ''), number_format((float) ($l['credit'] ?? 0), 2, '.', '')]),
            array_filter($lines, fn ($l) => round((float) ($l['debit'] ?? 0), 2) != 0 || round((float) ($l['credit'] ?? 0), 2) != 0));
        sort($rows);
        return $date . '#' . implode(';', $rows);
    }

    /** Make the books match: no entry (expected null), the same entry, or reverse + post again. */
    private function syncOne(string $refType, int $refId, ?array $expected): ?string
    {
        $old = $this->existing($refType, $refId);
        if (!$expected) {
            if (!$old) return null;
            $this->engine->reverseTransaction($old, "{$refType} #{$refId} cancelled, deleted or no longer counted", true);
            return 'reversed';
        }
        if ($old) {
            $je = $old->journalEntries->first();
            $oldLines = $je ? $je->lines->map(fn ($l) => ['account_id' => $l->account_id, 'party_id' => $l->party_id, 'debit' => $l->debit, 'credit' => $l->credit])->all() : [];
            $oldDate = \Carbon\Carbon::parse($old->transaction_date)->toDateString();
            if ($this->signature($oldDate, $oldLines) === $this->signature($expected['date'], $expected['lines'])) {
                return null;
            }
            $this->engine->reverseTransaction($old, "{$refType} #{$refId} changed; posted again", true);
        }
        $this->engine->postJournal([
            'transaction_date' => $expected['date'],
            'transaction_type' => $expected['type'],
            'reference_type' => $refType,
            'reference_id' => $refId,
            'description' => $expected['description'],
            'entry_type' => 'auto',
        ], $expected['lines']);
        return $old ? 'reposted' : 'posted';
    }

    /** Linked entries whose record is gone (hard-deleted) must be reversed too. */
    private function orphans(string $refType, array $knownIds, string $label): array
    {
        return AccountingTransaction::where('reference_type', $refType)->where('status', 'posted')
            ->whereNotIn('reference_id', $knownIds ?: [0])->pluck('reference_id')
            ->map(fn ($id) => ['ref_type' => $refType, 'ref_id' => (int) $id, 'label' => $label . ' (deleted)', 'order' => 0, 'expected' => null])->all();
    }

    private function inRange(?string $date): bool
    {
        $start = AccountingSettings::booksStartDate();
        return $date && (!$start || substr($date, 0, 10) >= $start);
    }

    // ------------------------------------------------------------------ accounts & parties

    private function code(string $code, string $what): int
    {
        return $this->accCache["c{$code}"] ??= (int) (ChartOfAccount::where('account_code', $code)->value('id')
            ?: throw new Exception("Account {$code} ({$what}) is missing from the chart of accounts."));
    }

    private function accountId($id, string $what): int
    {
        $id = (int) $id;
        if (!$id || !ChartOfAccount::whereKey($id)->exists()) {
            throw new Exception("Pick the {$what} in Accounting settings.");
        }
        return $id;
    }

    private function bankLedger($bankId, string $what): int
    {
        $bank = $bankId ? BankAccount::find((int) $bankId) : null;
        if (!$bank || !$bank->ledger_account_id) {
            throw new Exception("Pick the bank account for {$what} in Accounting settings.");
        }
        return (int) $bank->ledger_account_id;
    }

    public function expertPayableAccount(): ChartOfAccount
    {
        return $this->engine->systemAccount('Expert Fees Payable', 'liability', ['2155', '2156', '2157', '2158', '2159'], '2100',
            "Experts' share of paid sessions, until it is paid out to them.");
    }

    private function party(string $key, string $name, string $type, array $extra = []): int
    {
        if (isset($this->partyCache[$key])) return $this->partyCache[$key];
        $q = Party::query();
        $gstin = trim((string) ($extra['gstin'] ?? ''));
        $email = trim((string) ($extra['email'] ?? ''));
        $p = ($gstin !== '' ? (clone $q)->where('gstin', $gstin)->first() : null)
            ?? ($email !== '' && $type === 'vendor' ? (clone $q)->where('email', $email)->where('is_vendor', true)->first() : null)
            ?? (clone $q)->where('name', $name)->where($type === 'customer' ? 'is_customer' : 'is_vendor', true)->first();
        if (!$p) {
            $p = Party::create(array_merge([
                'party_type' => $type, 'name' => mb_substr($name, 0, 250),
                'is_customer' => $type === 'customer', 'is_vendor' => $type === 'vendor', 'is_investor' => false, 'is_founder' => false, 'is_employee' => false,
                'opening_balance' => 0, 'current_balance' => 0, 'status' => 'active',
            ], array_filter(['gstin' => $gstin ?: null, 'email' => $email ?: null, 'state' => $extra['state'] ?? null, 'state_code' => $gstin !== '' ? substr($gstin, 0, 2) : null])));
        }
        return $this->partyCache[$key] = (int) $p->id;
    }

    // ------------------------------------------------------------------ Billing

    private function itemsBilling(bool $on): array
    {
        $invoices = DB::table('billing_invoices')->get();
        $payments = DB::table('billing_payments')->get();
        $items = array_merge(
            $this->orphans('BillingInvoice', $invoices->pluck('id')->all(), 'Billing invoice'),
            $this->orphans('BillingPayment', $payments->pluck('id')->all(), 'Billing payment')
        );
        if (!$on) {
            // switched off: leave existing entries as they are (switching off is not a cancellation)
            return [];
        }
        $map = (array) AccountingSettings::link('billing_service_accounts', []);
        $default = AccountingSettings::link('billing_revenue_account_id');
        $byId = $invoices->keyBy('id');
        $live = fn ($inv) => $inv && !$inv->deleted_at && !in_array($inv->status, ['draft', 'cancelled'], true);

        foreach ($invoices as $inv) {
            $label = "Billing invoice {$inv->invoice_number}";
            $exp = null;
            try {
                if ($live($inv) && $this->inRange($inv->issue_date)) {
                    $party = $this->billingParty($inv);
                    $lines = [['account_id' => $this->code('1130', 'Accounts Receivable'), 'party_id' => $party, 'debit' => round((float) $inv->total_amount, 2), 'credit' => 0, 'description' => $label]];
                    $income = round((float) $inv->total_amount - (float) $inv->cgst_amount - (float) $inv->sgst_amount - (float) $inv->igst_amount, 2);
                    $its = DB::table('billing_invoice_items')->where('invoice_id', $inv->id)->get();
                    $groups = [];
                    foreach ($its as $it) {
                        $acc = $map[$it->billing_service_id] ?? $default;
                        $groups[(int) $acc] = ($groups[(int) $acc] ?? 0) + (float) $it->quantity * (float) $it->unit_price;
                    }
                    if (!$groups) $groups[(int) $default] = 1;
                    $sum = array_sum($groups) ?: 1; $left = $income; $n = count($groups); $i = 0;
                    foreach ($groups as $acc => $w) {
                        $amt = ++$i === $n ? $left : round($income * $w / $sum, 2);
                        $left = round($left - $amt, 2);
                        $lines[] = ['account_id' => $this->accountId($acc, 'income account for Billing services'), 'debit' => 0, 'credit' => $amt, 'description' => $label];
                    }
                    foreach (['cgst_amount' => ['2121', 'Output CGST'], 'sgst_amount' => ['2122', 'Output SGST'], 'igst_amount' => ['2123', 'Output IGST']] as $col => [$code, $name]) {
                        if ((float) $inv->$col > 0) $lines[] = ['account_id' => $this->code($code, $name), 'debit' => 0, 'credit' => round((float) $inv->$col, 2), 'description' => "{$name} on {$inv->invoice_number}", 'tax_code' => strtoupper(str_replace('_amount', '', $col))];
                    }
                    $exp = ['date' => substr($inv->issue_date, 0, 10), 'type' => 'billing_invoice', 'description' => $label . ' (Billing module)', 'lines' => $lines];
                }
            } catch (\Throwable $e) {
                $items[] = ['ref_type' => 'BillingInvoice', 'ref_id' => (int) $inv->id, 'label' => $label, 'order' => 1, 'expected' => null, 'error' => $e->getMessage()];
                continue;
            }
            $items[] = ['ref_type' => 'BillingInvoice', 'ref_id' => (int) $inv->id, 'label' => $label, 'order' => 1, 'expected' => $exp];
        }

        foreach ($payments as $pay) {
            $inv = $byId[$pay->invoice_id] ?? null;
            $label = 'Billing payment' . ($inv ? " for {$inv->invoice_number}" : '') . " ({$pay->payment_mode})";
            $exp = null;
            try {
                if ($inv && !$inv->deleted_at && $inv->status !== 'draft' && $this->inRange($pay->payment_date)) {
                    $party = $this->billingParty($inv);
                    $dr = $pay->payment_mode === 'TDS' ? $this->code('1160', 'TDS Receivable')
                        : ($pay->payment_mode === 'Cash' && AccountingSettings::link('billing_cash_bank_id')
                            ? $this->bankLedger(AccountingSettings::link('billing_cash_bank_id'), 'cash receipts')
                            : $this->bankLedger(AccountingSettings::link('billing_bank_id'), 'Billing receipts'));
                    $amt = round((float) $pay->amount, 2);
                    $desc = $label . ($pay->transaction_id ? " ref {$pay->transaction_id}" : '');
                    $exp = ['date' => substr($pay->payment_date, 0, 10), 'type' => $pay->payment_mode === 'TDS' ? 'billing_tds' : 'billing_receipt', 'description' => $desc, 'lines' => [
                        ['account_id' => $dr, 'debit' => $amt, 'credit' => 0, 'description' => $desc, 'tax_code' => $pay->payment_mode === 'TDS' ? 'TDS-RECEIVABLE' : null],
                        ['account_id' => $this->code('1130', 'Accounts Receivable'), 'party_id' => $party, 'debit' => 0, 'credit' => $amt, 'description' => $desc],
                    ]];
                }
            } catch (\Throwable $e) {
                $items[] = ['ref_type' => 'BillingPayment', 'ref_id' => (int) $pay->id, 'label' => $label, 'order' => 2, 'expected' => null, 'error' => $e->getMessage()];
                continue;
            }
            $items[] = ['ref_type' => 'BillingPayment', 'ref_id' => (int) $pay->id, 'label' => $label, 'order' => 2, 'expected' => $exp];
        }
        return $items;
    }

    private function billingParty($inv): int
    {
        if ($inv->client_type === 'organisation' && $inv->organisation_id) {
            $o = DB::table('organisations')->where('id', $inv->organisation_id)->first(['name', 'gst_number', 'registered_entity_name']);
            $name = trim((string) ($o->registered_entity_name ?? '')) ?: ($o->name ?? "Institution #{$inv->organisation_id}");
            return $this->party('org' . $inv->organisation_id, $name, 'customer', ['gstin' => $o->gst_number ?? null]);
        }
        $c = DB::table('billing_clients')->where('id', $inv->billing_client_id)->first();
        return $this->party('cl' . $inv->billing_client_id, $c->name ?? "Billing client #{$inv->billing_client_id}", 'customer', ['gstin' => $c->gstin ?? null, 'state' => $c->state ?? null, 'email' => $c->email ?? null]);
    }

    // ------------------------------------------------------------------ Payroll

    private function itemsPayroll(bool $on): array
    {
        $rows = DB::table('employee_payout')->get();
        $items = $this->orphans('StaffPayout', $rows->pluck('id')->all(), 'Salary payout');
        if (!$on) return [];
        $txns = DB::table('employee_transaction')->whereIn('id', $rows->pluck('statement_id')->filter()->all() ?: [0])->get()->keyBy('id');
        foreach ($rows as $r) {
            $label = "Salary {$r->month}/{$r->year}: {$r->name}";
            $t = $txns[$r->statement_id] ?? null;
            $date = substr((string) ($t->clearance_date ?? '') ?: (string) ($t->initiation_date ?? '') ?: (string) $r->created_at, 0, 10);
            $amt = round((float) preg_replace('/[^\d.]/', '', str_replace(',', '', (string) $r->amount)), 2);
            $exp = null;
            try {
                if (!$r->deleted_at && (!$t || !$t->deleted_at) && $amt > 0 && strtotime($date) && $this->inRange($date)) {
                    $bank = $this->bankLedger(AccountingSettings::link('payroll_bank_id'), 'salaries');
                    $lines = [
                        ['account_id' => $this->code('5210', 'Staff Salaries & Wages'), 'debit' => $amt, 'credit' => 0, 'description' => $label . " ({$r->payslip_id})"],
                        ['account_id' => $bank, 'debit' => 0, 'credit' => $amt, 'description' => $label],
                    ];
                    $charges = $t ? round((float) preg_replace('/[^\d.]/', '', (string) $t->bank_charges), 2) : 0;
                    if ($charges > 0) {
                        $lines[] = ['account_id' => $this->code('5810', 'Bank & Payment Gateway Fees'), 'debit' => $charges, 'credit' => 0, 'description' => "Bank charges: {$label}"];
                        $lines[] = ['account_id' => $bank, 'debit' => 0, 'credit' => $charges, 'description' => "Bank charges: {$label}"];
                    }
                    $exp = ['date' => $date, 'type' => 'staff_salary', 'description' => $label . ' (HR payroll)', 'lines' => $lines];
                }
            } catch (\Throwable $e) {
                $items[] = ['ref_type' => 'StaffPayout', 'ref_id' => (int) $r->id, 'label' => $label, 'order' => 4, 'expected' => null, 'error' => $e->getMessage()];
                continue;
            }
            $items[] = ['ref_type' => 'StaffPayout', 'ref_id' => (int) $r->id, 'label' => $label, 'order' => 4, 'expected' => $exp];
        }
        return $items;
    }

    // ------------------------------------------------------------------ Experts

    private function itemsExperts(bool $on): array
    {
        $bookings = DB::table('bookings')->get();
        $payouts = DB::table('payouts')->get();
        $items = array_merge(
            $this->orphans('ExpertBooking', $bookings->pluck('id')->all(), 'Expert session'),
            $this->orphans('ExpertPayout', $payouts->pluck('id')->all(), 'Expert payout')
        );
        if (!$on) return [];
        $experts = DB::table('experts')->whereIn('id', $bookings->pluck('expert_id')->merge($payouts->pluck('expert_id'))->filter()->unique()->all() ?: [0])->get(['id', 'name', 'email'])->keyBy('id');
        $expertParty = fn ($id) => $this->party('ex' . $id, 'Expert: ' . ($experts[$id]->name ?? "#{$id}"), 'vendor', ['email' => $experts[$id]->email ?? null]);

        foreach ($bookings as $b) {
            $label = 'Expert session ' . ($b->booking_id ?: "#{$b->id}");
            $amt = round((float) $b->amount, 2);
            $date = substr((string) $b->created_at, 0, 10);
            $exp = null;
            try {
                if (!$b->deleted_at && $b->payment_status === 'paid' && $amt > 0 && $this->inRange($date)) {
                    $share = min($amt, max(0, round((float) $b->expert_earning, 2)));
                    $lines = [['account_id' => $this->bankLedger(AccountingSettings::link('experts_bank_id'), 'expert sessions'), 'debit' => $amt, 'credit' => 0, 'description' => $label]];
                    if ($share > 0) $lines[] = ['account_id' => $this->expertPayableAccount()->id, 'party_id' => $expertParty($b->expert_id), 'debit' => 0, 'credit' => $share, 'description' => "Expert share, {$label}"];
                    if ($amt - $share > 0) $lines[] = ['account_id' => $this->code('4130', 'Advisory & Consultation Services'), 'debit' => 0, 'credit' => round($amt - $share, 2), 'description' => "Our share, {$label}"];
                    $exp = ['date' => $date, 'type' => 'expert_session', 'description' => $label . ' (paid session)', 'lines' => $lines];
                }
            } catch (\Throwable $e) {
                $items[] = ['ref_type' => 'ExpertBooking', 'ref_id' => (int) $b->id, 'label' => $label, 'order' => 3, 'expected' => null, 'error' => $e->getMessage()];
                continue;
            }
            $items[] = ['ref_type' => 'ExpertBooking', 'ref_id' => (int) $b->id, 'label' => $label, 'order' => 3, 'expected' => $exp];
        }
        foreach ($payouts as $p) {
            $label = 'Expert payout #' . $p->id . ' to ' . ($experts[$p->expert_id]->name ?? "expert #{$p->expert_id}");
            $date = substr((string) ($p->paid_at ?: $p->updated_at), 0, 10);
            $amt = round((float) $p->amount, 2);
            $exp = null;
            try {
                if ($p->status === 'paid' && $amt > 0 && $this->inRange($date)) {
                    $desc = $label . ($p->reference_id ? " ref {$p->reference_id}" : '');
                    $exp = ['date' => $date, 'type' => 'expert_payout', 'description' => $desc, 'lines' => [
                        ['account_id' => $this->expertPayableAccount()->id, 'party_id' => $expertParty($p->expert_id), 'debit' => $amt, 'credit' => 0, 'description' => $desc],
                        ['account_id' => $this->bankLedger(AccountingSettings::link('experts_bank_id'), 'expert payouts'), 'debit' => 0, 'credit' => $amt, 'description' => $desc],
                    ]];
                }
            } catch (\Throwable $e) {
                $items[] = ['ref_type' => 'ExpertPayout', 'ref_id' => (int) $p->id, 'label' => $label, 'order' => 5, 'expected' => null, 'error' => $e->getMessage()];
                continue;
            }
            $items[] = ['ref_type' => 'ExpertPayout', 'ref_id' => (int) $p->id, 'label' => $label, 'order' => 5, 'expected' => $exp];
        }
        return $items;
    }
}
