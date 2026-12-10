<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** 30 Nov 2026: what a student did on their details page (open, course, university, scholarship, link, whatsapp, callback). */
class LeadShareEvent extends Model
{
    public $timestamps = false;

    protected $fillable = ['share_id', 'type', 'ref', 'created_at'];

    protected $casts = ['created_at' => 'datetime'];
}
