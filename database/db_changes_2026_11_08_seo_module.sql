-- =====================================================================================================
-- SEO module: Page SEO, Redirects, Robots & Sitemap (CRM > SEO), starter data
-- Date: 8 Nov 2026
--
-- 1. Three new tables: seo_pages, seo_redirects, seo_site_settings (nothing existing is changed).
-- 2. Permissions for the three new screens (superadmin and admin roles).
-- 3. Starter settings, only where nothing is saved yet (an admin's later edits are never overwritten):
--    - domain rules: enrollzy.com is the real address, www.enrollzy.com redirects to it, always https;
--    - "Hide the whole website from search engines" stays ON and the sitemap stays OFF (switch both at launch);
--    - robots.txt text; Global Defaults; Homepage SEO (titles, keywords, sharing texts, WebSite + search schema);
--    - Global Organization sharing defaults and the organisation schema switched on;
--    - Page SEO for 55 page types: titles, descriptions, keywords, main headings, sitemap and robots settings.
--
-- Safe to run more than once. Take a backup (phpMyAdmin > Export) first.
-- =====================================================================================================

-- ---------------------------------------------------------------- 1. tables
CREATE TABLE IF NOT EXISTS seo_pages (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    page_key VARCHAR(80) NOT NULL,
    label VARCHAR(150) NOT NULL,
    group_name VARCHAR(60) NULL,
    sample_url VARCHAR(255) NULL,
    variables VARCHAR(500) NULL,
    title VARCHAR(255) NULL,
    description TEXT NULL,
    keywords VARCHAR(500) NULL,
    h1 VARCHAR(255) NULL,
    canonical VARCHAR(255) NULL,
    robots VARCHAR(60) NULL,
    og_title VARCHAR(255) NULL,
    og_description TEXT NULL,
    og_image VARCHAR(255) NULL,
    in_sitemap TINYINT(1) NOT NULL DEFAULT 1,
    sitemap_priority DECIMAL(2,1) NULL,
    sitemap_changefreq VARCHAR(20) NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    UNIQUE KEY seo_pages_page_key_unique (page_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS seo_redirects (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    from_path VARCHAR(500) NOT NULL,
    to_url VARCHAR(1000) NULL,
    status_code SMALLINT UNSIGNED NOT NULL DEFAULT 301,
    match_type VARCHAR(10) NOT NULL DEFAULT 'exact',
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    hits INT UNSIGNED NOT NULL DEFAULT 0,
    last_hit_at TIMESTAMP NULL,
    note VARCHAR(255) NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    KEY seo_redirects_from_path (from_path(191))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS seo_site_settings (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    preferred_host VARCHAR(190) NULL,
    force_https TINYINT(1) NOT NULL DEFAULT 1,
    www_redirect VARCHAR(20) NOT NULL DEFAULT 'none',
    robots_txt TEXT NULL,
    sitemap_enabled TINYINT(1) NOT NULL DEFAULT 0,
    noindex_all TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO migrations (migration, batch)
SELECT '2026_11_08_140000_create_seo_pages_redirects_site_settings', t.next_batch
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 AS next_batch FROM migrations) t
 WHERE NOT EXISTS (SELECT 1 FROM migrations WHERE migration = '2026_11_08_140000_create_seo_pages_redirects_site_settings');

-- ---------------------------------------------------------------- 2. permissions
-- permissions of the three new SEO sub-modules (Spatie, guard "admin"), given to the superadmin and admin roles
INSERT INTO permissions (name, module_title, guard_name, created_at, updated_at)
SELECT p.name, p.module_title, 'admin', NOW(), NOW() FROM (
    SELECT 'seo-pages-browse' name, 'Page SEO' module_title UNION ALL SELECT 'seo-pages-read', 'Page SEO' UNION ALL SELECT 'seo-pages-edit', 'Page SEO'
    UNION ALL SELECT 'seo-pages-add', 'Page SEO' UNION ALL SELECT 'seo-pages-delete', 'Page SEO'
    UNION ALL SELECT 'seo-redirects-browse', 'Redirects' UNION ALL SELECT 'seo-redirects-read', 'Redirects' UNION ALL SELECT 'seo-redirects-edit', 'Redirects'
    UNION ALL SELECT 'seo-redirects-add', 'Redirects' UNION ALL SELECT 'seo-redirects-delete', 'Redirects'
    UNION ALL SELECT 'seo-robots-browse', 'Robots & Sitemap' UNION ALL SELECT 'seo-robots-read', 'Robots & Sitemap' UNION ALL SELECT 'seo-robots-edit', 'Robots & Sitemap'
    UNION ALL SELECT 'seo-robots-add', 'Robots & Sitemap' UNION ALL SELECT 'seo-robots-delete', 'Robots & Sitemap'
) p
WHERE NOT EXISTS (SELECT 1 FROM permissions x WHERE x.name = p.name AND x.guard_name = 'admin');

INSERT INTO role_has_permissions (permission_id, role_id)
SELECT pm.id, r.id FROM permissions pm JOIN roles r ON r.name IN ('superadmin', 'admin') AND r.guard_name = 'admin'
WHERE pm.name IN ('seo-pages-browse','seo-pages-read','seo-pages-edit','seo-pages-add','seo-pages-delete',
                  'seo-redirects-browse','seo-redirects-read','seo-redirects-edit','seo-redirects-add','seo-redirects-delete',
                  'seo-robots-browse','seo-robots-read','seo-robots-edit','seo-robots-add','seo-robots-delete')
  AND NOT EXISTS (SELECT 1 FROM role_has_permissions x WHERE x.permission_id = pm.id AND x.role_id = r.id);

-- ---------------------------------------------------------------- 3. starter settings (only fields that are still empty)
INSERT INTO seo_site_settings (preferred_host, force_https, www_redirect, robots_txt, sitemap_enabled, noindex_all, created_at, updated_at)
SELECT 'enrollzy.com', 1, 'to_non_www',
       CONCAT('User-agent: *\nAllow: /\nDisallow: /user/\nDisallow: /expert/\nDisallow: /login\nDisallow: /login-otp\nDisallow: /register\n',
              'Disallow: /site-login\nDisallow: /verify-otp\nDisallow: /global-search\nDisallow: /live-search\n\nSitemap: {sitemap_url}'),
       0, 1, NOW(), NOW()
 WHERE NOT EXISTS (SELECT 1 FROM seo_site_settings);

-- Global Defaults
INSERT INTO seo_defaults (created_at, updated_at) SELECT NOW(), NOW() WHERE NOT EXISTS (SELECT 1 FROM seo_defaults);
UPDATE seo_defaults SET
    default_meta_title       = COALESCE(NULLIF(default_meta_title, ''), 'Enrollzy: Compare Colleges, Courses, Schools & Exams in India'),
    default_meta_description = COALESCE(NULLIF(default_meta_description, ''), 'Compare universities, colleges, courses, schools and coaching across India. Exam and counselling dates from official notices, scholarships and free admission counselling.'),
    `separator`              = COALESCE(NULLIF(`separator`, ''), '|'),
    title_format             = COALESCE(NULLIF(title_format, ''), '{title}'),
    default_robots           = COALESCE(NULLIF(default_robots, ''), 'index, follow, max-image-preview:large, max-snippet:-1'),
    default_schema_type      = COALESCE(NULLIF(default_schema_type, ''), 'WebPage'),
    default_author           = COALESCE(NULLIF(default_author, ''), 'Enrollzy'),
    default_publisher        = COALESCE(NULLIF(default_publisher, ''), 'Enrollzy'),
    default_language         = COALESCE(NULLIF(default_language, ''), 'en_IN'),
    default_country          = COALESCE(NULLIF(default_country, ''), 'IN'),
    updated_at = NOW();

-- Homepage SEO
INSERT INTO seo_homepage (allow_index, allow_snippet, allow_image_preview, allow_video_preview, created_at, updated_at)
SELECT 1, 1, 1, 1, NOW(), NOW() WHERE NOT EXISTS (SELECT 1 FROM seo_homepage);
UPDATE seo_homepage SET
    meta_title          = COALESCE(NULLIF(meta_title, ''), 'Enrollzy: Compare Colleges, Courses, Schools & Exams in India'),
    meta_description    = COALESCE(NULLIF(meta_description, ''), 'Find the right college, course, school and scholarship in India. Compare fees and placements, track exam and counselling dates, and get free admission counselling.'),
    focus_keyword       = COALESCE(NULLIF(focus_keyword, ''), 'college admission in India'),
    secondary_keywords  = COALESCE(NULLIF(secondary_keywords, ''), '["compare colleges in India","university admission 2026","entrance exams 2026","courses after 12th","scholarships for students","school admission","career counselling","coaching institutes"]'),
    canonical_url       = COALESCE(NULLIF(canonical_url, ''), 'https://enrollzy.com/'),
    robots              = COALESCE(NULLIF(robots, ''), 'index, follow, max-image-preview:large, max-snippet:-1'),
    og_title            = COALESCE(NULLIF(og_title, ''), 'Enrollzy: Find the Right College, Course & Career'),
    og_description      = COALESCE(NULLIF(og_description, ''), 'Compare universities, courses, schools and coaching, track exams and counselling, find scholarships and talk to expert counsellors. All in one place.'),
    twitter_title       = COALESCE(NULLIF(twitter_title, ''), 'Enrollzy: Find the Right College, Course & Career'),
    twitter_description = COALESCE(NULLIF(twitter_description, ''), 'Compare colleges, track exams and counselling, find scholarships and get free admission guidance on Enrollzy.'),
    schema_type         = COALESCE(NULLIF(schema_type, ''), 'WebSite'),
    custom_schema_json  = COALESCE(NULLIF(custom_schema_json, ''), '{"@context":"https://schema.org","@type":"WebSite","name":"Enrollzy","alternateName":"Enrollzy - India''s Single Window Education Marketplace","url":"https://enrollzy.com/","inLanguage":"en-IN","potentialAction":{"@type":"SearchAction","target":{"@type":"EntryPoint","urlTemplate":"https://enrollzy.com/search?q={search_term_string}"},"query-input":"required name=search_term_string"}}'),
    hero_title          = COALESCE(NULLIF(hero_title, ''), 'Find the right college, course and career'),
    hero_subtitle       = COALESCE(NULLIF(hero_subtitle, ''), 'India''s single window education marketplace'),
    hero_description    = COALESCE(NULLIF(hero_description, ''), 'Compare universities, schools, courses and coaching, track exams and counselling, and get free expert guidance.'),
    hero_cta_text       = COALESCE(NULLIF(hero_cta_text, ''), 'Explore universities'),
    hero_cta_link       = COALESCE(NULLIF(hero_cta_link, ''), '/university'),
    allow_index = 1, allow_snippet = 1, allow_image_preview = 1, allow_video_preview = 1,
    updated_at = NOW();
UPDATE seo_homepage SET sitemap_priority = 1.0 WHERE sitemap_priority IS NULL OR sitemap_priority = '';
UPDATE seo_homepage SET change_frequency = 'daily' WHERE change_frequency IS NULL OR change_frequency = '';

-- Global Organization: sharing defaults, robots, sitemap defaults, site search, and the organisation schema switched on.
-- (Google / Bing verification codes, GA4 / GTM / Clarity / Meta Pixel IDs, tax number and map location are not invented:
--  fill them in CRM > SEO > Global Organization when you have them.)
UPDATE seo_organization_settings SET
    default_og_title            = COALESCE(NULLIF(default_og_title, ''), 'Enrollzy: Find the Right College, Course & Career'),
    default_og_description      = COALESCE(NULLIF(default_og_description, ''), 'Compare universities, courses, schools and coaching, track exams and counselling, find scholarships and talk to expert counsellors on Enrollzy.'),
    default_twitter_title       = COALESCE(NULLIF(default_twitter_title, ''), 'Enrollzy: Find the Right College, Course & Career'),
    default_twitter_description = COALESCE(NULLIF(default_twitter_description, ''), 'Compare colleges, track exams and counselling, find scholarships and get free admission guidance on Enrollzy.'),
    default_robots              = COALESCE(NULLIF(default_robots, ''), 'index, follow, max-image-preview:large, max-snippet:-1'),
    default_change_frequency    = COALESCE(NULLIF(default_change_frequency, ''), 'weekly'),
    search_url                  = COALESCE(NULLIF(search_url, ''), 'https://enrollzy.com/search?q={search_term_string}'),
    updated_at = NOW();
UPDATE seo_organization_settings SET default_sitemap_priority = 0.5 WHERE default_sitemap_priority IS NULL OR default_sitemap_priority = '';
UPDATE seo_organization_settings SET schema_enabled = 1, organization_schema = 1, updated_at = NOW()
 WHERE COALESCE(organization_name, '') <> '' AND (schema_enabled = 0 OR organization_schema = 0);

-- ---------------------------------------------------------------- 4. Page SEO: 55 page types ({default_title} = the title the page writes itself, incl. each record's own SEO)
INSERT IGNORE INTO seo_pages (page_key, label, group_name, sample_url, variables, title, description, keywords, h1, robots, in_sitemap, sitemap_priority, sitemap_changefreq, is_active, created_at, updated_at) VALUES
('university', 'Universities (list)', 'Main pages', '/university', '', 'Top Universities in India {year}: Fees & Admission | {site}', 'Compare top universities in India for {year}: courses and fees at every campus, admission, exams, placements and rankings. Shortlist and apply on {site}.', 'universities in India, top universities in India, university admission {year}, university fees, best universities India', 'Universities in India', NULL, 1, 0.9, 'daily', 1, NOW(), NOW()),
('top.universities', 'Top universities', 'Main pages', '/top-universities', '', 'Best Universities in India {year}: NIRF Rankings | {site}', 'The best universities in India for {year}, ranked and compared: NIRF rank, NAAC grade, fees, courses, placements and admission. Find your fit on {site}.', 'top universities in India, best universities India {year}, NIRF ranking universities, university rankings India', 'Top Universities in India', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()),
('courses.index', 'Courses (list)', 'Main pages', '/courses', 'default_title, default_description', 'Courses in India {year}: Degrees, Diplomas & Fees | {site}', 'Explore 300+ courses in India: B.Tech, MBA, MBBS, BCA, B.Com and more, with eligibility, duration, fees, entrance exams, scope and colleges.', 'courses in India, degree courses, diploma courses, courses after 12th, course fees, best courses {year}', 'Courses in India', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()),
('all-schools', 'Schools (list)', 'Main pages', '/all-schools', '', 'Best Boarding Schools in India {year}: Fees & Admission | {site}', 'Find the best boarding and day schools in India: fees, admission {year}, boards, classes, hostel, facilities and parent reviews. Compare schools on {site}.', 'boarding schools in India, best schools in India, school admission {year}, school fees, CBSE schools, ICSE schools', 'Best Boarding Schools in India', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()),
('top.schools', 'Top schools', 'Main pages', '/top-schools', '', 'Top Schools in India {year}: Rankings, Fees & Boards | {site}', 'The top schools in India for {year} with rankings, fees, boards, classes, admission process and facilities, compared side by side on {site}.', 'top schools in India, best schools {year}, school rankings India, top CBSE schools, top boarding schools', 'Top Schools in India', NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()),
('all.coaching', 'Coaching institutes (list)', 'Main pages', '/all-coaching', '', 'Best Coaching Institutes in India {year}: Fees & Results | {site}', 'Compare coaching institutes for JEE, NEET, CUET, CAT, UPSC and more: courses, fees, batches, test series, results and branches near you on {site}.', 'coaching institutes in India, JEE coaching, NEET coaching, CAT coaching, UPSC coaching, coaching fees', 'Coaching Institutes in India', NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()),
('top.coaching', 'Top coaching institutes', 'Main pages', '/top-coaching', '', 'Top Coaching Institutes in India {year}: Results & Fees | {site}', 'The top coaching institutes in India for {year} with toppers, selection results, fees, batches and branches. Compare and choose the right coaching on {site}.', 'top coaching institutes, best coaching in India, JEE NEET coaching results, coaching rankings', 'Top Coaching Institutes in India', NULL, 1, 0.6, 'weekly', 1, NOW(), NOW()),
('top-exams', 'Entrance exams (list)', 'Main pages', '/top-exams', 'default_title, default_description', 'Entrance Exams {year}: Dates, Registration & Eligibility | {site}', 'All major entrance exams of {year}: JEE, NEET, CUET, CAT, CLAT and more. Dates, registration, eligibility, pattern and syllabus from official notices.', 'entrance exams {year}, exam dates {year}, JEE Main, NEET UG, CUET, CAT, CLAT, exam registration', 'Entrance Exams {year}', NULL, 1, 0.9, 'daily', 1, NOW(), NOW()),
('counselling.index', 'Counselling (list)', 'Main pages', '/counselling', 'default_title, default_description', 'Counselling {year}: Rounds, Dates & Seat Matrix | {site}', 'Track admission counselling for {year}: JoSAA, MCC NEET, state counsellings and more. Round dates, registration, choice filling, seat matrix and cutoffs.', 'counselling {year}, JoSAA counselling, NEET counselling, MCC counselling, seat matrix, counselling dates', 'Admission Counselling {year}', NULL, 1, 0.8, 'daily', 1, NOW(), NOW()),
('cutoffs.index', 'Cutoffs', 'Main pages', '/cutoffs', 'default_title, default_description', 'College Cutoffs {year}: Opening & Closing Ranks | {site}', 'Check opening and closing ranks of colleges by exam, round, category and quota. Previous years cutoffs to predict your admission chances for {year}.', 'college cutoffs, closing rank, opening rank, JoSAA cutoff, NEET cutoff, admission cutoff {year}', 'College Cutoffs', NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()),
('career.all', 'Career roadmaps (list)', 'Main pages', '/career-roadmap/all', 'default_title, default_description', 'Career Roadmaps After 10th & 12th: Exams & Courses | {site}', 'Free step-by-step career roadmaps for every class and stream: which exams to take, which courses to choose and which colleges to target, on {site}.', 'career roadmap, career after 10th, career after 12th, career options, stream selection, career guidance', 'Career Roadmaps', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()),
('career.careers', 'Careers (list)', 'Main pages', '/career-roadmap/careers', 'default_title, default_description', 'Careers in India: How to Become, Exams & Salary | {site}', 'How to become a doctor, engineer, CA, lawyer, IAS officer and more: the exams, courses, colleges, skills and salary for each career, step by step.', 'career options in India, how to become, career after 12th, career salary, career guidance', 'Careers in India', NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()),
('scholarships', 'Scholarships (list)', 'Main pages', '/scholarships-and-benefits', 'default_title, default_description', 'Scholarships for Students in India {year}: Eligibility | {site}', 'Find scholarships for school and college students in India for {year}: government, private and merit scholarships with eligibility, amount and how to apply.', 'scholarships in India, scholarships {year}, government scholarships, merit scholarships, scholarship for students', 'Scholarships for Students in India', NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()),
('blogs', 'Blogs (list)', 'Main pages', '/blogs', 'default_title, default_description', 'Education Blog: Admissions, Exams & Careers | {site}', 'Expert articles on college admissions, entrance exams, courses, careers and study tips. Practical guides for students and parents from the {site} team.', 'education blog, admission tips, exam preparation tips, career advice, study tips', 'Education Blog', NULL, 1, 0.7, 'daily', 1, NOW(), NOW()),
('experts', 'Experts (list)', 'Main pages', '/experts', 'default_title, default_description', 'Career & Admission Counsellors in India | {site} Experts', 'Book a one-to-one session with verified career and admission counsellors for help with courses, colleges, exams and careers. Choose yours on {site}.', 'career counsellor, admission counsellor, career guidance online, education consultant, career expert', 'Career & Admission Experts', NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()),
('mentors', 'Mentors (list)', 'Main pages', '/mentors', 'default_title, default_description', 'Student Mentors: Talk to Seniors & Alumni | {site}', 'Talk to student mentors and alumni from top colleges about campus life, courses, placements and admissions. Book a mentor session on {site}.', 'student mentors, college alumni, talk to seniors, mentorship for students', 'Student Mentors', NULL, 1, 0.5, 'weekly', 1, NOW(), NOW()),
('become-expert', 'Become an expert', 'Main pages', '/become-an-expert', 'default_title, default_description', 'Become a Career Counsellor on {site}: Guide Students', 'Are you a career or admission counsellor? Join {site} as an expert, set your fee and open times, and guide students across India online.', 'become a career counsellor, join as expert, counsellor jobs, education consultant', 'Become an Expert on Enrollzy', NULL, 1, 0.5, 'monthly', 1, NOW(), NOW()),
('compare', 'Compare colleges', 'Main pages', '/compare', '', 'Compare Colleges & Universities Side by Side | {site}', 'Compare colleges and universities side by side: fees, courses, placements, rankings, approvals, hostel and facilities. Make a confident choice on {site}.', 'compare colleges, compare universities, college comparison, college fees comparison', 'Compare Colleges', NULL, 1, 0.6, 'monthly', 1, NOW(), NOW()),
('ask.enrollzy', 'Ask Enrollzy (questions)', 'Main pages', '/ask-enrollzy', '', 'Ask {site}: Admission, Course & Exam Questions Answered', 'Ask your admission, course and exam questions and get answers from students, alumni and experts. Browse thousands of answered questions on {site}.', 'ask questions, admission questions, college questions answered, exam doubts', 'Ask Enrollzy', NULL, 1, 0.6, 'daily', 1, NOW(), NOW()),
('about-us', 'About us', 'Company pages', '/about-us', '', 'About {site}: India''s Single Window Education Marketplace', '{site} helps students and parents choose the right school, college, course and career with verified data, expert counsellors and free admission guidance.', 'about Enrollzy, education marketplace India, admission guidance platform', 'About Enrollzy', NULL, 1, 0.5, 'monthly', 1, NOW(), NOW()),
('contact', 'Contact us', 'Company pages', '/contact-us', '', 'Contact {site}: Admission Help & Student Support', 'Contact {site} for admission guidance, counselling sessions, partnerships and support. Call, email or WhatsApp our team; we reply within one working day.', 'contact Enrollzy, admission help, student support, counselling contact', 'Contact Enrollzy', NULL, 1, 0.5, 'yearly', 1, NOW(), NOW()),
('faq', 'FAQ', 'Company pages', '/faq', '', 'Frequently Asked Questions (FAQ) | {site}', 'Answers to common questions about {site}: counselling sessions, college admissions, scholarships, your account, bookings and payments.', 'Enrollzy FAQ, frequently asked questions, admission help', 'Frequently Asked Questions', NULL, 1, 0.4, 'monthly', 1, NOW(), NOW()),
('page.dynamic', 'Content pages (policies etc.)', 'Company pages', '/page/{slug}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.3, 'yearly', 1, NOW(), NOW()),
('university.detail', 'University: overview', 'University pages', '/university-detail/{university}', 'name, short, default_title, default_description', '{name}: Admission {year}, Fees & Courses | {site}', '{name} admission {year}: courses and fees at every campus, eligibility, exams, placements and rankings. Compare and apply on {site}.', '{name}, {name} admission {year}, {name} fees, {name} courses, {name} placements, {short}', NULL, NULL, 1, 0.9, 'weekly', 1, NOW(), NOW()),
('university.courses', 'University: courses and fees', 'University pages', '/university-detail/{university}/courses', 'name, short, default_title, default_description', '{name} Courses & Fees {year} | {site}', 'All courses at {name} with fees for every campus, duration, eligibility, entrance exams and online options for {year} admission.', '{name} courses, {name} fee structure, {name} courses and fees {year}', NULL, NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()),
('university.course', 'University: one course', 'University pages', '/university-detail/{university}/courses/{course}', 'course, name, short, default_title, default_description', '{course} at {name}: Fees, Eligibility & Placements | {site}', '{course} at {name}: fees at each campus, seats, eligibility, entrance exams, cutoffs and placements for {year} admission.', '{course} {name}, {name} {course} fees, {course} admission {year}', NULL, NULL, 0, 0.7, 'weekly', 1, NOW(), NOW()),
('university.campus', 'University: campus', 'University pages', '/university-detail/{university}/campuses/{campus}', 'campus, name, short, default_title, default_description', '{campus}, {name}: Courses, Fees & Hostel | {site}', '{campus} of {name}: courses and fees, admission, hostel, infrastructure, transport and placements. Plan your campus visit with {site}.', '{campus}, {name} campus, {name} hostel', NULL, NULL, 0, 0.7, 'weekly', 1, NOW(), NOW()),
('university.online', 'University: online courses', 'University pages', '/university-detail/{university}/online', 'name, short, default_title, default_description', '{name} Online Courses {year}: Fees & Eligibility | {site}', 'Online degree programmes from {name}: fees, duration, eligibility, approvals and how they compare with on-campus study, for {year} admission.', '{name} online courses, {name} online MBA, {name} distance education', NULL, NULL, 0, 0.5, 'monthly', 1, NOW(), NOW()),
('university.compare', 'University: compare courses', 'University pages', '/university-detail/{university}/compare', 'name, short, default_title, default_description', 'Compare Courses at {name} | {site}', 'Compare fees, placements and seats of courses at {name} and other universities, side by side.', NULL, NULL, 'noindex, follow', 0, NULL, NULL, 1, NOW(), NOW()),
('campus.detail', 'Campus (old page)', 'Detail pages', '/campus-detail/{slug}', 'name, city, state, organisation, default_title, default_description', '{name}, {city}: Courses, Fees, Admission & Facilities | {site}', '{name} in {city}, {state}: courses, fees, admission, hostel and facilities. Compare and apply on {site}.', NULL, NULL, NULL, 0, 0.6, 'weekly', 1, NOW(), NOW()),
('school.detail', 'School', 'Detail pages', '/school-detail/{school}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.8, 'weekly', 1, NOW(), NOW()),
('coaching.detail', 'Coaching institute', 'Detail pages', '/coaching-detail/{institute}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.7, 'weekly', 1, NOW(), NOW()),
('course.detail', 'Course (master course)', 'Detail pages', '/course/{course}', 'name, full_form, default_title, default_description', '{name}: Eligibility, Syllabus, Fees & Scope | {site}', '{name} ({full_form}): eligibility, admission, entrance exams, syllabus, fees, career scope and the top colleges in India for {year}.', '{name}, {name} course, {name} eligibility, {name} syllabus, {name} fees, {name} scope', NULL, NULL, 1, 0.7, 'monthly', 1, NOW(), NOW()),
('exam.detail', 'Exam', 'Detail pages', '/exam/{exam}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.9, 'daily', 1, NOW(), NOW()),
('exam.tab', 'Exam: tab (dates, syllabus...)', 'Detail pages', '/exam/{exam}/{tab}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 0, NULL, NULL, 1, NOW(), NOW()),
('counselling.show', 'Counselling', 'Detail pages', '/counselling/{counselling}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.8, 'daily', 1, NOW(), NOW()),
('counselling.colleges', 'Counselling: colleges', 'Detail pages', '/counselling/{counselling}/colleges', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 0, NULL, NULL, 1, NOW(), NOW()),
('counselling.cutoffs', 'Counselling: cutoffs', 'Detail pages', '/counselling/{counselling}/cutoffs', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 0, NULL, NULL, 1, NOW(), NOW()),
('counselling.seats', 'Counselling: seat matrix', 'Detail pages', '/counselling/{counselling}/seat-matrix', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 0, NULL, NULL, 1, NOW(), NOW()),
('career.roadmap', 'Career roadmap', 'Detail pages', '/career-roadmap/{class}/{roadmap}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.7, 'monthly', 1, NOW(), NOW()),
('career.career', 'Career', 'Detail pages', '/career-roadmap/careers/{career}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.7, 'monthly', 1, NOW(), NOW()),
('blog.detail', 'Blog post', 'Detail pages', '/blog/{post}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.6, 'monthly', 1, NOW(), NOW()),
('scholarship.detail', 'Scholarship', 'Detail pages', '/scholarship-detail/{scholarship}', 'name, default_title, default_description', '{name}: Eligibility, Amount & How to Apply | {site}', '{name}: who can apply, scholarship amount, documents, deadlines and the step-by-step application process for {year}. Check your eligibility on {site}.', '{name}, {name} eligibility, {name} apply online, scholarship {year}', NULL, NULL, 1, 0.6, 'monthly', 1, NOW(), NOW()),
('expert.detail', 'Expert profile', 'Detail pages', '/expert-detail/{expert}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, NULL, 1, 0.5, 'weekly', 1, NOW(), NOW()),
('mentor.detail', 'Mentor profile', 'Detail pages', '/mentor-detail/{mentor}', 'name, designation, default_title, default_description', '{name}: Student Mentor on {site}', 'Book a guidance session with {name} on {site}: campus life, courses, admissions and placements, from someone who has been there.', NULL, NULL, NULL, 0, NULL, NULL, 1, NOW(), NOW()),
('ask.enrollzy.detail', 'Ask Enrollzy: one question', 'Detail pages', '/ask-enrollzy/question/{id}', 'question, category, default_title, default_description', '{question} | Ask {site}', 'Answers from students, alumni and experts: {question} Read the answers or ask your own question on {site}.', NULL, NULL, NULL, 0, NULL, NULL, 1, NOW(), NOW()),
('search.results', 'Search results', 'Private & utility', '/search', 'default_title, default_description', 'Search Results | {site}', NULL, NULL, NULL, 'noindex, follow', 0, NULL, NULL, 1, NOW(), NOW()),
('expert.book', 'Book an expert', 'Private & utility', '/book/{expert}', 'default_title, default_description', '{default_title}', '{default_description}', NULL, NULL, 'noindex, nofollow', 0, NULL, NULL, 1, NOW(), NOW()),
('login', 'Login', 'Private & utility', '/login', '', 'Log In to Your Account | {site}', NULL, NULL, NULL, 'noindex, follow', 0, NULL, NULL, 1, NOW(), NOW()),
('login-otp', 'Login with OTP', 'Private & utility', '/login-otp', '', 'Log In with OTP | {site}', NULL, NULL, NULL, 'noindex, follow', 0, NULL, NULL, 1, NOW(), NOW()),
('register', 'Register', 'Private & utility', '/register', '', 'Create Your Free Account | {site}', NULL, NULL, NULL, 'noindex, follow', 0, NULL, NULL, 1, NOW(), NOW()),
('user.dashboard', 'Student dashboard', 'Private & utility', '/user/dashboard', 'default_title, default_description', '{default_title}', NULL, NULL, NULL, 'noindex, nofollow', 0, NULL, NULL, 1, NOW(), NOW()),
('user.profile', 'Student profile', 'Private & utility', '/user/profile', 'default_title, default_description', '{default_title}', NULL, NULL, NULL, 'noindex, nofollow', 0, NULL, NULL, 1, NOW(), NOW()),
('user.bookings', 'Student bookings', 'Private & utility', '/user/bookings', 'default_title, default_description', '{default_title}', NULL, NULL, NULL, 'noindex, nofollow', 0, NULL, NULL, 1, NOW(), NOW()),
('expert.dashboard', 'Expert dashboard', 'Private & utility', '/expert/dashboard', 'default_title, default_description', '{default_title}', NULL, NULL, NULL, 'noindex, nofollow', 0, NULL, NULL, 1, NOW(), NOW());

-- ---------------------------------------------------------------- check
SELECT (SELECT COUNT(*) FROM seo_pages) AS page_types,
       (SELECT preferred_host FROM seo_site_settings LIMIT 1) AS domain,
       (SELECT noindex_all FROM seo_site_settings LIMIT 1) AS hidden_from_search,
       (SELECT sitemap_enabled FROM seo_site_settings LIMIT 1) AS sitemap_on,
       (SELECT COUNT(*) FROM permissions WHERE name LIKE 'seo-pages-%' OR name LIKE 'seo-redirects-%' OR name LIKE 'seo-robots-%') AS new_permissions;
