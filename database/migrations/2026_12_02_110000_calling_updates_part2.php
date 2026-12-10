<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 2 Dec 2026: report submissions + referred-lead category fix. Live: database/db_changes_2026_12_02_calling_updates_part2.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_02_calling_updates_part2.sql'));
        $sql = preg_replace('/--[^\n]*/', '', $sql);
        foreach (array_filter(array_map('trim', explode(';', $sql))) as $stmt) {
            if (stripos($stmt, 'INSERT INTO `migrations`') === 0 || stripos($stmt, 'SELECT') === 0) continue;
            DB::statement($stmt);
        }
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS `calling_report_submissions`');
    }
};
