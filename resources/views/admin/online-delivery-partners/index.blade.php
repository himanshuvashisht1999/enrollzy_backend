@extends('admin.layouts.master')

@section('title', 'Online delivery partners')

{{-- 3 Dec 2026 (owner): companies that deliver universities' online programmes (e.g. upGrad for two O.P. Jindal MBAs) --}}
@section('content')
<div class="container-fluid py-3">
    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
        <div>
            <h4 class="fw-bold mb-0">Online delivery partners</h4>
            <div class="text-muted small">Companies that run a university's online programme (admissions, platform, live sessions, support). The degree is still the university's.
                Pick the partner on a programme's <b>Online page</b> tab; the website then shows "Delivered with …" and a partner page.</div>
        </div>
    </div>
    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if($errors->any())<div class="alert alert-danger py-2">{{ $errors->first() }}</div>@endif

    <div class="row g-3">
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-0">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light"><tr><th class="ps-3">Partner</th><th>Website</th><th class="text-end">Programmes</th><th>Status</th><th class="text-end pe-3"></th></tr></thead>
                        <tbody>
                        @forelse($partners as $p)
                            <tr>
                                <td class="ps-3 fw-semibold">{{ $p->name }}<div class="small text-muted">/online-degrees/partner/{{ $p->slug }}</div></td>
                                <td class="small">@if($p->website)<a href="{{ $p->website }}" target="_blank" rel="noopener">{{ parse_url($p->website, PHP_URL_HOST) }}</a>@else – @endif</td>
                                <td class="text-end">{{ $p->programmes }}@if($p->related)<div class="small text-muted">+ {{ $p->related }} listed as related</div>@endif</td>
                                <td>@if($p->status)<span class="badge bg-success-subtle text-success">On</span>@else<span class="badge bg-secondary-subtle text-secondary">Off</span>@endif</td>
                                <td class="text-end pe-3"><a class="btn btn-sm btn-outline-primary" href="{{ route('admin.online-delivery-partners.index', ['edit' => $p->id]) }}">Edit</a></td>
                            </tr>
                        @empty
                            <tr><td colspan="5" class="text-center text-muted py-4">No partners yet.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
            @if($edit)
                <div class="card border-0 shadow-sm rounded-4 mt-3">
                    <div class="card-body">
                        <h6 class="fw-bold mb-2">Programmes delivered with {{ $edit->name }} ({{ $programmes->count() }})</h6>
                        @forelse($programmes as $pr)
                            <div class="small"><a href="{{ route('admin.organisation-courses.edit', $pr->id) }}">{{ $pr->uni }} · {{ $pr->course }}</a></div>
                        @empty
                            <div class="small text-muted">None yet. Open a programme, go to its "Online page" tab and pick {{ $edit->name }} under "Delivered with".</div>
                        @endforelse
                        @if($related->isNotEmpty())
                            <h6 class="fw-bold mt-3 mb-2">Listed as "Related programmes" ({{ $related->count() }})</h6>
                            @foreach($related as $r)
                                <div class="small">{{ $r->name }} <span class="text-muted">· on</span> <a href="{{ route('admin.organisation-courses.edit', $r->id) }}">{{ $r->uni }} · {{ $r->course }}</a></div>
                            @endforeach
                        @endif
                    </div>
                </div>
            @endif
        </div>
        <div class="col-lg-5">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body">
                    <h6 class="fw-bold mb-3">{{ $edit ? 'Edit ' . $edit->name : 'Add a partner' }}</h6>
                    <form method="POST" action="{{ $edit ? route('admin.online-delivery-partners.update', $edit->id) : route('admin.online-delivery-partners.store') }}">
                        @csrf
                        @if($edit) @method('PUT') @endif
                        <div class="mb-2"><label class="form-label small fw-bold">Name</label><input name="name" class="form-control" required maxlength="150" value="{{ old('name', $edit->name ?? '') }}"></div>
                        <div class="mb-2"><label class="form-label small fw-bold">Website</label><input name="website" type="url" class="form-control" maxlength="255" value="{{ old('website', $edit->website ?? '') }}" placeholder="https://"></div>
                        <div class="mb-2"><label class="form-label small fw-bold">Logo (image link)</label><input name="logo" type="url" class="form-control" maxlength="255" value="{{ old('logo', $edit->logo ?? '') }}" placeholder="https://"></div>
                        <div class="mb-2"><label class="form-label small fw-bold">About (shown on the partner page)</label><textarea name="about" class="form-control" rows="4" maxlength="3000">{{ old('about', $edit->about ?? '') }}</textarea></div>
                        <div class="form-check form-switch mb-3"><input type="hidden" name="status" value="0"><input class="form-check-input" type="checkbox" name="status" value="1" id="odp-status" @checked(old('status', $edit->status ?? 1))><label class="form-check-label" for="odp-status">Show on the website</label></div>
                        <button class="btn btn-primary">{{ $edit ? 'Save' : 'Add partner' }}</button>
                        @if($edit)<a class="btn btn-light ms-1" href="{{ route('admin.online-delivery-partners.index') }}">Cancel</a>@endif
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
