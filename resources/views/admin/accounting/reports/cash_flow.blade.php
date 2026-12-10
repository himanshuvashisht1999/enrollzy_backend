@extends('admin.layouts.master')

@section('title', 'Cash Flow')

@section('content')
{{-- 28 Nov 2026 (Phase 4): money in and out of bank / cash accounts, by activity --}}
<div class="container-fluid px-4 py-3">
    <a href="{{ route('admin.accounting.reports.index') }}" class="btn btn-outline-secondary btn-sm mb-2 d-print-none"><i class="fas fa-arrow-left me-1"></i> Back to Reports</a>
    <h3 class="fw-bold mb-1"><i class="fas fa-water text-info me-2"></i>Cash Flow</h3>
    <p class="text-muted small mb-3">Where the money in the bank and cash accounts came from and went, {{ \Carbon\Carbon::parse($fromDate)->format('d M Y') }} to {{ \Carbon\Carbon::parse($toDate)->format('d M Y') }}. Transfers between your own accounts are left out.</p>

    @include('admin.accounting.reports._period', ['route' => 'admin.accounting.reports.cash_flow'])

    @php $names = ['operating' => ['Running the business', 'Income received, expenses, salaries, taxes, customers and suppliers'], 'investing' => ['Investing', 'Buying or selling equipment and other fixed assets'], 'financing' => ['Financing', 'Capital and loans in, loan repayments and dividends out']]; @endphp
    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body p-4">
            <div class="d-flex justify-content-between bg-light rounded-3 p-3 mb-4"><strong>Money at the start</strong><strong>₹{{ number_format($report['opening_cash'], 2) }}</strong></div>
            @foreach($names as $g => [$title, $hint])
                <h6 class="fw-bold mb-0">{{ $title }}</h6>
                <p class="small text-muted mb-2">{{ $hint }}</p>
                <div class="table-responsive">
                    <table class="table table-sm small mb-4">
                        <thead class="table-light"><tr><th>Account</th><th class="text-end">In</th><th class="text-end">Out</th><th class="text-end">Net</th></tr></thead>
                        <tbody>
                            @forelse($report['groups'][$g]['rows'] as $r)
                                <tr>
                                    <td><a href="{{ route('admin.accounting.reports.general_ledger', ['account_id' => $r['account']->id, 'from_date' => $fromDate, 'to_date' => $toDate]) }}" class="text-decoration-none text-dark">{{ $r['account']->account_code }} {{ $r['account']->name }}</a></td>
                                    <td class="text-end text-success">{{ $r['in'] ? '₹' . number_format($r['in'], 2) : '' }}</td>
                                    <td class="text-end text-danger">{{ $r['out'] ? '₹' . number_format($r['out'], 2) : '' }}</td>
                                    <td class="text-end fw-bold">₹{{ number_format($r['net'], 2) }}</td>
                                </tr>
                            @empty
                                <tr><td colspan="4" class="text-muted">Nothing in this period.</td></tr>
                            @endforelse
                            <tr class="fw-bold border-top"><td>Net</td><td></td><td></td><td class="text-end {{ $report['groups'][$g]['net'] < 0 ? 'text-danger' : 'text-success' }}">₹{{ number_format($report['groups'][$g]['net'], 2) }}</td></tr>
                        </tbody>
                    </table>
                </div>
            @endforeach
            <div class="d-flex justify-content-between bg-light rounded-3 p-3 mb-2"><strong>Change in money</strong><strong>₹{{ number_format($report['net_change'], 2) }}</strong></div>
            <div class="d-flex justify-content-between bg-primary text-white rounded-3 p-3"><strong>Money at the end</strong><strong>₹{{ number_format($report['closing_cash'], 2) }}</strong></div>
            @if(abs($report['difference']) >= 0.01)
                <p class="small text-warning mt-2 mb-0">Note: ₹{{ number_format($report['difference'], 2) }} moved between bank / cash accounts and other entries that this report can't place (for example a bank account's opening balance).</p>
            @endif
        </div>
    </div>
</div>
@endsection
