<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\BankAccount;
use App\Models\Accounting\BankTransaction;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\JournalEntryLine;
use App\Services\Accounting\AccountingEngineService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Exception;

class BankingController extends Controller
{
    protected AccountingEngineService $engine;

    public function __construct(AccountingEngineService $engine)
    {
        $this->engine = $engine;
    }

    public function index(Request $request)
    {
        $bankAccounts = BankAccount::with('ledgerAccount')->get();
        $totalBalance = $bankAccounts->sum('current_balance');

        $recentTransactions = BankTransaction::with('bankAccount')
            ->orderBy('transaction_date', 'desc')
            ->take(15)
            ->get();

        return view('admin.accounting.banking.index', compact('bankAccounts', 'totalBalance', 'recentTransactions'));
    }

    public function create()
    {
        $ledgerAccounts = ChartOfAccount::where('account_type', 'asset')
            ->where(function ($q) {
                $q->where('account_code', 'like', '112%')
                  ->orWhere('account_code', 'like', '111%')
                  ->orWhere('name', 'like', '%Bank%')
                  ->orWhere('name', 'like', '%Cash%');
            })->get();

        return view('admin.accounting.banking.create', compact('ledgerAccounts'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'account_name' => 'required|string|max:255',
            'bank_name' => 'required|string|max:255',
            'account_number_masked' => 'required|string|max:100',
            'ifsc' => 'nullable|string|max:50',
            'branch' => 'nullable|string|max:255',
            'opening_balance' => 'nullable|numeric',
            'ledger_account_id' => 'nullable|exists:chart_of_accounts,id',
        ]);

        $openingBal = round((float) ($validated['opening_balance'] ?? 0), 2);

        // 24 Nov 2026: a chosen ledger must be an active asset account that no other bank uses
        // (the engine updates only one bank per ledger, so two banks on one ledger would drift apart)
        $ledgerAccountId = $validated['ledger_account_id'] ?? null;
        if ($ledgerAccountId) {
            if (!ChartOfAccount::whereKey($ledgerAccountId)->where('account_type', 'asset')->where('is_active', true)->exists()) {
                return back()->withInput()->with('error', 'The ledger account must be an active asset (bank / cash) account.');
            }
            if (BankAccount::where('ledger_account_id', $ledgerAccountId)->exists()) {
                return back()->withInput()->with('error', 'That ledger account already belongs to another bank account. Leave it empty to create a new one.');
            }
        }

        try {
            DB::transaction(function () use ($validated, $openingBal, &$ledgerAccountId) {
                // If no ledger account chosen, create a sub-account under 1120 (first free code 11201..11299)
                if (!$ledgerAccountId) {
                    $parentBank = ChartOfAccount::where('account_code', '1120')->first();
                    $newCode = null;
                    for ($n = 1; $n <= 99 && !$newCode; $n++) {
                        $try = '112' . str_pad((string) $n, 2, '0', STR_PAD_LEFT);
                        if (!ChartOfAccount::where('account_code', $try)->exists()) $newCode = $try;
                    }
                    if (!$newCode) {
                        throw new Exception('No free account code under 1120. Please create the ledger account first.');
                    }
                    $coa = ChartOfAccount::create([
                        'account_code' => $newCode,
                        'name' => $validated['account_name'],
                        'account_type' => 'asset',
                        'parent_id' => $parentBank ? $parentBank->id : null,
                        'current_balance' => 0,
                        'is_system_account' => false,
                        'is_active' => true,
                    ]);
                    $ledgerAccountId = $coa->id;
                }

                // balances start at 0; the opening amount is posted through the ledger below
                BankAccount::create([
                    'account_name' => $validated['account_name'],
                    'bank_name' => $validated['bank_name'],
                    'account_number_masked' => $validated['account_number_masked'],
                    'ifsc' => $validated['ifsc'] ?? null,
                    'branch' => $validated['branch'] ?? null,
                    'opening_balance' => $openingBal,
                    'current_balance' => 0,
                    'ledger_account_id' => $ledgerAccountId,
                    'is_active' => true,
                ]);

                // Dr bank ledger / Cr Opening Balance Equity, so the trial balance still balances
                $this->engine->postOpeningBalance((int) $ledgerAccountId, null, $openingBal, "Opening balance of {$validated['account_name']}");
            });
        } catch (Exception $e) {
            return back()->withInput()->with('error', 'Bank account not saved: ' . $e->getMessage());
        }

        return redirect()->route('admin.accounting.banking.index')
            ->with('success', 'Bank account added successfully.');
    }

