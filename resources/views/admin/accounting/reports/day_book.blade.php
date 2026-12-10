@extends('admin.layouts.master')

@section('title', 'Day Book')

@section('content')
{{-- 28 Nov 2026 (Phase 4): every entry in the period with its lines --}}
<div class="container-fluid px-4 py-3">
    <a href="{{ route('admin.accounting.reports.index') }}" class="btn btn-outline-secondary btn-sm mb-2 d-print-none"><i class="fas fa-arrow-left me-1"></i> Back to Reports</a>
    <h3 class="fw-bold mb-1"><i class="fas fa-calendar-alt text-primary me-2"></i>Day Book</h3>
    <p class="text-muted small mb-3">Every entry from {{ \Carbon\Carbon::parse($fromDate)->format('d M Y') }} to {{ \Carbon\Carbon::parse($toDate)->format('d M Y') }}, oldest first. Cancelled entries show with their reversal.</p>

    @include('admin.accounting.reports._period', ['route' => 'admin.accounting.reports.day_book'])

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-sm align-middle small mb-0">
                    <thead class="table-light">
                        <tr><th>Date</th><th>Entry</th><th>Account</th><th>Party</th><th class="text-end">Debit</th><th class="text-end">Credit</th></tr>
                    </thead>
                    <tbody>
                        @forelse($entries as $je)
                            <tr class="table-group-divider">
                                <td class="text-nowrap fw-bold">{{ $je->journal_date->format('d M Y') }}</td>
                                <td colspan="5">
                                    <a href="{{ route('admin.accounting.journals.show', $je->id) }}" class="font-monospace fw-bold">{{ $je->journal_number }}</a>
                                    <span class="text-muted">{{ $je->description }}</span>
                                    @if($je->status === 'reversed')<span class="badge bg-secondary ms-1">cancelled</span>@endif
                                </td>
                            </tr>
                            @foreach($je->lines as $l)
                                <tr>
                                    <td></td><td></td>
                                    <td class="{{ $l->credit > 0 ? 'ps-4' : '' }}">{{ $l->account->account_code ?? '' }} {{ $l->account->name ?? '' }}</td>
                                    <td>{{ $l->party->name ?? '' }}</td>
                                    <td class="text-end">{{ $l->debit > 0 ? '₹' . number_format($l->debit, 2) : '' }}</td>
                                    <td class="text-end">{{ $l->credit > 0 ? '₹' . number_format($l->credit, 2) : '' }}</td>
                                </tr>
                            @endforeach
                        @empty
                            <tr><td colspan="6" class="text-center text-muted py-4">No entries in this period.</td></tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
            <div class="mt-3 d-print-none">{{ $entries->links() }}</div>
        </div>
    </div>
</div>
@endsection
