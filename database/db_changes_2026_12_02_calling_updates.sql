-- 2 Dec 2026: calling updates (owner request of 2 Dec)
--  1. lead_escalation_messages: escalations become live threads (comments from the caller and the person it went to)
--  2. calling_unknown_calls: for the daily calls report, a COUNT of calls with numbers that are not students
--     (no number, no name: only the phone's call id, direction, time and length)
-- Import this BEFORE uploading the code. Safe to run more than once.

CREATE TABLE IF NOT EXISTS `lead_escalation_messages` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `escalation_id` bigint(20) unsigned NOT NULL,
  `admin_id` bigint(20) unsigned NOT NULL,
  `kind` varchar(10) NOT NULL DEFAULT 'comment',
  `body` varchar(1000) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `lead_escalation_messages_escalation_id_index` (`escalation_id`, `id`),
  KEY `lead_escalation_messages_admin_id_index` (`admin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `calling_unknown_calls` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `device_id` bigint(20) unsigned NOT NULL,
  `admin_id` bigint(20) unsigned NOT NULL,
  `device_call_key` varchar(64) NOT NULL,
  `direction` varchar(10) NOT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `duration_sec` int(10) unsigned NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `calling_unknown_calls_device_key_unique` (`device_id`, `device_call_key`),
  KEY `calling_unknown_calls_admin_started_index` (`admin_id`, `started_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_02_100000_calling_updates' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_02_100000_calling_updates');

-- check
SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('lead_escalation_messages', 'calling_unknown_calls')) AS new_tables_present;
