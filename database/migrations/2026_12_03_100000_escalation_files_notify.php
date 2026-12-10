<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** 3 Dec 2026: escalation comment attachments + read tracking. Live: database/db_changes_2026_12_03_escalation_files_notify.sql */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('lead_escalation_messages', 'file_path')) {
            DB::statement('ALTER TABLE `lead_escalation_messages` ADD COLUMN `file_path` varchar(255) NULL AFTER `body`, ADD COLUMN `file_name` varchar(190) NULL AFTER `file_path`, ADD COLUMN `file_mime` varchar(100) NULL AFTER `file_name`, ADD COLUMN `file_size` int unsigned NULL AFTER `file_mime`');
        }
        DB::statement('CREATE TABLE IF NOT EXISTS `lead_escalation_reads` (`escalation_id` bigint(20) unsigned NOT NULL, `admin_id` bigint(20) unsigned NOT NULL, `read_at` timestamp NULL DEFAULT NULL, PRIMARY KEY (`escalation_id`, `admin_id`), KEY `lead_escalation_reads_admin_index` (`admin_id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci');
    }

    public function down(): void
    {
        DB::statement('DROP TABLE IF EXISTS `lead_escalation_reads`');
    }
};
