<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 4 Dec 2026: MOUs / agreements with universities and institutions (official use only). Live: database/db_changes_2026_12_04_organisation_agreements.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_04_organisation_agreements.sql'));
        // the same statements as the live file, without its migrations row, cache clean-up and check
        foreach (array_filter(array_map('trim', explode(";\n", $sql))) as $statement) {
            $body = trim(preg_replace('/^--.*$/m', '', $statement));
            if ($body === '' || str_contains($body, '`migrations`') || str_starts_with($body, 'SELECT') || str_starts_with($body, 'DELETE FROM `cache`')) continue;
            DB::statement($body);
        }
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS `organisation_agreement_logs`');
        DB::statement('DROP TABLE IF EXISTS `organisation_agreements`');
        DB::table('permissions')->where('name', 'like', 'organisation-agreements-%')->delete();
    }
};
