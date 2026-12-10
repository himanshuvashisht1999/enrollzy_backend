<?php

namespace App\Services\Accounting;

use App\Models\Accounting\AccountingTransaction;
use App\Models\Accounting\SalesInvoice;
use App\Models\Accounting\VendorBill;
use Exception;
use Illuminate\Support\Facades\DB;

/**
 * Credit notes on sales invoices and debit notes on vendor bills (28 Nov 2026, Phase 4).
 * A note takes back part (or all) of a posted document that is still unpaid: the document's own entry is mirrored,
 * scaled to the note amount, so income / expense, GST (and TDS on bills) go down in the same proportion and the
 * customer owes (or we owe the supplier) that much less. Notes are posted journals (reference SalesInvoiceCredit /
 * VendorBillDebit = the document id); a document with notes can't be cancelled as a whole.
 */
class CreditNoteService
{
    public function __construct(private AccountingEngineService $engine) {}

    public static function notes(string $refType, int $docId)
    {
        return AccountingTransaction::where('reference_type', $refType)->where('reference_id', $docId)->orderBy('id')->get();
    }

    public function creditInvoice(int $invoiceId, float $amount, string $reason, string $date): AccountingTransaction
    {
        return DB::transaction(function () use ($invoiceId, $amount, $reason, $date) {
            $inv = SalesInvoice::whereKey($invoiceId)->lockForUpdate()->firstOrFail();
            $t = $this->issue($inv, 'invoice_number', (float) $inv->total_amount, $amount, $reason, $date, 'credit_note', 'SalesInvoiceCredit', 'Credit note');
            $this->reduce($inv, $amount, $t);
            return $t;
        });
    }

    public function debitBill(int $billId, float $amount, string $reason, string $date): AccountingTransaction
    {
        return DB::transaction(function () use ($billId, $amount, $reason, $date) {
            $bill = VendorBill::whereKey($billId)->lockForUpdate()->firstOrFail();
            $t = $this->issue($bill, 'bill_number', (float) $bill->net_payable, $amount, $reason, $date, 'debit_note', 'VendorBillDebit', 'Debit note');
            $this->reduce($bill, $amount, $t);
            return $t;
        });
    }

    /** $base = the document amount the party line carries (invoice total; bill net payable after TDS). */
    private function issue($doc, string $numField, float $base, float $amount, string $reason, string $date, string $type, string $refType, string $label): AccountingTransaction
    {
        $amount = round($amount, 2);
        $no = $doc->$numField;
        if ($doc->status !== 'posted' || !$doc->transaction_id) {
            throw new Exception("{$no} is not posted, so there is nothing to credit. Edit or delete the draft instead.");
        }
        if ($amount <= 0 || $amount > round((float) $doc->balance_due, 2) + 0.001) {
            throw new Exception("{$label} must be more than zero and not more than the unpaid amount (₹" . number_format((float) $doc->balance_due, 2) . '). For money already received or paid, record a refund instead.');
        }
        if ($base <= 0) {
            throw new Exception("{$no} has no amount to credit.");
        }
        $original = AccountingTransaction::with('journalEntries.lines')->find($doc->transaction_id);
        $lines = $original?->journalEntries->first()?->lines ?? collect();
        $partyLine = $lines->first(fn ($l) => (int) $l->party_id === (int) $doc->party_id && in_array((int) $l->account_id, $this->partyAccounts(), true))
            ?? $lines->first(fn ($l) => (int) $l->party_id === (int) $doc->party_id);
        if (!$partyLine) {
            throw new Exception("Could not find {$no}'s customer / supplier line in its entry.");
        }
        $factor = $amount / $base;
        $desc = "{$label} on {$no}: {$reason}";
        $out = [];
        foreach ($lines as $l) {
            $isParty = $l->id === $partyLine->id;
            // mirror: debit becomes credit and the other way round, scaled
            $dr = $isParty ? ((float) $l->credit > 0 ? $amount : 0) : round((float) $l->credit * $factor, 2);
            $cr = $isParty ? ((float) $l->debit > 0 ? $amount : 0) : round((float) $l->debit * $factor, 2);
            if ($dr == 0 && $cr == 0) continue;
            $out[] = ['account_id' => $l->account_id, 'party_id' => $l->party_id, 'debit' => $dr, 'credit' => $cr, 'description' => $desc, 'tax_code' => $l->tax_code, 'reference' => mb_substr("{$type}-{$no}", 0, 100), 'party' => $isParty];
        }
        // rounding: put any paisa difference on the largest non-party line
        $diff = round(array_sum(array_column($out, 'debit')) - array_sum(array_column($out, 'credit')), 2);
        if ($diff != 0) {
            $idx = null; $max = -1;
            foreach ($out as $i => $o) { if (!$o['party'] && max($o['debit'], $o['credit']) > $max) { $max = max($o['debit'], $o['credit']); $idx = $i; } }
            if ($idx !== null) {
                if ($out[$idx]['debit'] > 0) $out[$idx]['debit'] = round($out[$idx]['debit'] - $diff, 2);
                else $out[$idx]['credit'] = round($out[$idx]['credit'] + $diff, 2);
            }
        }
        foreach ($out as &$o) unset($o['party']);
        return $this->engine->postJournal([
            'transaction_date' => $date,
            'transaction_type' => $type,
            'reference_type' => $refType,
            'reference_id' => $doc->id,
            'description' => $desc,
            'entry_type' => 'auto',
        ], $out);
    }

    private function partyAccounts(): array
    {
        return \App\Models\Accounting\ChartOfAccount::whereIn('account_code', ['1130', '2110'])->pluck('id')->map(fn ($i) => (int) $i)->all();
    }

    private function reduce($doc, float $amount, AccountingTransaction $t): void
    {
        $left = round((float) $doc->balance_due - $amount, 2);
        $doc->update([
            'balance_due' => max(0, $left),
            'payment_status' => $left <= 0.001 ? 'paid' : ((float) $doc->paid_amount > 0 ? 'partially_paid' : $doc->payment_status),
            'notes' => trim(($doc->notes ? $doc->notes . "\n" : '') . "Credit/debit note {$t->transaction_number}: ₹" . number_format($amount, 2) . ' on ' . now()->format('d M Y')),
        ]);
    }
}
