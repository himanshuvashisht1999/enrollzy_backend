-- 4 Dec 2026 (owner): each online level gets its own address: /online-degrees/online-ug-degrees, online-pg-degrees,
-- online-certificates-and-diplomas, online-dba-and-doctorate (was /online-degrees?level=pg, which now answers 301 to the new address).
-- This adds the page to CRM > SEO > Pages (title, description, sitemap are editable there).
-- Import BEFORE uploading the website files of 4 Dec (online level pages). Safe to run again.

INSERT INTO `seo_pages` (`page_key`, `label`, `group_name`, `sample_url`, `variables`, `title`, `description`, `keywords`, `h1`, `in_sitemap`, `sitemap_priority`, `sitemap_changefreq`, `is_active`, `created_at`, `updated_at`)
SELECT 'online.level', 'Online degrees: one level (UG, PG, certificates, DBA)', 'Online degrees', '/online-degrees/online-pg-degrees', 'level, count, default_title, default_description',
  '{default_title}', '{default_description}', '{level}, {level} from recognised universities', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `seo_pages` WHERE `page_key` = 'online.level');

-- check: one row
SELECT page_key, label, in_sitemap, is_active FROM `seo_pages` WHERE `page_key` = 'online.level';