    public function show($id)
    {
        $bankAccount = BankAccount::with('ledgerAccount')->findOrFail($id);

        $ledgerLines = JournalEntryLine::with(['journalEntry', 'party'])
            ->where('account_id', $bankAccount->ledger_account_id)
            ->whereHas('journalEntry', function ($q) {
                $q->whereIn('status', ['posted', 'reversed']); // a reversed entry and its reversal both stay, so they net to zero
            })
            ->join('journal_entries', 'journal_entries.id', '=', 'journal_entry_lines.journal_entry_id')
            ->orderBy('journal_entries.journal_date', 'desc')
            ->select('journal_entry_lines.*')
            ->paginate(25);

        return view('admin.accounting.banking.show', compact('bankAccount', 'ledgerLines'));
    }

    /** 24 Nov 2026 (Phase 3): correct a bank account's details or switch it off; balances never change here. */
    public function edit($id)
    {
        $bankAccount = BankAccount::with('ledgerAccount')->findOrFail($id);
        return view('admin.accounting.banking.edit', compact('bankAccount'));
    }

    public function update(Request $request, $id)
    {
        $bankAccount = BankAccount::findOrFail($id);
        $validated = $request->validate([
            'account_name' => 'required|string|max:255',
            'bank_name' => 'required|string|max:255',
            'account_number_masked' => 'required|string|max:100',
            'ifsc' => 'nullable|string|max:50',
            'branch' => 'nullable|string|max:255',
        ]);
        $validated['is_active'] = $request->boolean('is_active');
        $bankAccount->update($validated);
        return redirect()->route('admin.accounting.banking.show', $bankAccount->id)->with('success', 'Bank account updated.');
    }

    /** A bank account can be deleted only if it never had an entry; otherwise switch it off. */
    public function destroy($id)
    {
        $bankAccount = BankAccount::findOrFail($id);
        if (JournalEntryLine::where('account_id', $bankAccount->ledger_account_id)->exists()) {
            return redirect()->back()->with('error', 'This account has entries, so it cannot be deleted. Switch it off (Edit > Active) instead.');
        }
        $bankAccount->delete();
        return redirect()->route('admin.accounting.banking.index')->with('success', 'Bank account deleted.');
    }

    public function transfer(Request $request)
    {
        $validated = $request->validate([
            'from_account_id' => 'required|exists:bank_accounts,id|different:to_account_id',
            'to_account_id' => 'required|exists:bank_accounts,id',
            'transfer_date' => 'required|date',
            'amount' => 'required|numeric|min:0.01',
            'reference_number' => 'nullable|string|max:100',
            'notes' => 'nullable|string',
        ]);

        $fromBank = BankAccount::findOrFail($validated['from_account_id']);
        $toBank = BankAccount::findOrFail($validated['to_account_id']);
        $amount = (float) $validated['amount'];
        $adminId = Auth::guard('admin')->id() ?? 1;

        if (!$fromBank->is_active || !$toBank->is_active) {
            return redirect()->back()->with('error', 'Both bank accounts must be active.');
        }
        if ((int) $fromBank->ledger_account_id === (int) $toBank->ledger_account_id) {
            return redirect()->back()->with('error', 'These two bank accounts share one ledger account, so a transfer between them would change nothing.');
        }

        try {
            $lines = [
                // 1. DEBIT: Receiving Bank (Assets: Debit increases)
                [
                    'account_id' => $toBank->ledger_account_id,
                    'party_id' => null,
                    'debit' => $amount,
                    'credit' => 0.00,
                    'description' => "Fund transfer received from {$fromBank->account_name}",
                    'reference' => $validated['reference_number'] ?? null,
                ],
                // 2. CREDIT: Source Bank (Assets: Credit decreases)
                [
                    'account_id' => $fromBank->ledger_account_id,
                    'party_id' => null,
                    'debit' => 0.00,
                    'credit' => $amount,
                    'description' => "Fund transfer dispatched to {$toBank->account_name}",
                    'reference' => $validated['reference_number'] ?? null,
                ],
            ];

            $this->engine->postJournal([
                'transaction_date' => $validated['transfer_date'],
                'transaction_type' => 'bank_transfer',
                'description' => $validated['notes'] ?? "Bank Transfer from {$fromBank->account_name} to {$toBank->account_name}",
                'entry_type' => 'auto',
                'created_by' => $adminId,
            ], $lines);

            return redirect()->route('admin.accounting.banking.index')
                ->with('success', "Transfer of ₹" . number_format($amount, 2) . " completed successfully.");
        } catch (Exception $e) {
            return redirect()->back()->with('error', "Transfer failed: " . $e->getMessage());
        }
    }
}
