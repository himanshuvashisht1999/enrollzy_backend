@extends('admin.layouts.master')

@section('title', 'Redirects')

@section('content')
<div class="container-fluid px-4">
    <h2 class="mb-1">Redirects</h2>
    <p class="text-muted small">Domain rules for the whole website, and redirects from old addresses to new ones. The website applies changes within a minute.</p>

    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if($errors->any())<div class="alert alert-danger py-2"><ul class="mb-0 small">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif

    {{-- domain rules --}}
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white fw-bold text-primary">Domain rules</div>
        <div class="card-body">
            <form method="POST" action="{{ route('admin.seo_redirects.domain') }}" class="row g-3 align-items-end">
                @csrf
                <div class="col-md-4"><label class="form-label fw-bold">Preferred domain</label><input name="preferred_host" class="form-control" value="{{ old('preferred_host', $site->preferred_host) }}" placeholder="enrollzy.com"><div class="form-text">The one real address of the website. Canonical tags and the sitemap use it.</div></div>
                <div class="col-md-4"><label class="form-label fw-bold">www handling</label><select name="www_redirect" class="form-select">@foreach(\App\Models\SeoSiteSetting::WWW_MODES as $k => $l)<option value="{{ $k }}" @selected(old('www_redirect', $site->www_redirect) === $k)>{{ $l }}</option>@endforeach</select><div class="form-text">Sends visitors of the other spelling to the preferred one (301).</div></div>
                <div class="col-md-2"><div class="form-check form-switch mb-2"><input type="hidden" name="force_https" value="0"><input class="form-check-input" type="checkbox" name="force_https" value="1" id="rdHttps" @checked(old('force_https', $site->force_https))><label class="form-check-label fw-bold" for="rdHttps">Always https</label></div></div>
                <div class="col-md-2 text-end">@can('seo-redirects-edit')<button class="btn btn-primary w-100">Save domain rules</button>@endcan</div>
            </form>
            <div class="small text-muted mt-2">These rules only act on the preferred domain and its www spelling, never on test addresses such as localhost.</div>
        </div>
    </div>

    {{-- add / edit one redirect --}}
    @php $r = $edit; @endphp
    @canany(['seo-redirects-add', 'seo-redirects-edit'])
    <div class="card shadow-sm mb-4">
        <div class="card-header bg-white fw-bold text-primary">{{ $r ? 'Edit redirect #' . $r->id : 'Add a redirect' }}</div>
        <div class="card-body">
            <form method="POST" action="{{ $r ? route('admin.seo_redirects.update', $r) : route('admin.seo_redirects.store') }}" class="row g-3 align-items-end">
                @csrf @if($r) @method('PUT') @endif
                <div class="col-md-3"><label class="form-label fw-bold">Old address</label><input name="from_path" class="form-control" required value="{{ old('from_path', $r->from_path ?? '') }}" placeholder="/old-page"></div>
                <div class="col-md-2"><label class="form-label fw-bold">Match</label><select name="match_type" class="form-select">@foreach(\App\Models\SeoRedirect::MATCH_TYPES as $k => $l)<option value="{{ $k }}" @selected(old('match_type', $r->match_type ?? 'exact') === $k)>{{ $l }}</option>@endforeach</select></div>
                <div class="col-md-3"><label class="form-label fw-bold">New address</label><input name="to_url" class="form-control" value="{{ old('to_url', $r->to_url ?? '') }}" placeholder="/new-page or https://..."></div>
                <div class="col-md-2"><label class="form-label fw-bold">Type</label><select name="status_code" class="form-select">@foreach(\App\Models\SeoRedirect::STATUSES as $k => $l)<option value="{{ $k }}" @selected((int) old('status_code', $r->status_code ?? 301) === $k)>{{ $l }}</option>@endforeach</select></div>
                <div class="col-md-2"><div class="form-check form-switch mb-2"><input type="hidden" name="is_active" value="0"><input class="form-check-input" type="checkbox" name="is_active" value="1" id="rdActive" @checked(old('is_active', $r->is_active ?? true))><label class="form-check-label fw-bold" for="rdActive">On</label></div></div>
                <div class="col-md-10"><label class="form-label fw-bold">Note</label><input name="note" class="form-control" value="{{ old('note', $r->note ?? '') }}" placeholder="why this redirect exists"></div>
                <div class="col-md-2 d-flex gap-2">@if($r)<a href="{{ route('admin.seo_redirects.index') }}" class="btn btn-light border">Cancel</a>@endif<button class="btn btn-primary flex-grow-1">{{ $r ? 'Save' : 'Add' }}</button></div>
                <div class="col-12 small text-muted">"Address starting with" also moves everything below it: /blog-old → /blogs sends /blog-old/post-1 to /blogs/post-1. A 410 tells search engines the page is gone for good (no new address).</div>
            </form>
        </div>
    </div>
    @endcanany

    {{-- list --}}
    <div class="card shadow-sm">
        <div class="card-header bg-white d-flex justify-content-between align-items-center">
            <span class="fw-bold">Redirects <span class="badge bg-light text-dark border">{{ $redirects->total() }}</span></span>
            <form method="GET" class="d-flex gap-2"><input type="search" name="q" value="{{ $q }}" class="form-control form-control-sm" placeholder="Search"><button class="btn btn-sm btn-outline-secondary">Search</button></form>
        </div>
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0 small">
                <thead class="table-light"><tr><th>Old address</th><th>New address</th><th>Type</th><th>Hits</th><th>Status</th><th></th></tr></thead>
                <tbody>
                @forelse($redirects as $x)
                    <tr>
                        <td><code>{{ $x->from_path }}</code>@if($x->match_type === 'prefix')<span class="badge bg-light text-dark border ms-1">and below</span>@endif @if($x->note)<div class="text-muted">{{ $x->note }}</div>@endif</td>
                        <td>{{ $x->to_url ?: '—' }}</td>
                        <td>{{ $x->status_code }}</td>
                        <td>{{ $x->hits }}@if($x->last_hit_at)<div class="text-muted">{{ $x->last_hit_at->format('d M Y') }}</div>@endif</td>
                        <td>@if($x->is_active)<span class="badge bg-success-subtle text-success">On</span>@else<span class="badge bg-secondary-subtle text-secondary">Off</span>@endif</td>
                        <td class="text-end text-nowrap">
                            @can('seo-redirects-edit')
                                <a href="{{ route('admin.seo_redirects.index', ['edit' => $x->id]) }}" class="btn btn-sm btn-outline-primary">Edit</a>
                                <form method="POST" action="{{ route('admin.seo_redirects.toggle', $x) }}" class="d-inline">@csrf @method('PATCH')<button class="btn btn-sm btn-outline-secondary">{{ $x->is_active ? 'Switch off' : 'Switch on' }}</button></form>
                            @endcan
                            @can('seo-redirects-delete')
                                <form method="POST" action="{{ route('admin.seo_redirects.destroy', $x) }}" class="d-inline" onsubmit="return confirm('Delete this redirect?')">@csrf @method('DELETE')<button class="btn btn-sm btn-outline-danger">Delete</button></form>
                            @endcan
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="6" class="text-muted text-center py-3">No redirects yet.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
        <div class="card-footer bg-white">{{ $redirects->links() }}</div>
    </div>
</div>
@endsection
