<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 30 Nov 2026: student references + referral commission caps. Live: database/db_changes_2026_11_30_lead_references.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_11_30_lead_references.sql'));
        $sql = preg_replace('/^\s*--.*$/m', '', $sql);
        foreach (array_filter(array_map('trim', explode(';', $sql))) as $stmt) {
            if (stripos($stmt, 'INSERT INTO `migrations`') === 0) continue; // Laravel records the migration itself
            DB::statement($stmt);
        }
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS `referral_commission_caps`');
        DB::statement('DROP TABLE IF EXISTS `lead_references`');
    }
};
