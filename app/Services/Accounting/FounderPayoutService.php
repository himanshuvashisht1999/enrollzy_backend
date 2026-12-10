<?php

namespace App\Services\Accounting;

use App\Models\Accounting\AccountingTransaction;
use App\Models\Accounting\BankAccount;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\JournalEntryLine;
use App\Models\Accounting\Party;
use Exception;
use Illuminate\Support\Facades\DB;

/**
 * Money going from the company to its shareholders and directors (28 Nov 2026).
 * A private limited company has no "drawings": money leaves only as
 *  - director salary (an expense, TDS under section 192 held back),
 *  - dividend (declared from profit, then paid; TDS under section 194 held back),
 *  - repayment of a loan / advance a shareholder or director gave the company.
 * Expense reimbursements go through Expenses as before.
 * Every entry is a normal posted journal (reference_type FounderPayout, reference_id = the person's party id).
 */
class FounderPayoutService
{
    public const TYPES = [
        'founder_salary' => 'Director salary',
        'dividend_declared' => 'Dividend declared',
        'dividend_paid' => 'Dividend paid',
        'loan_repaid' => 'Loan / advance repaid',
    ];

    public function __construct(private AccountingEngineService $engine, private FinancialReportService $reports) {}

    // ---- accounts (found by name, created with the first free code on first use) ----

    public function salaryAccount(bool $create = true): ?ChartOfAccount
    {
        if (!$create) return ChartOfAccount::where('name', "Directors' Remuneration")->first();
        return $this->engine->systemAccount("Directors' Remuneration", 'expense', ['5240', '5250', '5260', '5290'], '5200',
            'Salary / remuneration paid to the company directors.');
    }

    public function tdsSalaryAccount(): ChartOfAccount
    {
        return $this->engine->systemAccount('TDS Payable - 192 (Salary)', 'liability', ['2134', '2135', '2136', '2137', '2138'], '2130',
            'Income tax held back from salaries (section 192), to be deposited with the government.');
    }

    public function tdsDividendAccount(): ChartOfAccount
    {
        return $this->engine->systemAccount('TDS Payable - 194 (Dividend)', 'liability', ['2135', '2136', '2137', '2138', '2139'], '2130',
            'Income tax held back from dividends (section 194), to be deposited with the government.');
    }

    public function dividendPayableAccount(bool $create = true): ?ChartOfAccount
    {
        if (!$create) return ChartOfAccount::where('name', 'Dividend Payable')->first();
        return $this->engine->systemAccount('Dividend Payable', 'liability', ['2160', '2170', '2180', '2190'], '2100',
            'Dividends declared and not yet paid to shareholders.');
    }

    public function retainedEarningsAccount(bool $create = true): ?ChartOfAccount
    {
        return ChartOfAccount::where('account_code', '3300')->where('account_type', 'equity')->first()
            ?? ChartOfAccount::where('account_type', 'equity')->where('name', 'like', 'Retained Earnings%')->orderBy('account_code')->first()
            ?? (!$create ? null : $this->engine->systemAccount('Retained Earnings', 'equity', ['3300', '3310', '3350'], '3000', 'Profit kept in the company.'));
    }

    /** Liability (loan) accounts plus the founder current-account (equity 3140), where founder advances sit. */
    public function loanAccounts()
    {
        return ChartOfAccount::where('is_active', true)
            ->where(fn ($q) => $q->where('account_type', 'liability')->orWhere(fn ($q) => $q->where('account_type', 'equity')->where('name', 'like', '%Founder Current%')))
            ->whereNotIn('name', ['Dividend Payable'])
            ->where('name', 'not like', 'TDS%')->where('name', 'not like', '%GST%')->where('name', 'not like', 'Output%')
            ->orderBy('account_code')->get();
    }

    // ---- shareholder & director register (28 Nov 2026: in a company only shareholders and directors matter; "founder" is not a legal role) ----

    public const SHARE_CLASSES = ['equity' => 'Equity shares', 'preference' => 'Preference shares'];

    /** True once db_changes_2026_11_28_shareholder_register.sql is imported. */
    public static function hasRegister(): bool
    {
        static $has = null;
        return $has ??= \Illuminate\Support\Facades\Schema::hasColumn('parties', 'shares_held');
    }

