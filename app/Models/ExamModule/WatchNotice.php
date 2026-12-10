<?php

namespace App\Models\ExamModule;

use Illuminate\Database\Eloquent\Model;

/** 27 Nov 2026: an official notice (PDF / page on the official site) the watcher found; visible ones show on the exam / counselling page. */
class WatchNotice extends Model
{
    protected $table = 'exm_watch_notices';
    protected $guarded = ['id'];
    protected $casts = ['is_visible' => 'boolean', 'title_found' => 'boolean', 'notice_date' => 'date'];
}
