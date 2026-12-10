@extends('admin.layouts.master')

@section('title', 'Listing Claims')

@php use App\Models\ListingClaim as C; use App\Support\Listings\OwnerFields as F; @endphp

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold">Listing Claims</h4>
        <p class="text-muted mb-0">People claiming a university, college, coaching institute or school page (or one campus) on enrollzy.com/claim-your-institution. An approved claimant can see the listing's details and send changes.</p>
    </div>
    <a href="{{ route('listing-changes.index') }}" class="btn btn-light border">Owner change requests @if($openChanges)<span class="badge bg-warning text-dark">{{ $openChanges }}</span>@endif</a>
</div>

<div class="d-flex flex-wrap gap-2 mb-3 align-items-center">
    @foreach(C::STATUSES as $k => $label)
        <a href="{{ route('listing-claims.index', ['status' => $k]) }}" class="btn btn-sm {{ $status === $k ? 'btn-primary' : 'btn-light border' }}">{{ $label }} <span class="badge bg-white text-dark ms-1">{{ $counts[$k] ?? 0 }}</span></a>
    @endforeach
    <form class="ms-auto d-flex gap-2" method="GET"><input type="hidden" name="status" value="{{ $status }}"><input type="search" name="q" value="{{ $q }}" class="form-control form-control-sm" placeholder="Institution, name or email"><button class="btn btn-sm btn-light border">Search</button></form>
</div>

<div class="card border-0 shadow-sm rounded-4"><div class="table-responsive">
    <table class="table table-hover align-middle mb-0">
        <thead class="bg-light"><tr><th class="ps-4">Listing</th><th>Claimant</th><th>Email check</th><th>{{ $status === 'pending' ? 'Sent' : 'Decided' }}</th><th class="text-end pe-4"></th></tr></thead>
        <tbody>
        @forelse($claims as $c)
            <tr>
                <td class="ps-4"><span class="fw-semibold">{{ $c->label() }}</span>
                    <div class="small text-muted">{{ F::TYPES[$c->organisation->organisation_type_id ?? 0] ?? '' }} · {{ $c->campus_id ? 'one campus' : 'whole institution' }}</div></td>
                <td class="small"><span class="fw-semibold">{{ $c->claimant_name }}</span>, {{ $c->designation }}<div class="text-muted">{{ $c->phone }}</div></td>
                <td class="small">{{ $c->official_email }}
                    <div>@if($c->domain_match)<span class="badge bg-success-subtle text-success">domain matches website</span>@else<span class="badge bg-warning-subtle text-warning-emphasis">personal or other domain</span>@endif
                        @if($c->document)<span class="badge bg-info-subtle text-info-emphasis">proof attached</span>@endif</div></td>
                <td class="small text-nowrap">{{ ($status === 'pending' ? $c->created_at : ($c->reviewed_at ?? $c->updated_at))?->format('d M Y, h:i A') }}@if($c->reviewer)<div class="text-muted">{{ $c->reviewer->name }}</div>@endif</td>
                <td class="text-end pe-4"><a href="{{ route('listing-claims.show', $c) }}" class="btn btn-sm {{ $status === 'pending' ? 'btn-primary' : 'btn-light border' }}">{{ $status === 'pending' ? 'Review' : 'Open' }}</a></td>
            </tr>
        @empty
            <tr><td colspan="5" class="text-center text-muted py-5">Nothing here.</td></tr>
        @endforelse
        </tbody>
    </table>
</div></div>
<div class="mt-3">{{ $claims->links() }}</div>
@endsection
