<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

// 3 Dec 2026: online delivery partners + structured online programme page content. The SQL file is the source of truth
// (database/db_changes_2026_12_03_online_programme_pages.sql, safe to run twice); this migration runs the same file.
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_03_online_programme_pages.sql'));
        foreach (array_filter(array_map('trim', preg_split('/;\s*\n/', preg_replace('/^--.*$/m', '', $sql)))) as $stmt) {
            if ($stmt !== '' && !str_starts_with(strtoupper($stmt), 'SELECT (SELECT') && !str_contains($stmt, 'INSERT INTO `migrations`')) DB::unprepared($stmt);
        }
    }

    public function down(): void
    {
    }
};
