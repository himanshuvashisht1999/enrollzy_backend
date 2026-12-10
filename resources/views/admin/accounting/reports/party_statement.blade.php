@extends('admin.layouts.master')

@section('title', 'Party Statement')

@section('content')
{{-- 28 Nov 2026 (Phase 4): everything with one customer, vendor, founder, investor or employee --}}
<div class="container-fluid px-4 py-3">
    <a href="{{ route('admin.accounting.reports.index') }}" class="btn btn-outline-secondary btn-sm mb-2 d-print-none"><i class="fas fa-arrow-left me-1"></i> Back to Reports</a>
    <h3 class="fw-bold mb-1"><i class="fas fa-file-alt text-success me-2"></i>Party Statement{{ $report ? ': ' . $report['party']->name : '' }}</h3>
    <p class="text-muted small mb-3">Everything billed, received, paid and owed with one customer, supplier, founder, investor or employee.</p>

    @php ob_start(); @endphp
        <div class="col-md-4">
            <label class="form-label small fw-bold">Party</label>
            <select name="party_id" class="form-select" required>
                <option value="">Select a party</option>
                @foreach($parties as $p)
                    <option value="{{ $p->id }}" {{ (int) $partyId === $p->id ? 'selected' : '' }}>{{ $p->name }} ({{ $p->party_type }})</option>
                @endforeach
            </select>
        </div>
    @php $psFields = ob_get_clean(); @endphp
    @include('admin.accounting.reports._period', ['route' => 'admin.accounting.reports.party_statement', 'extra' => $partyId ? ['party_id' => $partyId] : [], 'fieldsHtml' => $psFields])

    @if($report)
        <div class="card border-0 shadow-sm rounded-3">
            <div class="card-body">
                <p class="small text-muted mb-2">Balance shows {{ $report['they_owe'] ? 'what they owe the company' : 'what the company owes them' }} (a minus amount means the other way round).</p>
                <div class="table-responsive">
                    <table class="table table-sm table-hover align-middle small mb-0">
                        <thead class="table-light"><tr><th>Date</th><th>Entry</th><th>Account</th><th>Description</th><th class="text-end">Debit</th><th class="text-end">Credit</th><th class="text-end">Balance</th></tr></thead>
                        <tbody>
                            <tr class="table-light"><td colspan="6" class="fw-bold">Opening balance ({{ \Carbon\Carbon::parse($fromDate)->format('d M Y') }})</td><td class="text-end fw-bold">₹{{ number_format($report['opening_balance'], 2) }}</td></tr>
                            @forelse($report['rows'] as $r)
                                <tr>
                                    <td class="text-nowrap">{{ optional($r['line']->journalEntry->journal_date)->format('d M Y') }}</td>
                                    <td><a href="{{ route('admin.accounting.journals.show', $r['line']->journal_entry_id) }}" class="font-monospace">{{ $r['line']->journalEntry->journal_number }}</a></td>
                                    <td>{{ $r['line']->account->name ?? '' }}</td>
                                    <td>{{ $r['line']->description }}</td>
                                    <td class="text-end">{{ $r['debit'] > 0 ? '₹' . number_format($r['debit'], 2) : '' }}</td>
                                    <td class="text-end">{{ $r['credit'] > 0 ? '₹' . number_format($r['credit'], 2) : '' }}</td>
                                    <td class="text-end fw-bold">₹{{ number_format($r['balance'], 2) }}</td>
                                </tr>
                            @empty
                                <tr><td colspan="7" class="text-center text-muted py-3">No entries in this period.</td></tr>
                            @endforelse
                        </tbody>
                        <tfoot class="table-light fw-bold">
                            <tr><td colspan="4" class="text-end">Totals / closing balance</td><td class="text-end">₹{{ number_format($report['total_debit'], 2) }}</td><td class="text-end">₹{{ number_format($report['total_credit'], 2) }}</td><td class="text-end text-primary">₹{{ number_format($report['closing_balance'], 2) }}</td></tr>
                        </tfoot>
                    </table>
                </div>
            </div>
        </div>
    @else
        <div class="alert alert-light border">Pick a party to see the statement.</div>
    @endif
</div>
@endsection
