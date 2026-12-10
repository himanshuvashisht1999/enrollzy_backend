@extends('admin.layouts.master')

@section('title', 'Owner Review Replies')

@php use App\Models\ListingReviewReply as R; @endphp

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold">Owner Review Replies</h4>
        <p class="text-muted mb-0">Verified owners reply publicly to reviews of their institution. A reply shows under the review as "Response from the institution" once you approve it. You can correct the wording before approving.</p>
    </div>
    <div class="d-flex gap-2"><a href="{{ route('listing-claims.index') }}" class="btn btn-light border">Listing claims</a><a href="{{ route('listing-changes.index') }}" class="btn btn-light border">Owner change requests</a></div>
</div>

<div class="d-flex flex-wrap gap-2 mb-3">
    @foreach(R::STATUSES as $k => $label)
        <a href="{{ route('listing-replies.index', ['status' => $k]) }}" class="btn btn-sm {{ $status === $k ? 'btn-primary' : 'btn-light border' }}">{{ $label }} <span class="badge bg-white text-dark ms-1">{{ $counts[$k] ?? 0 }}</span></a>
    @endforeach
</div>

@forelse($replies as $r)
    <div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body">
        <div class="d-flex justify-content-between flex-wrap gap-2 mb-2">
            <div><span class="fw-semibold">{{ trim((string) $r->organisation?->name) }}{{ $r->campus_id ? ', ' . (trim((string) ($r->campus?->campus_name ?: $r->campus?->city)) ?: 'campus') : '' }}</span>
                <div class="small text-muted">by {{ $r->claim->claimant_name ?? '—' }} ({{ $r->claim->designation ?? '' }}, {{ $r->claim->official_email ?? '' }}) · {{ $r->updated_at->format('d M Y, h:i A') }}@if($r->reviewer) · decided by {{ $r->reviewer->name }}@endif</div></div>
            @if($r->claim)<a href="{{ route('listing-claims.show', $r->claim) }}" class="btn btn-sm btn-light border">Claim</a>@endif
        </div>
        <div class="small text-muted mb-1">The review</div>
        <blockquote class="small border-start ps-2 mb-3" style="white-space:pre-line">{{ $r->review_excerpt ?: '—' }}</blockquote>
        @if($status === 'pending')
            <form action="{{ route('listing-replies.approve', $r) }}" method="POST" class="mb-2">
                @csrf
                <div class="small text-muted mb-1">The owner's reply (you can correct it)</div>
                <textarea name="reply" rows="3" maxlength="2000" class="form-control form-control-sm mb-2">{{ $r->reply }}</textarea>
                <button class="btn btn-success btn-sm"><i class="fas fa-check me-1"></i> Approve and publish</button>
            </form>
            <form action="{{ route('listing-replies.reject', $r) }}" method="POST" class="d-flex gap-2 flex-wrap">
                @csrf
                <input type="text" name="note" maxlength="1000" class="form-control form-control-sm" style="max-width:520px" placeholder="Why not (emailed to the owner, required): e.g. no personal details of the reviewer">
                <button class="btn btn-outline-danger btn-sm">Reject</button>
            </form>
        @else
            <div class="small text-muted mb-1">The reply</div>
            <p class="small mb-0" style="white-space:pre-line">{{ $r->reply }}</p>
            @if($r->note)<p class="small text-danger mt-2 mb-0">Note to the owner: {{ $r->note }}</p>@endif
        @endif
    </div></div>
@empty
    <div class="card border-0 shadow-sm rounded-4"><div class="card-body text-center text-muted py-5">Nothing here.</div></div>
@endforelse
<div class="mt-3">{{ $replies->links() }}</div>
<p class="small text-muted">Approve only polite, factual replies: no personal details of the reviewer, no offers or discounts, no attacks on the reviewer.</p>
@endsection
