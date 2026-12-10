<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\AccountingAuditLog;
use App\Models\Accounting\AccountingTransaction;
use App\Models\Accounting\BankAccount;
use App\Models\Accounting\FundingRecord;
use App\Models\Accounting\Party;
use App\Services\Accounting\FounderPayoutService;
use App\Support\Accounting\AccountingSettings;
use Exception;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

/**
 * Shareholder & director payouts (28 Nov 2026; route names keep "founder_payouts"): director salary (directors only),
 * dividends split by shares held, loan repayments, and the shareholder & director register. See FounderPayoutService.
 */
class FounderPayoutController extends Controller
{
    public function __construct(private FounderPayoutService $svc) {}

    public function index(Request $request)
    {
        $fyFrom = AccountingSettings::fyStart();
        $fyTo = AccountingSettings::fyEnd();
        $tx = AccountingTransaction::where('reference_type', 'FounderPayout')
            ->with(['journalEntries.lines.account', 'journalEntries.lines.party'])
            ->when($request->filled('type') && isset(FounderPayoutService::TYPES[$request->type]), fn ($q) => $q->where('transaction_type', $request->type))
            ->orderByDesc('transaction_date')->orderByDesc('id')->paginate(25)->withQueryString();

        $payable = $this->svc->dividendPayableAccount(false);
        $salaryAcc = $this->svc->salaryAccount(false);
        $fy = AccountingTransaction::where('reference_type', 'FounderPayout')->where('status', 'posted')
            ->whereBetween('transaction_date', [$fyFrom, $fyTo])->with('journalEntries.lines')->get();
        $reg = FounderPayoutService::hasRegister();
        $classTotals = $reg ? Party::where('shares_held', '>', 0)->get()->groupBy(fn ($p) => $p->share_class ?: 'equity')->map(fn ($g) => (float) $g->sum('shares_held')) : collect();
        $loanAccounts = $this->svc->loanAccounts();

        $summary = $this->svc->people()->map(function ($p) use ($payable, $salaryAcc, $fy, $reg, $classTotals, $loanAccounts) {
            $salary = 0; $divPaid = 0;
            foreach ($fy as $t) {
                $lines = $t->journalEntries->first()?->lines ?? collect();
                if ($t->transaction_type === 'founder_salary' && (int) $t->reference_id === $p->id) $salary += (float) $lines->where('account_id', $salaryAcc?->id)->sum('debit');
                if ($t->transaction_type === 'dividend_paid') $divPaid += (float) $lines->where('account_id', $payable?->id)->where('party_id', $p->id)->sum('debit');
            }
            $class = $reg ? ($p->share_class ?: 'equity') : null;
            $shares = $reg ? (float) $p->shares_held : 0;
            return [
                'party' => $p,
                'shares' => $shares,
                'class' => $class,
                'percent' => $shares > 0 && ($classTotals[$class] ?? 0) > 0 ? round($shares * 100 / $classTotals[$class], 2) : 0,
                'director' => $reg && $p->is_director,
                'capital' => (float) FundingRecord::where('party_id', $p->id)->where('status', 'posted')->whereIn('funding_type', ['founder_capital', 'equity_investment', 'preference_shares'])->sum('amount'),
                'loans' => round($loanAccounts->sum(fn ($a) => max(0, $this->svc->owedOn($a->id, $p->id))), 2),
                'dividend_due' => $this->svc->owedOn($payable?->id, $p->id),
                'salary_fy' => round($salary, 2),
                'dividend_fy' => round($divPaid, 2),
            ];
        });

        return view('admin.accounting.founder_payouts.index', [
            'transactions' => $tx,
            'summary' => $summary,
            'types' => FounderPayoutService::TYPES,
            'profit' => $this->svc->availableProfit(),
            'fyLabel' => AccountingSettings::fyLabel(),
            'hasRegister' => $reg,
            'classes' => FounderPayoutService::SHARE_CLASSES,
        ]);
    }

