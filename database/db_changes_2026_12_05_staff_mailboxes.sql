-- 5 Dec 2026 (owner): every employee connects their own Gmail; "Mail" in the CRM opens their own inbox (read, search, reply,
-- forward, send from their own address). Admins can open every employee's mailbox (owner decision, 5 Dec); each such visit is
-- recorded in mailbox_access_logs.
--  * staff_mailboxes: one Gmail per staff member; the Google app password is stored ENCRYPTED with the CRM's app key
--    (never shown again, never sent anywhere but Gmail).
--  * permission "mailboxes-admin" (module "Mailboxes"): the staff mailboxes page + opening other people's mail. Admin and
--    super admin always have it; give it to a role only on purpose.
-- Import BEFORE uploading the CRM files of 5 Dec (mail). Safe to run again.

CREATE TABLE IF NOT EXISTS `staff_mailboxes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `admin_id` bigint(20) unsigned NOT NULL,
  `email` varchar(190) NOT NULL,
  `app_password` text NOT NULL,
  `display_name` varchar(120) DEFAULT NULL,
  `signature` text DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'ok',
  `last_ok_at` timestamp NULL DEFAULT NULL,
  `last_error` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `staff_mailboxes_admin_unique` (`admin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `mailbox_access_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `owner_id` bigint(20) unsigned NOT NULL,
  `viewer_id` bigint(20) unsigned DEFAULT NULL,
  `action` varchar(30) NOT NULL,
  `detail` varchar(255) DEFAULT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `mailbox_access_logs_owner_index` (`owner_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `permissions` (`name`, `module_title`, `guard_name`, `created_at`, `updated_at`)
SELECT 'mailboxes-admin', 'Mailboxes', 'admin', NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `permissions` WHERE `name` = 'mailboxes-admin' AND `guard_name` = 'admin');

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_05_100000_staff_mailboxes' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_05_100000_staff_mailboxes');

DELETE FROM `cache` WHERE `key` LIKE '%spatie.permission.cache%';

-- check: 2 tables, 1 permission
SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('staff_mailboxes', 'mailbox_access_logs')) AS tables_ok,
       (SELECT COUNT(*) FROM `permissions` WHERE `name` = 'mailboxes-admin') AS permission_ok;
