@extends('admin.layouts.master')

@section('title', 'Shareholder & Director Payouts')

@section('content')
{{-- 28 Nov 2026: money from the company to its shareholders and directors: director salary, dividends (split by shares), loan repayments --}}
<div class="container-fluid px-4 py-3">
    <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-4">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-user-tie text-warning me-2"></i>Shareholder & Director Payouts</h3>
            <p class="text-muted small mb-0">In a private limited company only two roles matter: <strong>shareholders</strong> (dividends, always split by shares held) and <strong>directors</strong> (director salary). There are no "withdrawals"; a loan someone gave the company can be repaid. Expense refunds go through Expenses.</p>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="{{ route('admin.accounting.founder_payouts.create', ['type' => 'founder_salary']) }}" class="btn btn-primary btn-sm"><i class="fas fa-money-check me-1"></i> Pay salary</a>
            <a href="{{ route('admin.accounting.founder_payouts.create', ['type' => 'dividend_declared']) }}" class="btn btn-outline-success btn-sm"><i class="fas fa-gavel me-1"></i> Declare dividend</a>
            <a href="{{ route('admin.accounting.founder_payouts.create', ['type' => 'dividend_paid']) }}" class="btn btn-outline-success btn-sm"><i class="fas fa-hand-holding-usd me-1"></i> Pay dividend</a>
            <a href="{{ route('admin.accounting.founder_payouts.create', ['type' => 'loan_repaid']) }}" class="btn btn-outline-dark btn-sm"><i class="fas fa-undo me-1"></i> Repay loan</a>
            <a href="{{ route('admin.accounting.founder_payouts.register') }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-id-card me-1"></i> Shareholder register</a>
            <a href="{{ route('admin.accounting.funding.create') }}" class="btn btn-outline-warning btn-sm"><i class="fas fa-plus me-1"></i> Money in (Funding)</a>
        </div>
    </div>

    @if(session('success'))<div class="alert alert-success"><i class="fas fa-check-circle me-1"></i> {{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-danger"><i class="fas fa-exclamation-triangle me-1"></i> {{ session('error') }}</div>@endif

    <div class="alert alert-light border small mb-4">
        <i class="fas fa-chart-line text-success me-1"></i>
        <strong>Profit available for dividend today:</strong> ₹{{ number_format(max(0, $profit['available']), 2) }}
        <span class="text-muted">(profit to date ₹{{ number_format($profit['profit_to_date'], 2) }}{{ $profit['retained'] ? ', retained earnings / dividends ₹' . number_format($profit['retained'], 2) : '' }})</span>.
        Enter the year's income tax before declaring a dividend. Please check salary and dividend amounts with your CA.
    </div>

    @if(!$hasRegister)<div class="alert alert-warning small">The shareholder register needs a database update first (db_changes_2026_11_28_shareholder_register.sql).</div>@endif
    <h6 class="fw-bold text-uppercase text-muted small mb-3">Shareholders & directors ({{ $fyLabel }})</h6>
    <div class="row g-3 mb-4">
        @forelse($summary as $s)
            <div class="col-md-6 col-xl-4">
                <div class="card border-0 shadow-sm rounded-3 h-100">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <div>
                                <h6 class="fw-bold mb-1">{{ $s['party']->name }}</h6>
                                @if($s['director'])<span class="badge bg-primary">Director{{ $s['party']->din ? ' · DIN ' . $s['party']->din : '' }}</span>@endif
                                @if($s['shares'] > 0)<span class="badge bg-success">{{ number_format($s['shares']) }} {{ $s['class'] === 'preference' ? 'preference' : 'equity' }} shares · {{ $s['percent'] }}%</span>@endif
                            </div>
                            <a href="{{ route('admin.accounting.reports.party_statement', ['party_id' => $s['party']->id]) }}" class="small">Statement</a>
                        </div>
                        <table class="table table-sm table-borderless small mb-0">
                            <tr><td class="text-muted">Capital put in (Funding)</td><td class="text-end fw-bold">₹{{ number_format($s['capital'], 2) }}</td></tr>
                            <tr><td class="text-muted">Loans / advances owed to them</td><td class="text-end fw-bold">₹{{ number_format($s['loans'], 2) }}</td></tr>
                            <tr><td class="text-muted">Dividend declared, unpaid</td><td class="text-end fw-bold">₹{{ number_format($s['dividend_due'], 2) }}</td></tr>
                            <tr><td class="text-muted">Salary this year (gross)</td><td class="text-end">₹{{ number_format($s['salary_fy'], 2) }}</td></tr>
                            <tr><td class="text-muted">Dividend paid this year (gross)</td><td class="text-end">₹{{ number_format($s['dividend_fy'], 2) }}</td></tr>
                        </table>
                    </div>
                </div>
            </div>
        @empty
            <div class="col-12"><div class="alert alert-warning mb-0">Nobody on the register yet. Add each shareholder in <a href="{{ route('admin.accounting.parties.create') }}">Parties Directory</a> (type "Founder (shareholder)" or "Investor (shareholder)"), then fill in their shares and tick the directors in the <a href="{{ route('admin.accounting.founder_payouts.register') }}">Shareholder register</a>.</div></div>
        @endforelse
    </div>

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <h6 class="fw-bold mb-0">Entries</h6>
                <div class="btn-group btn-group-sm flex-wrap">
                    <a href="{{ route('admin.accounting.founder_payouts.index') }}" class="btn btn-outline-secondary {{ !request('type') ? 'active' : '' }}">All</a>
                    @foreach($types as $k => $label)
                        <a href="{{ route('admin.accounting.founder_payouts.index', ['type' => $k]) }}" class="btn btn-outline-secondary {{ request('type') === $k ? 'active' : '' }}">{{ $label }}</a>
                    @endforeach
                </div>
            </div>
            <div class="table-responsive">
                <table class="table table-hover align-middle small">
                    <thead class="table-light">
                        <tr><th>Date</th><th>Number</th><th>Type</th><th>Details</th><th class="text-end">Amount</th><th>Status</th><th></th></tr>
                    </thead>
                    <tbody>
                        @forelse($transactions as $t)
                            @php $je = $t->journalEntries->first(); @endphp
                            <tr>
                                <td class="text-nowrap">{{ \Carbon\Carbon::parse($t->transaction_date)->format('d M Y') }}</td>
                                <td class="font-monospace">@if($je)<a href="{{ route('admin.accounting.journals.show', $je->id) }}">{{ $t->transaction_number }}</a>@else{{ $t->transaction_number }}@endif</td>
                                <td>{{ $types[$t->transaction_type] ?? $t->transaction_type }}</td>
                                <td>{{ $t->description }}</td>
                                <td class="text-end fw-bold">₹{{ number_format($t->total_amount, 2) }}</td>
                                <td><span class="badge {{ $t->status === 'posted' ? 'bg-success' : 'bg-secondary' }}">{{ $t->status === 'reversed' ? 'cancelled' : $t->status }}</span></td>
                                <td class="text-end">
                                    @if($t->status === 'posted')
                                        @include('admin.accounting.partials._cancel_delete', ['deleteUrl' => null, 'cancelUrl' => route('admin.accounting.founder_payouts.cancel', $t->id)])
                                    @endif
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="7" class="text-center text-muted py-4">No payouts yet.</td></tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
            {{ $transactions->links() }}
        </div>
    </div>
</div>
@endsection
