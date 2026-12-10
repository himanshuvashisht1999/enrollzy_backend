<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\JournalEntryLine;
use App\Models\Accounting\Party;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PartyController extends Controller
{
    public function index(Request $request)
    {
        $query = Party::query()->with('vendorType');

        if ($request->filled('type')) {
            $type = $request->type;
            if ($type === 'customer') $query->where('is_customer', true);
            elseif ($type === 'vendor') $query->where('is_vendor', true);
            elseif ($type === 'founder') $query->where('is_founder', true);
            elseif ($type === 'investor') $query->where('is_investor', true);
            elseif ($type === 'employee') $query->where('is_employee', true);
        }

        // 29 Nov 2026: Vendor Types filter on the vendor list
        if ($request->filled('vendor_type')) {
            $query->where('vendor_type_id', (int) $request->vendor_type);
        }

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('name', 'like', "%{$s}%")
                  ->orWhere('email', 'like', "%{$s}%")
                  ->orWhere('phone', 'like', "%{$s}%")
                  ->orWhere('gstin', 'like', "%{$s}%")
                  ->orWhere('pan', 'like', "%{$s}%");
            });
        }

        $parties = $query->orderBy('name', 'asc')->paginate(20)->withQueryString(); // keeps the type filter on page 2+

        $vendorTypes = \App\Models\Accounting\VendorType::options();

        return view('admin.accounting.parties.index', compact('parties', 'vendorTypes'));
    }

    public function create()
    {
        return view('admin.accounting.parties.create', ['vendorTypes' => \App\Models\Accounting\VendorType::options()]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'legal_name' => 'nullable|string|max:255',
            'party_type' => 'required|in:customer,vendor,investor,founder,employee',
            'vendor_type_id' => 'nullable|integer|exists:vendor_types,id',
            'phone' => 'nullable|string|max:50',
            'email' => 'nullable|email|max:255',
            'gstin' => 'nullable|string|max:50',
            'pan' => 'nullable|string|max:50',
            'billing_address' => 'nullable|string',
            'shipping_address' => 'nullable|string',
            'state' => 'nullable|string|max:100',
            'state_code' => 'nullable|string|max:10',
            'is_customer' => 'sometimes|boolean',
            'is_vendor' => 'sometimes|boolean',
            'is_investor' => 'sometimes|boolean',
            'is_founder' => 'sometimes|boolean',
            'is_employee' => 'sometimes|boolean',
            'opening_balance' => 'nullable|numeric',
        ]);

        // Auto flags based on party_type if not checked
        $validated['is_customer'] = $request->has('is_customer') || $validated['party_type'] === 'customer';
        $validated['is_vendor'] = $request->has('is_vendor') || $validated['party_type'] === 'vendor';
        $validated['is_investor'] = $request->has('is_investor') || $validated['party_type'] === 'investor';
        $validated['is_founder'] = $request->has('is_founder') || $validated['party_type'] === 'founder';
        $validated['is_employee'] = $request->has('is_employee') || $validated['party_type'] === 'employee';
        $validated['opening_balance'] = round((float) ($validated['opening_balance'] ?? 0), 2);
        $validated['current_balance'] = 0; // the opening amount is posted through the ledger below (24 Nov 2026)
        $validated['status'] = 'active';

        // 24 Nov 2026: an opening balance becomes a journal (customer: Dr Receivables, vendor: Cr Payables, against
        // Opening Balance Equity), so the receivable / payable accounts match the party balances
        $opening = $validated['opening_balance'];
        $control = null;
        if ($opening != 0) {
            if ($validated['is_customer']) {
                $control = \App\Models\Accounting\ChartOfAccount::where('account_code', '1130')->first();
            } elseif ($validated['is_vendor']) {
                $control = \App\Models\Accounting\ChartOfAccount::where('account_code', '2110')->first();
            } else {
                return back()->withInput()->with('error', 'An opening balance can only be entered for a customer (amount they owe) or a vendor (amount we owe). Record founder / investor money under Funding.');
            }
            if (!$control) {
                return back()->withInput()->with('error', 'The Receivables (1130) / Payables (2110) account is missing from the chart of accounts.');
            }
        }

        try {
            $party = null;
            DB::transaction(function () use ($validated, $opening, $control, &$party) {
                $party = Party::create($validated);
                if ($control) {
                    app(\App\Services\Accounting\AccountingEngineService::class)
                        ->postOpeningBalance($control->id, $party->id, $opening, "Opening balance of {$party->name}");
                }
            });
        } catch (\Exception $e) {
            return back()->withInput()->with('error', 'Party not saved: ' . $e->getMessage());
        }

        // 29 Nov 2026: opened from the bill / expense form: go back there with the new party picked
        $back = ['bill' => 'admin.accounting.bills.create', 'expense' => 'admin.accounting.expenses.create'][$request->input('return')] ?? null;
        if ($back && isset($party)) {
            return redirect()->route($back, ['party_id' => $party->id])->with('success', "{$party->name} added. Continue with the form.");
        }

        // 29 Nov 2026: opened from Vendors: back to the vendor list
        if ($request->input('return') === 'vendors') {
            return redirect()->route('admin.accounting.parties.index', ['type' => 'vendor'])->with('success', 'Vendor added.');
        }

        return redirect()->route('admin.accounting.parties.index')
            ->with('success', 'Party created successfully.');
    }

    public function show($id)
    {
        $party = Party::with(['salesInvoices', 'vendorBills', 'fundingRecords'])->findOrFail($id);

        $ledgerLines = JournalEntryLine::with(['journalEntry', 'account'])
            ->where('party_id', $party->id)
            ->whereHas('journalEntry', function ($q) {
                $q->whereIn('status', ['posted', 'reversed']); // a reversed entry and its reversal both stay, so they net to zero
            })
            ->join('journal_entries', 'journal_entries.id', '=', 'journal_entry_lines.journal_entry_id')
            ->orderBy('journal_entries.journal_date', 'desc')
            ->select('journal_entry_lines.*')
            ->take(50)
            ->get();

        return view('admin.accounting.parties.show', compact('party', 'ledgerLines'));
    }

    public function edit($id)
    {
        $party = Party::findOrFail($id);
        return view('admin.accounting.parties.edit', ['party' => $party, 'vendorTypes' => \App\Models\Accounting\VendorType::options()]);
    }

    public function update(Request $request, $id)
    {
        $party = Party::findOrFail($id);

        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'legal_name' => 'nullable|string|max:255',
            'party_type' => 'required|in:customer,vendor,investor,founder,employee',
            'vendor_type_id' => 'nullable|integer|exists:vendor_types,id',
            'phone' => 'nullable|string|max:50',
            'email' => 'nullable|email|max:255',
            'gstin' => 'nullable|string|max:50',
            'pan' => 'nullable|string|max:50',
            'billing_address' => 'nullable|string',
            'shipping_address' => 'nullable|string',
            'state' => 'nullable|string|max:100',
            'state_code' => 'nullable|string|max:10',
            'is_customer' => 'sometimes|boolean',
            'is_vendor' => 'sometimes|boolean',
            'is_investor' => 'sometimes|boolean',
            'is_founder' => 'sometimes|boolean',
            'is_employee' => 'sometimes|boolean',
            'status' => 'required|in:active,inactive',
        ]);

        $validated['is_customer'] = $request->has('is_customer');
        $validated['is_vendor'] = $request->has('is_vendor');
        $validated['is_investor'] = $request->has('is_investor');
        $validated['is_founder'] = $request->has('is_founder');
        $validated['is_employee'] = $request->has('is_employee');

        // 24 Nov 2026: once a party has postings, don't change the flags that decide which way its balance counts
        // (customer = debit balance, vendor / investor / founder = credit balance)
        $side = fn ($p) => !empty($p['is_customer']) ? 'debit' : ((!empty($p['is_vendor']) || !empty($p['is_investor']) || !empty($p['is_founder'])) ? 'credit' : 'debit');
        if ($side($party->getAttributes()) !== $side($validated) && JournalEntryLine::where('party_id', $party->id)->exists()) {
            return back()->withInput()->with('error', "{$party->name} already has postings, so the customer / vendor / investor / founder ticks that decide how its balance is counted can't be changed. Create a new party for the other role.");
        }

        $party->update($validated);

        if ($request->input('return') === 'vendors') {
            return redirect()->route('admin.accounting.parties.index', ['type' => 'vendor'])->with('success', "{$party->name} updated.");
        }

        return redirect()->route('admin.accounting.parties.index')
            ->with('success', 'Party updated successfully.');
    }

    public function destroy($id)
    {
        $party = Party::findOrFail($id);

        if ($party->salesInvoices()->count() > 0 || $party->vendorBills()->count() > 0 || JournalEntryLine::where('party_id', $party->id)->exists()) {
            return redirect()->back()->with('error', 'Cannot delete party with existing financial transactions. You can set status to inactive.');
        }

        $party->delete();

        return redirect()->route('admin.accounting.parties.index')
            ->with('success', 'Party deleted successfully.');
    }
}
