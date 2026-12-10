<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 5 Dec 2026: Gmail inside the CRM (staff mailboxes + admin access log). Live: database/db_changes_2026_12_05_staff_mailboxes.sql */
return new class extends Migration
{
    public function up(): void
    {
        $sql = file_get_contents(database_path('db_changes_2026_12_05_staff_mailboxes.sql'));
        // the same statements as the live file, without its migrations row, cache clean-up and check
        foreach (array_filter(array_map('trim', explode(";\n", $sql))) as $statement) {
            $body = trim(preg_replace('/^--.*$/m', '', $statement));
            if ($body === '' || str_contains($body, '`migrations`') || str_starts_with($body, 'SELECT') || str_starts_with($body, 'DELETE FROM `cache`')) continue;
            DB::statement($body);
        }
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS `mailbox_access_logs`');
        DB::statement('DROP TABLE IF EXISTS `staff_mailboxes`');
        DB::table('permissions')->where('name', 'mailboxes-admin')->delete();
    }
};
