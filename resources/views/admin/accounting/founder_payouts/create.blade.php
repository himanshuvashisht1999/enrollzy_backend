@extends('admin.layouts.master')

@section('title', $types[$type])

@section('content')
<div class="container-fluid px-4 py-3">
    <a href="{{ route('admin.accounting.founder_payouts.index') }}" class="btn btn-outline-secondary btn-sm mb-2"><i class="fas fa-arrow-left me-1"></i> Shareholders & Directors</a>
    <h3 class="fw-bold mb-3">{{ $types[$type] }}</h3>

    <ul class="nav nav-pills mb-3 flex-wrap">
        @foreach($types as $k => $label)
            <li class="nav-item"><a class="nav-link {{ $k === $type ? 'active' : '' }}" href="{{ route('admin.accounting.founder_payouts.create', ['type' => $k]) }}">{{ $label }}</a></li>
        @endforeach
    </ul>

    @if(session('error'))<div class="alert alert-danger"><i class="fas fa-exclamation-triangle me-1"></i> {{ session('error') }}</div>@endif
    @if($errors->any())<div class="alert alert-danger"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif
    @if(!$hasRegister)
        <div class="alert alert-warning">The shareholder register needs a database update first (db_changes_2026_11_28_shareholder_register.sql).</div>
    @elseif($type === 'founder_salary' && $people->isEmpty())
        <div class="alert alert-warning">No directors yet. Tick the directors in the <a href="{{ route('admin.accounting.founder_payouts.register') }}">Shareholder register</a> first.</div>
    @elseif($type === 'dividend_paid' && $people->isEmpty())
        <div class="alert alert-warning">No declared dividend is waiting to be paid.</div>
    @elseif($people->isEmpty())
        <div class="alert alert-warning">Nobody on the register yet. Fill in the <a href="{{ route('admin.accounting.founder_payouts.register') }}">Shareholder register</a> first.</div>
    @endif

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body p-4">
            <p class="text-muted small">
                @switch($type)
                    @case('founder_salary') Director salary is a company expense and only goes to people ticked as directors in the register. Enter the full (gross) salary and the income tax held back (TDS, section 192); the bank pays the rest. A board resolution should approve director pay. @break
                    @case('dividend_declared') A dividend can only be paid from profit and goes to every holder of the share class in proportion to the shares they hold (from the register). Profit available today: <strong>₹{{ number_format(max(0, $profit['available']), 2) }}</strong>. This records the decision (board / shareholders); pay it with "Dividend paid" within 30 days. @break
                    @case('dividend_paid') Pays a dividend that was declared. Hold back 10% TDS (section 194) when the person's dividends this financial year pass ₹5,000; the bank pays the rest. @break
                    @case('loan_repaid') Gives back money a shareholder or director lent / advanced to the company (recorded through Funding as a loan or founder current account). Capital put in for shares can't be taken back this way. @break
                @endswitch
            </p>
            <form method="POST" action="{{ route('admin.accounting.founder_payouts.store') }}">
                @csrf
                <input type="hidden" name="type" value="{{ $type }}">
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Date <span class="text-danger">*</span></label>
                        <input type="date" name="date" class="form-control" value="{{ old('date', now()->toDateString()) }}" max="{{ now()->toDateString() }}" required>
                    </div>

                    @if($type === 'dividend_declared')
                        <div class="col-md-4">
                            <label class="form-label fw-bold">Share class <span class="text-danger">*</span></label>
                            <select name="share_class" id="ezClass" class="form-select" required>
                                @foreach($classes as $k => $label)
                                    <option value="{{ $k }}" {{ old('share_class', 'equity') === $k ? 'selected' : '' }}>{{ $label }}</option>
                                @endforeach
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-bold">Total dividend <span class="text-danger">*</span></label>
                            <input type="number" step="0.01" min="0.01" name="total" id="ezTotal" class="form-control" value="{{ old('total') }}" required>
                        </div>
                        <div class="col-12">
                            <label class="form-label fw-bold">Split by shares held</label>
                            <div class="table-responsive">
                                <table class="table table-sm align-middle small mb-0">
                                    <thead class="table-light"><tr><th>Shareholder</th><th class="text-end">Shares</th><th class="text-end">Holding</th><th class="text-end">Dividend</th></tr></thead>
                                    <tbody id="ezSplit"></tbody>
                                </table>
                            </div>
                            <small class="text-muted" id="ezPerShare"></small>
                        </div>
                    @else
                        <div class="col-md-4">
                            <label class="form-label fw-bold">{{ $type === 'founder_salary' ? 'Director' : 'Shareholder / director' }} <span class="text-danger">*</span></label>
                            <select name="party_id" id="ezParty" class="form-select" required>
                                <option value="">Select</option>
                                @foreach($people as $p)
                                    <option value="{{ $p->id }}" {{ (string) old('party_id') === (string) $p->id ? 'selected' : '' }}>{{ $p->name }}</option>
                                @endforeach
                            </select>
                            @if($type === 'dividend_paid')
                                <small class="text-muted" id="ezDue"></small>
                            @endif
                        </div>
                        @if($type === 'loan_repaid')
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Loan / advance account <span class="text-danger">*</span></label>
                                <select name="account_id" id="ezLoanAcc" class="form-select" required>
                                    @foreach($loanAccounts as $a)
                                        <option value="{{ $a->id }}" {{ (string) old('account_id') === (string) $a->id ? 'selected' : '' }}>{{ $a->account_code }} {{ $a->name }}</option>
                                    @endforeach
                                </select>
                                <small class="text-muted" id="ezOwed"></small>
                            </div>
                        @endif
                        @if($type === 'founder_salary')
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Salary for (month) <span class="text-danger">*</span></label>
                                <input type="text" name="period" class="form-control" value="{{ old('period', now()->format('M Y')) }}" maxlength="40" required>
                            </div>
                        @endif
                        <div class="col-md-4">
                            <label class="form-label fw-bold">{{ $type === 'loan_repaid' ? 'Amount repaid' : 'Gross amount' }} <span class="text-danger">*</span></label>
                            <input type="number" step="0.01" min="0.01" name="amount" id="ezAmount" class="form-control" value="{{ old('amount') }}" required>
                        </div>
                        @if($type !== 'loan_repaid')
                            <div class="col-md-4">
                                <label class="form-label fw-bold">Tax held back (TDS)</label>
                                <div class="input-group">
                                    <input type="number" step="0.01" min="0" name="tds" id="ezTds" class="form-control" value="{{ old('tds', 0) }}">
                                    @if($type === 'dividend_paid')<button type="button" class="btn btn-outline-secondary" id="ezTds10">10%</button>@endif
                                </div>
                                <small class="text-muted">Paid from the bank: ₹<span id="ezNet">0.00</span></small>
                            </div>
                        @endif
                        <div class="col-md-4">
                            <label class="form-label fw-bold">Paid from <span class="text-danger">*</span></label>
                            <select name="bank_account_id" class="form-select" required>
                                @foreach($banks as $b)
                                    <option value="{{ $b->id }}" {{ (string) old('bank_account_id') === (string) $b->id ? 'selected' : '' }}>{{ $b->account_name }} (₹{{ number_format($b->current_balance, 2) }})</option>
                                @endforeach
                            </select>
                        </div>
                    @endif
                    <div class="col-md-8">
                        <label class="form-label fw-bold">Note</label>
                        <input type="text" name="note" class="form-control" maxlength="200" value="{{ old('note') }}" placeholder="e.g. board resolution date / reference">
                    </div>
                </div>
                <div class="d-flex justify-content-end gap-2 mt-4">
                    <a href="{{ route('admin.accounting.founder_payouts.index') }}" class="btn btn-secondary">Cancel</a>
                    <button type="submit" class="btn btn-primary" onclick="return confirm('Save and post this entry to the books?');"><i class="fas fa-check me-1"></i> Save & post</button>
                </div>
            </form>
        </div>
    </div>
