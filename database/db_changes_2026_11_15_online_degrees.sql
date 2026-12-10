-- Online Degrees (15 Nov 2026): highlighted ONLINE DEGREES item in the header, Page SEO entries for the three new pages
-- (/online-degrees, /online-degrees/{university}, /online-degrees/{university}/{programme}) and the home page's
-- "Online Degrees" section moved up, right after the hero.
-- Safe to import twice. Import AFTER uploading the website files (before them, the header item would open the old
-- university pages' menu fallback and the new pages would not exist yet).
SET NAMES utf8mb4;

-- 1. header: ONLINE DEGREES first in the menu (CRM > Header Links; its dropdown is built from the online programmes)
INSERT INTO header_links (parent_id, title, url, sort_order, status, created_at, updated_at)
SELECT NULL, 'ONLINE DEGREES', 'https://enrollzy.com/online-degrees', 0, 1, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM header_links WHERE parent_id IS NULL AND (url LIKE '%/online-degrees%' OR UPPER(title) = 'ONLINE DEGREES'));

-- 2. Page SEO (CRM > SEO > Page SEO > Online degrees): {default_title} / {default_description} keep each page's own
--    text (a degree's fee comparison, a university, a programme) until someone writes a template here
INSERT INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, h1, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at)
SELECT 'online.index', 'Online degrees (all universities)', 'Online degrees', '/online-degrees', 'level, degree, count, default_title, default_description',
  '{default_title}', '{default_description}', 'online degree, online MBA, online MCA, online BBA, online BCA, online M.Com, online DBA, online courses from universities, UGC approved online degree', NULL, 1, 0.9, 'weekly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM seo_pages WHERE page_key = 'online.index');
INSERT INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, h1, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at)
SELECT 'online.university', 'Online degrees: one university', 'Online degrees', '/online-degrees/jain-university', 'name, short, count, default_title, default_description',
  '{default_title}', '{default_description}', '{name} online, {short} online courses, {short} online MBA, {short} online fees', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM seo_pages WHERE page_key = 'online.university');
INSERT INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, h1, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at)
SELECT 'online.course', 'Online degrees: one programme', 'Online degrees', '/online-degrees/lovely-professional-university/mba-online', 'course, name, short, default_title, default_description',
  '{default_title}', '{default_description}', '{course} {short}, {course} fees, {course} eligibility, {course} admission', NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM seo_pages WHERE page_key = 'online.course');

-- 3. home page: Online Degrees right after the hero (the four sections that were between them move one place down)
UPDATE homepage_sections SET sort_order = CASE section_key
    WHEN 'hero_banner' THEN 1 WHEN 'online_degrees' THEN 2 WHEN 'journey_stages' THEN 3 WHEN 'happening_now' THEN 4
    WHEN 'university_grid' THEN 5 WHEN 'university_comparison' THEN 6 END, updated_at = NOW()
WHERE section_key IN ('hero_banner', 'online_degrees', 'journey_stages', 'happening_now', 'university_grid', 'university_comparison');

SELECT (SELECT COUNT(*) FROM header_links WHERE url LIKE '%/online-degrees%') AS header_item,
  (SELECT COUNT(*) FROM seo_pages WHERE page_key LIKE 'online.%') AS seo_pages,
  (SELECT sort_order FROM homepage_sections WHERE section_key = 'online_degrees') AS home_position;
