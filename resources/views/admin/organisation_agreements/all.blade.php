@extends('admin.layouts.master')

@section('title', 'Agreements & MOUs')

@push('css')
<style>
    .ag-cards { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 12px; }
    @media (max-width: 992px) { .ag-cards { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
    .ag-card { display: block; background: #fff; border: 1px solid #e9ecef; border-radius: 14px; padding: 14px 16px; text-decoration: none; color: inherit; }
    .ag-card:hover, .ag-card.on { border-color: #0d6efd; box-shadow: 0 2px 10px rgba(13,110,253,.12); }
    .ag-card .n { font-size: 1.6rem; font-weight: 700; line-height: 1.1; } .ag-card .t { font-size: .78rem; color: #6c757d; text-transform: uppercase; font-weight: 600; }
    .ag-badge { font-size: .72rem; font-weight: 600; padding: 3px 9px; border-radius: 20px; white-space: nowrap; }
    .ag-active { background: #e6f6ec; color: #18794e; } .ag-draft, .ag-sent { background: #fff4e5; color: #9a5b00; }
    .ag-expired, .ag-terminated { background: #fde8e8; color: #b42318; }
    .ag-official { background: #1f2a44; color: #fff; font-size: .7rem; letter-spacing: .04em; padding: 3px 8px; border-radius: 6px; text-transform: uppercase; }
    .ag-table td { vertical-align: top; font-size: .88rem; }
</style>
@endpush

@section('content')
<div class="container-fluid">
    @php $q = fn ($extra) => route('admin.agreements.index', array_merge($filters, $extra)); $vw = $filters['view'] ?? ''; @endphp
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="mb-0 fw-bold">Agreements &amp; MOUs <span class="ag-official ms-2">Official use only</span></h4>
            <div class="text-muted small">MOUs and agreements with universities and institutions. To add one, open the university in Organisations and press "Agreements &amp; MOUs".</div>
        </div>
        <a href="{{ route('admin.organisations.index') }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-university me-1"></i> Organisations</a>
    </div>

    <div class="ag-cards mb-3">
        <a class="ag-card {{ $vw === '' ? 'on' : '' }}" href="{{ $q(['view' => null]) }}"><div class="n">{{ $counts['all'] }}</div><div class="t">All agreements</div></a>
        <a class="ag-card {{ $vw === 'active' ? 'on' : '' }}" href="{{ $q(['view' => 'active']) }}"><div class="n text-success">{{ $counts['active'] }}</div><div class="t">In force</div></a>
        <a class="ag-card {{ $vw === 'ending' ? 'on' : '' }}" href="{{ $q(['view' => 'ending']) }}"><div class="n text-warning">{{ $counts['ending'] }}</div><div class="t">Ending in 60 days</div></a>
        <a class="ag-card {{ $vw === 'ended' ? 'on' : '' }}" href="{{ $q(['view' => 'ended']) }}"><div class="n text-danger">{{ $counts['ended'] }}</div><div class="t">Ended</div></a>
        <div class="ag-card"><div class="n">{{ $counts['organisations'] }}</div><div class="t">Universities / institutions</div></div>
    </div>

    <form method="GET" class="card border-0 shadow-sm rounded-4 p-3 mb-3">
        <div class="row g-2 align-items-end">
            <div class="col-md-5"><label class="form-label small fw-bold text-muted">Search</label><input name="q" value="{{ $filters['q'] ?? '' }}" class="form-control form-control-sm" placeholder="University, title or reference"></div>
            <div class="col-md-3"><label class="form-label small fw-bold text-muted">Type</label>
                <select name="type" class="form-select form-select-sm"><option value="">All types</option>@foreach(\App\Models\OrganisationAgreement::TYPES as $k => $label)<option value="{{ $k }}" @selected(($filters['type'] ?? '') === $k)>{{ $label }}</option>@endforeach</select></div>
            <div class="col-md-2"><label class="form-label small fw-bold text-muted">Status</label>
                <select name="status" class="form-select form-select-sm"><option value="">Any</option>@foreach(\App\Models\OrganisationAgreement::STATUSES as $k => $label)<option value="{{ $k }}" @selected(($filters['status'] ?? '') === $k)>{{ $label }}</option>@endforeach</select></div>
            <div class="col-md-2">@if($vw)<input type="hidden" name="view" value="{{ $vw }}">@endif<button class="btn btn-primary btn-sm w-100">Filter</button></div>
        </div>
    </form>

    <div class="card border-0 shadow-sm rounded-4">
        <div class="table-responsive">
            <table class="table table-hover mb-0 ag-table">
                <thead class="table-light"><tr><th>University / institution</th><th>Agreement</th><th>Status</th><th>Valid</th><th>File</th></tr></thead>
                <tbody>
                @forelse($agreements as $a)
                    @php $st = $a->shownStatus(); $left = $a->daysLeft(); @endphp
                    <tr>
                        <td><a href="{{ route('admin.agreements.organisation', $a->organisation_id) }}" class="fw-semibold">{{ $a->organisation->name ?? 'Organisation #' . $a->organisation_id }}</a></td>
                        <td><div>{{ $a->title }}</div><div class="small text-muted">{{ $a->typeLabel() }}{{ $a->reference_no ? ' · Ref ' . $a->reference_no : '' }}</div></td>
                        <td><span class="ag-badge ag-{{ $st }}">{{ \App\Models\OrganisationAgreement::STATUSES[$st] ?? ucfirst($st) }}</span>
                            @if($st === 'active' && $left !== null && $left <= 60)<div class="small text-danger fw-semibold mt-1">Ends in {{ $left }} {{ \Illuminate\Support\Str::plural('day', $left) }}</div>@endif</td>
                        <td class="small text-nowrap">{{ $a->valid_from?->format('d M Y') ?: '—' }} – {{ $a->valid_until?->format('d M Y') ?: 'no end date' }}</td>
                        <td class="small text-nowrap">@if($a->file_path)<a href="{{ route('admin.agreements.file', $a->id) }}" target="_blank" rel="noopener"><i class="fas fa-file-alt me-1"></i>Open</a>@else — @endif</td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="text-center text-muted py-5">No agreements match these filters.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
        @if($agreements->hasPages())<div class="p-3">{{ $agreements->links('pagination::bootstrap-5') }}</div>@endif
    </div>
</div>
@endsection
