<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** 24 Nov 2026 (SEO O3): switch in SEO > Robots & Sitemap - keep thin college pages (no programmes, no about) out of Google. */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('seo_site_settings', 'noindex_thin_pages')) {
            Schema::table('seo_site_settings', function (Blueprint $table) {
                $table->boolean('noindex_thin_pages')->default(true)->after('noindex_all');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('seo_site_settings', 'noindex_thin_pages')) {
            Schema::table('seo_site_settings', fn (Blueprint $table) => $table->dropColumn('noindex_thin_pages'));
        }
    }
};
