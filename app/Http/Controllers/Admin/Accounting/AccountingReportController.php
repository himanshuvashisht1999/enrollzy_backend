<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\Party;
use App\Services\Accounting\FinancialReportService;
use App\Support\Accounting\AccountingSettings;
use Illuminate\Http\Request;

class AccountingReportController extends Controller
{
    protected FinancialReportService $reportService;

    public function __construct(FinancialReportService $reportService)
    {
        $this->reportService = $reportService;
    }

    /** 28 Nov 2026 (Phase 4): bring in Billing, salary and expert entries (when switched on) before a report is read. */
    private function syncLinks(): void
    {
        rescue(fn () => app(\App\Services\Accounting\ModuleLinkService::class)->runIfDue(), null, true);
    }

    /** 28 Nov 2026: periods default to the Indian financial year (1 April to today), not the calendar year. */
    private function period(Request $request): array
    {
        $this->syncLinks();
        $from = $request->input('from_date') ?: AccountingSettings::fyStart();
        $to = $request->input('to_date') ?: now()->toDateString();
        if (!strtotime($from) || !strtotime($to)) {
            $from = AccountingSettings::fyStart();
            $to = now()->toDateString();
        }
        $from = date('Y-m-d', strtotime($from));
        $to = date('Y-m-d', strtotime($to));
        if ($from > $to) [$from, $to] = [$to, $from];
        return [$from, $to];
    }

