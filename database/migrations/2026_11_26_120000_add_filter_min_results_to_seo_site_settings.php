<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** 26 Nov 2026: SEO > Robots & Sitemap > "Minimum results for a filter page" - fewer results: noindex + out of the sitemap. */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('seo_site_settings', 'filter_min_results')) {
            Schema::table('seo_site_settings', function (Blueprint $table) {
                $table->unsignedSmallInteger('filter_min_results')->default(3)->after('noindex_thin_pages');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('seo_site_settings', 'filter_min_results')) {
            Schema::table('seo_site_settings', fn (Blueprint $table) => $table->dropColumn('filter_min_results'));
        }
    }
};
