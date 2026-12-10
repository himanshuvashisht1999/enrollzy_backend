-- 4 Dec 2026 (owner): each online degree gets its own address, e.g. /online-degrees/online-mba (was /online-degrees?degree=mba,
-- which now answers 301 to the new address). This adds the page to CRM > SEO > Pages (title, description, sitemap are editable there).
-- Import BEFORE uploading the website files of 4 Dec (online degree pages). Safe to run again.

INSERT INTO `seo_pages` (`page_key`, `label`, `group_name`, `sample_url`, `variables`, `title`, `description`, `keywords`, `h1`, `in_sitemap`, `sitemap_priority`, `sitemap_changefreq`, `is_active`, `created_at`, `updated_at`)
SELECT 'online.degree', 'Online degrees: one degree at every university', 'Online degrees', '/online-degrees/online-mba', 'degree, level, count, default_title, default_description',
  '{default_title}', '{default_description}', 'online {degree}, online {degree} fees, online {degree} universities', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `seo_pages` WHERE `page_key` = 'online.degree');

-- check: one row
SELECT page_key, label, in_sitemap, is_active FROM `seo_pages` WHERE `page_key` = 'online.degree';
