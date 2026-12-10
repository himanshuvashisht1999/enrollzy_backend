<?php

namespace App\Models\ExamModule;

use Illuminate\Database\Eloquent\Model;

/** 27 Nov 2026: an official page the watcher reads for an exam or counselling (App\Services\ExamModule\Watcher\Watcher). */
class WatchSource extends Model
{
    protected $table = 'exm_watch_sources';
    protected $guarded = ['id'];
    protected $casts = ['is_active' => 'boolean', 'auto_added' => 'boolean', 'next_check_at' => 'datetime', 'last_checked_at' => 'datetime',
        'last_changed_at' => 'datetime', 'last_ai_at' => 'datetime'];
    protected $hidden = ['last_text', 'last_links'];

    public function entityName(): string
    {
        $row = $this->entity_type === 'exam'
            ? \Illuminate\Support\Facades\DB::table('exm_exams')->where('id', $this->entity_id)->first(['name', 'short_name'])
            : \Illuminate\Support\Facades\DB::table('cns_counsellings')->where('id', $this->entity_id)->first(['name', 'short_name']);
        return $row ? (string) ($row->short_name ?: $row->name) : ucfirst($this->entity_type) . ' #' . $this->entity_id;
    }
}
