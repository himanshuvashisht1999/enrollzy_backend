@extends('admin.layouts.master')

@section('title', 'Robots & Sitemap')

@section('content')
<div class="container-fluid px-4">
    <h2 class="mb-1">Robots &amp; Sitemap</h2>
    <p class="text-muted small">What search engines may crawl (robots.txt) and the list of pages offered to them (sitemap.xml). Which page types are listed, and their priority, is set per page in Page SEO.</p>

    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-danger py-2">{{ session('error') }}</div>@endif
    @if($errors->any())<div class="alert alert-danger py-2"><ul class="mb-0 small">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif

    <form method="POST" action="{{ route('admin.seo_robots.update') }}">
        @csrf
        <div class="row g-4">
            <div class="col-lg-7">
                <div class="card shadow-sm h-100">
                    <div class="card-header bg-white fw-bold text-primary">robots.txt</div>
                    <div class="card-body">
                        <textarea name="robots_txt" rows="14" class="form-control font-monospace small">{{ old('robots_txt', $site->robots_txt) }}</textarea>
                        <div class="form-text">Shown at <a href="{{ $websiteUrl }}/robots.txt" target="_blank" rel="noopener">{{ $websiteUrl }}/robots.txt</a>. Write <code>{sitemap_url}</code> for the sitemap address. Cloudflare may add its own AI-crawler lines above this text.</div>
                    </div>
                </div>
            </div>
            <div class="col-lg-5">
                <div class="card shadow-sm mb-4 border-warning">
                    <div class="card-header bg-white fw-bold text-warning">Search engine visibility</div>
                    <div class="card-body">
                        <div class="form-check form-switch mb-2"><input type="hidden" name="noindex_all" value="0"><input class="form-check-input" type="checkbox" name="noindex_all" value="1" id="niAll" @checked(old('noindex_all', $site->noindex_all))><label class="form-check-label fw-bold" for="niAll">Hide the whole website from search engines</label></div>
                        <div class="small text-muted">While on, every page tells Google not to list it (X-Robots-Tag: noindex, nofollow), whatever the page settings say. Keep it on until launch; switch it off when the website opens to visitors.</div>
                        @if(\Illuminate\Support\Facades\Schema::hasColumn('seo_site_settings', 'noindex_thin_pages'))
                        <hr>
                        <div class="form-check form-switch mb-2"><input type="hidden" name="noindex_thin_pages" value="0"><input class="form-check-input" type="checkbox" name="noindex_thin_pages" value="1" id="niThin" @checked(old('noindex_thin_pages', $site->noindex_thin_pages ?? true))><label class="form-check-label fw-bold" for="niThin">Keep thin college pages out of Google</label></div>
                        <div class="small text-muted">A college with no programmes and no About text says noindex and is left out of the sitemap, until it gets content. The same for a college's course page with none of its own fee, fee structure, eligibility, admission process, syllabus, careers or placements (it comes back once its CRM record has one of them), and a general course page with no overview, syllabus, careers or eligibility text. A robots value in Page SEO &gt; College still wins.</div>
                        @endif
                        @if(\Illuminate\Support\Facades\Schema::hasColumn('seo_site_settings', 'filter_min_results'))
                        <hr>
                        <label class="form-label fw-bold mb-1" for="fMin">Minimum results for a filter page</label>
                        <input type="number" min="1" max="100" name="filter_min_results" id="fMin" class="form-control" style="max-width:120px" value="{{ old('filter_min_results', $site->filter_min_results ?? 3) }}">
                        <div class="small text-muted">A filter landing page (Universities in Ladakh, NDA coaching ...) with fewer results says noindex and is left out of the sitemap, until it has enough. The sitemap catches up within 6 hours.</div>
                        @endif
                        @if(\Illuminate\Support\Facades\Schema::hasColumn('seo_site_settings', 'noindex_urls'))
                        @php $niCount = collect(preg_split('/\R/', (string) old('noindex_urls', $site->noindex_urls)))->map(fn ($l) => trim(preg_replace('/#.*$/', '', $l)))->filter()->count(); @endphp
                        <hr>
                        <label class="form-label fw-bold mb-1" for="niUrls">No-index addresses <span class="badge bg-warning text-dark">{{ $niCount }}</span></label>
                        <div class="small text-muted mb-2">One address per line (full link or just the path). Each one says "noindex, follow" and is left out of the sitemap until you take it off the list. A line starting with # is a note. Use it for pages that are being reworked.</div>
                        <textarea name="noindex_urls" id="niUrls" rows="10" class="form-control font-monospace small" placeholder="https://enrollzy.com/physics&#10;/online-degrees/parul-university/bca-bachelor-of-computer-applications">{{ old('noindex_urls', $site->noindex_urls) }}</textarea>
                        @endif
                        @if(\Illuminate\Support\Facades\Schema::hasColumn('seo_site_settings', 'city_aliases'))
                        {{-- 7 Dec 2026: city nicknames for {city} in Page SEO titles and descriptions --}}
                        @php $caCount = collect(preg_split('/\R/', (string) old('city_aliases', $site->city_aliases)))->map(fn ($l) => trim(preg_replace('/#.*$/', '', $l)))->filter(fn ($l) => str_contains($l, '='))->count(); @endphp
                        <hr>
                        <label class="form-label fw-bold mb-1" for="caList">City nicknames <span class="badge bg-info text-dark">{{ $caCount }}</span></label>
                        <div class="small text-muted mb-2">One city per line: <code>Official name = name people search</code>, for example <code>Tiruchirappalli = Trichy</code>. Wherever Page SEO uses <code>{city}</code> (college pages, college course pages), the title and description then say "Tiruchirappalli (Trichy)", so the page is found under both names. It works both ways: a campus typed as "Bangalore" shows "Bangalore (Bengaluru)". Use <code>{city_name}</code> for the name alone. A line starting with # is a note.</div>
                        <textarea name="city_aliases" id="caList" rows="8" class="form-control font-monospace small" placeholder="Tiruchirappalli = Trichy&#10;Bengaluru = Bangalore">{{ old('city_aliases', $site->city_aliases) }}</textarea>
                        @endif
                    </div>
                </div>
                <div class="card shadow-sm mb-4">
                    <div class="card-header bg-white fw-bold text-primary">Sitemap</div>
                    <div class="card-body">
                        <div class="form-check form-switch mb-2"><input type="hidden" name="sitemap_enabled" value="0"><input class="form-check-input" type="checkbox" name="sitemap_enabled" value="1" id="smOn" @checked(old('sitemap_enabled', $site->sitemap_enabled))><label class="form-check-label fw-bold" for="smOn">Publish /sitemap.xml</label></div>
                        <div class="small text-muted">Address: <a href="{{ $websiteUrl }}/sitemap.xml" target="_blank" rel="noopener">{{ $websiteUrl }}/sitemap.xml</a>. Keep it off until the website is open to visitors, then switch it on and submit it in Google Search Console.</div>
                    </div>
                </div>
                @if($hasIndexNow ?? false)
                <div class="card shadow-sm mb-4">
                    <div class="card-header bg-white fw-bold text-primary">IndexNow (Bing, Yandex, Seznam, Naver)</div>
                    <div class="card-body">
                        <div class="form-check form-switch mb-2"><input type="hidden" name="indexnow_enabled" value="0"><input class="form-check-input" type="checkbox" name="indexnow_enabled" value="1" id="inOn" @checked(old('indexnow_enabled', $site->indexnow_enabled))><label class="form-check-label fw-bold" for="inOn">Tell search engines about changed pages</label></div>
                        <div class="small text-muted">When a university, college, school, coaching institute, course, blog, exam, scholarship, counselling or content page is saved in the CRM, its website address is sent to IndexNow straight away. Google does not use IndexNow (it reads the sitemap).</div>
                        @if($site->indexnow_key)
                            <div class="small mt-2">Key file: <a href="{{ $websiteUrl }}/{{ $site->indexnow_key }}.txt" target="_blank" rel="noopener">{{ $websiteUrl }}/{{ $site->indexnow_key }}.txt</a></div>
                        @endif
                        @if($site->indexnow_last_at)
                            <div class="small mt-1 text-muted">Last sent {{ $site->indexnow_last_at->format('d M Y, H:i') }}: {{ $site->indexnow_last_result }}</div>
                        @endif
                        @can('seo-robots-edit')
                            @if($site->indexnow_enabled && $site->indexnow_key)
                                <button type="submit" form="indexNowAll" class="btn btn-outline-primary btn-sm mt-3" onclick="return confirm('Send every address in the sitemap to IndexNow now?')"><i class="fas fa-paper-plane me-1"></i>Send all sitemap pages now</button>
                            @endif
                        @endcan
                    </div>
                </div>
                @endif
                <div class="card shadow-sm">
                    <div class="card-header bg-white fw-bold">Page types in the sitemap</div>
                    <ul class="list-group list-group-flush small">
                        @foreach($pages as $p)
                            <li class="list-group-item d-flex justify-content-between align-items-center">
                                <span>{{ $p->label }} <span class="text-muted">· {{ $p->group_name }}</span></span>
                                <span>@if($p->in_sitemap && $p->is_active)<span class="badge bg-success-subtle text-success">listed {{ $p->sitemap_priority }}</span>@else<span class="badge bg-light text-muted border">not listed</span>@endif
                                    @can('seo-pages-edit')<a href="{{ route('admin.seo_pages.edit', $p) }}" class="ms-1">edit</a>@endcan</span>
                            </li>
                        @endforeach
                    </ul>
                </div>
            </div>
        </div>
        <div class="text-end mt-4">@can('seo-robots-edit')<button class="btn btn-primary btn-lg"><i class="fas fa-save me-2"></i>Save</button>@endcan</div>
    </form>
    {{-- 25 Nov 2026: separate form for the IndexNow "send all" button (forms cannot be nested) --}}
    <form id="indexNowAll" method="POST" action="{{ route('admin.seo_robots.indexnow') }}">@csrf</form>
</div>
@endsection
