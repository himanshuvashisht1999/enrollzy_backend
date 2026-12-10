<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * 25 Nov 2026: sub-categories for Experts > Expertise areas (Career Guidance > After Class 10 ...). A sub-category is a row
 * with parent_id; names are unique within their parent. Experts / applications store a sub as "Parent › Sub".
 * The starting sub-categories + "Psychometric & Psychology" come with database/db_changes_2026_11_25_expert_subcategories.sql.
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('expert_expertise_areas', 'parent_id')) {
            Schema::table('expert_expertise_areas', function (Blueprint $table) {
                $table->unsignedBigInteger('parent_id')->nullable()->after('id')->index();
            });
        }
        $idx = collect(DB::select("SHOW INDEX FROM expert_expertise_areas"))->pluck('Key_name')->unique()->all();
        Schema::table('expert_expertise_areas', function (Blueprint $table) use ($idx) {
            if (in_array('expert_expertise_areas_name_unique', $idx, true)) $table->dropUnique('expert_expertise_areas_name_unique');
            if (!in_array('expert_expertise_areas_parent_name_unique', $idx, true)) $table->unique(['parent_id', 'name'], 'expert_expertise_areas_parent_name_unique');
        });
    }

    public function down(): void
    {
        Schema::table('expert_expertise_areas', function (Blueprint $table) {
            $table->dropUnique('expert_expertise_areas_parent_name_unique');
            $table->dropColumn('parent_id');
        });
    }
};
