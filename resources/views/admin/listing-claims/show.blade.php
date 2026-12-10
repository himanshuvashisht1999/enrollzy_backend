@extends('admin.layouts.master')

@section('title', 'Claim: ' . $claim->label())

@php
    use App\Models\ListingClaim as C;
    use App\Models\ListingChangeRequest as R;
    $badge = ['pending' => 'bg-warning-subtle text-warning-emphasis', 'approved' => 'bg-success-subtle text-success', 'rejected' => 'bg-danger-subtle text-danger', 'revoked' => 'bg-danger-subtle text-danger'][$claim->status] ?? 'bg-secondary-subtle text-secondary';
    $o = $claim->organisation;
    $site = rtrim((string) config('cns.frontend_url', 'https://enrollzy.com'), '/');
    $hosts = collect([$o->official_website, $o->admission_portal_url, $o->helpdesk_email, $claim->campus?->campus_website, $claim->campus?->campus_email])->filter()->unique();
@endphp

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-1 fw-bold">{{ $claim->label() }}</h4>
        <span class="badge {{ $badge }}">{{ C::STATUSES[$claim->status] ?? $claim->status }}</span>
        <span class="text-muted small ms-2">{{ $type }} · {{ $claim->campus_id ? 'claim of one campus' : 'claim of the whole institution' }} · sent {{ $claim->created_at->format('d M Y, h:i A') }}@if($claim->reviewed_at) · decided {{ $claim->reviewed_at->format('d M Y') }}{{ $claim->reviewer ? ' by ' . $claim->reviewer->name : '' }}@endif</span>
    </div>
    <div class="d-flex gap-2 flex-wrap">
        <a href="{{ route('listing-claims.index') }}" class="btn btn-light border"><i class="fas fa-arrow-left me-1"></i> Claims</a>
        <a href="{{ route('admin.organisations.edit', $o->id) }}" class="btn btn-light border">Organisation</a>
        @if($claim->campus_id)<a href="{{ route('admin.organisations.campuses.edit', [$o->id, $claim->campus_id]) }}" class="btn btn-light border">Campus</a>@endif
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
            <h6 class="fw-bold mb-3">Who is claiming</h6>
            <table class="table table-sm mb-0">
                <tr><th class="text-muted fw-normal" style="width:30%">Name and role</th><td>{{ $claim->claimant_name }}, {{ $claim->designation }}</td></tr>
                <tr><th class="text-muted fw-normal">Phone</th><td>{{ $claim->phone ?: '—' }}</td></tr>
                <tr><th class="text-muted fw-normal">Official email</th><td>{{ $claim->official_email }} <span class="badge bg-success-subtle text-success">code checked {{ $claim->email_verified_at?->format('d M Y') }}</span>
                    @if($claim->domain_match)<span class="badge bg-success-subtle text-success">domain matches the institution's website</span>@else<span class="badge bg-warning-subtle text-warning-emphasis">personal or other domain</span>@endif</td></tr>
                <tr><th class="text-muted fw-normal">Institution's own addresses</th><td class="small">{{ $hosts->implode(' · ') ?: 'none on record' }}</td></tr>
                <tr><th class="text-muted fw-normal">Website account</th><td>{{ $claim->user->name ?? '—' }} · {{ $claim->user->email ?? 'no email' }} · {{ $claim->user->mobile ?? '' }} <span class="text-muted small">(#{{ $claim->user_id }})</span></td></tr>
                <tr><th class="text-muted fw-normal">Proof</th><td>@if($claim->document)<a href="{{ route('listing-claims.document', $claim) }}" target="_blank" rel="noopener" class="btn btn-sm btn-light border"><i class="fas fa-external-link-alt me-1"></i> Open the attached file</a>@else<span class="text-muted">none attached</span>@endif</td></tr>
                <tr><th class="text-muted fw-normal">Message</th><td style="white-space:pre-line">{{ $claim->message ?: '—' }}</td></tr>
            </table>
        </div></div>

        <div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
            <h6 class="fw-bold mb-2">Before approving</h6>
            <ul class="small mb-0">
                <li>A student or alumnus may also have an address on the institution's domain: check the role, and call the number or the institution's own published number.</li>
                <li>The email was found on the institution's own website before the code was sent: the page is the first line of the message. Open it to check the address is shown for the institution (not, say, a student's or an agent's).</li>
                <li>An institution can have several owners (admissions, marketing). If someone else already owns this page, check with them or the institution first.</li>
            </ul>
        </div></div>

        <div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
            <h6 class="fw-bold mb-2">Other claims of this listing</h6>
            @forelse($same as $s)
                <div class="small border-top py-2 d-flex justify-content-between"><span>{{ $s->claimant_name }} ({{ $s->official_email }}) · {{ $s->campus_id ? 'campus' : 'whole institution' }}</span><span><span class="badge bg-light text-dark border">{{ C::STATUSES[$s->status] ?? $s->status }}</span> <a href="{{ route('listing-claims.show', $s) }}">open</a></span></div>
            @empty<p class="small text-muted mb-0">None.</p>@endforelse
            @if($theirs->isNotEmpty())
                <h6 class="fw-bold mt-3 mb-2">This account's other claims</h6>
                @foreach($theirs as $t)<div class="small border-top py-2 d-flex justify-content-between"><span>{{ $t->label() }}</span><span><span class="badge bg-light text-dark border">{{ C::STATUSES[$t->status] ?? $t->status }}</span> <a href="{{ route('listing-claims.show', $t) }}">open</a></span></div>@endforeach
            @endif
        </div></div>

        @if($requests->isNotEmpty())
        <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
            <h6 class="fw-bold mb-2">Change requests from this owner</h6>
            @foreach($requests as $r)<div class="small border-top py-2 d-flex justify-content-between"><span>{{ \App\Support\Listings\Approvals::target($r) }} · {{ $r->updated_at->format('d M Y') }}</span><span><span class="badge bg-light text-dark border">{{ R::STATUSES[$r->status] ?? $r->status }}</span> <a href="{{ route('listing-changes.show', $r) }}">open</a></span></div>@endforeach
        </div></div>
        @endif
    </div>

    <div class="col-lg-4">
        @if($claim->status === 'pending')
        <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
            <h6 class="fw-bold mb-3">Decide</h6>
            <form action="{{ route('listing-claims.approve', $claim) }}" method="POST" class="mb-3">
                @csrf
                <textarea name="note" rows="2" maxlength="1000" class="form-control form-control-sm mb-2" placeholder="Note to the claimant (optional)"></textarea>
                <button class="btn btn-success btn-sm w-100" data-confirm="Give {{ $claim->claimant_name }} owner access to {{ $claim->label() }}?"><i class="fas fa-check me-1"></i> Approve the claim</button>
            </form>
            <hr>
            <form action="{{ route('listing-claims.reject', $claim) }}" method="POST">
                @csrf
                <textarea name="note" rows="3" maxlength="1000" class="form-control form-control-sm mb-2" placeholder="Why not (emailed to the claimant, required)">{{ old('note') }}</textarea>
                <button class="btn btn-outline-danger btn-sm w-100">Reject</button>
            </form>
            <p class="small text-muted mt-3 mb-0">The claimant is emailed at {{ $claim->official_email }} either way.</p>
        </div></div>
        @elseif($claim->status === 'approved')
        <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
            <h6 class="fw-bold mb-2">Owner access</h6>
            <p class="small">{{ $claim->claimant_name }} manages this listing from their Enrollzy account.@if($claim->note) Note: {{ $claim->note }}@endif</p>
            <form action="{{ route('listing-claims.revoke', $claim) }}" method="POST">
                @csrf
                <textarea name="note" rows="2" maxlength="1000" class="form-control form-control-sm mb-2" placeholder="Why (emailed to the owner, required)"></textarea>
                <button class="btn btn-outline-danger btn-sm w-100" data-confirm="Remove {{ $claim->claimant_name }}'s owner access?">Remove access</button>
            </form>
        </div></div>
        <div class="card border-0 shadow-sm rounded-4 mt-3"><div class="card-body">
            <h6 class="fw-bold mb-2">Student enquiries</h6>
            <p class="small">{{ $claim->leads_access ? 'On: the owner sees the enquiries sent from the pages of this listing (last 6 months) and can download them.' : 'Off: the owner sees a note that enquiry access is part of the partner plan.' }} Only enquiries sent after the forms told students the institution may contact them are ever shown.</p>
            <form action="{{ route('listing-claims.leads-access', $claim) }}" method="POST">@csrf<input type="hidden" name="on" value="{{ $claim->leads_access ? 0 : 1 }}">
                <button class="btn btn-sm w-100 {{ $claim->leads_access ? 'btn-outline-secondary' : 'btn-primary' }}">{{ $claim->leads_access ? 'Switch enquiry access off' : 'Switch enquiry access on' }}</button></form>
        </div></div>
        @elseif($claim->note)
        <div class="card border-0 shadow-sm rounded-4"><div class="card-body"><h6 class="fw-bold mb-2">Note to the claimant</h6><p class="small mb-0" style="white-space:pre-line">{{ $claim->note }}</p></div></div>
        @endif
    </div>
</div>
@endsection
