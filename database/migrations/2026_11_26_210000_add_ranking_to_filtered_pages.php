<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// 26 Nov 2026 (SEO audit): a filter page can be a ranking page (ranked institutions in rank order) and show the top N
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('filtered_pages', function (Blueprint $t) {
            if (!Schema::hasColumn('filtered_pages', 'ranking_category_id')) $t->unsignedInteger('ranking_category_id')->nullable()->after('course_id');
            if (!Schema::hasColumn('filtered_pages', 'ranking_limit')) $t->unsignedSmallInteger('ranking_limit')->nullable()->after('ranking_category_id');
        });
    }

    public function down(): void
    {
        Schema::table('filtered_pages', function (Blueprint $t) {
            $t->dropColumn(['ranking_category_id', 'ranking_limit']);
        });
    }
};