    /** 28 Nov 2026: "Download Excel" = a CSV file that opens in Excel (UTF-8 with BOM so ₹ and Hindi names show correctly). */
    private function csv(string $name, array $rows)
    {
        return response()->streamDownload(function () use ($rows) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF");
            foreach ($rows as $r) {
                fputcsv($out, array_map(fn ($v) => is_float($v) ? number_format($v, 2, '.', '') : $v, $r));
            }
            fclose($out);
        }, $name . '.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    public function index()
    {
        return view('admin.accounting.reports.index');
    }

    public function trialBalance(Request $request)
    {
        [$fromDate, $toDate] = $this->period($request);
        $report = $this->reportService->getTrialBalance($fromDate, $toDate);

        if ($request->input('export') === 'csv') {
            $rows = [['Trial balance as of ' . $toDate], [], ['Code', 'Account', 'Type', 'Debit', 'Credit']];
            foreach ($report['rows'] as $r) {
                $rows[] = [$r['account']->account_code, $r['account']->name, $r['account']->account_type, (float) $r['debit_balance'], (float) $r['credit_balance']];
            }
            $rows[] = ['', 'Total', '', (float) $report['total_debit'], (float) $report['total_credit']];
            return $this->csv("trial-balance-{$toDate}", $rows);
        }
        return view('admin.accounting.reports.trial_balance', compact('report', 'fromDate', 'toDate'));
    }

    public function profitAndLoss(Request $request)
    {
        [$fromDate, $toDate] = $this->period($request);
        $report = $this->reportService->getProfitAndLoss($fromDate, $toDate);

        if ($request->input('export') === 'csv') {
            $rows = [["Profit & Loss {$fromDate} to {$toDate}"], [], ['Section', 'Code', 'Account', 'Amount']];
            foreach ($report['revenue_rows'] as $r) $rows[] = ['Income', $r['account']->account_code, $r['account']->name, (float) $r['amount']];
            $rows[] = ['Total income', '', '', (float) $report['total_revenue']];
            foreach ($report['expense_rows'] as $r) $rows[] = ['Expenses', $r['account']->account_code, $r['account']->name, (float) $r['amount']];
            $rows[] = ['Total expenses', '', '', (float) $report['total_expenses']];
            $rows[] = ['Operating profit', '', '', (float) $report['operating_profit']];
            foreach ($report['tax_rows'] as $r) $rows[] = ['Taxes', $r['account']->account_code, $r['account']->name, (float) $r['amount']];
            $rows[] = ['Net profit / (loss)', '', '', (float) $report['net_profit']];
            return $this->csv("profit-loss-{$fromDate}-to-{$toDate}", $rows);
        }
        return view('admin.accounting.reports.profit_loss', compact('report', 'fromDate', 'toDate'));
    }

    public function balanceSheet(Request $request)
    {
        $this->syncLinks();
        $asOfDate = $request->input('as_of_date') && strtotime($request->input('as_of_date')) ? date('Y-m-d', strtotime($request->input('as_of_date'))) : now()->toDateString();
        $report = $this->reportService->getBalanceSheet($asOfDate);

        if ($request->input('export') === 'csv') {
            $rows = [["Balance sheet as of {$asOfDate}"], [], ['Section', 'Code', 'Account', 'Amount']];
            foreach ($report['asset_rows'] as $r) $rows[] = ['Assets', $r['account']->account_code, $r['account']->name, (float) $r['amount']];
            $rows[] = ['Total assets', '', '', (float) $report['total_assets']];
            foreach ($report['liability_rows'] as $r) $rows[] = ['Liabilities', $r['account']->account_code, $r['account']->name, (float) $r['amount']];
            $rows[] = ['Total liabilities', '', '', (float) $report['total_liabilities']];
            foreach ($report['equity_rows'] as $r) $rows[] = ['Equity', $r['account']->account_code, $r['account']->name, (float) $r['amount']];
            $rows[] = ['Equity', '', 'Profit / (loss) of earlier years', (float) $report['profit_earlier_years']];
            $rows[] = ['Equity', '', 'Profit / (loss) this year (from ' . $report['fy_start'] . ')', (float) $report['profit_this_year']];
            $rows[] = ['Total equity', '', '', (float) $report['total_equity']];
            $rows[] = ['Total liabilities + equity', '', '', (float) $report['total_liabilities_and_equity']];
            return $this->csv("balance-sheet-{$asOfDate}", $rows);
        }
        return view('admin.accounting.reports.balance_sheet', compact('report', 'asOfDate'));
    }

    public function generalLedger(Request $request)
    {
        $accounts = ChartOfAccount::orderBy('account_code', 'asc')->get();
        // 28 Nov 2026: with no account picked, open the first account that has entries (not always code 1000, which is a heading)
        $selectedAccountId = (int) $request->input('account_id')
            ?: (int) (\App\Models\Accounting\JournalEntryLine::query()->join('chart_of_accounts', 'chart_of_accounts.id', '=', 'journal_entry_lines.account_id')
                ->orderBy('chart_of_accounts.account_code')->value('journal_entry_lines.account_id') ?: ($accounts->first()->id ?? 1));
        [$fromDate, $toDate] = $this->period($request);

        $report = $this->reportService->getGeneralLedger($selectedAccountId, $fromDate, $toDate);

        if ($request->input('export') === 'csv') {
            $a = $report['account'];
            $rows = [["Ledger: {$a->account_code} {$a->name}, {$fromDate} to {$toDate}"], [], ['Date', 'Entry', 'Description', 'Party', 'Debit', 'Credit', 'Balance'],
                ['', '', 'Opening balance', '', '', '', (float) $report['opening_balance']]];
            foreach ($report['lines'] as $l) {
                $rows[] = [optional($l['journal_entry']->journal_date)->format('Y-m-d'), $l['journal_entry']->journal_number, $l['line']->description, $l['line']->party->name ?? '', (float) $l['debit'], (float) $l['credit'], (float) $l['running_balance']];
            }
            $rows[] = ['', '', 'Closing balance', '', (float) $report['total_debit'], (float) $report['total_credit'], (float) $report['closing_balance']];
            return $this->csv("ledger-{$a->account_code}-{$fromDate}-to-{$toDate}", $rows);
        }
        return view('admin.accounting.reports.general_ledger', compact('report', 'accounts', 'selectedAccountId', 'fromDate', 'toDate'));
    }

    public function dayBook(Request $request)
    {
        [$fromDate, $toDate] = $this->period($request->merge(['from_date' => $request->input('from_date') ?: now()->startOfMonth()->toDateString()]));
        if ($request->input('export') === 'csv') {
            $rows = [["Day book {$fromDate} to {$toDate}"], [], ['Date', 'Entry', 'Type', 'Status', 'Account code', 'Account', 'Party', 'Debit', 'Credit', 'Description']];
            foreach ($this->reportService->getDayBook($fromDate, $toDate) as $je) {
                foreach ($je->lines as $l) {
                    $rows[] = [$je->journal_date->format('Y-m-d'), $je->journal_number, $je->transaction->transaction_type ?? $je->entry_type, $je->status, $l->account->account_code ?? '', $l->account->name ?? '', $l->party->name ?? '', (float) $l->debit, (float) $l->credit, $l->description];
                }
            }
            return $this->csv("day-book-{$fromDate}-to-{$toDate}", $rows);
        }
        $entries = $this->reportService->getDayBook($fromDate, $toDate, 50);
        return view('admin.accounting.reports.day_book', compact('entries', 'fromDate', 'toDate'));
    }

    public function partyStatement(Request $request)
    {
        [$fromDate, $toDate] = $this->period($request);
        $parties = Party::orderBy('name')->get();
        $partyId = (int) $request->input('party_id');
        $report = $partyId && $parties->firstWhere('id', $partyId) ? $this->reportService->getPartyStatement($partyId, $fromDate, $toDate) : null;

        if ($report && $request->input('export') === 'csv') {
            $p = $report['party'];
            $rows = [["Statement: {$p->name}, {$fromDate} to {$toDate}"], [$report['they_owe'] ? 'Balance = amount they owe us' : 'Balance = amount we owe them'], [],
                ['Date', 'Entry', 'Account', 'Description', 'Debit', 'Credit', 'Balance'], ['', '', '', 'Opening balance', '', '', (float) $report['opening_balance']]];
            foreach ($report['rows'] as $r) {
                $rows[] = [optional($r['line']->journalEntry->journal_date)->format('Y-m-d'), $r['line']->journalEntry->journal_number, $r['line']->account->name ?? '', $r['line']->description, (float) $r['debit'], (float) $r['credit'], (float) $r['balance']];
            }
            $rows[] = ['', '', '', 'Closing balance', (float) $report['total_debit'], (float) $report['total_credit'], (float) $report['closing_balance']];
            return $this->csv('statement-' . \Illuminate\Support\Str::slug($p->name) . "-{$fromDate}-to-{$toDate}", $rows);
        }
        return view('admin.accounting.reports.party_statement', compact('report', 'parties', 'partyId', 'fromDate', 'toDate'));
    }

    public function cashFlow(Request $request)
    {
        [$fromDate, $toDate] = $this->period($request);
        $report = $this->reportService->getCashFlow($fromDate, $toDate);

        if ($request->input('export') === 'csv') {
            $names = ['operating' => 'Operating', 'investing' => 'Investing', 'financing' => 'Financing'];
            $rows = [["Cash flow {$fromDate} to {$toDate}"], [], ['', '', 'Money at the start', '', '', (float) $report['opening_cash']], ['Activity', 'Code', 'Account', 'In', 'Out', 'Net']];
            foreach ($names as $g => $label) {
                foreach ($report['groups'][$g]['rows'] as $r) $rows[] = [$label, $r['account']->account_code, $r['account']->name, (float) $r['in'], (float) $r['out'], (float) $r['net']];
                $rows[] = ["Net {$label}", '', '', '', '', (float) $report['groups'][$g]['net']];
            }
            $rows[] = ['', '', 'Money at the end', '', '', (float) $report['closing_cash']];
            return $this->csv("cash-flow-{$fromDate}-to-{$toDate}", $rows);
        }
        return view('admin.accounting.reports.cash_flow', compact('report', 'fromDate', 'toDate'));
    }

    public function customerAgeing(Request $request)
    {
        \App\Support\Accounting\AccountingSettings::markOverdue(); // 24 Nov 2026
        $asOfDate = $request->input('as_of_date', now()->toDateString());
        $report = $this->reportService->getCustomerAgeing($asOfDate);

        return view('admin.accounting.reports.customer_ageing', compact('report', 'asOfDate'));
    }

    public function vendorAgeing(Request $request)
    {
        \App\Support\Accounting\AccountingSettings::markOverdue(); // 24 Nov 2026
        $asOfDate = $request->input('as_of_date', now()->toDateString());
        $report = $this->reportService->getVendorAgeing($asOfDate);

        return view('admin.accounting.reports.vendor_ageing', compact('report', 'asOfDate'));
    }

    public function gstReport(Request $request)
    {
        [$fromDate, $toDate] = $this->period($request);
        $report = $this->reportService->getGstReport($fromDate, $toDate);

        return view('admin.accounting.reports.gst_report', compact('report', 'fromDate', 'toDate'));
    }

    public function tdsReport(Request $request)
    {
        [$fromDate, $toDate] = $this->period($request);
        $report = $this->reportService->getTdsReport($fromDate, $toDate);

        return view('admin.accounting.reports.tds_report', compact('report', 'fromDate', 'toDate'));
    }
}