    /** Everyone on the register: founders, investors, anyone holding shares, and directors. */
    public function people()
    {
        return Party::where('status', 'active')->where(function ($q) {
            $q->where('is_founder', true)->orWhere('is_investor', true);
            if (self::hasRegister()) $q->orWhere('is_director', true)->orWhereNotNull('shares_held'); // added to the register (even with 0 shares)
        })->orderBy('name')->get();
    }

    /** People holding shares (of one class, if given). */
    public function shareholders(?string $class = null)
    {
        if (!self::hasRegister()) return collect();
        return Party::where('status', 'active')->where('shares_held', '>', 0)
            ->when($class, fn ($q) => $q->where(fn ($q) => $class === 'equity' ? $q->where('share_class', 'equity')->orWhereNull('share_class') : $q->where('share_class', $class)))
            ->orderByDesc('shares_held')->orderBy('name')->get();
    }

    public function directors()
    {
        return self::hasRegister() ? Party::where('status', 'active')->where('is_director', true)->orderBy('name')->get() : collect();
    }

    /** Split a dividend over one class by shares held (paise left over go to the largest holder). */
    public function split(float $total, string $class): array
    {
        $holders = $this->shareholders($class);
        $shares = (float) $holders->sum('shares_held');
        if ($holders->isEmpty() || $shares <= 0) {
            throw new Exception('No ' . strtolower(self::SHARE_CLASSES[$class] ?? $class) . ' are in the shareholder register yet. Fill in the shares each person holds first.');
        }
        $total = round($total, 2);
        $out = [];
        foreach ($holders as $p) {
            $out[$p->id] = ['party' => $p, 'shares' => (float) $p->shares_held, 'percent' => round((float) $p->shares_held * 100 / $shares, 4), 'amount' => floor($total * (float) $p->shares_held / $shares * 100) / 100];
        }
        $left = round($total - array_sum(array_column($out, 'amount')), 2);
        $out[$holders->first()->id]['amount'] = round($out[$holders->first()->id]['amount'] + $left, 2);
        return $out;
    }

    // ---- balances ----

    /** What the company owes $partyId on $accountId (credit minus debit), posted entries up to $asOf. */
    public function owedOn(?int $accountId, int $partyId, ?string $asOf = null): float
    {
        if (!$accountId) return 0.0;
        $q = JournalEntryLine::where('account_id', $accountId)->where('party_id', $partyId)
            ->whereHas('journalEntry', function ($q) use ($asOf) {
                $q->whereIn('status', ['posted', 'reversed']);
                if ($asOf) $q->where('journal_date', '<=', $asOf);
            });
        return round((float) (clone $q)->sum('credit') - (float) $q->sum('debit'), 2);
    }

    /** Profit available for dividend: all profit to date (after any income tax entered) plus Retained Earnings, minus dividends already declared. */
    public function availableProfit(?string $asOf = null): array
    {
        $asOf = $asOf ?: now()->toDateString();
        $profit = (float) $this->reports->getProfitAndLoss('1970-01-01', $asOf)['net_profit'];
        $re = $this->retainedEarningsAccount(false);
        $lines = JournalEntryLine::where('account_id', $re->id ?? 0)
            ->whereHas('journalEntry', fn ($q) => $q->whereIn('status', ['posted', 'reversed'])->where('journal_date', '<=', $asOf));
        $reBalance = round((float) (clone $lines)->sum('credit') - (float) $lines->sum('debit'), 2);
        return ['profit_to_date' => round($profit, 2), 'retained' => $reBalance, 'available' => round($profit + $reBalance, 2)];
    }

    // ---- posting ----

    private function bankLedger(int $bankAccountId): BankAccount
    {
        $bank = BankAccount::whereKey($bankAccountId)->where('is_active', true)->first();
        if (!$bank || !$bank->ledger_account_id) {
            throw new Exception('Please pick an active bank / cash account.');
        }
        return $bank;
    }

