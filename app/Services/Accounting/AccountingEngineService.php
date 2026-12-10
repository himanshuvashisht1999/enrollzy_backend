<?php

namespace App\Services\Accounting;

use App\Models\Accounting\AccountingAuditLog;
use App\Models\Accounting\AccountingTransaction;
use App\Models\Accounting\BankAccount;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\JournalEntry;
use App\Models\Accounting\JournalEntryLine;
use App\Models\Accounting\Party;
use App\Support\Accounting\AccountingSettings;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Exception;

class AccountingEngineService
{
    /**
     * Post a balanced double-entry journal voucher.
     *
     * @param array $transactionData
     * @param array $lines Array of ['account_id' => int, 'party_id' => int|null, 'debit' => float, 'credit' => float, 'description' => string, 'tax_code' => string|null, 'reference' => string|null]
     * @return AccountingTransaction
     * @throws Exception
     */
    public function postJournal(array $transactionData, array $lines, bool $draft = false): AccountingTransaction
    {
        return DB::transaction(function () use ($transactionData, $lines, $draft) {
            $totalDebit = 0.00;
            $totalCredit = 0.00;
            $used = 0;

            // 24 Nov 2026: every line must be a real, active account with one positive side only
            foreach ($lines as $i => $line) {
                $debit = round((float) ($line['debit'] ?? 0), 2);
                $credit = round((float) ($line['credit'] ?? 0), 2);
                $no = $i + 1;
                if ($debit < 0 || $credit < 0) {
                    throw new Exception("Line {$no}: amounts cannot be negative. Put the amount on the other side instead.");
                }
                if ($debit > 0 && $credit > 0) {
                    throw new Exception("Line {$no}: a line can have a debit or a credit, not both.");
                }
                if ($debit == 0 && $credit == 0) {
                    continue;
                }
                $account = ChartOfAccount::find($line['account_id'] ?? 0);
                if (!$account) {
                    throw new Exception("Line {$no}: the account does not exist.");
                }
                if (!$account->is_active) {
                    throw new Exception("Line {$no}: account {$account->account_code} {$account->name} is inactive. Activate it first or pick another account.");
                }
                $totalDebit += $debit;
                $totalCredit += $credit;
                $used++;
            }

            if ($used < 2 || round($totalDebit, 2) <= 0) {
                throw new Exception('An entry needs at least two lines with amounts (one debit and one credit).');
            }

            // Check double-entry balance (Allow negligible float epsilon difference < 0.01)
            $difference = abs(round($totalDebit, 2) - round($totalCredit, 2));
            if ($difference >= 0.01) {
                throw new Exception("Double-entry unbalanced: Total Debits (₹" . number_format($totalDebit, 2) . ") must equal Total Credits (₹" . number_format($totalCredit, 2) . "). Difference: ₹" . number_format($difference, 2));
            }

            $adminId = Auth::guard('admin')->id() ?? $transactionData['created_by'] ?? 1;

            // 24 Nov 2026 (Phase 3): no entries inside the locked period or at odd dates
            AccountingSettings::assertOpenDate($transactionData['transaction_date'] ?? null);

            // Generate Transaction Number
            $txnNumber = $this->generateNumber('TXN', 'accounting_transactions', 'transaction_number');
            $journalNumber = $this->generateNumber('JV', 'journal_entries', 'journal_number');

            // 1. Create Transaction Header (a draft waits for someone else to approve it; nothing moves until then)
            $transaction = AccountingTransaction::create([
                'organization_id' => $transactionData['organization_id'] ?? null,
                'transaction_number' => $txnNumber,
                'transaction_date' => $transactionData['transaction_date'] ?? now()->toDateString(),
                'transaction_type' => $transactionData['transaction_type'] ?? 'journal',
                'reference_type' => $transactionData['reference_type'] ?? null,
                'reference_id' => $transactionData['reference_id'] ?? null,
                'total_amount' => round($totalDebit, 2),
                'description' => $transactionData['description'] ?? null,
                'status' => $draft ? 'pending_approval' : 'posted',
                'created_by' => $adminId,
                'approved_by' => $draft ? null : $adminId,
                'approved_at' => $draft ? null : now(),
                'posted_by' => $draft ? null : $adminId,
                'posted_at' => $draft ? null : now(),
            ]);

            // 2. Create Journal Entry Header
            $journalEntry = JournalEntry::create([
                'organization_id' => $transactionData['organization_id'] ?? null,
                'transaction_id' => $transaction->id,
                'journal_number' => $journalNumber,
                'journal_date' => $transactionData['transaction_date'] ?? now()->toDateString(),
                'entry_type' => $transactionData['entry_type'] ?? 'auto',
                'description' => $transactionData['description'] ?? null,
                'total_debit' => round($totalDebit, 2),
                'total_credit' => round($totalCredit, 2),
                'status' => $draft ? 'draft' : 'posted',
                'created_by' => $adminId,
                'posted_by' => $draft ? null : $adminId,
                'posted_at' => $draft ? null : now(),
            ]);

            // 3. Create Journal Entry Lines & Update Account Balances
            foreach ($lines as $line) {
                $debit = round((float) ($line['debit'] ?? 0), 2);
                $credit = round((float) ($line['credit'] ?? 0), 2);

                if ($debit == 0 && $credit == 0) {
                    continue;
                }

                $journalLine = JournalEntryLine::create([
                    'journal_entry_id' => $journalEntry->id,
                    'account_id' => $line['account_id'],
                    'party_id' => $line['party_id'] ?? null,
                    'debit' => $debit,
                    'credit' => $credit,
                    'description' => $line['description'] ?? $transactionData['description'] ?? null,
                    'tax_code' => $line['tax_code'] ?? null,
                    'reference' => $line['reference'] ?? null,
                ]);

                if (!$draft) {
                    $this->applyLine($line['account_id'], $line['party_id'] ?? null, $debit, $credit);
                }
            }

            if (!$draft && ($transactionData['transaction_type'] ?? '') !== 'opening_balance') {
                $this->assertNoNegativeBank(array_column($lines, 'account_id'));
            }

            // 4. Audit Log
            AccountingAuditLog::create([
                'organization_id' => $transactionData['organization_id'] ?? null,
                'user_id' => $adminId,
                'entity_type' => 'AccountingTransaction',
                'entity_id' => $transaction->id,
                'action' => $draft ? 'Saved Journal for Approval' : 'Posted Journal Entry',
                'old_values' => null,
                'new_values' => [
                    'transaction_number' => $txnNumber,
                    'journal_number' => $journalNumber,
                    'total_amount' => $totalDebit,
                    'lines_count' => count($lines),
                ],
                'ip_address' => request()->ip() ?? '127.0.0.1',
                'created_at' => now(),
            ]);

            return $transaction;
        });
    }

