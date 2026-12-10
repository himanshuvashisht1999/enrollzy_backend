{{-- Organisation edit page: the verified owners (Claim your institution) and waiting claims / change requests. Needs $ownersOrgId. --}}
@php
    $ownerClaims = rescue(fn () => \App\Models\ListingClaim::with('campus:id,campus_name,city')->where('organisation_id', $ownersOrgId)->whereIn('status', ['approved', 'pending'])->orderBy('status')->get(), collect(), false);
    $ownerChanges = rescue(fn () => \App\Models\ListingChangeRequest::where('organisation_id', $ownersOrgId)->where('status', 'pending')->count(), 0, false);
@endphp
@if($ownerClaims->isNotEmpty() || $ownerChanges)
    <div class="alert alert-info d-flex flex-wrap gap-2 align-items-center small py-2">
        <i class="fas fa-user-check"></i>
        @foreach($ownerClaims as $oc)
            <a href="{{ route('listing-claims.show', $oc) }}" class="badge {{ $oc->status === 'approved' ? 'bg-success' : 'bg-warning text-dark' }} text-decoration-none">{{ $oc->status === 'approved' ? 'Owner' : 'Claim waiting' }}: {{ $oc->claimant_name }}{{ $oc->campus_id ? ' (' . (trim((string) ($oc->campus?->campus_name ?: $oc->campus?->city)) ?: 'campus') . ')' : '' }}</a>
        @endforeach
        @if($ownerChanges)<a href="{{ route('listing-changes.index') }}" class="badge bg-warning text-dark text-decoration-none">{{ $ownerChanges }} owner change request(s) waiting</a>@endif
        <span class="text-muted">Owners send corrections from enrollzy.com; check these before editing by hand.</span>
    </div>
@endif
