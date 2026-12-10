<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\AccountingTransaction;
use App\Models\Accounting\BankAccount;
use App\Models\Accounting\Expense;
use App\Models\Accounting\FundingRecord;
use App\Models\Accounting\SalesInvoice;
use App\Models\Accounting\VendorBill;
use App\Services\Accounting\AccountingEngineService;
use App\Services\Accounting\FinancialReportService;
use App\Support\Accounting\AccountingSettings;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class AccountingDashboardController extends Controller
{
    protected FinancialReportService $reportService;

    public function __construct(FinancialReportService $reportService)
    {
        $this->reportService = $reportService;
    }

    public function index(Request $request)
    {
        AccountingSettings::markOverdue();
        rescue(fn () => app(\App\Services\Accounting\ModuleLinkService::class)->runIfDue(), null, true); // 28 Nov 2026 (Phase 4)
        $today = now()->toDateString();
        $startOfMonth = now()->startOfMonth()->toDateString();
        $endOfMonth = now()->endOfMonth()->toDateString();
        $startOfYear = AccountingSettings::fyStart(); // 28 Nov 2026: financial year from 1 April

        // 1. Receivables
        $totalReceivables = SalesInvoice::where('status', 'posted')->sum('balance_due');
        $overdueReceivables = SalesInvoice::where('status', 'posted')
            ->where('balance_due', '>', 0)
            ->where('due_date', '<', $today)
            ->sum('balance_due');
        $invoicedThisMonth = SalesInvoice::where('status', 'posted')
            ->whereBetween('invoice_date', [$startOfMonth, $endOfMonth])
            ->sum('total_amount');
        $receivedThisMonth = SalesInvoice::where('status', 'posted')
            ->whereBetween('invoice_date', [$startOfMonth, $endOfMonth])
            ->sum('paid_amount');
        // 29 Nov 2026: customer invoices are made in the Billing module, so its unpaid invoices count as receivables too
        $billingOpen = \App\Support\Accounting\BillingReceivables::open($today);
        $totalReceivables += $billingOpen->sum('balance');
        $overdueReceivables += $billingOpen->where('due_date', '<', $today)->sum('balance');
        if (\Illuminate\Support\Facades\Schema::hasTable('billing_invoices')) {
            $invoicedThisMonth += (float) DB::table('billing_invoices')->whereNull('deleted_at')->whereNotIn('status', ['draft', 'cancelled'])
                ->whereBetween('issue_date', [$startOfMonth, $endOfMonth])->sum('total_amount');
            $receivedThisMonth += (float) DB::table('billing_payments')->whereBetween('payment_date', [$startOfMonth, $endOfMonth])->sum('amount');
        }

        // 2. Payables
        $totalPayables = VendorBill::where('status', 'posted')->sum('balance_due');
        $overduePayables = VendorBill::where('status', 'posted')
            ->where('balance_due', '>', 0)
            ->where('due_date', '<', $today)
            ->sum('balance_due');
        $billedThisMonth = VendorBill::where('status', 'posted')
            ->whereBetween('bill_date', [$startOfMonth, $endOfMonth])
            ->sum('net_payable');
        $paidThisMonth = VendorBill::where('status', 'posted')
            ->whereBetween('bill_date', [$startOfMonth, $endOfMonth])
            ->sum('paid_amount');

        // 3. Bank & Cash Balances
        $bankAccounts = BankAccount::where('is_active', true)->get();
        $totalBankCashBalance = $bankAccounts->sum('current_balance');

        // 4. Funding & Equity
        $totalFounderCapital = FundingRecord::where('status', 'posted')
            ->whereIn('funding_type', ['founder_capital', 'founder_current'])
            ->sum('amount');
        $totalInvestorFunding = FundingRecord::where('status', 'posted')
            ->whereNotIn('funding_type', ['founder_capital', 'founder_current'])
            ->sum('amount');

        // 5. P&L Quick Snapshot
        $monthlyPnl = $this->reportService->getProfitAndLoss($startOfMonth, $endOfMonth);
        $ytdPnl = $this->reportService->getProfitAndLoss($startOfYear, $today);

        // 6. Pending Actions
        $pendingExpenses = Expense::where('status', 'submitted')
            ->with(['categoryAccount', 'party', 'submitter'])
            ->orderBy('created_at', 'desc')
            ->take(5)
            ->get();

        $recentTransactions = AccountingTransaction::with('creator')
            ->orderBy('created_at', 'desc')
            ->take(8)
            ->get();

        $overdueInvoices = SalesInvoice::with('party')
            ->where('status', 'posted')
            ->where('balance_due', '>', 0)
            ->where('due_date', '<', $today)
            ->orderBy('due_date', 'asc')
            ->take(5)
            ->get()
            ->map(fn ($i) => ['number' => $i->invoice_number, 'name' => $i->party->name ?? 'Customer', 'due_date' => $i->due_date->toDateString(), 'balance' => (float) $i->balance_due, 'url' => route('admin.accounting.invoices.show', $i->id), 'source' => null])
            // 29 Nov 2026: plus overdue Billing invoices
            ->concat($billingOpen->where('due_date', '<', $today)->map(fn ($b) => ['number' => $b['number'], 'name' => $b['name'], 'due_date' => $b['due_date'], 'balance' => $b['balance'], 'url' => $b['url'], 'source' => 'Billing']))
            ->sortBy('due_date')->take(5)->values();

        $overdueBills = VendorBill::with('party')
            ->where('status', 'posted')
            ->where('balance_due', '>', 0)
            ->where('due_date', '<', $today)
            ->orderBy('due_date', 'asc')
            ->take(5)
            ->get();

        return view('admin.accounting.dashboard.index', compact(
            'totalReceivables',
            'overdueReceivables',
            'invoicedThisMonth',
            'receivedThisMonth',
            'totalPayables',
            'overduePayables',
            'billedThisMonth',
            'paidThisMonth',
            'bankAccounts',
            'totalBankCashBalance',
            'totalFounderCapital',
            'totalInvestorFunding',
            'monthlyPnl',
            'ytdPnl',
            'pendingExpenses',
            'recentTransactions',
            'overdueInvoices',
            'overdueBills'
        ) + [
            // 24 Nov 2026 (Phase 3): admins see a warning when stored balances differ from the journal lines, and
            // the journals waiting for approval
            'balanceDrift' => \App\Services\WorkManagement\WorkHierarchyService::isSuperAdmin() ? app(AccountingEngineService::class)->recalculateBalances(true) : 0,
            'pendingJournals' => \App\Models\Accounting\JournalEntry::where('status', 'draft')->count(),
            'lockDate' => AccountingSettings::lockDate(),
            'linksLastRun' => AccountingSettings::all()['links_last_run'] ?? null,
        ]);
    }

    /** Accounting settings: company GST state and the period lock (admins only, via AccountingAccess). */
    public function settings()
    {
        return view('admin.accounting.settings', [
            'states' => AccountingSettings::GST_STATES,
            'stateCode' => AccountingSettings::companyStateCode(),
            'stateSaved' => AccountingSettings::all()['company_state_code'] ?? null,
            'lockDate' => AccountingSettings::lockDate(),
            // 28 Nov 2026 (Phase 4)
            'booksStart' => AccountingSettings::booksStartDate(),
            'links' => AccountingSettings::all()['links'] ?? [],
            'lastRun' => AccountingSettings::all()['links_last_run'] ?? null,
            'modules' => \App\Services\Accounting\ModuleLinkService::MODULES,
            'banks' => BankAccount::where('is_active', true)->orderBy('account_name')->get(),
            'incomeAccounts' => \App\Models\Accounting\ChartOfAccount::where('account_type', 'revenue')->where('is_active', true)->orderBy('account_code')->get(),
            'services' => DB::table('billing_services')->orderBy('name')->get(['id', 'name']),
        ]);
    }

    public function saveSettings(Request $request)
    {
        $validated = $request->validate([
            'company_state_code' => 'required|in:' . implode(',', array_keys(AccountingSettings::GST_STATES)),
            'lock_date' => 'nullable|date|before_or_equal:today',
            // 28 Nov 2026 (Phase 4): books start date + links from other modules
            'books_start_date' => 'nullable|date',
            'links' => 'nullable|array',
            'links.billing_bank_id' => 'nullable|integer|exists:bank_accounts,id',
            'links.billing_cash_bank_id' => 'nullable|integer|exists:bank_accounts,id',
            'links.payroll_bank_id' => 'nullable|integer|exists:bank_accounts,id',
            'links.experts_bank_id' => 'nullable|integer|exists:bank_accounts,id',
            'links.billing_revenue_account_id' => 'nullable|integer|exists:chart_of_accounts,id',
            'links.billing_service_accounts' => 'nullable|array',
            'links.billing_service_accounts.*' => 'nullable|integer|exists:chart_of_accounts,id',
        ]);
        $links = [];
        foreach (array_keys(\App\Services\Accounting\ModuleLinkService::MODULES) as $m) {
            $links['enabled_' . $m] = (bool) $request->input('links.enabled_' . $m);
        }
        foreach (['billing_bank_id', 'billing_cash_bank_id', 'payroll_bank_id', 'experts_bank_id', 'billing_revenue_account_id'] as $k) {
            $links[$k] = $request->input('links.' . $k) ? (int) $request->input('links.' . $k) : null;
        }
        $links['billing_service_accounts'] = array_map('intval', array_filter((array) $request->input('links.billing_service_accounts', [])));
        if (($links['enabled_billing'] || $links['enabled_payroll'] || $links['enabled_experts']) && !$request->input('books_start_date')) {
            return back()->withInput()->with('error', 'Set the books start date before switching on a link, so older records are not brought in.');
        }
        $old = AccountingSettings::all();
        AccountingSettings::save([
            'company_state_code' => $validated['company_state_code'],
            'lock_date' => $validated['lock_date'] ?? null,
            'books_start_date' => $validated['books_start_date'] ?? null,
            'links' => $links,
            'updated_by' => Auth::guard('admin')->id(),
            'updated_at' => now()->toDateTimeString(),
        ]);
        \App\Models\Accounting\AccountingAuditLog::create([
            'user_id' => Auth::guard('admin')->id(),
            'entity_type' => 'AccountingSettings',
            'entity_id' => 0,
            'action' => 'Changed Accounting Settings',
            'old_values' => ['company_state_code' => $old['company_state_code'] ?? null, 'lock_date' => $old['lock_date'] ?? null],
            'new_values' => ['company_state_code' => $validated['company_state_code'], 'lock_date' => $validated['lock_date'] ?? null, 'books_start_date' => $validated['books_start_date'] ?? null, 'links' => $links],
            'ip_address' => $request->ip(),
            'created_at' => now(),
        ]);
        return redirect()->route('admin.accounting.settings.edit')->with('success', 'Accounting settings saved.');
    }

    /** 28 Nov 2026 (Phase 4): bring Billing / salary / expert records into the books now. */
    public function syncLinks()
    {
        \Illuminate\Support\Facades\Cache::forget('accounting_links_running');
        $r = app(\App\Services\Accounting\ModuleLinkService::class)->run();
        $msg = "Links checked: {$r['posted']} entr" . ($r['posted'] === 1 ? 'y' : 'ies') . " posted, {$r['reversed']} reversed.";
        return redirect()->route('admin.accounting.settings.edit')->with($r['problems'] ? 'error' : 'success', $msg . ($r['problems'] ? ' ' . count($r['problems']) . ' record(s) need attention (listed below).' : ''));
    }

    /** Recalculate the stored balances from the journal lines (the books are the truth). */
    public function recalculate()
    {
        $n = DB::transaction(fn () => app(AccountingEngineService::class)->recalculateBalances());
        \App\Models\Accounting\AccountingAuditLog::create([
            'user_id' => Auth::guard('admin')->id(),
            'entity_type' => 'Balances',
            'entity_id' => 0,
            'action' => 'Recalculated Balances',
            'old_values' => null,
            'new_values' => ['corrected_rows' => $n],
            'ip_address' => request()->ip(),
            'created_at' => now(),
        ]);
        return redirect()->route('admin.accounting.dashboard')->with('success', $n ? "{$n} stored balance(s) corrected from the books." : 'All stored balances already match the books.');
    }
}