    /** $role: 'director' (salary), 'shareholder' (holds shares) or 'register' (anyone on the register). */
    private function party(int $partyId, string $role = 'register'): Party
    {
        $p = Party::find($partyId);
        $onRegister = $p && $this->people()->contains('id', $p->id);
        if (!$p || !$onRegister) {
            throw new Exception('Please pick someone from the shareholder & director register.');
        }
        if ($role === 'director' && !(self::hasRegister() && $p->is_director)) {
            throw new Exception("{$p->name} is not marked as a director in the register. Director salary can only go to directors.");
        }
        if ($role === 'shareholder' && !(self::hasRegister() && (float) $p->shares_held > 0)) {
            throw new Exception("{$p->name} holds no shares in the register.");
        }
        return $p;
    }

    private function post(string $type, ?int $partyId, string $date, string $description, array $lines): AccountingTransaction
    {
        return $this->engine->postJournal([
            'transaction_date' => $date,
            'transaction_type' => $type,
            'reference_type' => 'FounderPayout',
            'reference_id' => $partyId,
            'description' => $description,
            'entry_type' => 'auto',
        ], $lines);
    }

    /** Director salary: Dr Directors' Remuneration (gross) / Cr bank (net) / Cr TDS 192 (tax held back). */
    public function salary(int $partyId, float $gross, float $tds, int $bankId, string $date, string $period, ?string $note = null): AccountingTransaction
    {
        $gross = round($gross, 2); $tds = round($tds, 2);
        if ($gross <= 0 || $tds < 0 || $tds >= $gross) {
            throw new Exception('Salary must be more than zero, and the tax held back must be less than the salary.');
        }
        $p = $this->party($partyId, 'director');
        $bank = $this->bankLedger($bankId);
        $desc = "Director salary {$period}: {$p->name}" . ($note ? " ({$note})" : '');
        $lines = [
            ['account_id' => $this->salaryAccount()->id, 'debit' => $gross, 'credit' => 0, 'description' => $desc],
            ['account_id' => $bank->ledger_account_id, 'debit' => 0, 'credit' => round($gross - $tds, 2), 'description' => "Salary paid to {$p->name} ({$period})"],
        ];
        if ($tds > 0) {
            $lines[] = ['account_id' => $this->tdsSalaryAccount()->id, 'debit' => 0, 'credit' => $tds, 'description' => "TDS 192 on salary of {$p->name} ({$period})", 'tax_code' => 'TDS-192'];
        }
        return DB::transaction(fn () => $this->post('founder_salary', $p->id, $date, $desc, $lines));
    }

    /**
     * Declare a dividend on one share class: Dr Retained Earnings / Cr Dividend Payable for every holder of that class,
     * split by shares held (a dividend can't go to only some shareholders of the same class).
     */
    public function declareDividend(float $total, string $class, string $date, ?string $note = null): AccountingTransaction
    {
        $total = round($total, 2);
        if ($total <= 0 || !isset(self::SHARE_CLASSES[$class])) {
            throw new Exception('Enter the total dividend and pick the share class.');
        }
        $split = $this->split($total, $class);
        $shares = array_map(fn ($r) => $r['amount'], $split);
        $perShare = $total / array_sum(array_column($split, 'shares'));
        $note = trim(self::SHARE_CLASSES[$class] . ', ₹' . rtrim(rtrim(number_format($perShare, 4, '.', ''), '0'), '.') . ' per share' . ($note ? "; {$note}" : ''));
        return DB::transaction(function () use ($shares, $total, $date, $note) {
            $avail = $this->availableProfit($date);
            if ($total > $avail['available'] + 0.001) {
                throw new Exception('A dividend can only come out of profit. Profit available on ' . $date . ': ₹' . number_format(max(0, $avail['available']), 2)
                    . ', dividend entered: ₹' . number_format($total, 2) . '. (Enter this year\'s income tax first if it is not in the books yet.)');
            }
            $payable = $this->dividendPayableAccount();
            $desc = 'Dividend declared on ' . \Carbon\Carbon::parse($date)->format('d M Y') . ($note ? " ({$note})" : '');
            $lines = [['account_id' => $this->retainedEarningsAccount()->id, 'debit' => $total, 'credit' => 0, 'description' => $desc]];
            foreach ($shares as $pid => $amt) {
                if ($amt <= 0) continue;
                $p = $this->party((int) $pid, 'shareholder');
                $lines[] = ['account_id' => $payable->id, 'party_id' => $p->id, 'debit' => 0, 'credit' => $amt, 'description' => "Dividend due to {$p->name}"];
            }
            return $this->post('dividend_declared', count($shares) === 1 ? (int) array_key_first($shares) : null, $date, $desc, $lines);
        });
    }

