<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 5 Dec 2026: several Gmail addresses per CRM account. Live: database/db_changes_2026_12_05_staff_mailboxes_multi.sql */
return new class extends Migration
{
    private function has(string $index): bool
    {
        return DB::table('information_schema.STATISTICS')->where('TABLE_SCHEMA', DB::getDatabaseName())
            ->where('TABLE_NAME', 'staff_mailboxes')->where('INDEX_NAME', $index)->exists();
    }

    public function up(): void
    {
        if (!$this->has('staff_mailboxes_admin_email_unique')) DB::statement('ALTER TABLE `staff_mailboxes` ADD UNIQUE KEY `staff_mailboxes_admin_email_unique` (`admin_id`, `email`)');
        if ($this->has('staff_mailboxes_admin_unique')) DB::statement('ALTER TABLE `staff_mailboxes` DROP INDEX `staff_mailboxes_admin_unique`');
    }

    public function down(): void
    {
    }
};
