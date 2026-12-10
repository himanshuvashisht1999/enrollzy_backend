-- 24 Nov 2026: SEO launch fixes (gap report database/reports/Enrollzy_SEO_Gaps_before_launch.xlsx: O1, O2, O3, O7, F1, T8)
-- Safe to run more than once (MariaDB 10.4: ADD COLUMN IF NOT EXISTS; every insert / update checks first).
-- Import order: AFTER uploading the website + CRM files of 24 Nov (the code works before it too, with the defaults).

-- ---------------------------------------------------------------- 1. O3: switch "Keep thin college pages out of Google"
-- CRM > SEO > Robots & Sitemap. On (1): colleges with no programmes and no About text say noindex and stay out of the sitemap.
ALTER TABLE `seo_site_settings`
    ADD COLUMN IF NOT EXISTS `noindex_thin_pages` TINYINT(1) NOT NULL DEFAULT 1 AFTER `noindex_all`;

INSERT INTO migrations (migration, batch)
SELECT '2026_11_24_180000_add_noindex_thin_pages_to_seo_site_settings', t.next_batch
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 AS next_batch FROM migrations) t
 WHERE NOT EXISTS (SELECT 1 FROM migrations WHERE migration = '2026_11_24_180000_add_noindex_thin_pages_to_seo_site_settings');

-- ---------------------------------------------------------------- 2. O1 + T8: Page SEO row for the filter landing pages
-- /universities-in-punjab, /b-tech, /boarding-schools-in-delhi ... (216 pages). {heading} = the page's title made into a
-- full heading ("B.Tech" -> "B.Tech Colleges in India"); {count} = how many are listed (empty for 0 or 1); {facets} /
-- {details} = what the page type is compared by (exams: dates & eligibility; colleges: fees & admission ...). Editable in CRM > SEO > Page SEO.
INSERT INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, h1, canonical, robots,
                       og_title, og_description, og_image, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at)
SELECT 'filtered.page', 'Filter landing pages (Universities in Punjab, B.Tech, boarding schools ...)', 'Main pages', '/{filter-page}',
       'heading, name, count, category, place, facets, details, sub_title, default_title, default_description',
       '{heading} {year}: {facets} | {site}',
       'Compare {count} {heading} on {site}: {details}, updated for {year}.',
       NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()
 WHERE NOT EXISTS (SELECT 1 FROM seo_pages WHERE page_key = 'filtered.page');

-- ---------------------------------------------------------------- 3. O7: Organization schema
-- name = the brand only (the tagline stays in the description). The phone stays 7528833369 (owner, 24 Nov: the correct
-- number); the website prints it in the schema as +91 75288 33369.
UPDATE seo_organization_settings SET organization_name = 'Enrollzy', updated_at = NOW()
 WHERE organization_name LIKE 'Enrollzy :%' OR organization_name LIKE 'Enrollzy:%';

-- ---------------------------------------------------------------- 4. F1: footer social icons
-- they all pointed to the placeholder https://www.instagram.com/?hl=en; use the real profiles saved in SEO > Global Organization
UPDATE settings s JOIN (SELECT * FROM seo_organization_settings ORDER BY id LIMIT 1) o
   SET s.facebook_url = COALESCE(NULLIF(o.facebook_url, ''), s.facebook_url)
 WHERE s.facebook_url LIKE '%instagram.com/?hl=%';
UPDATE settings s JOIN (SELECT * FROM seo_organization_settings ORDER BY id LIMIT 1) o
   SET s.instagram_url = COALESCE(NULLIF(o.instagram_url, ''), s.instagram_url)
 WHERE s.instagram_url LIKE '%instagram.com/?hl=%';
UPDATE settings s JOIN (SELECT * FROM seo_organization_settings ORDER BY id LIMIT 1) o
   SET s.linkedin_url = COALESCE(NULLIF(o.linkedin_url, ''), s.linkedin_url)
 WHERE s.linkedin_url LIKE '%instagram.com/?hl=%';
UPDATE settings s JOIN (SELECT * FROM seo_organization_settings ORDER BY id LIMIT 1) o
   SET s.twitter_url = COALESCE(NULLIF(o.twitter_url, ''), s.twitter_url)
 WHERE s.twitter_url LIKE '%instagram.com/?hl=%';
UPDATE settings s JOIN (SELECT * FROM seo_organization_settings ORDER BY id LIMIT 1) o
   SET s.youtube_url = o.youtube_url
 WHERE (s.youtube_url IS NULL OR s.youtube_url = '') AND o.youtube_url IS NOT NULL AND o.youtube_url <> '';

-- check: SELECT facebook_url, instagram_url, linkedin_url, twitter_url, youtube_url FROM settings;
--        SELECT organization_name, phone FROM seo_organization_settings;
--        SELECT page_key, title FROM seo_pages WHERE page_key = 'filtered.page';
