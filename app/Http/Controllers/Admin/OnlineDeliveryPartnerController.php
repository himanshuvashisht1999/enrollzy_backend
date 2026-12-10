<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * 3 Dec 2026 (owner): companies that deliver a university's online programmes (e.g. upGrad delivers two of O.P. Jindal's MBAs).
 * A programme picks its partner on its "Online page" tab; the website shows "Delivered with ..." and a partner page.
 * A partner with programmes is never deleted: switch it off instead.
 */
class OnlineDeliveryPartnerController extends Controller
{
    public function index(Request $request)
    {
        abort_unless(\Illuminate\Support\Facades\Schema::hasTable('online_delivery_partners'), 404, 'Import db_changes_2026_12_03_online_programme_pages.sql first.');
        $partners = DB::table('online_delivery_partners as p')
            ->select('p.*')->selectRaw('(SELECT COUNT(*) FROM organisation_courses oc WHERE oc.delivery_partner_id = p.id) AS programmes')
            ->orderBy('p.name')->get();
        // programmes that name the partner in their "Related programmes" (e.g. JGU's page lists its two MBAs run with upGrad)
        $mentions = DB::table('organisation_courses as oc')->join('organisations as o', 'o.id', '=', 'oc.organisation_id')->join('courses as c', 'c.id', '=', 'oc.course_id')
            ->where('oc.online_details', 'like', '%"delivered_with":%')->get(['oc.id', 'oc.online_details', 'o.name as uni', 'c.name as course'])
            ->flatMap(fn ($r) => collect(json_decode((string) $r->online_details, true)['related'] ?? [])
                ->filter(fn ($x) => is_array($x) && !empty($x['delivered_with']))
                ->map(fn ($x) => (object) ['id' => $r->id, 'uni' => $r->uni, 'course' => $r->course, 'name' => $x['name'] ?? '', 'partner' => mb_strtolower(trim($x['delivered_with']))]));
        $partners->each(fn ($p) => $p->related = $mentions->where('partner', mb_strtolower($p->name))->count());
        $edit = $request->filled('edit') ? $partners->firstWhere('id', (int) $request->input('edit')) : null;
        $programmes = $edit ? DB::table('organisation_courses as oc')->join('organisations as o', 'o.id', '=', 'oc.organisation_id')->join('courses as c', 'c.id', '=', 'oc.course_id')
            ->where('oc.delivery_partner_id', $edit->id)->orderBy('o.name')->get(['oc.id', 'o.name as uni', 'c.name as course']) : collect();
        $related = $edit ? $mentions->where('partner', mb_strtolower($edit->name))->values() : collect();
        return view('admin.online-delivery-partners.index', compact('partners', 'edit', 'programmes', 'related'));
    }

    public function store(Request $request)
    {
        $d = $this->data($request);
        $d['slug'] = $this->slug($d['name']);
        DB::table('online_delivery_partners')->insert($d + ['created_at' => now(), 'updated_at' => now()]);
        return redirect()->route('admin.online-delivery-partners.index')->with('success', $d['name'] . ' added.');
    }

    public function update(Request $request, int $partner)
    {
        abort_unless(DB::table('online_delivery_partners')->where('id', $partner)->exists(), 404);
        $d = $this->data($request);
        DB::table('online_delivery_partners')->where('id', $partner)->update($d + ['updated_at' => now()]);
        // programme pages that show this partner refresh (their cache key follows organisation_courses.updated_at)
        DB::table('organisation_courses')->where('delivery_partner_id', $partner)->update(['updated_at' => now()]);
        return redirect()->route('admin.online-delivery-partners.index')->with('success', $d['name'] . ' saved.');
    }

    private function data(Request $request): array
    {
        $v = $request->validate([
            'name' => 'required|string|max:150', 'website' => 'nullable|url|max:255', 'logo' => 'nullable|url|max:255',
            'about' => 'nullable|string|max:3000', 'status' => 'nullable|boolean',
        ]);
        return ['name' => trim($v['name']), 'website' => $v['website'] ?? null, 'logo' => $v['logo'] ?? null,
            'about' => isset($v['about']) ? trim(strip_tags($v['about'])) : null, 'status' => $request->boolean('status') ? 1 : 0];
    }

    private function slug(string $name): string
    {
        $base = Str::slug($name) ?: 'partner';
        for ($s = $base, $i = 2; DB::table('online_delivery_partners')->where('slug', $s)->exists(); $i++) $s = $base . '-' . $i;
        return $s;
    }
}
