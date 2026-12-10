<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** One row: the website's preferred domain, https and www handling, robots.txt text and sitemap switch. */
class SeoSiteSetting extends Model
{
    protected $table = 'seo_site_settings';

    protected $fillable = ['preferred_host', 'force_https', 'www_redirect', 'robots_txt', 'sitemap_enabled', 'noindex_all', 'noindex_thin_pages', 'filter_min_results', 'noindex_urls', 'city_aliases', 'indexnow_enabled', 'indexnow_key', 'indexnow_last_at', 'indexnow_last_result'];

    protected $casts = ['force_https' => 'boolean', 'sitemap_enabled' => 'boolean', 'noindex_all' => 'boolean', 'noindex_thin_pages' => 'boolean', 'indexnow_enabled' => 'boolean', 'indexnow_last_at' => 'datetime'];

    public const WWW_MODES = ['to_non_www' => 'www.example.com → example.com', 'to_www' => 'example.com → www.example.com', 'none' => 'No www redirect'];

    public static function current(): self
    {
        return self::first() ?? new self(['force_https' => true, 'www_redirect' => 'none', 'sitemap_enabled' => false, 'noindex_all' => true, 'noindex_thin_pages' => true]);
    }
}
