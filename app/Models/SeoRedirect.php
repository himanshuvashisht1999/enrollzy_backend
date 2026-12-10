<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** One redirect of the website: an old address sends visitors and search engines to a new one (or says it is gone). */
class SeoRedirect extends Model
{
    protected $table = 'seo_redirects';

    protected $fillable = ['from_path', 'to_url', 'status_code', 'match_type', 'is_active', 'note'];

    protected $casts = ['is_active' => 'boolean', 'last_hit_at' => 'datetime'];

    public const STATUSES = [301 => '301 Moved permanently', 302 => '302 Moved temporarily', 410 => '410 Gone (page removed)'];
    public const MATCH_TYPES = ['exact' => 'Exact address', 'prefix' => 'Address starting with'];
}
