-- College programme pages (/college-detail/{college}/courses/{course}): Page SEO entry "college.course", editable in
-- CRM > SEO > Page SEO. 13 Nov 2026. Safe to import twice (added only if missing).
-- Import AFTER uploading the website files (CollegeController.php, routes/web.php, college/course.blade.php ...).
SET NAMES utf8mb4;
INSERT INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, h1, canonical, robots, og_title, og_description, og_image, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at)
SELECT 'college.course', 'College: one course', 'Detail pages', '/college-detail/{college}/courses/{course}',
       'course, name, university, university_short, city, state, fee, level, duration',
       '{course} at {name}, {city}: Fees, Eligibility & Admission | {site}',
       '{course} at {name}, {city} ({university}): fee, seats, eligibility, entrance exam and admission process, with free counselling on {site}.',
       '{course} {name}, {name} {course} fees, {course} admission {city}',
       NULL, NULL, NULL, NULL, NULL, NULL, 1, 0.5, 'monthly', 1, NOW(), NOW()
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM seo_pages WHERE page_key = 'college.course');
SELECT page_key, title FROM seo_pages WHERE page_key = 'college.course';