    /** Move the stored balances for one posted line: account, party (if any) and the bank on that ledger (if any). */
    protected function applyLine(int $accountId, $partyId, float $debit, float $credit): void
    {
        $this->updateAccountBalance($accountId, $debit, $credit);
        if (!empty($partyId)) {
            $this->updatePartyBalance((int) $partyId, $debit, $credit);
        }
        $bankAccount = BankAccount::where('ledger_account_id', $accountId)->first();
        if ($bankAccount) {
            // Bank accounts are Assets: Debit increases balance, Credit decreases balance
            $bankAccount->increment('current_balance', $debit - $credit);
        }
    }

    /** 24 Nov 2026 (Phase 3): money can't leave a bank / cash account that doesn't have it. */
    protected function assertNoNegativeBank(array $accountIds): void
    {
        foreach (BankAccount::whereIn('ledger_account_id', array_unique(array_filter($accountIds)))->get() as $bank) {
            if (round((float) $bank->fresh()->current_balance, 2) < 0) {
                throw new Exception("Not enough money in {$bank->account_name}: this would take its balance below zero (₹" . number_format((float) $bank->fresh()->current_balance, 2) . "). Record the money coming in first.");
            }
        }
    }

    /**
     * Approve and post a manual journal that was saved for approval (maker-checker, 24 Nov 2026).
     * The approver must be someone else than the person who entered it (admins / superadmins excepted).
     */
    public function approveDraftJournal(JournalEntry $journal, bool $mayApproveOwn = false): AccountingTransaction
    {
        return DB::transaction(function () use ($journal, $mayApproveOwn) {
            $journal = JournalEntry::whereKey($journal->id)->lockForUpdate()->with('lines')->firstOrFail();
            $transaction = AccountingTransaction::whereKey($journal->transaction_id)->lockForUpdate()->firstOrFail();
            if ($journal->status !== 'draft' || $transaction->status !== 'pending_approval') {
                throw new Exception("Journal {$journal->journal_number} is not waiting for approval.");
            }
            $adminId = Auth::guard('admin')->id();
            if (!$adminId) {
                throw new Exception('Please use your CRM staff login to approve journals.');
            }
            if ((int) $journal->created_by === (int) $adminId && !$mayApproveOwn) {
                throw new Exception('You entered this journal, so someone else has to approve it.');
            }
            AccountingSettings::assertOpenDate($journal->journal_date ? $journal->journal_date->toDateString() : null, "Journal {$journal->journal_number}");

            foreach ($journal->lines as $line) {
                $account = ChartOfAccount::find($line->account_id);
                if (!$account || !$account->is_active) {
                    throw new Exception("Account " . ($account->account_code ?? $line->account_id) . " is inactive now. Delete this journal and enter it again.");
                }
                $this->applyLine($line->account_id, $line->party_id, (float) $line->debit, (float) $line->credit);
            }
            $this->assertNoNegativeBank($journal->lines->pluck('account_id')->all());

            $journal->update(['status' => 'posted', 'posted_by' => $adminId, 'posted_at' => now()]);
            $transaction->update(['status' => 'posted', 'approved_by' => $adminId, 'approved_at' => now(), 'posted_by' => $adminId, 'posted_at' => now()]);

            AccountingAuditLog::create([
                'organization_id' => $transaction->organization_id,
                'user_id' => $adminId,
                'entity_type' => 'AccountingTransaction',
                'entity_id' => $transaction->id,
                'action' => 'Approved Journal Entry',
                'old_values' => ['status' => 'pending_approval'],
                'new_values' => ['status' => 'posted', 'journal_number' => $journal->journal_number],
                'ip_address' => request()->ip() ?? '127.0.0.1',
                'created_at' => now(),
            ]);

            return $transaction;
        });
    }

