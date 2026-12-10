-- 3 Dec 2026 (owner): richer online programme pages + delivery partners (e.g. O.P. Jindal and upGrad).
--  1. online_delivery_partners: companies that deliver a university's online programmes (upGrad, TimesPro ...). Edited in the CRM.
--  2. organisation_courses.delivery_partner_id: "Delivered with" this partner (empty = the university delivers it itself).
--  3. organisation_courses.online_details: the page's structured content (highlights, syllabus by term, specialisations, skills,
--     tools, careers, certificate, faculty, services, admission steps, refund policy, FAQs, sources), edited in the CRM.
-- Import this BEFORE uploading the code. Safe to run more than once.

SET @db = DATABASE();

CREATE TABLE IF NOT EXISTS `online_delivery_partners` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `slug` varchar(160) NOT NULL,
  `website` varchar(255) NULL,
  `logo` varchar(255) NULL,
  `about` text NULL,
  `status` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `online_delivery_partners_slug_unique` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET @s = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'delivery_partner_id') = 0,
  'ALTER TABLE `organisation_courses` ADD COLUMN `delivery_partner_id` bigint(20) unsigned NULL, ADD KEY `organisation_courses_delivery_partner_index` (`delivery_partner_id`)',
  'SELECT 1');
PREPARE q FROM @s; EXECUTE q; DEALLOCATE PREPARE q;

SET @s = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'online_details') = 0,
  'ALTER TABLE `organisation_courses` ADD COLUMN `online_details` longtext NULL',
  'SELECT 1');
PREPARE q FROM @s; EXECUTE q; DEALLOCATE PREPARE q;

-- upGrad: delivers two of O.P. Jindal Global University's online MBAs
INSERT INTO `online_delivery_partners` (`name`, `slug`, `website`, `about`, `status`, `created_at`, `updated_at`)
SELECT 'upGrad', 'upgrad', 'https://www.upgrad.com', 'Online learning company that delivers degree programmes of Indian and international universities: admissions, the learning platform, live sessions and student support. The degree is awarded by the university.', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `online_delivery_partners` WHERE `slug` = 'upgrad');

-- the partner page (/online-degrees/partner/upgrad) in the SEO module: title, description, robots and sitemap editable there
INSERT INTO `seo_pages` (`page_key`, `label`, `group_name`, `sample_url`, `variables`, `title`, `description`, `keywords`, `h1`, `in_sitemap`, `sitemap_priority`, `sitemap_changefreq`, `is_active`, `created_at`, `updated_at`)
SELECT 'online.partner', 'Online degrees: one delivery partner', 'Online degrees', '/online-degrees/partner/upgrad', 'name, count, default_title, default_description',
  '{default_title}', '{default_description}', '{name} online degrees, {name} university programmes, {name} online MBA', NULL, 1, 0.6, 'weekly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `seo_pages` WHERE `page_key` = 'online.partner');

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_03_200000_online_programme_pages' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_03_200000_online_programme_pages');

-- check: 1, 1, 1, 1, 1
SELECT (SELECT COUNT(*) FROM `seo_pages` WHERE `page_key` = 'online.partner') AS seo_page, (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'online_delivery_partners') AS partners_table,
       (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'delivery_partner_id') AS partner_column,
       (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'online_details') AS details_column,
       (SELECT COUNT(*) FROM `online_delivery_partners` WHERE `slug` = 'upgrad') AS upgrad;
