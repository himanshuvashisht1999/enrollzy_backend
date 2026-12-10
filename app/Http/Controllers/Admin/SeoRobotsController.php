<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\SeoPage;
use App\Models\SeoSiteSetting;
use App\Services\Seo\IndexNow;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/** SEO > Robots & Sitemap: the website's robots.txt text and whether /sitemap.xml is published (which pages: Page SEO). */
class SeoRobotsController extends Controller
{
    public function edit()
    {
        $site = SeoSiteSetting::current();
        $pages = SeoPage::orderBy('group_name')->orderBy('label')->get(['id', 'label', 'group_name', 'page_key', 'in_sitemap', 'sitemap_priority', 'sitemap_changefreq', 'is_active']);
        $websiteUrl = $site->preferred_host ? 'https://' . $site->preferred_host : rtrim((string) config('cns.frontend_url'), '/');
        $hasIndexNow = Schema::hasColumn('seo_site_settings', 'indexnow_enabled');
        return view('admin.seo_robots.edit', compact('site', 'pages', 'websiteUrl', 'hasIndexNow'));
    }

    public function update(Request $request)
    {
        $data = $request->validate(['robots_txt' => 'nullable|string|max:20000']);
        $data['sitemap_enabled'] = $request->boolean('sitemap_enabled');
        $data['noindex_all'] = $request->boolean('noindex_all');
        // 24 Nov 2026 (SEO O3): only once the column exists (SQL db_changes_2026_11_24_seo_launch_fixes.sql)
        if (Schema::hasColumn('seo_site_settings', 'noindex_thin_pages')) $data['noindex_thin_pages'] = $request->boolean('noindex_thin_pages');
        // 26 Nov 2026: a filter landing page needs at least this many results to be indexed and in the sitemap
        if (Schema::hasColumn('seo_site_settings', 'filter_min_results')) {
            $request->validate(['filter_min_results' => 'nullable|integer|min:1|max:100']);
            $data['filter_min_results'] = (int) $request->input('filter_min_results') ?: 3;
        }
        // 25 Nov 2026: "No-index addresses", one per line ("#" = a note); blank lines and spaces tidied
        if (Schema::hasColumn('seo_site_settings', 'noindex_urls')) {
            $request->validate(['noindex_urls' => 'nullable|string|max:1000000']);
            $lines = array_map('trim', preg_split('/\R/', (string) $request->input('noindex_urls', '')));
            $data['noindex_urls'] = trim(implode("\n", array_filter($lines, fn ($l, $i) => $l !== '' || ($i > 0 && $lines[$i - 1] !== ''), ARRAY_FILTER_USE_BOTH))) ?: null;
        }
        // 7 Dec 2026: "City nicknames" ("Tiruchirappalli = Trichy"), only when the form sent the box (an older form keeps the list)
        if (Schema::hasColumn('seo_site_settings', 'city_aliases') && $request->has('city_aliases')) {
            $request->validate(['city_aliases' => 'nullable|string|max:20000']);
            $lines = array_map(fn ($l) => trim(preg_replace('/[ \t]+/', ' ', $l)), preg_split('/\R/', (string) $request->input('city_aliases', '')));
            $data['city_aliases'] = trim(implode("\n", array_filter($lines, fn ($l, $i) => $l !== '' || ($i > 0 && $lines[$i - 1] !== ''), ARRAY_FILTER_USE_BOTH))) ?: null;
        }
        $site = SeoSiteSetting::first() ?? new SeoSiteSetting(['force_https' => true, 'www_redirect' => 'none']);
        // 25 Nov 2026: IndexNow switch; a key is made the first time it is switched on (kept afterwards, so the key file stays valid)
        if (Schema::hasColumn('seo_site_settings', 'indexnow_enabled')) {
            $data['indexnow_enabled'] = $request->boolean('indexnow_enabled');
            if ($data['indexnow_enabled'] && !$site->indexnow_key) $data['indexnow_key'] = Str::lower(Str::random(32));
        }
        $site->fill($data)->save();
        return redirect()->route('admin.seo_robots.edit')->with('success', 'Robots & sitemap settings saved. The website applies them within a minute.');
    }

    /** 25 Nov 2026: sends every address in the website's sitemap to IndexNow (Bing, Yandex, Seznam, Naver). */
    public function indexNowAll()
    {
        if (!IndexNow::config()) {
            return redirect()->route('admin.seo_robots.edit')->with('error', 'Switch IndexNow on and save first (and wait a minute for the website to show the key file).');
        }
        $urls = IndexNow::sitemapUrls();
        if (!$urls) return redirect()->route('admin.seo_robots.edit')->with('error', 'The website sitemap could not be read (is "Publish /sitemap.xml" on?).');
        [$ok, $msg] = IndexNow::submit($urls);
        return redirect()->route('admin.seo_robots.edit')->with($ok ? 'success' : 'error', 'IndexNow: ' . $msg);
    }
}