    public function create(Request $request)
    {
        $type = isset(FounderPayoutService::TYPES[$request->type]) ? $request->type : 'founder_salary';
        $payable = $this->svc->dividendPayableAccount(false);
        $people = $this->svc->people();
        $dividendDue = $people->mapWithKeys(fn ($p) => [$p->id => $this->svc->owedOn($payable?->id, $p->id)]);
        $list = match ($type) {
            'founder_salary' => $this->svc->directors(),
            'dividend_paid' => $people->filter(fn ($p) => ($dividendDue[$p->id] ?? 0) > 0)->values(),
            default => $people,
        };
        $holders = [];
        foreach (array_keys(FounderPayoutService::SHARE_CLASSES) as $c) {
            $holders[$c] = $this->svc->shareholders($c)->map(fn ($p) => ['id' => $p->id, 'name' => $p->name, 'shares' => (float) $p->shares_held])->values();
        }
        return view('admin.accounting.founder_payouts.create', [
            'type' => $type,
            'types' => FounderPayoutService::TYPES,
            'people' => $list,
            'holders' => $holders,
            'classes' => FounderPayoutService::SHARE_CLASSES,
            'hasRegister' => FounderPayoutService::hasRegister(),
            'banks' => BankAccount::where('is_active', true)->orderBy('account_name')->get(),
            'loanAccounts' => $this->svc->loanAccounts(),
            'profit' => $this->svc->availableProfit(),
            'dividendDue' => $dividendDue,
            'owed' => $people->mapWithKeys(fn ($p) => [$p->id => $this->svc->loanAccounts()->mapWithKeys(fn ($a) => [$a->id => $this->svc->owedOn($a->id, $p->id)])->filter(fn ($v) => $v > 0)]),
        ]);
    }

    public function store(Request $request)
    {
        $type = $request->input('type');
        $rules = [
            'type' => 'required|in:' . implode(',', array_keys(FounderPayoutService::TYPES)),
            'date' => 'required|date|before_or_equal:today',
            'note' => 'nullable|string|max:200',
        ];
        if ($type === 'dividend_declared') {
            $rules['total'] = 'required|numeric|min:0.01';
            $rules['share_class'] = 'required|in:' . implode(',', array_keys(FounderPayoutService::SHARE_CLASSES));
        } else {
            $rules['party_id'] = 'required|integer|exists:parties,id';
            $rules['amount'] = 'required|numeric|min:0.01';
            $rules['bank_account_id'] = 'required|integer|exists:bank_accounts,id';
            $rules['tds'] = 'nullable|numeric|min:0';
            if ($type === 'founder_salary') $rules['period'] = 'required|string|max:40';
            if ($type === 'loan_repaid') $rules['account_id'] = 'required|integer|exists:chart_of_accounts,id';
        }
        $v = $request->validate($rules);

        try {
            $t = match ($type) {
                'founder_salary' => $this->svc->salary((int) $v['party_id'], (float) $v['amount'], (float) ($v['tds'] ?? 0), (int) $v['bank_account_id'], $v['date'], $v['period'], $v['note'] ?? null),
                'dividend_declared' => $this->svc->declareDividend((float) $v['total'], $v['share_class'], $v['date'], $v['note'] ?? null),
                'dividend_paid' => $this->svc->payDividend((int) $v['party_id'], (float) $v['amount'], (float) ($v['tds'] ?? 0), (int) $v['bank_account_id'], $v['date'], $v['note'] ?? null),
                'loan_repaid' => $this->svc->repayLoan((int) $v['party_id'], (int) $v['account_id'], (float) $v['amount'], (int) $v['bank_account_id'], $v['date'], $v['note'] ?? null),
            };
        } catch (Exception $e) {
            return back()->withInput()->with('error', $e->getMessage());
        }
        return redirect()->route('admin.accounting.founder_payouts.index')
            ->with('success', FounderPayoutService::TYPES[$type] . " saved and posted ({$t->transaction_number}).");
    }

