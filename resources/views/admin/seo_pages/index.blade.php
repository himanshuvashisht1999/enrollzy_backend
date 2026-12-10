@extends('admin.layouts.master')

@section('title', 'Page SEO')

@section('content')
<div class="container-fluid px-4">
    <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
        <div>
            <h2 class="mb-0">Page SEO</h2>
            <p class="text-muted small mb-0">Title, description, canonical, robots, social sharing and sitemap settings of every page of the website. Texts can use {placeholders} the page fills in (shown on each page's form). Empty fields fall back to Global Defaults.</p>
        </div>
        <div class="d-flex gap-2">
            <form method="GET" class="d-flex gap-2">
                <input type="search" name="q" value="{{ $q }}" class="form-control" placeholder="Search page, address or title">
                <button class="btn btn-outline-secondary">Search</button>
            </form>
            @can('seo-pages-add')<a href="{{ route('admin.seo_pages.create') }}" class="btn btn-primary"><i class="fas fa-plus me-1"></i> Add page</a>@endcan
        </div>
    </div>

    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif

    @forelse($pages as $group => $rows)
        <div class="card shadow-sm mb-3">
            <div class="card-header bg-white fw-bold">{{ $group }} <span class="badge bg-light text-dark border">{{ $rows->count() }}</span></div>
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0 small">
                    <thead class="table-light"><tr><th style="width:22%">Page</th><th>Title</th><th style="width:9%">Robots</th><th style="width:11%">Sitemap</th><th style="width:7%">Status</th><th style="width:8%"></th></tr></thead>
                    <tbody>
                    @foreach($rows as $p)
                        <tr>
                            <td><div class="fw-bold">{{ $p->label }}</div><div class="text-muted">{{ $p->sample_url }}</div><code class="small">{{ $p->page_key }}</code></td>
                            <td>{{ $p->title ?: '—' }}@if($p->description)<div class="text-muted text-truncate" style="max-width:520px">{{ $p->description }}</div>@endif</td>
                            <td>{{ $p->robots ?: 'default' }}</td>
                            <td>@if($p->in_sitemap)<span class="badge bg-success-subtle text-success">Included</span> <span class="text-muted">{{ $p->sitemap_priority ?? '' }}</span>@else<span class="badge bg-light text-muted border">Not included</span>@endif</td>
                            <td>@if($p->is_active)<span class="badge bg-success-subtle text-success">On</span>@else<span class="badge bg-secondary-subtle text-secondary">Off</span>@endif</td>
                            <td class="text-end">@can('seo-pages-edit')<a href="{{ route('admin.seo_pages.edit', $p) }}" class="btn btn-sm btn-outline-primary">Edit</a>@endcan</td>
                        </tr>
                    @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    @empty
        <div class="alert alert-light border">No pages yet. Import the SEO module SQL file, or add a page.</div>
    @endforelse
</div>
@endsection
