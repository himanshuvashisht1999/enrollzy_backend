-- 3 Dec 2026 (owner): escalations
--  1. a comment can carry one image or document (kept in PRIVATE storage: storage/app/private/escalations, served only
--     to staff who may see that escalation, never from the public folder)
--  2. lead_escalation_reads: when each person last opened an escalation, for the "new comment / new escalation" notifications
-- Import this BEFORE uploading the code. Safe to run more than once.

SET @db = DATABASE();

SET @s = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'lead_escalation_messages' AND COLUMN_NAME = 'file_path') = 0,
  'ALTER TABLE `lead_escalation_messages` ADD COLUMN `file_path` varchar(255) NULL AFTER `body`, ADD COLUMN `file_name` varchar(190) NULL AFTER `file_path`, ADD COLUMN `file_mime` varchar(100) NULL AFTER `file_name`, ADD COLUMN `file_size` int unsigned NULL AFTER `file_mime`',
  'SELECT 1');
PREPARE q FROM @s; EXECUTE q; DEALLOCATE PREPARE q;

CREATE TABLE IF NOT EXISTS `lead_escalation_reads` (
  `escalation_id` bigint(20) unsigned NOT NULL,
  `admin_id` bigint(20) unsigned NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`escalation_id`, `admin_id`),
  KEY `lead_escalation_reads_admin_index` (`admin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_03_100000_escalation_files_notify' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_03_100000_escalation_files_notify');

-- check: 1 and 1
SELECT (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'lead_escalation_messages' AND COLUMN_NAME = 'file_path') AS file_columns,
       (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'lead_escalation_reads') AS reads_table;
