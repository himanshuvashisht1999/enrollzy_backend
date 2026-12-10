<?php

namespace App\Services\Accounting;

use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\JournalEntryLine;
use App\Models\Accounting\Party;
use App\Models\Accounting\SalesInvoice;
use App\Models\Accounting\VendorBill;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class FinancialReportService
{
    /**
     * Generate Trial Balance as of date range.
     */
    public function getTrialBalance(?string $fromDate = null, ?string $toDate = null): array
    {
        $toDate = $toDate ?: now()->toDateString();
        $fromDate = $fromDate ?: now()->startOfYear()->toDateString();

        $accounts = ChartOfAccount::orderBy('account_code', 'asc')->get();

        $rows = [];
        $totalDebit = 0.00;
        $totalCredit = 0.00;

        foreach ($accounts as $acc) {
            // Aggregate journal lines up to toDate
            $query = JournalEntryLine::where('account_id', $acc->id)
                ->whereHas('journalEntry', function ($q) use ($toDate, $fromDate) {
                    $q->whereIn('status', ['posted', 'reversed'])
                      ->where('journal_date', '<=', $toDate);
                });

            $lines = $query->get();
            $sumDebit = (float) $lines->sum('debit');
            $sumCredit = (float) $lines->sum('credit');

            if ($sumDebit == 0 && $sumCredit == 0) {
                continue;
            }

            $netBalance = 0.00;
            $debitBalance = 0.00;
            $creditBalance = 0.00;

            if (in_array($acc->account_type, ['asset', 'expense'])) {
                $net = $sumDebit - $sumCredit;
                if ($net >= 0) {
                    $debitBalance = $net;
                } else {
                    $creditBalance = abs($net);
                }
            } else {
                $net = $sumCredit - $sumDebit;
                if ($net >= 0) {
                    $creditBalance = $net;
                } else {
                    $debitBalance = abs($net);
                }
            }

            $totalDebit += $debitBalance;
            $totalCredit += $creditBalance;

            $rows[] = [
                'account' => $acc,
                'sum_debit' => $sumDebit,
                'sum_credit' => $sumCredit,
                'debit_balance' => round($debitBalance, 2),
                'credit_balance' => round($creditBalance, 2),
            ];
        }

        return [
            'from_date' => $fromDate,
            'to_date' => $toDate,
            'rows' => $rows,
            'total_debit' => round($totalDebit, 2),
            'total_credit' => round($totalCredit, 2),
            'is_balanced' => abs($totalDebit - $totalCredit) < 0.01,
            'difference' => abs(round($totalDebit - $totalCredit, 2)),
        ];
    }

    /**
     * Generate Profit & Loss Statement (Income Statement).
     */
    public function getProfitAndLoss(?string $fromDate = null, ?string $toDate = null): array
    {
        $toDate = $toDate ?: now()->toDateString();
        $fromDate = $fromDate ?: now()->startOfYear()->toDateString();

        // 1. Revenue Accounts (4000s)
        $revenueAccounts = ChartOfAccount::where('account_type', 'revenue')
            ->orderBy('account_code', 'asc')
            ->get();

        $revenueRows = [];
        $totalRevenue = 0.00;

        foreach ($revenueAccounts as $acc) {
            $lines = JournalEntryLine::where('account_id', $acc->id)
                ->whereHas('journalEntry', function ($q) use ($fromDate, $toDate) {
                    $q->whereIn('status', ['posted', 'reversed'])
                      ->whereBetween('journal_date', [$fromDate, $toDate]);
                })->get();

            $credit = (float) $lines->sum('credit');
            $debit = (float) $lines->sum('debit');
            $net = $credit - $debit;

            if ($net != 0) {
                $revenueRows[] = [
                    'account' => $acc,
                    'amount' => round($net, 2),
                ];
                $totalRevenue += $net;
            }
        }

        // 2. Expense Accounts (5000s)
        $expenseAccounts = ChartOfAccount::where('account_type', 'expense')
            ->orderBy('account_code', 'asc')
            ->get();

        $expenseRows = [];
        $totalExpenses = 0.00;

        foreach ($expenseAccounts as $acc) {
            $lines = JournalEntryLine::where('account_id', $acc->id)
                ->whereHas('journalEntry', function ($q) use ($fromDate, $toDate) {
                    $q->whereIn('status', ['posted', 'reversed'])
                      ->whereBetween('journal_date', [$fromDate, $toDate]);
                })->get();

            $debit = (float) $lines->sum('debit');
            $credit = (float) $lines->sum('credit');
            $net = $debit - $credit;

            if ($net != 0) {
                $expenseRows[] = [
                    'account' => $acc,
                    'amount' => round($net, 2),
                ];
                $totalExpenses += $net;
            }
        }

        // 3. Tax Accounts (6000s)
        $taxAccounts = ChartOfAccount::where('account_type', 'tax')
            ->orderBy('account_code', 'asc')
            ->get();

        $taxRows = [];
        $totalTaxes = 0.00;

        foreach ($taxAccounts as $acc) {
            $lines = JournalEntryLine::where('account_id', $acc->id)
                ->whereHas('journalEntry', function ($q) use ($fromDate, $toDate) {
                    $q->whereIn('status', ['posted', 'reversed'])
                      ->whereBetween('journal_date', [$fromDate, $toDate]);
                })->get();

            $debit = (float) $lines->sum('debit');
            $credit = (float) $lines->sum('credit');
            $net = $debit - $credit;

            if ($net != 0) {
                $taxRows[] = [
                    'account' => $acc,
                    'amount' => round($net, 2),
                ];
                $totalTaxes += $net;
            }
        }

        $operatingProfit = $totalRevenue - $totalExpenses;
        $netProfit = $operatingProfit - $totalTaxes;

        return [
            'from_date' => $fromDate,
            'to_date' => $toDate,
            'revenue_rows' => $revenueRows,
            'total_revenue' => round($totalRevenue, 2),
            'expense_rows' => $expenseRows,
            'total_expenses' => round($totalExpenses, 2),
            'operating_profit' => round($operatingProfit, 2),
            'tax_rows' => $taxRows,
            'total_taxes' => round($totalTaxes, 2),
            'net_profit' => round($netProfit, 2),
        ];
    }

    /**
     * Generate Balance Sheet as of specific date (Assets = Liabilities + Equity).
     */
    public function getBalanceSheet(?string $asOfDate = null): array
    {
        $asOfDate = $asOfDate ?: now()->toDateString();

        // 1. Assets (1000s)
        $assetAccounts = ChartOfAccount::where('account_type', 'asset')
            ->orderBy('account_code', 'asc')
            ->get();

        $assetRows = [];
        $totalAssets = 0.00;

        foreach ($assetAccounts as $acc) {
            $lines = JournalEntryLine::where('account_id', $acc->id)
                ->whereHas('journalEntry', function ($q) use ($asOfDate) {
                    $q->whereIn('status', ['posted', 'reversed'])
                      ->where('journal_date', '<=', $asOfDate);
                })->get();

            $debit = (float) $lines->sum('debit');
            $credit = (float) $lines->sum('credit');
            $net = $debit - $credit;

            if ($net != 0) {
                $assetRows[] = [
                    'account' => $acc,
                    'amount' => round($net, 2),
                ];
                $totalAssets += $net;
            }
        }

        // 2. Liabilities (2000s)
        $liabilityAccounts = ChartOfAccount::where('account_type', 'liability')
            ->orderBy('account_code', 'asc')
            ->get();

        $liabilityRows = [];
        $totalLiabilities = 0.00;

        foreach ($liabilityAccounts as $acc) {
            $lines = JournalEntryLine::where('account_id', $acc->id)
                ->whereHas('journalEntry', function ($q) use ($asOfDate) {
                    $q->whereIn('status', ['posted', 'reversed'])
                      ->where('journal_date', '<=', $asOfDate);
                })->get();

            $credit = (float) $lines->sum('credit');
            $debit = (float) $lines->sum('debit');
            $net = $credit - $debit;

            if ($net != 0) {
                $liabilityRows[] = [
                    'account' => $acc,
                    'amount' => round($net, 2),
                ];
                $totalLiabilities += $net;
            }
        }

        // 3. Equity (3000s)
        $equityAccounts = ChartOfAccount::where('account_type', 'equity')
            ->orderBy('account_code', 'asc')
            ->get();

        $equityRows = [];
        $totalDirectEquity = 0.00;

        foreach ($equityAccounts as $acc) {
            $lines = JournalEntryLine::where('account_id', $acc->id)
                ->whereHas('journalEntry', function ($q) use ($asOfDate) {
                    $q->whereIn('status', ['posted', 'reversed'])
                      ->where('journal_date', '<=', $asOfDate);
                })->get();

            $credit = (float) $lines->sum('credit');
            $debit = (float) $lines->sum('debit');
            $net = $credit - $debit;

            if ($net != 0) {
                $equityRows[] = [
                    'account' => $acc,
                    'amount' => round($net, 2),
                ];
                $totalDirectEquity += $net;
            }
        }

        // Calculate Cumulative Net Profit from beginning up to asOfDate
        $pnlAllTime = $this->getProfitAndLoss('1970-01-01', $asOfDate);
        $cumulativeNetProfit = $pnlAllTime['net_profit'];

        $totalEquity = $totalDirectEquity + $cumulativeNetProfit;
        $totalLiabilitiesAndEquity = $totalLiabilities + $totalEquity;

        $isBalanced = abs($totalAssets - $totalLiabilitiesAndEquity) < 0.01;

        return [
            'as_of_date' => $asOfDate,
            'asset_rows' => $assetRows,
            'total_assets' => round($totalAssets, 2),
            'liability_rows' => $liabilityRows,
            'total_liabilities' => round($totalLiabilities, 2),
            'equity_rows' => $equityRows,
            'total_direct_equity' => round($totalDirectEquity, 2),
            'cumulative_net_profit' => round($cumulativeNetProfit, 2),
            // 28 Nov 2026: the same profit split at the start of the financial year (1 April) that contains $asOfDate
            'fy_start' => $fyStart = \App\Support\Accounting\AccountingSettings::fyStart($asOfDate),
            'profit_this_year' => $thisYear = round($this->getProfitAndLoss($fyStart, $asOfDate)['net_profit'], 2),
            'profit_earlier_years' => round($cumulativeNetProfit - $thisYear, 2),
            'total_equity' => round($totalEquity, 2),
            'total_liabilities_and_equity' => round($totalLiabilitiesAndEquity, 2),
            'is_balanced' => $isBalanced,
            'difference' => abs(round($totalAssets - $totalLiabilitiesAndEquity, 2)),
        ];
    }

    /**
     * Get General Ledger for a specific account.
     */
    public function getGeneralLedger(int $accountId, ?string $fromDate = null, ?string $toDate = null): array
    {
        $account = ChartOfAccount::findOrFail($accountId);
        $toDate = $toDate ?: now()->toDateString();
        $fromDate = $fromDate ?: now()->startOfYear()->toDateString();

        // Calculate Opening Balance prior to fromDate
        $priorLines = JournalEntryLine::where('account_id', $accountId)
            ->whereHas('journalEntry', function ($q) use ($fromDate) {
                $q->whereIn('status', ['posted', 'reversed'])
                  ->where('journal_date', '<', $fromDate);
            })->get();

        $priorDebit = (float) $priorLines->sum('debit');
        $priorCredit = (float) $priorLines->sum('credit');

        $isDebitNormal = in_array($account->account_type, ['asset', 'expense']);
        $openingBalance = $isDebitNormal ? ($priorDebit - $priorCredit) : ($priorCredit - $priorDebit);

        // Fetch period lines
        $periodLines = JournalEntryLine::with(['journalEntry', 'party'])
            ->where('account_id', $accountId)
            ->whereHas('journalEntry', function ($q) use ($fromDate, $toDate) {
                $q->whereIn('status', ['posted', 'reversed'])
                  ->whereBetween('journal_date', [$fromDate, $toDate]);
            })
            ->join('journal_entries', 'journal_entries.id', '=', 'journal_entry_lines.journal_entry_id')
            ->orderBy('journal_entries.journal_date', 'asc')
            ->orderBy('journal_entry_lines.id', 'asc')
            ->select('journal_entry_lines.*')
            ->get();

        $running = $openingBalance;
        $formattedLines = [];
        $totalDebit = 0.00;
        $totalCredit = 0.00;

        foreach ($periodLines as $line) {
            $debit = (float) $line->debit;
            $credit = (float) $line->credit;
            $totalDebit += $debit;
            $totalCredit += $credit;

            if ($isDebitNormal) {
                $running += ($debit - $credit);
            } else {
                $running += ($credit - $debit);
            }

            $formattedLines[] = [
                'line' => $line,
                'journal_entry' => $line->journalEntry,
                'debit' => $debit,
                'credit' => $credit,
                'running_balance' => round($running, 2),
            ];
        }

        return [
            'account' => $account,
            'from_date' => $fromDate,
            'to_date' => $toDate,
            'opening_balance' => round($openingBalance, 2),
            'lines' => $formattedLines,
            'total_debit' => round($totalDebit, 2),
            'total_credit' => round($totalCredit, 2),
            'closing_balance' => round($running, 2),
        ];
    }

    /**
     * Customer Receivables Ageing Report.
     */
    public function getCustomerAgeing(?string $asOfDate = null): array
    {
        $asOfDate = $asOfDate ?: now()->toDateString();
        $refDate = Carbon::parse($asOfDate);

        $invoices = SalesInvoice::with('party')
            ->where('status', 'posted')
            ->where('balance_due', '>', 0)
            ->where('invoice_date', '<=', $asOfDate)
            ->get();

        $parties = [];
        $grandTotal = ['current' => 0, 'age_1_30' => 0, 'age_31_60' => 0, 'age_61_90' => 0, 'age_90_plus' => 0, 'total' => 0];

        foreach ($invoices as $inv) {
            $partyId = $inv->party_id;
            $partyName = $inv->party->name ?? 'Unknown Customer';

            if (!isset($parties[$partyId])) {
                $parties[$partyId] = [
                    'party_id' => $partyId,
                    'party_name' => $partyName,
                    'current' => 0.00,
                    'age_1_30' => 0.00,
                    'age_31_60' => 0.00,
                    'age_61_90' => 0.00,
                    'age_90_plus' => 0.00,
                    'total' => 0.00,
                ];
            }

            $days = $refDate->diffInDays(Carbon::parse($inv->due_date), false);
            $overdueDays = -$days; // If positive, overdue
            $balance = (float) $inv->balance_due;

            if ($overdueDays <= 0) {
                $parties[$partyId]['current'] += $balance;
                $grandTotal['current'] += $balance;
            } elseif ($overdueDays <= 30) {
                $parties[$partyId]['age_1_30'] += $balance;
                $grandTotal['age_1_30'] += $balance;
            } elseif ($overdueDays <= 60) {
                $parties[$partyId]['age_31_60'] += $balance;
                $grandTotal['age_31_60'] += $balance;
            } elseif ($overdueDays <= 90) {
                $parties[$partyId]['age_61_90'] += $balance;
                $grandTotal['age_61_90'] += $balance;
            } else {
                $parties[$partyId]['age_90_plus'] += $balance;
                $grandTotal['age_90_plus'] += $balance;
            }

            $parties[$partyId]['total'] += $balance;
            $grandTotal['total'] += $balance;
        }

        // 29 Nov 2026: customer invoices made in the Billing module (where the real invoices are made)
        foreach (\App\Support\Accounting\BillingReceivables::open($asOfDate) as $b) {
            $k = 'billing-' . $b['key'];
            $parties[$k] = $parties[$k] ?? ['party_id' => null, 'party_name' => $b['name'], 'source' => 'Billing', 'invoices' => [],
                'current' => 0.00, 'age_1_30' => 0.00, 'age_31_60' => 0.00, 'age_61_90' => 0.00, 'age_90_plus' => 0.00, 'total' => 0.00];
            $overdueDays = -$refDate->diffInDays(Carbon::parse($b['due_date']), false);
            $bucket = $overdueDays <= 0 ? 'current' : ($overdueDays <= 30 ? 'age_1_30' : ($overdueDays <= 60 ? 'age_31_60' : ($overdueDays <= 90 ? 'age_61_90' : 'age_90_plus')));
            $parties[$k][$bucket] += $b['balance'];
            $grandTotal[$bucket] += $b['balance'];
            $parties[$k]['total'] += $b['balance'];
            $grandTotal['total'] += $b['balance'];
            $parties[$k]['invoices'][] = ['number' => $b['number'], 'url' => $b['url'], 'balance' => $b['balance'], 'due_date' => $b['due_date']];
        }
        uasort($parties, fn ($a, $b) => $b['total'] <=> $a['total']);

        return [
            'as_of_date' => $asOfDate,
            'parties' => array_values($parties),
            'totals' => $grandTotal,
        ];
    }

    /**
     * Vendor Payables Ageing Report.
     */
    public function getVendorAgeing(?string $asOfDate = null): array
    {
        $asOfDate = $asOfDate ?: now()->toDateString();
        $refDate = Carbon::parse($asOfDate);

        $bills = VendorBill::with('party')
            ->where('status', 'posted')
            ->where('balance_due', '>', 0)
            ->where('bill_date', '<=', $asOfDate)
            ->get();

        $parties = [];
        $grandTotal = ['current' => 0, 'age_1_30' => 0, 'age_31_60' => 0, 'age_61_90' => 0, 'age_90_plus' => 0, 'total' => 0];

        foreach ($bills as $bill) {
            $partyId = $bill->party_id;
            $partyName = $bill->party->name ?? 'Unknown Vendor';

            if (!isset($parties[$partyId])) {
                $parties[$partyId] = [
                    'party_id' => $partyId,
                    'party_name' => $partyName,
                    'current' => 0.00,
                    'age_1_30' => 0.00,
                    'age_31_60' => 0.00,
                    'age_61_90' => 0.00,
                    'age_90_plus' => 0.00,
                    'total' => 0.00,
                ];
            }

            $days = $refDate->diffInDays(Carbon::parse($bill->due_date), false);
            $overdueDays = -$days;
            $balance = (float) $bill->balance_due;

            if ($overdueDays <= 0) {
                $parties[$partyId]['current'] += $balance;
                $grandTotal['current'] += $balance;
            } elseif ($overdueDays <= 30) {
                $parties[$partyId]['age_1_30'] += $balance;
                $grandTotal['age_1_30'] += $balance;
            } elseif ($overdueDays <= 60) {
                $parties[$partyId]['age_31_60'] += $balance;
                $grandTotal['age_31_60'] += $balance;
            } elseif ($overdueDays <= 90) {
                $parties[$partyId]['age_61_90'] += $balance;
                $grandTotal['age_61_90'] += $balance;
            } else {
                $parties[$partyId]['age_90_plus'] += $balance;
                $grandTotal['age_90_plus'] += $balance;
            }

            $parties[$partyId]['total'] += $balance;
            $grandTotal['total'] += $balance;
        }

        return [
            'as_of_date' => $asOfDate,
            'parties' => array_values($parties),
            'totals' => $grandTotal,
        ];
    }

    /**
     * GST Tax Summary Register.
     */
    public function getGstReport(?string $fromDate = null, ?string $toDate = null): array
    {
        $toDate = $toDate ?: now()->toDateString();
        $fromDate = $fromDate ?: now()->startOfYear()->toDateString();

        $invoices = SalesInvoice::with('party')
            ->where('status', 'posted')
            ->whereBetween('invoice_date', [$fromDate, $toDate])
            ->get();

        $outputGst = [
            'taxable_amount' => (float) $invoices->sum('subtotal'),
            'cgst' => (float) $invoices->sum('cgst_amount'),
            'sgst' => (float) $invoices->sum('sgst_amount'),
            'igst' => (float) $invoices->sum('igst_amount'),
            'total' => (float) $invoices->sum('total_tax'),
        ];

        // 24 Nov 2026 (Phase 3): input GST only from registered suppliers (with a GSTIN), as in the bill posting
        $bills = VendorBill::with('party')
            ->where('status', 'posted')
            ->whereBetween('bill_date', [$fromDate, $toDate])
            ->whereHas('party', fn ($q) => $q->whereNotNull('gstin')->where('gstin', '!=', ''))
            ->get();

        $inputGst = [
            'taxable_amount' => (float) $bills->sum('subtotal'),
            'cgst' => (float) $bills->sum('cgst_amount'),
            'sgst' => (float) $bills->sum('sgst_amount'),
            'igst' => (float) $bills->sum('igst_amount'),
            'total' => (float) $bills->sum('total_tax'),
        ];

        $netGstLiability = [
            'cgst' => $outputGst['cgst'] - $inputGst['cgst'],
            'sgst' => $outputGst['sgst'] - $inputGst['sgst'],
            'igst' => $outputGst['igst'] - $inputGst['igst'],
            'total' => $outputGst['total'] - $inputGst['total'],
        ];

        return [
            'from_date' => $fromDate,
            'to_date' => $toDate,
            'output_gst' => $outputGst,
            'input_gst' => $inputGst,
            'net_gst_liability' => $netGstLiability,
            'invoices' => $invoices,
            'bills' => $bills,
        ];
    }

    /**
     * TDS Report.
     */
    public function getTdsReport(?string $fromDate = null, ?string $toDate = null): array
    {
        $toDate = $toDate ?: now()->toDateString();
        $fromDate = $fromDate ?: now()->startOfYear()->toDateString();

        // 1. TDS Withheld on Vendor Bills (Payables)
        $billsWithTds = VendorBill::with(['party', 'tdsRate'])
            ->where('status', 'posted')
            ->where('tds_amount', '>', 0)
            ->whereBetween('bill_date', [$fromDate, $toDate])
            ->get();

        $tdsPayableTotal = (float) $billsWithTds->sum('tds_amount');

        // 2. TDS Deducted by Customers (Receivables)
        $invoicesWithTds = SalesInvoice::with('party')
            ->where('status', 'posted')
            ->where('tds_deducted', '>', 0)
            ->whereBetween('invoice_date', [$fromDate, $toDate])
            ->get();

        $tdsReceivableTotal = (float) $invoicesWithTds->sum('tds_deducted');

        return [
            'from_date' => $fromDate,
            'to_date' => $toDate,
            'bills_with_tds' => $billsWithTds,
            'tds_payable_total' => round($tdsPayableTotal, 2),
            'invoices_with_tds' => $invoicesWithTds,
            'tds_receivable_total' => round($tdsReceivableTotal, 2),
        ];
    }

    // ---------------------------------------------------------------- 28 Nov 2026 (Phase 4)

    /** Day book: every entry in the period with its lines, oldest first. */
    public function getDayBook(string $fromDate, string $toDate, ?int $limit = null)
    {
        $q = \App\Models\Accounting\JournalEntry::with(['lines.account', 'lines.party', 'transaction'])
            ->whereIn('status', ['posted', 'reversed'])
            ->whereBetween('journal_date', [$fromDate, $toDate])
            ->orderBy('journal_date')->orderBy('id');
        return $limit ? $q->paginate($limit)->withQueryString() : $q->get();
    }

    /**
     * Statement for one party (customer, vendor, founder, investor, employee): every line carrying the party, with the
     * balance before the period and a running balance. Customers: positive = they owe us. Others: positive = we owe them.
     */
    public function getPartyStatement(int $partyId, string $fromDate, string $toDate): array
    {
        $party = Party::findOrFail($partyId);
        $theyOwe = $party->is_customer || !($party->is_vendor || $party->is_investor || $party->is_founder);
        $sign = fn ($d, $c) => $theyOwe ? $d - $c : $c - $d;
        $base = fn () => JournalEntryLine::where('party_id', $partyId)
            ->join('journal_entries', 'journal_entries.id', '=', 'journal_entry_lines.journal_entry_id')
            ->whereIn('journal_entries.status', ['posted', 'reversed']);

        $prior = $base()->where('journal_entries.journal_date', '<', $fromDate)
            ->selectRaw('COALESCE(SUM(journal_entry_lines.debit),0) d, COALESCE(SUM(journal_entry_lines.credit),0) c')->first();
        $opening = round($sign((float) $prior->d, (float) $prior->c), 2);

        $lines = $base()->whereBetween('journal_entries.journal_date', [$fromDate, $toDate])
            ->with(['account', 'journalEntry'])
            ->orderBy('journal_entries.journal_date')->orderBy('journal_entry_lines.id')
            ->select('journal_entry_lines.*')->get();

        $running = $opening; $rows = []; $td = 0; $tc = 0;
        foreach ($lines as $l) {
            $d = (float) $l->debit; $c = (float) $l->credit;
            $td += $d; $tc += $c;
            $running += $sign($d, $c);
            $rows[] = ['line' => $l, 'debit' => $d, 'credit' => $c, 'balance' => round($running, 2)];
        }
        return [
            'party' => $party, 'they_owe' => $theyOwe, 'from_date' => $fromDate, 'to_date' => $toDate,
            'opening_balance' => $opening, 'rows' => $rows,
            'total_debit' => round($td, 2), 'total_credit' => round($tc, 2), 'closing_balance' => round($running, 2),
        ];
    }

    /** Ledger accounts that hold money: every bank / cash account, plus cash-type asset accounts. */
    public function cashAccountIds(): array
    {
        $ids = \App\Models\Accounting\BankAccount::whereNotNull('ledger_account_id')->pluck('ledger_account_id')->all();
        $more = ChartOfAccount::where('account_type', 'asset')->where(fn ($q) => $q->where('name', 'like', 'Cash%')->orWhere('name', 'like', '%Petty Cash%'))->pluck('id')->all();
        return array_values(array_unique(array_map('intval', array_merge($ids, $more))));
    }

    /**
     * Cash flow (direct method): money in and out of bank / cash accounts in the period, grouped by what was on the
     * other side of each entry. Operating = income, expenses, customers, suppliers, taxes, salaries.
     * Investing = fixed assets (codes 12xx). Financing = capital, loans (22xx and founder / investor accounts), dividends.
     * Moves between two money accounts (transfers) are left out.
     */
    public function getCashFlow(string $fromDate, string $toDate): array
    {
        $cash = $this->cashAccountIds();
        $balanceAt = function (string $date, bool $before) use ($cash) {
            if (!$cash) return 0.0;
            $r = JournalEntryLine::whereIn('account_id', $cash)
                ->whereHas('journalEntry', fn ($q) => $q->whereIn('status', ['posted', 'reversed'])->where('journal_date', $before ? '<' : '<=', $date))
                ->selectRaw('COALESCE(SUM(debit),0) d, COALESCE(SUM(credit),0) c')->first();
            return round((float) $r->d - (float) $r->c, 2);
        };
        $classify = function (ChartOfAccount $a): string {
            if (str_starts_with((string) $a->account_code, '12')) return 'investing';
            if ($a->account_type === 'equity' || str_starts_with((string) $a->account_code, '22') || stripos($a->name, 'Dividend') !== false) return 'financing';
            return 'operating';
        };

        $groups = ['operating' => [], 'investing' => [], 'financing' => []];
        $entries = \App\Models\Accounting\JournalEntry::with('lines.account')->whereIn('status', ['posted', 'reversed'])
            ->whereBetween('journal_date', [$fromDate, $toDate])
            ->whereHas('lines', fn ($q) => $q->whereIn('account_id', $cash))
            ->whereDoesntHave('transaction', fn ($q) => $q->where('transaction_type', 'opening_balance'))->get(); // opening amounts are not money moving
        foreach ($entries as $je) {
            $cashLines = $je->lines->filter(fn ($l) => in_array((int) $l->account_id, $cash, true));
            $other = $je->lines->reject(fn ($l) => in_array((int) $l->account_id, $cash, true));
            $net = (float) $cashLines->sum('debit') - (float) $cashLines->sum('credit'); // + money in, - money out
            if (abs($net) < 0.005 || $other->isEmpty()) continue; // transfer between money accounts
            // share the cash amount over the other lines by their size, on the side opposite to the cash
            $weights = $other->map(fn ($l) => $net > 0 ? (float) $l->credit - (float) $l->debit : (float) $l->debit - (float) $l->credit);
            $sumW = $weights->sum();
            foreach ($other->values() as $i => $l) {
                $w = $weights->values()[$i];
                $part = abs($sumW) > 0.005 ? $net * $w / $sumW : $net / $other->count();
                if (abs($part) < 0.005 || !$l->account) continue;
                $g = $classify($l->account);
                $k = $l->account->id;
                $groups[$g][$k] = $groups[$g][$k] ?? ['account' => $l->account, 'in' => 0.0, 'out' => 0.0];
                if ($part > 0) $groups[$g][$k]['in'] += $part; else $groups[$g][$k]['out'] += -$part;
            }
        }
        $out = [];
        foreach ($groups as $g => $rows) {
            uasort($rows, fn ($a, $b) => strcmp((string) $a['account']->account_code, (string) $b['account']->account_code));
            $rows = array_values(array_map(fn ($r) => ['account' => $r['account'], 'in' => round($r['in'], 2), 'out' => round($r['out'], 2), 'net' => round($r['in'] - $r['out'], 2)], $rows));
            $out[$g] = ['rows' => $rows, 'net' => round(array_sum(array_column($rows, 'net')), 2)];
        }
        $opening = $balanceAt($fromDate, true);
        $closing = $balanceAt($toDate, false);
        $netChange = round($out['operating']['net'] + $out['investing']['net'] + $out['financing']['net'], 2);
        return [
            'from_date' => $fromDate, 'to_date' => $toDate, 'groups' => $out,
            'opening_cash' => $opening, 'closing_cash' => $closing, 'net_change' => $netChange,
            'difference' => round($closing - $opening - $netChange, 2),
        ];
    }
}
