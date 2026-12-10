-- 2 Dec 2026 (owner), part 2 of the calling updates:
--  1. calling_report_submissions: the daily calls report is SUBMITTED in the CRM (one click), not e-mailed. Each caller
--     submits today's numbers; they show on the CRM dashboard of the accounts with the report e-mails
--     (vinay.singh@enrollzy.com, manpreet.enrollzy@gmail.com). One row per person per day; submitting again updates it.
--  2. Referred leads: a new lead made from a reference copied the referring student's category (Ashutosh Sharma showed
--     "BSC Passout 2026", the category of the student who referred him). Clear that copied category.
-- Import this BEFORE uploading the code. Safe to run more than once.

CREATE TABLE IF NOT EXISTS `calling_report_submissions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `admin_id` bigint(20) unsigned NOT NULL,
  `report_date` date NOT NULL,
  `data` text NOT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `calling_report_submissions_admin_date_unique` (`admin_id`, `report_date`),
  KEY `calling_report_submissions_date_index` (`report_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. only leads CREATED from a reference (was_existing = 0) whose category is still the referrer's
UPDATE `users` u
JOIN `lead_references` r ON r.`customer_id` = u.`id` AND r.`was_existing` = 0
JOIN `users` s ON s.`id` = r.`referrer_id`
SET u.`category_id` = NULL, u.`updated_at` = NOW()
WHERE u.`category_id` IS NOT NULL AND u.`category_id` = s.`category_id`;

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_02_110000_calling_updates_part2' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_02_110000_calling_updates_part2');

-- check: the table, the two accounts that receive the reports, and referred leads still carrying the referrer's category (should be 0)
SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'calling_report_submissions') AS table_present,
       (SELECT GROUP_CONCAT(`name` SEPARATOR ', ') FROM `admin` WHERE `email` IN ('vinay.singh@enrollzy.com', 'manpreet.enrollzy@gmail.com')) AS report_goes_to,
       (SELECT COUNT(*) FROM `users` u JOIN `lead_references` r ON r.`customer_id` = u.`id` AND r.`was_existing` = 0 JOIN `users` s ON s.`id` = r.`referrer_id`
         WHERE u.`category_id` IS NOT NULL AND u.`category_id` = s.`category_id`) AS referred_with_copied_category;
