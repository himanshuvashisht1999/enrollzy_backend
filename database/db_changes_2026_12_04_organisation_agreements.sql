-- 4 Dec 2026 (owner): MOUs and agreements with universities / institutions, for official use only.
--  * organisation_agreements: one row per MOU / agreement / addendum / renewal, with its signed file (kept in the CRM's private
--    folder storage/app/.private/agreements/..., never reachable by a web address; files open only through the CRM after a
--    permission check).
--  * organisation_agreement_logs: who uploaded, opened, changed or removed each agreement (audit trail).
--  * permissions "Agreements & MOUs": browse (see list + open files), add, edit, delete. Admin and super admin always have every
--    permission in this CRM; other staff see nothing until a role is given these permissions in CRM > Roles.
-- Import BEFORE uploading the CRM files of 4 Dec (agreements). Safe to run again.

CREATE TABLE IF NOT EXISTS `organisation_agreements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` bigint(20) unsigned NOT NULL,
  `agreement_type` varchar(40) NOT NULL DEFAULT 'mou',
  `title` varchar(255) NOT NULL,
  `reference_no` varchar(120) DEFAULT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'active',
  `signed_on` date DEFAULT NULL,
  `valid_from` date DEFAULT NULL,
  `valid_until` date DEFAULT NULL,
  `auto_renew` tinyint(1) NOT NULL DEFAULT 0,
  `notice_days` smallint(5) unsigned DEFAULT NULL,
  `partner_signatory` varchar(190) DEFAULT NULL,
  `our_signatory` varchar(190) DEFAULT NULL,
  `commercial_terms` text DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `file_name` varchar(190) DEFAULT NULL,
  `file_mime` varchar(100) DEFAULT NULL,
  `file_size` int(10) unsigned DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `updated_by` bigint(20) unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `organisation_agreements_org_index` (`organisation_id`),
  KEY `organisation_agreements_valid_until_index` (`valid_until`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `organisation_agreement_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `agreement_id` bigint(20) unsigned NOT NULL,
  `admin_id` bigint(20) unsigned DEFAULT NULL,
  `action` varchar(30) NOT NULL,
  `detail` varchar(255) DEFAULT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `organisation_agreement_logs_agreement_index` (`agreement_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `permissions` (`name`, `module_title`, `guard_name`, `created_at`, `updated_at`)
SELECT p.name, 'Agreements & MOUs', 'admin', NOW(), NOW()
FROM (SELECT 'organisation-agreements-browse' AS name UNION ALL SELECT 'organisation-agreements-add'
      UNION ALL SELECT 'organisation-agreements-edit' UNION ALL SELECT 'organisation-agreements-delete') p
WHERE NOT EXISTS (SELECT 1 FROM `permissions` x WHERE x.name = p.name AND x.guard_name = 'admin');

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_04_120000_organisation_agreements' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_04_120000_organisation_agreements');

-- the CRM keeps permissions cached: clear it so the new permissions show in CRM > Roles at once
DELETE FROM `cache` WHERE `key` LIKE '%spatie.permission.cache%';

-- check: 2 tables and 4 permissions
SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('organisation_agreements', 'organisation_agreement_logs')) AS tables_ok,
       (SELECT COUNT(*) FROM `permissions` WHERE `name` LIKE 'organisation-agreements-%') AS permissions_ok;
