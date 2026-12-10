<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Same as database/db_changes_2026_11_23_work_projects_columns.sql (Work Management Phase 3).
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('projects', function (Blueprint $table) {
            if (!Schema::hasColumn('projects', 'project_type_id')) {
                $table->unsignedBigInteger('project_type_id')->nullable()->after('category_id')->index();
            }
            if (!Schema::hasColumn('projects', 'priority')) {
                $table->string('priority', 20)->default('medium')->after('status');
            }
        });
    }

    public function down(): void
    {
        Schema::table('projects', function (Blueprint $table) {
            if (Schema::hasColumn('projects', 'project_type_id')) $table->dropColumn('project_type_id');
            if (Schema::hasColumn('projects', 'priority')) $table->dropColumn('priority');
        });
    }
};
