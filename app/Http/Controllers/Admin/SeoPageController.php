<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\SeoPage;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\File;

/** SEO > Page SEO: title, description, canonical, robots, social and sitemap settings of every page type of the website. */
class SeoPageController extends Controller
{
    public function index(Request $request)
    {
        $q = trim((string) $request->query('q'));
        $pages = SeoPage::query()
            ->when($q !== '', fn ($w) => $w->where(fn ($x) => $x->where('label', 'like', "%{$q}%")->orWhere('page_key', 'like', "%{$q}%")
                ->orWhere('title', 'like', "%{$q}%")->orWhere('sample_url', 'like', "%{$q}%")))
            ->orderBy('group_name')->orderBy('label')->get()->groupBy(fn ($p) => $p->group_name ?: 'Other');
        return view('admin.seo_pages.index', compact('pages', 'q'));
    }

    public function create()
    {
        return view('admin.seo_pages.form', ['page' => new SeoPage(['in_sitemap' => true, 'is_active' => true])]);
    }

    public function store(Request $request)
    {
        $page = new SeoPage();
        $this->save($request, $page);
        return redirect()->route('admin.seo_pages.index')->with('success', 'Page SEO added.');
    }

    public function edit(SeoPage $seoPage)
    {
        return view('admin.seo_pages.form', ['page' => $seoPage]);
    }

    public function update(Request $request, SeoPage $seoPage)
    {
        $this->save($request, $seoPage);
        return redirect()->route('admin.seo_pages.index')->with('success', 'Page SEO for "' . $seoPage->label . '" saved. The website uses it within a minute.');
    }

    public function destroy(SeoPage $seoPage)
    {
        $seoPage->delete();
        return redirect()->route('admin.seo_pages.index')->with('success', 'Page SEO removed: the page falls back to the Global Defaults.');
    }

    private function save(Request $request, SeoPage $page): void
    {
        $data = $request->validate([
            'page_key' => 'required|string|max:80|regex:/^[a-z0-9._-]+$/|unique:seo_pages,page_key' . ($page->exists ? ',' . $page->id : ''),
            'label' => 'required|string|max:150',
            'group_name' => 'nullable|string|max:60',
            'sample_url' => 'nullable|string|max:255',
            'variables' => 'nullable|string|max:500',
            'title' => 'nullable|string|max:255',
            'description' => 'nullable|string|max:2000',
            'keywords' => 'nullable|string|max:500',
            'h1' => 'nullable|string|max:255',
            'canonical' => 'nullable|string|max:255',
            'robots' => ['nullable', \Illuminate\Validation\Rule::in(array_filter(array_keys(SeoPage::ROBOTS)))],
            'og_title' => 'nullable|string|max:255',
            'og_description' => 'nullable|string|max:2000',
            'og_image' => 'nullable|image|max:2048',
            'remove_og_image' => 'nullable|boolean',
            'sitemap_priority' => 'nullable|numeric|min:0|max:1',
            'sitemap_changefreq' => ['nullable', \Illuminate\Validation\Rule::in(array_filter(array_keys(SeoPage::CHANGEFREQ)))],
        ]);
        $data['in_sitemap'] = $request->boolean('in_sitemap');
        $data['is_active'] = $request->boolean('is_active');
        unset($data['og_image'], $data['remove_og_image']);

        if ($request->boolean('remove_og_image') && $page->og_image) {
            if (File::exists(public_path($page->og_image))) File::delete(public_path($page->og_image));
            $data['og_image'] = null;
        }
        if ($request->hasFile('og_image')) {
            $dir = public_path('uploads/seo/pages');
            if (!File::exists($dir)) File::makeDirectory($dir, 0755, true);
            $file = $request->file('og_image');
            $name = time() . '_' . preg_replace('/[^a-z0-9._-]/', '-', $data['page_key']) . '.' . $file->getClientOriginalExtension();
            $file->move($dir, $name);
            if ($page->og_image && File::exists(public_path($page->og_image))) File::delete(public_path($page->og_image));
            $data['og_image'] = 'uploads/seo/pages/' . $name;
        }
        $page->fill($data)->save();
    }
}