    /**
     * Recalculate the stored running balances (accounts, banks, parties) from the journal lines (24 Nov 2026).
     * Returns how many rows were corrected. With $dryRun nothing is saved.
     */
    public function recalculateBalances(bool $dryRun = false): int
    {
        $fixed = 0;
        $sums = JournalEntryLine::query()
            ->join('journal_entries', 'journal_entries.id', '=', 'journal_entry_lines.journal_entry_id')
            ->whereIn('journal_entries.status', ['posted', 'reversed'])
            ->groupBy('journal_entry_lines.account_id')
            ->selectRaw('journal_entry_lines.account_id, SUM(debit) d, SUM(credit) c')
            ->get()->keyBy('account_id');

        foreach (ChartOfAccount::all() as $acc) {
            $s = $sums[$acc->id] ?? null;
            $d = $s ? (float) $s->d : 0.0;
            $c = $s ? (float) $s->c : 0.0;
            $should = round(in_array($acc->account_type, ['asset', 'expense'], true) ? $d - $c : $c - $d, 2);
            if (round((float) $acc->current_balance, 2) != $should) {
                $fixed++;
                if (!$dryRun) $acc->update(['current_balance' => $should]);
            }
            foreach (BankAccount::where('ledger_account_id', $acc->id)->get() as $bank) {
                $bankShould = round($d - $c, 2);
                if (round((float) $bank->current_balance, 2) != $bankShould) {
                    $fixed++;
                    if (!$dryRun) $bank->update(['current_balance' => $bankShould]);
                }
            }
        }

        $partySums = JournalEntryLine::query()
            ->join('journal_entries', 'journal_entries.id', '=', 'journal_entry_lines.journal_entry_id')
            ->whereIn('journal_entries.status', ['posted', 'reversed'])
            ->whereNotNull('journal_entry_lines.party_id')
            ->groupBy('journal_entry_lines.party_id')
            ->selectRaw('journal_entry_lines.party_id, SUM(debit) d, SUM(credit) c')
            ->get()->keyBy('party_id');
        foreach (Party::all() as $party) {
            $s = $partySums[$party->id] ?? null;
            $d = $s ? (float) $s->d : 0.0;
            $c = $s ? (float) $s->c : 0.0;
            $creditSide = !$party->is_customer && ($party->is_vendor || $party->is_investor || $party->is_founder);
            $should = round($creditSide ? $c - $d : $d - $c, 2);
            if (round((float) $party->current_balance, 2) != $should) {
                $fixed++;
                if (!$dryRun) $party->update(['current_balance' => $should]);
            }
        }
        return $fixed;
    }

