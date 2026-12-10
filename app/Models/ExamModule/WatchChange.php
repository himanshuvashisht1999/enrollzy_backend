<?php

namespace App\Models\ExamModule;

use Illuminate\Database\Eloquent\Model;

/** 27 Nov 2026: a date / cut-off change the watcher found (applied automatically, or waiting for approval). */
class WatchChange extends Model
{
    protected $table = 'exm_watch_changes';
    protected $guarded = ['id'];
    protected $casts = ['proposed' => 'array', 'before' => 'array', 'quote_found' => 'boolean', 'decided_at' => 'datetime', 'confidence' => 'float'];

    public function source()
    {
        return $this->belongsTo(WatchSource::class, 'source_id');
    }
}
