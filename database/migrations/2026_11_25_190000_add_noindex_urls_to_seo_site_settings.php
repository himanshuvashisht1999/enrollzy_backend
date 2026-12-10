<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** 25 Nov 2026: SEO > Robots & Sitemap > "No-index addresses" - pages that say noindex and stay out of the sitemap. */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('seo_site_settings', 'noindex_urls')) {
            Schema::table('seo_site_settings', function (Blueprint $table) {
                $table->mediumText('noindex_urls')->nullable()->after('noindex_thin_pages');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('seo_site_settings', 'noindex_urls')) {
            Schema::table('seo_site_settings', fn (Blueprint $table) => $table->dropColumn('noindex_urls'));
        }
    }
};
