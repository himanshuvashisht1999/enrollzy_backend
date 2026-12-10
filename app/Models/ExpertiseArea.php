<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Schema;

/**
 * An expertise an expert can have (Career Guidance, Study Abroad...): the list is managed in the CRM.
 * 25 Nov 2026: a row with parent_id is a sub-category (Career Guidance > After Class 10). Experts and applications store a
 * sub-category as "Parent › Sub" (SEP), next to the main area names.
 */
class ExpertiseArea extends Model
{
    public const SEP = ' › ';

    protected $table = 'expert_expertise_areas';
    protected $fillable = ['parent_id', 'name', 'sort_order', 'status'];
    protected $casts = ['status' => 'boolean'];

    public function parent() { return $this->belongsTo(self::class, 'parent_id'); }
    public function children() { return $this->hasMany(self::class, 'parent_id')->orderBy('sort_order')->orderBy('name'); }

    public static function hasParents(): bool
    {
        static $has = null;
        return $has ??= Schema::hasColumn('expert_expertise_areas', 'parent_id');
    }

    /** active main areas in the admin's order (what forms offer and the website filters by) */
    public static function names(): array
    {
        $q = static::where('status', true);
        if (static::hasParents()) $q->whereNull('parent_id');
        return $q->orderBy('sort_order')->orderBy('name')->pluck('name')->all();
    }

    /** active sub-categories per main area: ['Career Guidance' => ['After Class 10', ...]] */
    public static function subNames(): array
    {
        if (!static::hasParents()) return [];
        $out = [];
        foreach (static::whereNull('parent_id')->where('status', true)->orderBy('sort_order')->orderBy('name')->with(['children' => fn ($q) => $q->where('status', true)])->get() as $p)
            if ($p->children->isNotEmpty()) $out[$p->name] = $p->children->pluck('name')->all();
        return $out;
    }

    /** every value an expert may have (hidden ones too): main names and "Main › Sub" */
    public static function allLabels(): array
    {
        if (!static::hasParents()) return static::pluck('name')->all();
        $rows = static::get(['id', 'parent_id', 'name']);
        $byId = $rows->keyBy('id');
        return $rows->map(fn ($r) => $r->parent_id ? (($byId[$r->parent_id]->name ?? '?') . self::SEP . $r->name) : $r->name)->all();
    }

    /** 25 Nov 2026 (owner): one main area per expert + only its sub-categories (the first main area wins) */
    public static function oneMain(array $vals): array
    {
        $main = collect($vals)->first(fn ($v) => !str_contains((string) $v, self::SEP));
        if (!$main) return [];
        return array_values(array_unique(array_merge([$main], array_filter($vals, fn ($v) => str_starts_with((string) $v, $main . self::SEP)))));
    }

    /** how this row is stored on experts: "Main" or "Main › Sub" */
    public function label(): string
    {
        return $this->parent_id ? (($this->parent->name ?? '?') . self::SEP . $this->name) : $this->name;
    }
}
