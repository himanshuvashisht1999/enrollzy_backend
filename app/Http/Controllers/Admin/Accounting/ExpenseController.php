<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\BankAccount;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\Expense;
use App\Models\Accounting\Party;
use App\Models\Accounting\TaxRate;
use App\Services\Accounting\AccountingEngineService;
use App\Services\Accounting\ExpensePostingService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Exception;

class ExpenseController extends Controller
{
    protected ExpensePostingService $expensePostingService;
    protected AccountingEngineService $engine;

    public function __construct(ExpensePostingService $expensePostingService, AccountingEngineService $engine)
    {
        $this->expensePostingService = $expensePostingService;
        $this->engine = $engine;
    }

    public function index(Request $request)
    {
        $query = Expense::with(['categoryAccount', 'paidThroughAccount', 'party', 'submitter', 'approver']);

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('category_account_id')) {
            $query->where('category_account_id', $request->category_account_id);
        }

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('expense_number', 'like', "%{$s}%")
                  ->orWhere('title', 'like', "%{$s}%");
            });
        }

        $expenses = $query->orderBy('expense_date', 'desc')->paginate(20);
        $categories = ChartOfAccount::where('account_type', 'expense')->orderBy('account_code', 'asc')->get();

        return view('admin.accounting.expenses.index', compact('expenses', 'categories'));
    }

    public function create()
    {
        $categories = ChartOfAccount::where('account_type', 'expense')->orderBy('account_code', 'asc')->get();
        $bankAccounts = BankAccount::where('is_active', true)->get();
        $parties = Party::orderBy('name', 'asc')->get();
        $taxRates = TaxRate::where('tax_type', 'gst')->where('is_active', true)->get();
        $nextExpenseNumber = $this->engine->generateNumber('EXP', 'expenses', 'expense_number');

        return view('admin.accounting.expenses.create', compact('categories', 'bankAccounts', 'parties', 'taxRates', 'nextExpenseNumber'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'expense_date' => 'required|date',
            'category_account_id' => 'required|exists:chart_of_accounts,id',
            'paid_through_account_id' => 'required|exists:bank_accounts,id',
            'party_id' => 'nullable|exists:parties,id',
            'subtotal' => 'required|numeric|min:0.01',
            'tax_amount' => 'nullable|numeric|min:0',
            'payment_method' => 'required|string|max:50',
            'payment_reference' => 'nullable|string|max:100',
            'receipt' => 'nullable|file|mimes:pdf,jpg,jpeg,png|max:5120',
            'notes' => 'nullable|string',
            'action' => 'required|in:save_draft,submit,pay_now',
        ]);

        // 24 Nov 2026: the category must be an expense account and the money must come from an active bank / cash account
        if (optional(ChartOfAccount::find($validated['category_account_id']))->account_type !== 'expense') {
            return back()->withInput()->with('error', 'Please pick an expense account as the category.');
        }
        if (!BankAccount::whereKey($validated['paid_through_account_id'])->where('is_active', true)->exists()) {
            return back()->withInput()->with('error', 'That bank / cash account is inactive. Please pick an active one.');
        }

        $receiptPath = null;
        if ($request->hasFile('receipt')) {
            // private disk (storage/app/private): only staff with expense rights can open it, via the receipt address
            $receiptPath = $request->file('receipt')->store('accounting/receipts', 'local');
        }

        $adminId = Auth::guard('admin')->id() ?? 1;

        $subtotal = (float) $validated['subtotal'];
        $taxAmount = (float) ($validated['tax_amount'] ?? 0);
        $totalAmount = $subtotal + $taxAmount;

        $status = 'draft';
        if (in_array($validated['action'], ['submit', 'pay_now'], true)) {
            $status = 'submitted';
        }

        // 24 Nov 2026 (Phase 3): number + save in one transaction, so the number row lock holds until the save
        $expense = \Illuminate\Support\Facades\DB::transaction(function () use ($validated, $adminId, $receiptPath, $subtotal, $taxAmount, $totalAmount, $status) {
            $expenseNumber = $this->engine->generateNumber('EXP', 'expenses', 'expense_number');
            return Expense::create([
                'expense_number' => $expenseNumber,
                'expense_date' => $validated['expense_date'],
                'title' => $validated['title'],
                'category_account_id' => $validated['category_account_id'],
                'paid_through_account_id' => $validated['paid_through_account_id'],
                'party_id' => $validated['party_id'] ?? null,
                'subtotal' => round($subtotal, 2),
                'tax_amount' => round($taxAmount, 2),
                'total_amount' => round($totalAmount, 2),
                'payment_method' => $validated['payment_method'],
                'payment_reference' => $validated['payment_reference'] ?? null,
                'receipt_attachment' => $receiptPath,
                'status' => $status,
                'submitted_by' => in_array($validated['action'], ['submit', 'pay_now']) ? $adminId : null,
                'submitted_at' => in_array($validated['action'], ['submit', 'pay_now']) ? now() : null,
                'notes' => $validated['notes'] ?? null,
            ]);
        });

        if ($validated['action'] === 'pay_now') {
            // "Pay now" approves and pays in one step, so only an admin may use it; everyone else submits for approval
            if (!\App\Services\WorkManagement\WorkHierarchyService::isSuperAdmin()) {
                $expense->update(['status' => 'submitted', 'submitted_by' => $adminId, 'submitted_at' => now()]);
                return redirect()->route('admin.accounting.expenses.show', $expense->id)
                    ->with('error', 'Saved and sent for approval: someone else has to approve it before it is paid.');
            }
            try {
                $this->expensePostingService->approveExpense($expense);
                $this->expensePostingService->postExpense($expense);
            } catch (Exception $e) {
                return redirect()->route('admin.accounting.expenses.show', $expense->id)
                    ->with('error', 'Expense created but failed to post: ' . $e->getMessage());
            }
        }

        return redirect()->route('admin.accounting.expenses.show', $expense->id)
            ->with('success', 'Expense record created successfully.');
    }

    public function show($id)
    {
        $expense = Expense::with(['categoryAccount', 'paidThroughAccount', 'party', 'submitter', 'approver', 'poster', 'transaction.journalEntries.lines.account'])
            ->findOrFail($id);

        return view('admin.accounting.expenses.show', compact('expense'));
    }

    public function submit($id)
    {
        $expense = Expense::findOrFail($id);
        try {
            $this->expensePostingService->submitExpense($expense);
        } catch (Exception $e) {
            return redirect()->back()->with('error', $e->getMessage());
        }

        return redirect()->back()->with('success', 'Expense submitted for approval.');
    }

    public function approve($id)
    {
        $expense = Expense::findOrFail($id);
        // nobody approves their own claim (admins excepted)
        $me = Auth::guard('admin')->id() ?? auth()->id();
        if ((int) $expense->submitted_by === (int) $me && !\App\Services\WorkManagement\WorkHierarchyService::isSuperAdmin()) {
            return redirect()->back()->with('error', 'You cannot approve your own expense. Someone else has to approve it.');
        }
        try {
            $this->expensePostingService->approveExpense($expense);
        } catch (Exception $e) {
            return redirect()->back()->with('error', $e->getMessage());
        }

        return redirect()->back()->with('success', 'Expense approved.');
    }

    public function reject(Request $request, $id)
    {
        $expense = Expense::findOrFail($id);
        $reason = mb_substr((string) $request->input('rejection_reason', 'Rejected by manager.'), 0, 1000);
        try {
            $this->expensePostingService->rejectExpense($expense, $reason);
        } catch (Exception $e) {
            return redirect()->back()->with('error', $e->getMessage());
        }

        return redirect()->back()->with('success', 'Expense marked as rejected.');
    }

    /** The receipt file, for staff with expense rights only (it used to sit in public storage). */
    public function receipt($id)
    {
        $expense = Expense::findOrFail($id);
        $path = (string) $expense->receipt_attachment;
        if ($path === '' || str_contains($path, '..')) abort(404);
        foreach (['local', 'public'] as $disk) {
            if (\Illuminate\Support\Facades\Storage::disk($disk)->exists($path)) {
                return \Illuminate\Support\Facades\Storage::disk($disk)->response($path, basename($path), ['X-Content-Type-Options' => 'nosniff']);
            }
        }
        abort(404);
    }

    /**
     * 24 Nov 2026 (Phase 3): delete an unpaid claim, or cancel a paid one (its payment entry is reversed and the claim
     * goes back to "rejected" with the reason, so it can be corrected and sent again).
     */
    public function destroy($id)
    {
        $expense = Expense::findOrFail($id);
        if (!in_array($expense->status, ['draft', 'submitted', 'rejected'], true)) {
            return redirect()->back()->with('error', 'Only unpaid expenses that are not yet approved can be deleted. Use Cancel payment for a paid one.');
        }
        $expense->delete();
        return redirect()->route('admin.accounting.expenses.index')->with('success', "Expense {$expense->expense_number} deleted.");
    }

    public function cancel(Request $request, $id)
    {
        $reason = mb_substr(trim((string) $request->input('reason')), 0, 500) ?: 'Cancelled';
        try {
            DB::transaction(function () use ($id, $reason) {
                $expense = Expense::whereKey($id)->lockForUpdate()->firstOrFail();
                if ($expense->status !== 'paid' || !$expense->transaction) {
                    throw new Exception('Only paid expenses can be cancelled.');
                }
                $rev = $this->engine->reverseTransaction($expense->transaction, "Expense {$expense->expense_number} payment cancelled: {$reason}", true);
                $expense->update([
                    'status' => 'rejected',
                    'transaction_id' => null,
                    'rejection_reason' => "Payment cancelled ({$rev->transaction_number}): {$reason}",
                ]);
            });
        } catch (Exception $e) {
            return redirect()->back()->with('error', 'Cancel failed: ' . $e->getMessage());
        }
        return redirect()->back()->with('success', 'Payment cancelled and reversed. The claim is back to "rejected", so it can be corrected and sent again.');
    }

    public function edit($id)
    {
        return redirect()->route('admin.accounting.expenses.show', $id)
            ->with('error', 'Expenses cannot be edited. Delete an unpaid claim and enter it again, or cancel the payment of a paid one.');
    }

    public function update(Request $request, $id)
    {
        return $this->edit($id);
    }

    public function pay($id)
    {
        $expense = Expense::findOrFail($id);

        try {
            $this->expensePostingService->postExpense($expense);
            return redirect()->back()->with('success', "Expense {$expense->expense_number} has been paid and posted to the General Ledger.");
        } catch (Exception $e) {
            return redirect()->back()->with('error', 'Payment posting failed: ' . $e->getMessage());
        }
    }
}
