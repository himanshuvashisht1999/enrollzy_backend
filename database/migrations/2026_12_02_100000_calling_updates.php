<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 2 Dec 2026: escalation threads + unknown-call counts for the daily report. Live: database/db_changes_2026_12_02_calling_updates.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_02_calling_updates.sql'));
        $sql = preg_replace('/--[^\n]*/', '', $sql);
        foreach (array_filter(array_map('trim', explode(';', $sql))) as $stmt) {
            if (stripos($stmt, 'INSERT INTO `migrations`') === 0 || stripos($stmt, 'SELECT') === 0) continue;
            DB::statement($stmt);
        }
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS `lead_escalation_messages`');
        DB::statement('DROP TABLE IF EXISTS `calling_unknown_calls`');
    }
};