    public function cancel(Request $request, $id)
    {
        $t = AccountingTransaction::where('reference_type', 'FounderPayout')->findOrFail($id);
        $reason = mb_substr(trim((string) $request->input('reason')), 0, 300) ?: 'Cancelled';
        try {
            $rev = $this->svc->cancel($t, "Payout {$t->transaction_number} cancelled: {$reason}");
        } catch (Exception $e) {
            return back()->with('error', 'Cancel failed: ' . $e->getMessage());
        }
        return back()->with('success', "{$t->transaction_number} cancelled (reversal {$rev->transaction_number}).");
    }

    /** Shareholder & director register: shares held, share class, director (with DIN). */
    public function register()
    {
        $people = $this->svc->people();
        return view('admin.accounting.founder_payouts.register', [
            'hasRegister' => FounderPayoutService::hasRegister(),
            'people' => $people,
            // 29 Nov 2026: only people who can be shareholders or directors (founders, investors, employees); customers and vendors are left out
            'others' => Party::where('status', 'active')->whereNotIn('id', $people->pluck('id')->all() ?: [0])
                ->where(fn ($q) => $q->where('is_founder', true)->orWhere('is_investor', true)->orWhere('is_employee', true)->orWhereIn('party_type', ['founder', 'investor', 'employee']))
                ->orderBy('name')->get(['id', 'name', 'party_type']),
            'classes' => FounderPayoutService::SHARE_CLASSES,
        ]);
    }

    public function saveRegister(Request $request)
    {
        if (!FounderPayoutService::hasRegister()) {
            return back()->with('error', 'The register needs the database update db_changes_2026_11_28_shareholder_register.sql first.');
        }
        $v = $request->validate([
            'rows' => 'nullable|array',
            'rows.*.shares_held' => 'nullable|numeric|min:0|max:9999999999999',
            'rows.*.share_class' => 'nullable|in:' . implode(',', array_keys(FounderPayoutService::SHARE_CLASSES)),
            'rows.*.is_director' => 'nullable|boolean',
            'rows.*.din' => ['nullable', 'regex:/^\d{8}$/'],
            'add_party_id' => 'nullable|integer|exists:parties,id',
        ], ['rows.*.din.regex' => 'A DIN is 8 digits.']);

        $rows = (array) ($v['rows'] ?? []);
        if (!empty($v['add_party_id'])) {
            $rows[$v['add_party_id']] = $rows[$v['add_party_id']] ?? ['shares_held' => '0', 'is_director' => 0];
        }
        $changes = [];
        DB::transaction(function () use ($rows, &$changes) {
            foreach ($rows as $id => $r) {
                $p = Party::find((int) $id);
                if (!$p) continue;
                $new = [
                    'shares_held' => isset($r['shares_held']) && $r['shares_held'] !== '' ? round((float) $r['shares_held'], 2) : null,
                    'share_class' => ($r['share_class'] ?? null) ?: (!empty($r['shares_held']) ? 'equity' : null),
                    'is_director' => !empty($r['is_director']),
                    'din' => trim((string) ($r['din'] ?? '')) ?: null,
                ];
                $old = ['shares_held' => $p->shares_held !== null ? (float) $p->shares_held : null, 'share_class' => $p->share_class, 'is_director' => (bool) $p->is_director, 'din' => $p->din];
                if ($old !== $new) { // strict: "empty" and 0 shares are different (0 = added to the register)
                    $p->update($new);
                    $changes[] = ['party' => $p->name, 'old' => $old, 'new' => $new];
                }
            }
        });
        if ($changes) {
            AccountingAuditLog::create([
                'user_id' => Auth::guard('admin')->id(),
                'entity_type' => 'ShareholderRegister',
                'entity_id' => 0,
                'action' => 'Changed Shareholder & Director Register',
                'old_values' => array_map(fn ($c) => [$c['party'] => $c['old']], $changes),
                'new_values' => array_map(fn ($c) => [$c['party'] => $c['new']], $changes),
                'ip_address' => $request->ip(),
                'created_at' => now(),
            ]);
        }
        return redirect()->route('admin.accounting.founder_payouts.register')->with('success', $changes ? count($changes) . ' register row(s) saved.' : 'No changes.');
    }
}
