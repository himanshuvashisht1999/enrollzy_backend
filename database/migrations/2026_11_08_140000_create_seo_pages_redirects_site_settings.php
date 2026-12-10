<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * SEO module sub-modules (everything SEO is edited in the CRM, nothing hard-coded on the website):
 *  - seo_pages: title / description / canonical / robots / social / sitemap settings for every page type of the website,
 *    as templates with {placeholders} filled by the page (e.g. "{name} - Courses, Fees | {site}");
 *  - seo_redirects: old address -> new address redirects (301 / 302 / 410);
 *  - seo_site_settings: one row: preferred domain, https and www handling, robots.txt text, sitemap on/off.
 * Raw SQL so database/db_changes_2026_11_08_seo_module.sql does exactly the same on live.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement(<<<'SQL'
CREATE TABLE IF NOT EXISTS seo_pages (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    page_key VARCHAR(80) NOT NULL,
    label VARCHAR(150) NOT NULL,
    group_name VARCHAR(60) NULL,
    sample_url VARCHAR(255) NULL,
    variables VARCHAR(500) NULL,
    title VARCHAR(255) NULL,
    description TEXT NULL,
    keywords VARCHAR(500) NULL,
    h1 VARCHAR(255) NULL,
    canonical VARCHAR(255) NULL,
    robots VARCHAR(60) NULL,
    og_title VARCHAR(255) NULL,
    og_description TEXT NULL,
    og_image VARCHAR(255) NULL,
    in_sitemap TINYINT(1) NOT NULL DEFAULT 1,
    sitemap_priority DECIMAL(2,1) NULL,
    sitemap_changefreq VARCHAR(20) NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    UNIQUE KEY seo_pages_page_key_unique (page_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
SQL);
        DB::statement(<<<'SQL'
CREATE TABLE IF NOT EXISTS seo_redirects (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    from_path VARCHAR(500) NOT NULL,
    to_url VARCHAR(1000) NULL,
    status_code SMALLINT UNSIGNED NOT NULL DEFAULT 301,
    match_type VARCHAR(10) NOT NULL DEFAULT 'exact',
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    hits INT UNSIGNED NOT NULL DEFAULT 0,
    last_hit_at TIMESTAMP NULL,
    note VARCHAR(255) NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    KEY seo_redirects_from_path (from_path(191))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
SQL);
        DB::statement(<<<'SQL'
CREATE TABLE IF NOT EXISTS seo_site_settings (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    preferred_host VARCHAR(190) NULL,
    force_https TINYINT(1) NOT NULL DEFAULT 1,
    www_redirect VARCHAR(20) NOT NULL DEFAULT 'none',
    robots_txt TEXT NULL,
    sitemap_enabled TINYINT(1) NOT NULL DEFAULT 0,
    noindex_all TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
SQL);
    }

    public function down(): void
    {
        Schema::dropIfExists('seo_pages');
        Schema::dropIfExists('seo_redirects');
        Schema::dropIfExists('seo_site_settings');
    }
};
