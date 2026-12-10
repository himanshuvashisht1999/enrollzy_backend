<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 6 Dec 2026: Company Documents (company papers + meeting minutes, private files). Live: database/db_changes_2026_12_06_company_documents.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_06_company_documents.sql'));
        // the same statements as the live file, without its migrations row, cache clean-up and check
        foreach (array_filter(array_map('trim', explode(";\n", $sql))) as $statement) {
            $body = trim(preg_replace('/^--.*$/m', '', $statement));
            if ($body === '' || str_contains($body, '`migrations`') || str_starts_with($body, 'SELECT') || str_starts_with($body, 'DELETE FROM `cache`')) continue;
            DB::statement($body);
        }
    }

    public function down(): void
    {
        foreach (['company_document_logs', 'company_document_files', 'company_documents', 'company_document_categories'] as $t) DB::statement("DROP TABLE IF EXISTS `$t`");
        DB::table('permissions')->where('name', 'like', 'company-documents-%')->delete();
    }
};