    /** Pay a declared dividend: Dr Dividend Payable (gross) / Cr bank (net) / Cr TDS 194. */
    public function payDividend(int $partyId, float $gross, float $tds, int $bankId, string $date, ?string $note = null): AccountingTransaction
    {
        $gross = round($gross, 2); $tds = round($tds, 2);
        if ($gross <= 0 || $tds < 0 || $tds >= $gross) {
            throw new Exception('Dividend must be more than zero, and the tax held back must be less than the dividend.');
        }
        return DB::transaction(function () use ($partyId, $gross, $tds, $bankId, $date, $note) {
            $p = $this->party($partyId);
            $bank = $this->bankLedger($bankId);
            $payable = $this->dividendPayableAccount();
            $due = $this->owedOn($payable->id, $p->id);
            if ($gross > $due + 0.001) {
                throw new Exception("Only ₹" . number_format($due, 2) . " of declared dividend is unpaid for {$p->name}. Declare the dividend first.");
            }
            $desc = "Dividend paid to {$p->name}" . ($note ? " ({$note})" : '');
            $lines = [
                ['account_id' => $payable->id, 'party_id' => $p->id, 'debit' => $gross, 'credit' => 0, 'description' => $desc],
                ['account_id' => $bank->ledger_account_id, 'debit' => 0, 'credit' => round($gross - $tds, 2), 'description' => $desc],
            ];
            if ($tds > 0) {
                $lines[] = ['account_id' => $this->tdsDividendAccount()->id, 'debit' => 0, 'credit' => $tds, 'description' => "TDS 194 on dividend of {$p->name}", 'tax_code' => 'TDS-194'];
            }
            return $this->post('dividend_paid', $p->id, $date, $desc, $lines);
        });
    }

    /** Repay a founder loan / advance: Dr the loan account (founder) / Cr bank. Not more than is owed. */
    public function repayLoan(int $partyId, int $accountId, float $amount, int $bankId, string $date, ?string $note = null): AccountingTransaction
    {
        $amount = round($amount, 2);
        if ($amount <= 0) {
            throw new Exception('Enter the amount repaid.');
        }
        return DB::transaction(function () use ($partyId, $accountId, $amount, $bankId, $date, $note) {
            $p = $this->party($partyId);
            $acc = $this->loanAccounts()->firstWhere('id', $accountId);
            if (!$acc) {
                throw new Exception('Please pick the loan / advance account the money was received on.');
            }
            $bank = $this->bankLedger($bankId);
            $owed = $this->owedOn($acc->id, $p->id);
            if ($amount > $owed + 0.001) {
                throw new Exception("The company owes {$p->name} only ₹" . number_format($owed, 2) . " on {$acc->account_code} {$acc->name}. Founder capital (shares) can't be taken back this way.");
            }
            $desc = "Loan / advance repaid to {$p->name}" . ($note ? " ({$note})" : '');
            return $this->post('loan_repaid', $p->id, $date, $desc, [
                ['account_id' => $acc->id, 'party_id' => $p->id, 'debit' => $amount, 'credit' => 0, 'description' => $desc],
                ['account_id' => $bank->ledger_account_id, 'debit' => 0, 'credit' => $amount, 'description' => $desc],
            ]);
        });
    }

    /** Cancel an entry (a reversal dated today). A dividend declaration can't be cancelled once part of it is paid. */
    public function cancel(AccountingTransaction $t, string $reason): AccountingTransaction
    {
        if ($t->reference_type !== 'FounderPayout' || $t->status !== 'posted') {
            throw new Exception('Only posted payouts can be cancelled.');
        }
        return DB::transaction(function () use ($t, $reason) {
            if ($t->transaction_type === 'dividend_declared') {
                $payable = $this->dividendPayableAccount();
                $lines = $t->journalEntries()->with('lines')->first()?->lines ?? collect();
                foreach ($lines->where('account_id', $payable->id) as $l) {
                    if ($this->owedOn($payable->id, (int) $l->party_id) + 0.001 < (float) $l->credit) {
                        throw new Exception('Part of this dividend is already paid. Cancel those payments first.');
                    }
                }
            }
            return $this->engine->reverseTransaction($t, $reason, true);
        });
    }
}
