-- SEO module entries for the new online learning platform pages (10 Nov 2026): /learning-platforms and
-- /learning-platforms/{platform}. Titles and descriptions are editable in CRM > SEO > Pages. Safe to import more than once.
SET NAMES utf8mb4;

INSERT INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, h1, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at)
SELECT 'platforms.index', 'Online learning platforms (list)', 'Main pages', '/learning-platforms', 'count, default_title, default_description',
       'Online Learning Platforms: Free & Paid Courses with Certificates | {site}',
       'Online learning platforms on Enrollzy and the courses they offer: Google, Microsoft, IBM, Cisco, SWAYAM, freeCodeCamp, Harvard CS50 and more, with price, duration and certificate.',
       'online learning platforms, free online courses, online courses with certificate, online certification courses India',
       'Online learning platforms', 1, 0.7, 'weekly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM seo_pages WHERE page_key = 'platforms.index');

INSERT INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at)
SELECT 'platform.detail', 'Online learning platform', 'Detail pages', '/learning-platforms/{platform}', 'name, count, default_title, default_description',
       '{name} Courses: Free Online Courses & Certificates | {site}',
       '{name}: {count} online courses with duration, price and certificate, and the Enrollzy course page for each.',
       '{name}, {name} courses, {name} free courses, {name} certificate',
       1, 0.6, 'monthly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM seo_pages WHERE page_key = 'platform.detail');

SELECT page_key, title FROM seo_pages WHERE page_key IN ('platforms.index', 'platform.detail');
