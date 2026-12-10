<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// 26 Nov 2026 (SEO audit): CRM > SEO > Global Defaults > "Maximum title length" / "Maximum description length" (0 = off)
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('seo_defaults', function (Blueprint $t) {
            if (!Schema::hasColumn('seo_defaults', 'title_max_length')) $t->unsignedSmallInteger('title_max_length')->default(65)->after('title_format');
            if (!Schema::hasColumn('seo_defaults', 'description_max_length')) $t->unsignedSmallInteger('description_max_length')->default(0)->after('title_max_length');
        });
    }

    public function down(): void
    {
        Schema::table('seo_defaults', function (Blueprint $t) {
            $t->dropColumn(['title_max_length', 'description_max_length']);
        });
    }
};
