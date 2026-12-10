@extends('admin.layouts.master')

@section('title', 'Owner Change Requests')

@php use App\Models\ListingChangeRequest as R; use App\Support\Listings\Approvals; @endphp

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold">Owner Change Requests</h4>
        <p class="text-muted mb-0">Changes sent by verified owners of a university, college, coaching institute or school (or one campus). Nothing changes on the website until you apply it here.</p>
    </div>
    <a href="{{ route('listing-claims.index') }}" class="btn btn-light border">Listing claims</a>
</div>

<div class="d-flex flex-wrap gap-2 mb-3">
    @foreach(R::STATUSES as $k => $label)
        <a href="{{ route('listing-changes.index', ['status' => $k]) }}" class="btn btn-sm {{ $status === $k ? 'btn-primary' : 'btn-light border' }}">{{ $label }} <span class="badge bg-white text-dark ms-1">{{ $counts[$k] ?? 0 }}</span></a>
    @endforeach
</div>

<div class="card border-0 shadow-sm rounded-4"><div class="table-responsive">
    <table class="table table-hover align-middle mb-0">
        <thead class="bg-light"><tr><th class="ps-4">Listing</th><th>Owner</th><th>What</th><th>{{ $status === 'pending' ? 'Sent' : 'Decided' }}</th><th class="text-end pe-4"></th></tr></thead>
        <tbody>
        @forelse($changes as $r)
            @php $f = count((array) ($r->changes['listing'] ?? [])); $p = count((array) ($r->changes['programmes'] ?? [])); $a = count((array) $r->attachments); @endphp
            <tr>
                <td class="ps-4 fw-semibold">{{ Approvals::target($r) }}</td>
                <td class="small">{{ $r->claim->claimant_name ?? '—' }}<div class="text-muted">{{ $r->claim->official_email ?? '' }}</div></td>
                <td class="small">{{ collect([$f ? "$f detail(s)" : null, $p ? "$p programme(s)" : null, $r->other_changes ? 'a note' : null, $a ? "$a file(s)" : null])->filter()->implode(', ') ?: '—' }}</td>
                <td class="small text-nowrap">{{ ($status === 'pending' ? $r->updated_at : ($r->reviewed_at ?? $r->updated_at))?->format('d M Y, h:i A') }}@if($r->reviewer)<div class="text-muted">{{ $r->reviewer->name }}</div>@endif</td>
                <td class="text-end pe-4"><a href="{{ route('listing-changes.show', $r) }}" class="btn btn-sm {{ $status === 'pending' ? 'btn-primary' : 'btn-light border' }}">{{ $status === 'pending' ? 'Review' : 'Open' }}</a></td>
            </tr>
        @empty
            <tr><td colspan="5" class="text-center text-muted py-5">Nothing here.</td></tr>
        @endforelse
        </tbody>
    </table>
</div></div>
<div class="mt-3">{{ $changes->links() }}</div>
@endsection
