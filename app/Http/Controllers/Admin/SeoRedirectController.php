<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\SeoRedirect;
use App\Models\SeoSiteSetting;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** SEO > Redirects: the website's domain rules (preferred domain, https, www) and old address -> new address redirects. */
class SeoRedirectController extends Controller
{
    public function index(Request $request)
    {
        $q = trim((string) $request->query('q'));
        $redirects = SeoRedirect::query()
            ->when($q !== '', fn ($w) => $w->where(fn ($x) => $x->where('from_path', 'like', "%{$q}%")->orWhere('to_url', 'like', "%{$q}%")->orWhere('note', 'like', "%{$q}%")))
            ->orderByDesc('id')->paginate(50)->withQueryString();
        $site = SeoSiteSetting::current();
        $edit = $request->filled('edit') ? SeoRedirect::find($request->query('edit')) : null;
        return view('admin.seo_redirects.index', compact('redirects', 'site', 'q', 'edit'));
    }

    /** The domain rules: which domain is the real one, https, and www.example.com <-> example.com. */
    public function updateDomain(Request $request)
    {
        $data = $request->validate([
            'preferred_host' => ['nullable', 'string', 'max:190', 'regex:/^(?!https?:\/\/)[a-z0-9.-]+\.[a-z]{2,}$/i'],
            'www_redirect' => ['required', Rule::in(array_keys(SeoSiteSetting::WWW_MODES))],
        ], ['preferred_host.regex' => 'Enter only the domain, e.g. enrollzy.com (no https:// and no slash).']);
        $data['preferred_host'] = $data['preferred_host'] ? strtolower(preg_replace('/^www\./i', '', $data['preferred_host'])) : null;
        $data['force_https'] = $request->boolean('force_https');
        $site = SeoSiteSetting::first() ?? new SeoSiteSetting();
        $site->fill($data)->save();
        return redirect()->route('admin.seo_redirects.index')->with('success', 'Domain rules saved. The website applies them within a minute.');
    }

    public function store(Request $request)
    {
        SeoRedirect::create($this->validated($request));
        return redirect()->route('admin.seo_redirects.index')->with('success', 'Redirect added.');
    }

    public function update(Request $request, SeoRedirect $seoRedirect)
    {
        $seoRedirect->update($this->validated($request, $seoRedirect));
        return redirect()->route('admin.seo_redirects.index')->with('success', 'Redirect saved.');
    }

    public function toggle(SeoRedirect $seoRedirect)
    {
        $seoRedirect->update(['is_active' => !$seoRedirect->is_active]);
        return back()->with('success', 'Redirect ' . ($seoRedirect->is_active ? 'switched on.' : 'switched off.'));
    }

    public function destroy(SeoRedirect $seoRedirect)
    {
        $seoRedirect->delete();
        return redirect()->route('admin.seo_redirects.index')->with('success', 'Redirect deleted.');
    }

    private function validated(Request $request, ?SeoRedirect $current = null): array
    {
        $data = $request->validate([
            'from_path' => ['required', 'string', 'max:500', 'regex:/^\/\S*$/'],
            'to_url' => ['nullable', 'required_unless:status_code,410', 'string', 'max:1000', 'regex:/^(\/\S*|https?:\/\/\S+)$/'],
            'status_code' => ['required', Rule::in(array_keys(SeoRedirect::STATUSES))],
            'match_type' => ['required', Rule::in(array_keys(SeoRedirect::MATCH_TYPES))],
            'note' => 'nullable|string|max:255',
        ], [
            'from_path.regex' => 'The old address must start with / (e.g. /old-page), without the domain.',
            'to_url.regex' => 'The new address must start with / or be a full https:// address.',
        ]);
        // one spelling: leading slash, no trailing slash (the website compares addresses the same way)
        $data['from_path'] = '/' . trim($data['from_path'], '/');
        if ((int) $data['status_code'] === 410) $data['to_url'] = null;
        if ($data['to_url'] !== null && rtrim($data['to_url'], '/') === rtrim($data['from_path'], '/')) {
            throw \Illuminate\Validation\ValidationException::withMessages(['to_url' => 'The new address is the same as the old one: that would loop.']);
        }
        $dup = SeoRedirect::where('from_path', $data['from_path'])->where('match_type', $data['match_type'])->when($current, fn ($q) => $q->where('id', '!=', $current->id))->exists();
        if ($dup) throw \Illuminate\Validation\ValidationException::withMessages(['from_path' => 'A redirect for this address already exists.']);
        $data['is_active'] = $request->boolean('is_active', true);
        return $data;
    }
}
