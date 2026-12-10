<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\ExpertiseArea;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/**
 * Experts > Expertise areas: the list experts pick from (CRM expert form, the website's application form) and the
 * website's experts page filters by. Experts keep the names, so renaming an area renames it on every expert and
 * application; an area in use can be hidden, not deleted.
 * 25 Nov 2026: sub-categories (a row with a parent): shown under their area once it is ticked; stored as "Area › Sub".
 */
class ExpertiseAreaController extends Controller
{
    public function index()
    {
        $hasParents = ExpertiseArea::hasParents();
        $all = ExpertiseArea::orderBy('sort_order')->orderBy('name')->get();
        $areas = $hasParents ? $all->whereNull('parent_id')->values() : $all;
        foreach ($areas as $a) {
            $a->used = $this->usedBy($a->name);
            $a->subs = $hasParents ? $all->where('parent_id', $a->id)->values()->each(fn ($s) => $s->used = $this->usedBy($a->name . ExpertiseArea::SEP . $s->name)) : collect();
        }
        return view('admin.experts.expertise-areas', compact('areas', 'hasParents'));
    }

    public function store(Request $request)
    {
        $parentId = ExpertiseArea::hasParents() && $request->filled('parent_id') ? (int) $request->input('parent_id') : null;
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100', 'not_regex:/›/', Rule::unique('expert_expertise_areas', 'name')->where(fn ($q) => $parentId ? $q->where('parent_id', $parentId) : (ExpertiseArea::hasParents() ? $q->whereNull('parent_id') : $q))],
            'parent_id' => ['nullable', 'integer', Rule::exists('expert_expertise_areas', 'id')->where(fn ($q) => ExpertiseArea::hasParents() ? $q->whereNull('parent_id') : $q)],
        ], ['name.unique' => $parentId ? 'This sub-category already exists under that area.' : 'This expertise area already exists.', 'name.not_regex' => 'The name cannot contain "›".']);
        $siblings = ExpertiseArea::query()->when(ExpertiseArea::hasParents(), fn ($q) => $parentId ? $q->where('parent_id', $parentId) : $q->whereNull('parent_id'));
        ExpertiseArea::create(['name' => trim($data['name']), 'sort_order' => (int) $siblings->max('sort_order') + 1, 'status' => true] + (ExpertiseArea::hasParents() ? ['parent_id' => $parentId] : []));
        return back()->with('success', $parentId ? 'Sub-category added.' : 'Expertise area added.');
    }

    public function update(Request $request, ExpertiseArea $area)
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100', 'not_regex:/›/', Rule::unique('expert_expertise_areas', 'name')->ignore($area->id)
                ->where(fn ($q) => ExpertiseArea::hasParents() ? ($area->parent_id ? $q->where('parent_id', $area->parent_id) : $q->whereNull('parent_id')) : $q)],
            'sort_order' => 'nullable|integer|min:0',
        ], ['name.not_regex' => 'The name cannot contain "›".']);
        $oldLabel = $area->label();
        $oldName = $area->name;
        $new = trim($data['name']);
        DB::transaction(function () use ($area, $data, $oldLabel, $oldName, $new, $request) {
            $area->update(['name' => $new, 'sort_order' => (int) ($data['sort_order'] ?? $area->sort_order), 'status' => $request->boolean('status')]);
            if ($oldName === $new) return;
            $area->refresh();
            foreach (['experts', 'expert_applications'] as $table) {
                $this->rename($table, $oldLabel, $area->label());
                // a main area renamed: its sub-categories' stored "Old › Sub" follow
                if (!$area->parent_id) $this->renamePrefix($table, $oldName . ExpertiseArea::SEP, $new . ExpertiseArea::SEP);
            }
        });
        return back()->with('success', $oldName !== $new ? "Renamed to \"$new\" on every expert and application." : ($area->parent_id ? 'Sub-category saved.' : 'Expertise area saved.'));
    }

    public function destroy(ExpertiseArea $area)
    {
        if (ExpertiseArea::hasParents() && !$area->parent_id && ExpertiseArea::where('parent_id', $area->id)->exists()) {
            return back()->with('error', 'This area has sub-categories. Delete or move them first, or hide the area (untick Active).');
        }
        if ($n = $this->usedBy($area->label())) {
            return back()->with('error', "$n " . ($n === 1 ? 'expert or application uses' : 'experts or applications use') . ' this ' . ($area->parent_id ? 'sub-category' : 'area') . '. Hide it instead (untick Active).');
        }
        $area->delete();
        return back()->with('success', ($area->parent_id ? 'Sub-category' : 'Expertise area') . ' deleted.');
    }

    /** experts and applications that have this area (or "Area › Sub") */
    private function usedBy(string $label): int
    {
        // read in PHP: names may be stored with escaped characters, so a LIKE on the text could miss them
        return collect(['experts', 'expert_applications'])->sum(fn ($t) => DB::table($t)->whereNotNull('expertise_areas')->get(['expertise_areas'])
            ->filter(fn ($r) => in_array($label, (array) json_decode((string) $r->expertise_areas, true), true))->count());
    }

    private function rename(string $table, string $old, string $new): void
    {
        DB::table($table)->whereNotNull('expertise_areas')->get(['id', 'expertise_areas'])
            ->each(function ($r) use ($table, $old, $new) {
                $list = (array) json_decode((string) $r->expertise_areas, true);
                if (!in_array($old, $list, true)) return;
                $list = array_values(array_unique(array_map(fn ($x) => $x === $old ? $new : $x, $list)));
                DB::table($table)->where('id', $r->id)->update(['expertise_areas' => json_encode($list, JSON_UNESCAPED_UNICODE)]);
            });
    }

    private function renamePrefix(string $table, string $old, string $new): void
    {
        DB::table($table)->whereNotNull('expertise_areas')->get(['id', 'expertise_areas'])
            ->each(function ($r) use ($table, $old, $new) {
                $list = (array) json_decode((string) $r->expertise_areas, true);
                $changed = false;
                foreach ($list as &$x) if (is_string($x) && str_starts_with($x, $old)) { $x = $new . substr($x, strlen($old)); $changed = true; }
                unset($x);
                if ($changed) DB::table($table)->where('id', $r->id)->update(['expertise_areas' => json_encode(array_values(array_unique($list)), JSON_UNESCAPED_UNICODE)]);
            });
    }
}
