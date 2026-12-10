<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** SEO of one page type of the website (by its route name), as templates with {placeholders} the page fills in. */
class SeoPage extends Model
{
    protected $table = 'seo_pages';

    protected $fillable = [
        'page_key', 'label', 'group_name', 'sample_url', 'variables', 'title', 'description', 'keywords', 'h1', 'canonical', 'robots',
        'og_title', 'og_description', 'og_image', 'in_sitemap', 'sitemap_priority', 'sitemap_changefreq', 'is_active',
    ];

    protected $casts = ['in_sitemap' => 'boolean', 'is_active' => 'boolean', 'sitemap_priority' => 'float'];

    public const ROBOTS = ['' => 'Default (Global Defaults)', 'index, follow' => 'index, follow', 'noindex, follow' => 'noindex, follow', 'noindex, nofollow' => 'noindex, nofollow', 'index, nofollow' => 'index, nofollow'];
    public const CHANGEFREQ = ['' => 'Default', 'always' => 'always', 'hourly' => 'hourly', 'daily' => 'daily', 'weekly' => 'weekly', 'monthly' => 'monthly', 'yearly' => 'yearly', 'never' => 'never'];
}
