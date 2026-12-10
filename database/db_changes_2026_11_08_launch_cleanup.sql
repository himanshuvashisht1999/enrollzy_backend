-- =====================================================================================================================
-- Launch cleanup (Diwali launch, 8 Nov 2026). Safe to run more than once. Nothing is deleted: everything here only
-- switches status off (undo any line in the CRM by switching it back on) or corrects one phone number.
--
-- 1. Contact phone: CRM > Contact Us still held the dummy "+91 98765 43210" (shown in the call pop-up on every page);
--    it becomes +91 79730 56438 (the number in the website header). The dummy toll-free "1800-123-4567" is cleared.
-- 2. Test records switched off: organisation "TEST – Demo College", its campus, the "TEST DUMMY Kota Talwandi Branch"
--    campus and the scholarship "Test".
-- 3. Menu items with nothing real behind them hidden for now (CRM > Frontend Setup > header links / mega menu):
--      Universities > Ranking tab (20 links) and Study Mode tab (5 links): the listing cannot filter by ranking or
--        mode yet, so every one showed the same unfiltered list
--      Universities > Ownership: Government-Aided, Trust/Society, Minority (same unfiltered list)
--      Universities > Degree level: Postgraduate, Doctoral, Certificate, Integrated (same unfiltered list)
--      Universities > Region: Arunachal Pradesh, Manipur, Nagaland, Tripura (no university yet)
--      Boarding Schools > Region: Goa (no school yet)
--      Top Exams > Government exams tab, and every entrance exam except JEE Main (those exams are not published yet)
--      Integrated Coaching (whole menu): no coaching institute is published yet
--    Switch each back on in the CRM once its content is published.
-- =====================================================================================================================

-- 1. contact phone (only while it is still the dummy number)
UPDATE contact_us_details SET phone_general = '+91 79730 56438', updated_at = NOW()
 WHERE phone_general LIKE '%98765%43210%';
-- the dummy toll-free number is cleared, so the contact page leaves that row out until a real one is entered
UPDATE contact_us_details SET phone_toll_free = NULL, updated_at = NOW()
 WHERE phone_toll_free LIKE '%1800%123%4567%';

-- 2. test records
UPDATE organisations SET status = 0 WHERE id = 598 AND name LIKE 'TEST%';
UPDATE campuses SET status = 0
 WHERE campus_name LIKE 'TEST%Demo College Main Campus' OR campus_name LIKE 'TEST DUMMY Kota Talwandi Branch%';
UPDATE scholarships SET status = 0 WHERE id = 1 AND title = 'Test';

-- 3. menu items
-- Universities: Ranking tab (28) and Study Mode tab (30)
UPDATE header_links SET status = 0 WHERE id IN (28, 30);
-- Universities > Ownership (29) and Degree Level (31): the entries that showed the unfiltered list
UPDATE mega_menus SET status = 0
 WHERE header_link_id = 29 AND title IN ('Government-Aided Universities', 'Trust/Society Managed', 'Minority managed');
UPDATE mega_menus SET status = 0
 WHERE header_link_id = 31 AND title IN ('Postgraduate (PG)', 'Doctoral / PhD', 'Certificate', 'Integrated Programs');
-- Universities > Region (26): states without a university yet
UPDATE mega_menus SET status = 0
 WHERE header_link_id = 26 AND title IN ('Arunachal Pradesh', 'Manipur', 'Nagaland', 'Tripura');
-- Boarding Schools > Region (20): Goa
UPDATE mega_menus SET status = 0 WHERE header_link_id = 20 AND title = 'Goa';
-- Top Exams: Government exams tab (37); Entrance exams tab (38) keeps JEE Main only
UPDATE header_links SET status = 0 WHERE id = 37;
UPDATE mega_menus SET status = 0 WHERE header_link_id = 38 AND parent_id IS NOT NULL AND title NOT LIKE 'JEE Main%';
-- Integrated Coaching: the whole menu (12)
UPDATE header_links SET status = 0 WHERE id = 12;

-- 4. University course pages that pointed at the wrong course (CRM > Frontend Setup > filtered pages)
--    BBA: no course set (the BBA course id sat in the stream field); BAMS: the course is named in full
UPDATE filtered_pages SET course_id = (SELECT id FROM courses WHERE name = 'BBA' ORDER BY id LIMIT 1)
 WHERE slug = 'bba' AND course_id IS NULL;
UPDATE filtered_pages SET course_id = (SELECT id FROM courses WHERE name = 'Bachelor of Ayurvedic Medicine & Surgery' ORDER BY id LIMIT 1)
 WHERE slug = 'bams' AND (course_id IS NULL OR course_id NOT IN (SELECT id FROM courses));
--    MBBS: no college offers it yet, so the menu link is hidden (Universities > Courses tab 27)
UPDATE mega_menus SET status = 0 WHERE header_link_id = 27 AND title = 'MBBS';

-- check: what is now hidden
SELECT 'header_links hidden' what, GROUP_CONCAT(CONCAT(id, ' ', title) ORDER BY id SEPARATOR ' | ') items
  FROM header_links WHERE id IN (12, 28, 30, 37) AND status = 0
UNION ALL
SELECT 'mega_menus hidden', COUNT(*) FROM mega_menus WHERE status = 0 AND header_link_id IN (20, 26, 29, 31, 38)
UNION ALL
SELECT 'test records still on', (SELECT COUNT(*) FROM campuses WHERE status = 1 AND campus_name LIKE 'TEST%')
     + (SELECT COUNT(*) FROM organisations WHERE id = 598 AND status = 1) + (SELECT COUNT(*) FROM scholarships WHERE id = 1 AND title = 'Test' AND status = 1)
UNION ALL
SELECT 'dummy phone left', COUNT(*) FROM contact_us_details WHERE phone_general LIKE '%98765%43210%';
