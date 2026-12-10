@extends('admin.layouts.master')

@section('title', $page->exists ? 'Page SEO: ' . $page->label : 'Add page SEO')

@section('content')
@php
    $vars = array_filter(array_map('trim', explode(',', (string) $page->variables)));
    $base = ['site', 'year', 'url', 'path'];
@endphp
<div class="container-fluid px-4">
    <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
        <div>
            <h2 class="mb-0">{{ $page->exists ? $page->label : 'Add page SEO' }}</h2>
            @if($page->sample_url)<div class="text-muted small">Example address: {{ $page->sample_url }}</div>@endif
        </div>
        <a href="{{ route('admin.seo_pages.index') }}" class="btn btn-light border"><i class="fas fa-arrow-left me-1"></i> All pages</a>
    </div>

    @if($errors->any())<div class="alert alert-danger py-2"><ul class="mb-0 small">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif

    <div class="alert alert-info small">
        <strong>Placeholders you can use in the texts:</strong>
        @foreach(array_merge($vars, $base) as $v)<code class="me-2">{{ '{' . $v . '}' }}</code>@endforeach
        <div class="mt-1">{site} = the site name (Global Defaults > Publisher), {year} = this year, {url} = this page's address, {path} = the part after the domain. {default_title} / {default_description} = the title and description the page writes itself from its data. A placeholder with no value is left out.</div>
    </div>

    <form method="POST" action="{{ $page->exists ? route('admin.seo_pages.update', $page) : route('admin.seo_pages.store') }}" enctype="multipart/form-data">
        @csrf
        @if($page->exists) @method('PUT') @endif
        <div class="card shadow-sm mb-3"><div class="card-body row g-3">
            <div class="col-md-4"><label class="form-label fw-bold">Page name</label><input name="label" class="form-control" required value="{{ old('label', $page->label) }}"></div>
            <div class="col-md-3"><label class="form-label fw-bold">Page key (website route)</label><input name="page_key" class="form-control" required value="{{ old('page_key', $page->page_key) }}" {{ $page->exists ? 'readonly' : '' }}><div class="form-text">e.g. university.detail. Fixed once created.</div></div>
            <div class="col-md-2"><label class="form-label fw-bold">Group</label><input name="group_name" class="form-control" value="{{ old('group_name', $page->group_name) }}"></div>
            <div class="col-md-3"><label class="form-label fw-bold">Example address</label><input name="sample_url" class="form-control" value="{{ old('sample_url', $page->sample_url) }}"></div>
            <div class="col-md-12"><label class="form-label fw-bold">Placeholders this page fills</label><input name="variables" class="form-control" value="{{ old('variables', $page->variables) }}" placeholder="name, city, default_title"><div class="form-text">Comma separated; for reference (the website page provides them).</div></div>
        </div></div>

        <div class="card shadow-sm mb-3"><div class="card-header bg-white fw-bold text-primary">Search result</div><div class="card-body row g-3">
            <div class="col-md-12"><label class="form-label fw-bold">Meta title</label><input name="title" class="form-control" value="{{ old('title', $page->title) }}" maxlength="255"><div class="form-text">Aim for 50–60 characters after the placeholders are filled.</div></div>
            <div class="col-md-12"><label class="form-label fw-bold">Meta description</label><textarea name="description" rows="3" class="form-control">{{ old('description', $page->description) }}</textarea><div class="form-text">Aim for 140–160 characters.</div></div>
            <div class="col-md-6"><label class="form-label fw-bold">Keywords</label><input name="keywords" class="form-control" value="{{ old('keywords', $page->keywords) }}"></div>
            <div class="col-md-6"><label class="form-label fw-bold">Main heading (H1)</label><input name="h1" class="form-control" value="{{ old('h1', $page->h1) }}"><div class="form-text">Used on pages that take their main heading from here.</div></div>
            <div class="col-md-6"><label class="form-label fw-bold">Canonical address</label><input name="canonical" class="form-control" value="{{ old('canonical', $page->canonical) }}" placeholder="empty = this page's own address on the preferred domain"><div class="form-text">Only for special cases, e.g. {url} or a fixed https:// address.</div></div>
            <div class="col-md-3"><label class="form-label fw-bold">Robots</label><select name="robots" class="form-select">@foreach(\App\Models\SeoPage::ROBOTS as $k => $l)<option value="{{ $k }}" @selected(old('robots', $page->robots) === $k || ($k === '' && !$page->robots))>{{ $l }}</option>@endforeach</select></div>
            <div class="col-md-3 d-flex align-items-end"><div class="form-check form-switch"><input type="hidden" name="is_active" value="0"><input class="form-check-input" type="checkbox" name="is_active" value="1" id="pgActive" @checked(old('is_active', $page->is_active))><label class="form-check-label fw-bold" for="pgActive">Use these settings</label></div></div>
        </div></div>

        <div class="card shadow-sm mb-3"><div class="card-header bg-white fw-bold text-primary">Social sharing (Facebook, WhatsApp, LinkedIn, X)</div><div class="card-body row g-3">
            <div class="col-md-6"><label class="form-label fw-bold">Share title</label><input name="og_title" class="form-control" value="{{ old('og_title', $page->og_title) }}" placeholder="empty = meta title"></div>
            <div class="col-md-6"><label class="form-label fw-bold">Share image</label><input type="file" name="og_image" class="form-control" accept="image/*"><div class="form-text">1200 × 630 px. Empty = the page's own image, else the default share image.</div>
                @if($page->og_image)<div class="mt-2 d-flex align-items-center gap-2"><img src="{{ asset($page->og_image) }}" style="max-height:60px" class="border rounded"><label class="small"><input type="checkbox" name="remove_og_image" value="1"> remove</label></div>@endif</div>
            <div class="col-md-12"><label class="form-label fw-bold">Share description</label><textarea name="og_description" rows="2" class="form-control" placeholder="empty = meta description">{{ old('og_description', $page->og_description) }}</textarea></div>
        </div></div>

        <div class="card shadow-sm mb-3"><div class="card-header bg-white fw-bold text-primary">Sitemap</div><div class="card-body row g-3">
            <div class="col-md-4 d-flex align-items-end"><div class="form-check form-switch"><input type="hidden" name="in_sitemap" value="0"><input class="form-check-input" type="checkbox" name="in_sitemap" value="1" id="pgSitemap" @checked(old('in_sitemap', $page->in_sitemap))><label class="form-check-label fw-bold" for="pgSitemap">List these pages in /sitemap.xml</label></div></div>
            <div class="col-md-4"><label class="form-label fw-bold">Priority (0.0 – 1.0)</label><input type="number" step="0.1" min="0" max="1" name="sitemap_priority" class="form-control" value="{{ old('sitemap_priority', $page->sitemap_priority) }}"></div>
            <div class="col-md-4"><label class="form-label fw-bold">Change frequency</label><select name="sitemap_changefreq" class="form-select">@foreach(\App\Models\SeoPage::CHANGEFREQ as $k => $l)<option value="{{ $k }}" @selected(old('sitemap_changefreq', $page->sitemap_changefreq) === $k)>{{ $l }}</option>@endforeach</select></div>
        </div></div>

        <div class="d-flex justify-content-between">
            <div>@if($page->exists)@can('seo-pages-delete')<button type="submit" form="pgDelete" class="btn btn-outline-danger" onclick="return confirm('Remove these settings? The page falls back to the Global Defaults.')">Remove</button>@endcan @endif</div>
            <button class="btn btn-primary btn-lg"><i class="fas fa-save me-2"></i>Save</button>
        </div>
    </form>
    @if($page->exists)<form id="pgDelete" method="POST" action="{{ route('admin.seo_pages.destroy', $page) }}">@csrf @method('DELETE')</form>@endif
</div>
@endsection
