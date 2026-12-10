<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** 6 Dec 2026: a folder of CRM > Company Documents (is_meeting = its documents are meetings: board, AGM / EGM ...). */
class CompanyDocumentCategory extends Model
{
    protected $fillable = ['name', 'slug', 'icon', 'hint', 'is_meeting', 'sort_order'];
    protected $casts = ['is_meeting' => 'boolean'];

    public function documents()
    {
        return $this->hasMany(CompanyDocument::class, 'category_id');
    }
}