    /** Find an account by name, or create it with the first free code (used for Opening Balance Equity, Discount Allowed). */
    public function systemAccount(string $name, string $type, array $codes, ?string $parentCode, string $description): ChartOfAccount
    {
        $acc = ChartOfAccount::where('name', $name)->first();
        if ($acc) {
            return $acc;
        }
        $code = collect($codes)->first(fn ($c) => !ChartOfAccount::where('account_code', $c)->exists());
        if (!$code) {
            throw new Exception("No free account code for \"{$name}\". Please create it in the chart of accounts first.");
        }
        return ChartOfAccount::create([
            'account_code' => $code,
            'name' => $name,
            'account_type' => $type,
            'parent_id' => $parentCode ? optional(ChartOfAccount::where('account_code', $parentCode)->first())->id : null,
            'description' => $description,
            'current_balance' => 0,
            'is_system_account' => true,
            'is_active' => true,
        ]);
    }

    /**
     * Update Chart of Account current balance based on standard normal balance rules.
     */
    protected function updateAccountBalance(int $accountId, float $debit, float $credit): void
    {
        $account = ChartOfAccount::find($accountId);
        if (!$account) {
            return;
        }

        // For Assets & Expenses: Normal balance is Debit (Debit increases, Credit decreases)
        // For Liabilities, Equity, Revenue, Taxes: Normal balance is Credit (Credit increases, Debit decreases)
        if (in_array($account->account_type, ['asset', 'expense'])) {
            $netChange = $debit - $credit;
        } else {
            $netChange = $credit - $debit;
        }

        $account->increment('current_balance', $netChange);
    }

    /**
     * Update Party current balance.
     */
    protected function updatePartyBalance(int $partyId, float $debit, float $credit): void
    {
        $party = Party::find($partyId);
        if (!$party) {
            return;
        }

        // If Customer (Asset receivable): Debit increases customer balance (owes us more), Credit decreases
        // If Vendor (Liability payable): Credit increases vendor balance (we owe them more), Debit decreases
        if ($party->is_customer) {
            $netChange = $debit - $credit;
        } elseif ($party->is_vendor || $party->is_investor || $party->is_founder) {
            $netChange = $credit - $debit;
        } else {
            $netChange = $debit - $credit;
        }

        $party->increment('current_balance', $netChange);
    }

    /**
     * Reverse a previously posted transaction with balanced offsetting entries.
     */
    public function reverseTransaction(AccountingTransaction $transaction, string $reason = '', bool $forDocument = false, ?string $date = null): AccountingTransaction
    {
        return DB::transaction(function () use ($transaction, $reason, $forDocument, $date) {
            // lock the row so two clicks can't reverse it twice
            $transaction = AccountingTransaction::whereKey($transaction->id)->lockForUpdate()->firstOrFail();
            if ($transaction->status === 'reversed') {
                throw new Exception("Transaction {$transaction->transaction_number} is already reversed.");
            }
            // 24 Nov 2026: only manual journals are reversed here. Entries made by invoices, bills, receipts,
            // payments, expenses, funding or transfers belong to their document, and a reversal can't be reversed.
            if ($transaction->status !== 'posted') {
                throw new Exception("Transaction {$transaction->transaction_number} is not posted, so there is nothing to reverse.");
            }
            // $forDocument: cancelling an invoice / bill / expense / funding from its own page reverses its entry here
            if ($transaction->transaction_type === 'reversal' || (!$forDocument && ($transaction->transaction_type !== 'journal' || $transaction->reference_type !== null))) {
                throw new Exception($transaction->transaction_type === 'reversal'
                    ? "{$transaction->transaction_number} is itself a reversal and can't be reversed. Post a new journal if needed."
                    : "Only manual journal vouchers can be reversed here. {$transaction->transaction_number} was made by a document (invoice, bill, payment, expense, funding, transfer or opening balance); correct it from that document.");
            }

            $adminId = Auth::guard('admin')->id() ?? 1;
            $originalJournal = $transaction->journalEntries()->with('lines')->first();

            if (!$originalJournal) {
                throw new Exception("No journal entry found to reverse for transaction {$transaction->transaction_number}.");
            }

            // Invert debit and credit
            $reversalLines = [];
            foreach ($originalJournal->lines as $line) {
                $reversalLines[] = [
                    'account_id' => $line->account_id,
                    'party_id' => $line->party_id,
                    'debit' => $line->credit, // Invert
                    'credit' => $line->debit, // Invert
                    'description' => "Reversal of {$originalJournal->journal_number}: " . ($reason ?: $line->description),
                    'tax_code' => $line->tax_code,
                    'reference' => "REV-{$originalJournal->journal_number}",
                ];
            }

            $reversalTransaction = $this->postJournal([
                'organization_id' => $transaction->organization_id,
                'transaction_date' => $date ?: now()->toDateString(), // 28 Nov 2026: opening balances are removed on their own date
                'transaction_type' => 'reversal',
                'reference_type' => 'AccountingTransaction',
                'reference_id' => $transaction->id,
                'description' => "Reversal voucher for {$transaction->transaction_number}. Reason: {$reason}",
                'entry_type' => 'reversal',
                'created_by' => $adminId,
            ], $reversalLines);

            $transaction->update(['status' => 'reversed']);
            $originalJournal->update(['status' => 'reversed']);

            AccountingAuditLog::create([
                'organization_id' => $transaction->organization_id,
                'user_id' => $adminId,
                'entity_type' => 'AccountingTransaction',
                'entity_id' => $transaction->id,
                'action' => 'Reversed Transaction',
                'old_values' => ['status' => 'posted'],
                'new_values' => ['status' => 'reversed', 'reversal_txn' => $reversalTransaction->transaction_number, 'reason' => $reason],
                'ip_address' => request()->ip() ?? '127.0.0.1',
                'created_at' => now(),
            ]);

            return $reversalTransaction;
        });
    }

