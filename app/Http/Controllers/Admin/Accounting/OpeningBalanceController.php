<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\AccountingTransaction;
use App\Models\Accounting\ChartOfAccount;
use App\Models\Accounting\JournalEntryLine;
use App\Models\Accounting\Party;
use App\Services\Accounting\AccountingEngineService;
use App\Support\Accounting\AccountingSettings;
use Exception;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * Opening balances for any account (28 Nov 2026, admins only): what the company had and owed on the day the books start
 * (cash, equipment, founder capital, loans, customer dues ...). Each row is posted against "Opening Balance Equity";
 * when every opening amount is in, that account should come to zero.
 * Bank accounts and parties keep their own opening field on their forms; this page shows those entries too.
 */
class OpeningBalanceController extends Controller
{
    public function __construct(private AccountingEngineService $engine) {}

    public function index()
    {
        $obe = ChartOfAccount::where('name', 'Opening Balance Equity')->first();
        $obeBalance = 0.0;
        if ($obe) {
            $l = JournalEntryLine::where('account_id', $obe->id)->whereHas('journalEntry', fn ($q) => $q->whereIn('status', ['posted', 'reversed']));
            $obeBalance = round((float) (clone $l)->sum('credit') - (float) $l->sum('debit'), 2);
        }
        $start = AccountingSettings::booksStartDate();
        return view('admin.accounting.opening_balances.index', [
            'accounts' => ChartOfAccount::where('is_active', true)->where('name', '!=', 'Opening Balance Equity')->orderBy('account_code')->get(),
            'parties' => Party::where('status', 'active')->orderBy('name')->get(),
            'entries' => AccountingTransaction::where('transaction_type', 'opening_balance')->with('journalEntries.lines.account', 'journalEntries.lines.party')
                ->orderByDesc('transaction_date')->orderByDesc('id')->get(),
            'obe' => $obe,
            'obeBalance' => $obeBalance,
            'defaultDate' => $start ? \Carbon\Carbon::parse($start)->subDay()->toDateString() : \Carbon\Carbon::parse(AccountingSettings::fyStart())->subDay()->toDateString(),
            'booksStart' => $start,
        ]);
    }

    public function store(Request $request)
    {
        $v = $request->validate([
            'date' => 'required|date|before_or_equal:today',
            'rows' => 'required|array|min:1',
            'rows.*.account_id' => 'nullable|integer|exists:chart_of_accounts,id',
            'rows.*.party_id' => 'nullable|integer|exists:parties,id',
            'rows.*.debit' => 'nullable|numeric|min:0',
            'rows.*.credit' => 'nullable|numeric|min:0',
            'rows.*.note' => 'nullable|string|max:150',
        ]);
        $rows = collect($v['rows'])->filter(fn ($r) => !empty($r['account_id']) && (round((float) ($r['debit'] ?? 0), 2) > 0 || round((float) ($r['credit'] ?? 0), 2) > 0))->values();
        if ($rows->isEmpty()) {
            return back()->withInput()->with('error', 'Enter at least one account with a debit or credit amount.');
        }
        try {
            $n = DB::transaction(function () use ($rows, $v) {
                $obe = $this->engine->openingBalanceEquityAccount();
                foreach ($rows as $i => $r) {
                    $dr = round((float) ($r['debit'] ?? 0), 2);
                    $cr = round((float) ($r['credit'] ?? 0), 2);
                    if ($dr > 0 && $cr > 0) {
                        throw new Exception('Row ' . ($i + 1) . ': enter a debit or a credit, not both.');
                    }
                    $acc = ChartOfAccount::findOrFail($r['account_id']);
                    $party = !empty($r['party_id']) ? Party::find($r['party_id']) : null;
                    $desc = 'Opening balance: ' . $acc->account_code . ' ' . $acc->name . ($party ? ' - ' . $party->name : '') . (!empty($r['note']) ? ' (' . $r['note'] . ')' : '');
                    $amt = $dr ?: $cr;
                    $this->engine->postJournal([
                        'transaction_date' => $v['date'],
                        'transaction_type' => 'opening_balance',
                        'reference_type' => 'OpeningBalance',
                        'description' => $desc,
                        'entry_type' => 'auto',
                    ], [
                        ['account_id' => $acc->id, 'party_id' => $party?->id, 'debit' => $dr, 'credit' => $cr, 'description' => $desc],
                        ['account_id' => $obe->id, 'party_id' => null, 'debit' => $cr ? $amt : 0, 'credit' => $dr ? $amt : 0, 'description' => $desc],
                    ]);
                }
                return $rows->count();
            });
        } catch (Exception $e) {
            return back()->withInput()->with('error', $e->getMessage());
        }
        return redirect()->route('admin.accounting.opening_balances.index')->with('success', "{$n} opening balance(s) posted.");
    }

    public function cancel(Request $request, $id)
    {
        $t = AccountingTransaction::where('transaction_type', 'opening_balance')->where('status', 'posted')->findOrFail($id);
        try {
            $this->engine->reverseTransaction($t, 'Opening balance removed: ' . (mb_substr(trim((string) $request->input('reason')), 0, 300) ?: 'entered by mistake'), true, \Carbon\Carbon::parse($t->transaction_date)->toDateString());
        } catch (Exception $e) {
            return back()->with('error', 'Could not remove it: ' . $e->getMessage());
        }
        return back()->with('success', "Opening balance {$t->transaction_number} removed (reversed).");
    }
}
