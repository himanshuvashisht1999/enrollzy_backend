<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** 25 Nov 2026: IndexNow (Bing, Yandex, Seznam, Naver) - switch, key and last result in SEO > Robots & Sitemap. */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('seo_site_settings', function (Blueprint $table) {
            if (!Schema::hasColumn('seo_site_settings', 'indexnow_enabled')) $table->boolean('indexnow_enabled')->default(false);
            if (!Schema::hasColumn('seo_site_settings', 'indexnow_key')) $table->string('indexnow_key', 64)->nullable();
            if (!Schema::hasColumn('seo_site_settings', 'indexnow_last_at')) $table->timestamp('indexnow_last_at')->nullable();
            if (!Schema::hasColumn('seo_site_settings', 'indexnow_last_result')) $table->string('indexnow_last_result', 500)->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('seo_site_settings', function (Blueprint $table) {
            foreach (['indexnow_enabled', 'indexnow_key', 'indexnow_last_at', 'indexnow_last_result'] as $c)
                if (Schema::hasColumn('seo_site_settings', $c)) $table->dropColumn($c);
        });
    }
};