    /**
     * The "Opening Balance Equity" account that balances opening entries (created on first use, 24 Nov 2026).
     */
    public function openingBalanceEquityAccount(): ChartOfAccount
    {
        return $this->systemAccount('Opening Balance Equity', 'equity', ['3400', '3900', '3990', '3999'], '3000',
            'Balances the opening amounts of bank accounts and parties.');
    }

    /**
     * Post an opening balance through the ledger: the account (and party) on one side, Opening Balance Equity on the
     * other. $amount > 0 means the account's normal side (debit for asset/expense, credit for the rest).
     */
    public function postOpeningBalance(int $accountId, ?int $partyId, float $amount, string $description, ?string $date = null): ?AccountingTransaction
    {
        $amount = round($amount, 2);
        if ($amount == 0) {
            return null;
        }
        $account = ChartOfAccount::findOrFail($accountId);
        $debitNormal = in_array($account->account_type, ['asset', 'expense'], true);
        $onDebit = $debitNormal ? $amount > 0 : $amount < 0;
        $abs = abs($amount);
        $obe = $this->openingBalanceEquityAccount();

        return $this->postJournal([
            'transaction_date' => $date ?: now()->toDateString(),
            'transaction_type' => 'opening_balance',
            'reference_type' => 'OpeningBalance',
            'description' => $description,
            'entry_type' => 'auto',
        ], [
            ['account_id' => $account->id, 'party_id' => $partyId, 'debit' => $onDebit ? $abs : 0, 'credit' => $onDebit ? 0 : $abs, 'description' => $description],
            ['account_id' => $obe->id, 'party_id' => null, 'debit' => $onDebit ? 0 : $abs, 'credit' => $onDebit ? $abs : 0, 'description' => $description],
        ]);
    }

    /**
     * Unique number generator utility with locking.
     */
    public function generateNumber(string $prefix, string $table, string $column): string
    {
        $yearMonth = date('Ym');
        $pattern = "{$prefix}-{$yearMonth}-%";

        // 24 Nov 2026: inside a database transaction the last row is locked, so two saves at the same moment
        // wait for each other instead of getting the same number
        $q = DB::table($table)->where($column, 'like', $pattern)->orderBy('id', 'desc');
        if (DB::transactionLevel() > 0) {
            $q->lockForUpdate();
        }
        $lastRecord = $q->first();

        $nextSeq = 1;
        if ($lastRecord && preg_match("/{$prefix}-{$yearMonth}-(\d+)/", $lastRecord->$column, $matches)) {
            $nextSeq = intval($matches[1]) + 1;
        }

        return sprintf("%s-%s-%04d", $prefix, $yearMonth, $nextSeq);
    }
}
