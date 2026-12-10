@extends('admin.layouts.master')

@section('title', 'Owner change: ' . \App\Support\Listings\Approvals::target($r))

@php
    use App\Models\ListingChangeRequest as R;
    use App\Support\Listings\Approvals;
    use App\Support\Listings\OwnerFields as F;
    $badge = ['pending' => 'bg-warning-subtle text-warning-emphasis', 'approved' => 'bg-success-subtle text-success', 'partly' => 'bg-info-subtle text-info-emphasis', 'rejected' => 'bg-danger-subtle text-danger'][$r->status] ?? 'bg-secondary-subtle text-secondary';
    $open = $r->status === 'pending';
    $str = fn ($v) => $v === null ? '' : (is_float($v) && floor($v) == $v ? (string) (int) $v : (string) $v);
    $listing = (array) ($r->changes['listing'] ?? []);
    $progs = (array) ($r->changes['programmes'] ?? []);
    $media = (array) ($r->changes['media'] ?? []);
    $oldPhotos = !empty($media['remove']) ? \Illuminate\Support\Facades\DB::table('organisation_media')->whereIn('id', $media['remove'])->get()->keyBy('id') : collect();
    $applied = (array) ($r->applied ?? []);
@endphp

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-1 fw-bold">{{ Approvals::target($r) }}: owner's changes</h4>
        <span class="badge {{ $badge }}">{{ R::STATUSES[$r->status] ?? $r->status }}</span>
        <span class="text-muted small ms-2">from {{ $r->claim->claimant_name ?? '—' }} ({{ $r->claim->designation ?? '' }}, {{ $r->claim->official_email ?? '' }}) · sent {{ $r->updated_at->format('d M Y, h:i A') }}@if($r->reviewed_at) · decided {{ $r->reviewed_at->format('d M Y') }}{{ $r->reviewer ? ' by ' . $r->reviewer->name : '' }}@endif</span>
    </div>
    <div class="d-flex gap-2 flex-wrap">
        <a href="{{ route('listing-changes.index') }}" class="btn btn-light border"><i class="fas fa-arrow-left me-1"></i> Change requests</a>
        @if($r->claim)<a href="{{ route('listing-claims.show', $r->claim) }}" class="btn btn-light border">Claim</a>@endif
        <a href="{{ $r->campus_id ? route('admin.organisations.campuses.edit', [$r->organisation_id, $r->campus_id]) : route('admin.organisations.edit', $r->organisation_id) }}" class="btn btn-light border">{{ $r->campus_id ? 'Campus' : 'Organisation' }} in CRM</a>
    </div>
</div>

