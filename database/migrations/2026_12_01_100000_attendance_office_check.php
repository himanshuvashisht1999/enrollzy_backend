<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 1 Dec 2026: attendance office check (offices, punch proof columns, settings). Live: database/db_changes_2026_12_01_attendance_office_check.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_01_attendance_office_check.sql'));
        $sql = preg_replace('/--[^\n]*/', '', $sql);
        foreach (array_filter(array_map('trim', explode(';', $sql))) as $stmt) {
            if (stripos($stmt, 'INSERT INTO `migrations`') === 0) continue;
            DB::statement($stmt);
        }
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS `attendance_offices`');
    }
};