</div>
<script>
(function () {
    var due = @json($dividendDue), owed = @json($owed);
    function n(v) { return parseFloat(v) || 0; }
    function fmt(v) { return v.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 }); }
    var holders = {!! json_encode($holders, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_AMP | JSON_HEX_QUOT) !!}, cls = document.getElementById('ezClass'), tot = document.getElementById('ezTotal');
    function esc(t) { var d = document.createElement('div'); d.textContent = t; return d.innerHTML; }
    function split() {
        var body = document.getElementById('ezSplit'); if (!body) return;
        var list = holders[cls.value] || [], sum = list.reduce(function (a, h) { return a + h.shares; }, 0), total = n(tot.value), rows = '', given = 0;
        if (!list.length) { body.innerHTML = '<tr><td colspan="4" class="text-muted">No one holds these shares in the register yet.</td></tr>'; document.getElementById('ezPerShare').textContent = ''; return; }
        var amounts = list.map(function (h) { var a = Math.floor(total * h.shares / sum * 100) / 100; given += a; return a; });
        amounts[0] = Math.round((amounts[0] + total - given) * 100) / 100;
        list.forEach(function (h, i) { rows += '<tr><td>' + esc(h.name) + '</td><td class="text-end">' + h.shares.toLocaleString('en-IN') + '</td><td class="text-end">' + (h.shares * 100 / sum).toFixed(2) + '%</td><td class="text-end fw-bold">₹' + fmt(amounts[i]) + '</td></tr>'; });
        body.innerHTML = rows;
        document.getElementById('ezPerShare').textContent = total > 0 ? 'About ₹' + (total / sum).toFixed(4) + ' per share. Paise left over from rounding go to the largest holder.' : '';
    }
    if (cls && tot) { cls.addEventListener('change', split); tot.addEventListener('input', split); split(); }
    var amt = document.getElementById('ezAmount'), tds = document.getElementById('ezTds'), net = document.getElementById('ezNet');
    function upd() { if (net) net.textContent = fmt(Math.max(0, n(amt && amt.value) - n(tds && tds.value))); }
    [amt, tds].forEach(function (e) { if (e) e.addEventListener('input', upd); }); upd();
    var b10 = document.getElementById('ezTds10');
    if (b10) b10.addEventListener('click', function () { tds.value = (Math.round(n(amt.value) * 10) / 100).toFixed(2); upd(); });
    var party = document.getElementById('ezParty'), dueEl = document.getElementById('ezDue'), loan = document.getElementById('ezLoanAcc'), owedEl = document.getElementById('ezOwed');
    function info() {
        var p = party ? party.value : '';
        if (dueEl) dueEl.textContent = p ? 'Declared and unpaid: ₹' + fmt(n(due[p])) : '';
        if (owedEl) owedEl.textContent = p ? 'Company owes on this account: ₹' + fmt(n((owed[p] || {})[loan.value])) : '';
    }
    [party, loan].forEach(function (e) { if (e) e.addEventListener('change', info); }); info();
})();
</script>
@endsection