<form action="{{ route('listing-changes.apply', $r) }}" method="POST" id="apply-form">
@csrf
<div class="row g-4">
    <div class="col-lg-8">
        @if($listing)
        <div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
            <h6 class="fw-bold mb-1">{{ $r->campus_id ? 'Campus details' : 'Organisation details' }}</h6>
            @if($open)<p class="small text-muted">Ticked rows are applied. You can correct the requested value before applying.</p>@endif
            <table class="table table-sm align-middle mb-0">
                <thead class="table-light"><tr>@if($open)<th style="width:32px"><input type="checkbox" class="form-check-input" checked data-all="listing" title="All"></th>@endif<th style="width:20%">Field</th><th style="width:34%">Now on the website</th><th>Requested</th></tr></thead>
                <tbody>
                @foreach($listing as $k => $new)
                    @php [$label, $kind] = $fields[$k] ?? [$k, 'text']; $now = Approvals::live($r, $k); $moved = $open && F::show($now, $kind) !== F::show($r->previous['listing'][$k] ?? null, $kind); $done = array_key_exists($k, (array) ($applied['listing'] ?? [])); @endphp
                    <tr>
                        @if($open)<td><input type="checkbox" class="form-check-input" name="pick[listing][{{ $k }}]" value="1" checked data-grp="listing"></td>@endif
                        <td class="small fw-semibold">{{ $label }}</td>
                        <td class="small text-muted" style="white-space:pre-line">{{ \Illuminate\Support\Str::limit(F::show($now, $kind), 600) }}@if($moved)<div class="text-warning">changed by staff since the request</div>@endif</td>
                        <td class="small">
                            @if($open)
                                @if($kind === 'long')<textarea name="val[listing][{{ $k }}]" rows="5" class="form-control form-control-sm">{{ $str($new) }}</textarea>
                                @else<input type="text" name="val[listing][{{ $k }}]" value="{{ $str($new) }}" class="form-control form-control-sm">@endif
                                @if($kind === 'bool')<div class="text-muted">1 = Yes, 0 = No</div>@endif
                            @else
                                <span class="{{ $done ? 'bg-success-subtle' : 'text-decoration-line-through text-muted' }} px-1 rounded" style="white-space:pre-line">{{ F::show($done ? $applied['listing'][$k][1] : $new, $kind) }}</span>
                            @endif
                        </td>
                    </tr>
                @endforeach
                </tbody>
            </table>
        </div></div>
        @endif

        @if($progs)
        <div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
            <h6 class="fw-bold mb-1">Programmes ({{ count($progs) }})</h6>
            <div class="table-responsive">
            <table class="table table-sm align-middle mb-0">
                <thead class="table-light"><tr>@if($open)<th style="width:32px"><input type="checkbox" class="form-check-input" checked data-all="prog" title="All"></th>@endif<th>Programme</th><th>Field</th><th>Now</th><th>Requested</th></tr></thead>
                <tbody>
                @foreach($progs as $pid => $vals)
                    @php $p = $programmes[$pid] ?? null; $cur = $p ? F::current($p, F::PROGRAMME) : []; @endphp
                    @foreach((array) $vals as $k => $new)
                        @php $kind = F::PROGRAMME[$k][1] ?? 'text'; $done = array_key_exists($k, (array) ($applied['programmes'][$pid] ?? [])); @endphp
                        <tr>
                            @if($open)<td><input type="checkbox" class="form-check-input" name="pick[programmes][{{ $pid }}][{{ $k }}]" value="1" checked data-grp="prog" @disabled(!$p)></td>@endif
                            @if($loop->first)<td class="small fw-semibold" rowspan="{{ count((array) $vals) }}">{{ $p->course ?? 'Programme #' . $pid . ' (removed)' }}@if($p && $p->mode)<div class="text-muted fw-normal">{{ $p->mode }}</div>@endif</td>@endif
                            <td class="small">{{ F::PROGRAMME[$k][0] ?? $k }}</td>
                            <td class="small text-muted">{{ F::show($cur[$k] ?? null, $kind) }}</td>
                            <td class="small">@if($open)<input type="text" name="val[programmes][{{ $pid }}][{{ $k }}]" value="{{ $str($new) }}" class="form-control form-control-sm" style="min-width:110px">@else<span class="{{ $done ? 'bg-success-subtle' : 'text-decoration-line-through text-muted' }} px-1 rounded">{{ F::show($new, $kind) }}</span>@endif</td>
                        </tr>
                    @endforeach
                @endforeach
                </tbody>
            </table>
            </div>
            <p class="small text-muted mt-2 mb-0">A new total fee also rewrites the programme's short fee text. Check the longer fee description on the programme in the CRM if it quotes old numbers.</p>
        </div></div>
        @endif

        @if($media)
        <div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
            <h6 class="fw-bold mb-1">Logo and photos</h6>
            @if($open)<p class="small text-muted">Ticked images are published to the page. Check that they are real photos of the institution and show no student's face without consent.</p>@endif
            <div class="d-flex flex-wrap gap-3">
                @foreach(['logo' => 'New logo', 'cover' => 'New cover image'] as $k => $lab)
                    @if(!empty($media[$k]))
                        <div class="border rounded-3 p-2 text-center" style="width:200px">
                            @if($open)<img src="{{ route('listing-changes.image', [$r, $k]) }}" alt="" style="width:100%;height:120px;object-fit:contain">@endif
                            <label class="small d-block mt-1">@if($open)<input type="checkbox" class="form-check-input me-1" name="pick[media][{{ $k }}]" value="1" checked data-grp="media">@endif{{ $lab }}@if(!$open) <span class="badge {{ isset($applied['media'][$k]) ? 'bg-success' : 'bg-secondary' }}">{{ isset($applied['media'][$k]) ? 'published' : 'not used' }}</span>@endif</label>
                        </div>
                    @endif
                @endforeach
                @foreach((array) ($media['photos'] ?? []) as $i => $ph)
                    <div class="border rounded-3 p-2" style="width:200px">
                        @if($open)<img src="{{ route('listing-changes.image', [$r, 'p' . $i]) }}" alt="" style="width:100%;height:120px;object-fit:cover">@endif
                        <label class="small d-block mt-1">@if($open)<input type="checkbox" class="form-check-input me-1" name="pick[media][photos][{{ $i }}]" value="1" checked data-grp="media">@endif New photo</label>
                        @if($open)<input type="text" name="val[media][captions][{{ $i }}]" value="{{ $ph['caption'] ?? '' }}" class="form-control form-control-sm" placeholder="Caption">@else<div class="small text-muted">{{ $ph['caption'] ?? '' }}</div>@endif
                    </div>
                @endforeach
            </div>
            @if(!empty($media['remove']))
                <h6 class="fw-bold mt-3 mb-2 small">Photos to take off the page</h6>
                <div class="d-flex flex-wrap gap-3">
                    @foreach($media['remove'] as $mid)
                        @php $old = $oldPhotos[$mid] ?? null; @endphp
                        <div class="border rounded-3 p-2" style="width:160px">
                            @if($old)<img src="{{ \Illuminate\Support\Str::startsWith($old->file_path, 'http') ? $old->file_path : asset($old->file_path) }}" alt="" style="width:100%;height:90px;object-fit:cover">@else<div class="small text-muted">already removed</div>@endif
                            @if($open && $old)<label class="small d-block mt-1"><input type="checkbox" class="form-check-input me-1" name="pick[media][remove][{{ $mid }}]" value="1" checked data-grp="media"> Take off</label>@endif
                        </div>
                    @endforeach
                </div>
            @endif
        </div></div>
        @endif

        @if($r->other_changes || $r->attachments)
        <div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
            <h6 class="fw-bold mb-2">Other changes (do these by hand in the CRM)</h6>
            @if($r->other_changes)<p class="small" style="white-space:pre-line">{{ $r->other_changes }}</p>@endif
            @foreach((array) $r->attachments as $i => $f)
                <a href="{{ route('listing-changes.file', [$r, $i]) }}" target="_blank" rel="noopener" class="btn btn-sm btn-light border me-1 mb-1"><i class="fas fa-paperclip me-1"></i>{{ $f['name'] ?? 'File ' . ($i + 1) }}</a>
            @endforeach
        </div></div>
        @endif

        @if(!$listing && !$progs && !$media && !$r->other_changes && !$r->attachments)<div class="alert alert-light border">This request has no changes.</div>@endif
    </div>

    <div class="col-lg-4">
        @if($open)
        <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
            <h6 class="fw-bold mb-3">Decide</h6>
            <textarea name="note" rows="2" maxlength="1000" class="form-control form-control-sm mb-2" placeholder="Note to the owner (optional)"></textarea>
            @if($listing || $progs || $media)<button class="btn btn-success btn-sm w-100" data-confirm="Apply the ticked changes to the website?"><i class="fas fa-check me-1"></i> Apply ticked changes</button>@endif
            <p class="small text-muted mt-2 mb-0">Unticked changes are not applied; the owner is told how many were. Changes show on the website within about an hour (page caches).</p>
        </div></div>
        @elseif($r->note)
        <div class="card border-0 shadow-sm rounded-4"><div class="card-body"><h6 class="fw-bold mb-2">Note to the owner</h6><p class="small mb-0" style="white-space:pre-line">{{ $r->note }}</p></div></div>
        @endif
    </div>
</div>
</form>

@if($open)
<div class="row g-4 mt-0"><div class="col-lg-4 offset-lg-8">
    <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
        <form action="{{ route('listing-changes.reject', $r) }}" method="POST">
            @csrf
            <textarea name="note" rows="3" maxlength="1000" class="form-control form-control-sm mb-2" placeholder="Why not (emailed to the owner, required)">{{ old('note') }}</textarea>
            <button class="btn btn-outline-danger btn-sm w-100">Reject the whole request</button>
        </form>
    </div></div>
</div></div>
<script>
document.querySelectorAll('[data-all]').forEach(function (all) {
    all.addEventListener('change', function () { document.querySelectorAll('[data-grp="' + all.dataset.all + '"]:not(:disabled)').forEach(function (c) { c.checked = all.checked; }); });
});
</script>
@endif
@endsection
