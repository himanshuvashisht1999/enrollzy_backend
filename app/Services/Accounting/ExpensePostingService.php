<?php

namespace App\Services\Accounting;

use App\Models\Accounting\BankAccount;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\Expense;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Exception;

class ExpensePostingService
{
    protected AccountingEngineService $engine;

    public function __construct(AccountingEngineService $engine)
    {
        $this->engine = $engine;
    }

    /**
     * Submit an expense for approval.
     */
    public function submitExpense(Expense $expense): Expense
    {
        // 24 Nov 2026: only a draft (or a rejected claim being sent again) can be submitted
        if (!in_array($expense->status, ['draft', 'rejected'], true)) {
            throw new Exception("Expense {$expense->expense_number} is already '{$expense->status}', so it can't be submitted again.");
        }
        $adminId = Auth::guard('admin')->id() ?? 1;
        $expense->update([
            'rejection_reason' => null,
            'status' => 'submitted',
            'submitted_by' => $adminId,
            'submitted_at' => now(),
        ]);

        return $expense;
    }

    /**
     * Approve an expense.
     */
    public function approveExpense(Expense $expense): Expense
    {
        // only a submitted claim can be approved (a paid one can never go back to "approved" and be paid twice)
        if ($expense->status !== 'submitted') {
            throw new Exception("Only submitted expenses can be approved. {$expense->expense_number} is '{$expense->status}'.");
        }
        $adminId = Auth::guard('admin')->id() ?? 1;
        $expense->update([
            'status' => 'approved',
            'approved_by' => $adminId,
            'approved_at' => now(),
        ]);

        return $expense;
    }

    /**
     * Reject an expense with a reason.
     */
    public function rejectExpense(Expense $expense, string $reason): Expense
    {
        if (!in_array($expense->status, ['submitted', 'approved'], true)) {
            throw new Exception("Only submitted or approved (unpaid) expenses can be rejected. {$expense->expense_number} is '{$expense->status}'.");
        }
        $adminId = Auth::guard('admin')->id() ?? 1;
        $expense->update([
            'status' => 'rejected',
            'rejection_reason' => $reason,
            'approved_by' => $adminId,
            'approved_at' => now(),
        ]);

        return $expense;
    }

    /**
     * Post an approved expense to the General Ledger.
     */
    public function postExpense(Expense $expense): Expense
    {
        return DB::transaction(function () use ($expense) {
            // lock the row: two clicks on "Pay" must not pay twice
            $fresh = Expense::whereKey($expense->id)->lockForUpdate()->firstOrFail();
            if ($fresh->status === 'posted' || $fresh->status === 'paid' || $fresh->transaction_id) {
                throw new Exception("Expense {$fresh->expense_number} is already paid.");
            }
            // 24 Nov 2026: only an approved claim is paid (no skipping approval)
            if ($fresh->status !== 'approved') {
                throw new Exception("Expense {$fresh->expense_number} has to be approved before it is paid (it is '{$fresh->status}').");
            }
            $expense->setRawAttributes($fresh->getAttributes(), true);

            $adminId = Auth::guard('admin')->id() ?? 1;

            // Bank / Cash account paid through
            $bankAccount = BankAccount::find($expense->paid_through_account_id);
            if (!$bankAccount) {
                // Fallback to primary cash/bank account
                $bankAccount = BankAccount::where('is_active', true)->firstOrFail();
            }
            if (!$bankAccount->is_active) {
                throw new Exception("Bank account {$bankAccount->account_name} is inactive. Pick an active account to pay from.");
            }
            if ($expense->category_account_id && optional(ChartOfAccount::find($expense->category_account_id))->account_type !== 'expense') {
                throw new Exception('The expense category must be an expense account.');
            }

            $defaultExpenseAccount = ChartOfAccount::where('account_code', '5300')->first()
                ?? ChartOfAccount::where('account_type', 'expense')->firstOrFail();

            $lines = [];

            // 1. DEBIT: Expense Account(s)
            if ($expense->items()->count() > 0) {
                $grouped = [];
                foreach ($expense->items as $item) {
                    $accId = $item->account_id ?? $expense->category_account_id ?? $defaultExpenseAccount->id;
                    if (!isset($grouped[$accId])) {
                        $grouped[$accId] = 0.00;
                    }
                    $grouped[$accId] += (float) $item->amount;
                }

                foreach ($grouped as $accId => $amt) {
                    if ($amt > 0) {
                        $lines[] = [
                            'account_id' => $accId,
                            'party_id' => null, // paid straight away: no amount owed, so no party balance (24 Nov 2026)
                            'debit' => round($amt, 2),
                            'credit' => 0.00,
                            'description' => $expense->title,
                            'reference' => $expense->expense_number,
                        ];
                    }
                }
            } else {
                $expAccId = $expense->category_account_id ?? $defaultExpenseAccount->id;
                $lines[] = [
                    'account_id' => $expAccId,
                    'party_id' => null, // paid straight away: no amount owed, so no party balance (24 Nov 2026)
                    'debit' => (float) $expense->subtotal,
                    'credit' => 0.00,
                    'description' => $expense->title,
                    'reference' => $expense->expense_number,
                ];
            }

            // 24 Nov 2026 (Phase 3): GST can only be claimed when paid to a GST-registered supplier (party with a GSTIN);
            // otherwise it is part of the cost
            $claimInputGst = $expense->party_id && trim((string) optional($expense->party)->gstin) !== '';
            if ($expense->tax_amount > 0 && !$claimInputGst && $lines) {
                $lines[0]['debit'] = round((float) $lines[0]['debit'] + (float) $expense->tax_amount, 2);
            }

            // 2. DEBIT: GST Input Credit if tax is applicable
            if ($expense->tax_amount > 0 && $claimInputGst) {
                $gstInputAccount = ChartOfAccount::where('account_code', '1150')->first()
                    ?? ChartOfAccount::where('name', 'like', '%Input%')->firstOrFail();

                $lines[] = [
                    'account_id' => $gstInputAccount->id,
                    'party_id' => null, // paid straight away: no amount owed, so no party balance (24 Nov 2026)
                    'debit' => (float) $expense->tax_amount,
                    'credit' => 0.00,
                    'description' => "GST Input Credit on Expense {$expense->expense_number}",
                    'reference' => $expense->expense_number,
                ];
            }

            // 3. CREDIT: Bank Account or Cash (Assets: Credit decreases bank balance)
            $lines[] = [
                'account_id' => $bankAccount->ledger_account_id,
                'party_id' => null, // paid straight away: no amount owed, so no party balance (24 Nov 2026)
                'debit' => 0.00,
                'credit' => (float) $expense->total_amount,
                'description' => "Expense payment for {$expense->title} via {$bankAccount->account_name}",
                'reference' => $expense->payment_reference ?? $expense->expense_number,
            ];

            // Post journal
            $transaction = $this->engine->postJournal([
                'organization_id' => $expense->organization_id,
                'transaction_date' => $expense->expense_date->toDateString(),
                'transaction_type' => 'expense',
                'reference_type' => 'Expense',
                'reference_id' => $expense->id,
                'description' => "Expense: {$expense->title} (₹" . number_format($expense->total_amount, 2) . ")",
                'entry_type' => 'auto',
                'created_by' => $adminId,
            ], $lines);

            $expense->update([
                'status' => 'paid',
                'posted_by' => $adminId,
                'posted_at' => now(),
                'transaction_id' => $transaction->id,
            ]);

            return $expense;
        });
    }
}
