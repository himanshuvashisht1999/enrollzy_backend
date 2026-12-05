@extends('admin.layouts.master')

@section('title', 'Listing Emails')

@php use App\Support\Listings\OwnerFields as F; @endphp

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold">Listing Emails</h4>
        <p class="text-muted mb-0">Emails telling institutions their page is on Enrollzy and inviting them to claim it. Send one from <b>Organisations</b> (envelope button) or an organisation's <b>Campuses</b> page.</p>
    </div>
    <div class="d-flex gap-2">
        <a href="{{ route('listing-invites.templates') }}" class="btn btn-light border"><i class="fas fa-pen me-1"></i> Email texts</a>
        <a href="{{ route('admin.organisations.index') }}" class="btn btn-primary"><i class="fas fa-university me-1"></i> Organisations</a>
    </div>
</div>

<div class="row g-3 mb-3">
    @foreach([['Sent today', $today, 'primary'], ['Sent in total', $counts['sent'] ?? 0, 'success'], ['Claimed after our email', $claimed, 'info'], ['Failed', $counts['failed'] ?? 0, 'danger'], ['Unsubscribed', $optouts, 'secondary']] as [$label, $n, $tone])
        <div class="col-6 col-md"><div class="card border-0 shadow-sm rounded-4"><div class="card-body py-3">
            <div class="small text-muted">{{ $label }}</div><div class="fs-4 fw-bold text-{{ $tone }}">{{ number_format($n) }}</div></div></div></div>
    @endforeach
</div>

<div class="d-flex flex-wrap gap-2 mb-3 align-items-center">
    @foreach(['' => 'All', 'sent' => 'Sent', 'failed' => 'Failed'] as $k => $label)
        <a href="{{ route('listing-invites.index', array_filter(['status' => $k, 'q' => $q])) }}" class="btn btn-sm {{ $status === $k ? 'btn-primary' : 'btn-light border' }}">{{ $label }}</a>
    @endforeach
    <form class="ms-auto d-flex gap-2" method="GET"><input type="hidden" name="status" value="{{ $status }}"><input type="search" name="q" value="{{ $q }}" class="form-control form-control-sm" placeholder="Institution, campus or email"><button class="btn btn-sm btn-light border">Search</button></form>
</div>

<div class="card border-0 shadow-sm rounded-4"><div class="table-responsive">
    <table class="table table-hover align-middle mb-0">
        <thead class="bg-light"><tr><th class="ps-4">Listing</th><th>Sent to</th><th>Status</th><th>When / by</th><th class="text-end pe-4"></th></tr></thead>
        <tbody>
        @forelse($rows as $r)
            <tr>
                <td class="ps-4"><span class="fw-semibold">{{ $r->org_name ?? 'Deleted organisation' }}</span>@if($r->campus_id)<span class="text-muted">, {{ $r->campus_name ?: $r->campus_city }}</span>@endif
                    <div class="small text-muted">{{ F::TYPES[$r->organisation_type_id ?? 0] ?? '' }} · {{ $r->campus_id ? 'campus' : 'whole institution' }}</div></td>
                <td>{{ $r->email }}<div class="small text-muted text-truncate" style="max-width:320px">{{ $r->subject }}</div></td>
                <td><span class="badge {{ $r->status === 'sent' ? 'bg-success' : ($r->status === 'failed' ? 'bg-danger' : 'bg-secondary') }}">{{ $r->status }}</span>@if($r->ai_used) <span class="badge bg-info-subtle text-info border">AI</span>@endif
                    @if($r->error)<div class="small text-danger text-truncate" style="max-width:220px" title="{{ $r->error }}">{{ $r->error }}</div>@endif</td>
                <td class="small">{{ date('d M Y, h:i A', strtotime($r->created_at)) }}<div class="text-muted">{{ $r->sender ?? 'staff' }}</div></td>
                <td class="text-end pe-4"><a href="{{ route('listing-invites.compose', array_filter(['o' => $r->organisation_id, 'c' => $r->campus_id])) }}" class="btn btn-sm btn-light border">Open</a></td>
            </tr>
        @empty
            <tr><td colspan="5" class="text-center text-muted py-5">No listing emails yet. Open <a href="{{ route('admin.organisations.index') }}">Organisations</a> and press the <i class="fas fa-envelope"></i> button on a listing.</td></tr>
        @endforelse
        </tbody>
    </table>
</div></div>
<div class="mt-3">{{ $rows->links() }}</div>
@endsection
