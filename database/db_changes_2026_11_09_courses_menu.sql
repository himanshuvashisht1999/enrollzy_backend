-- Adds "COURSES" (https://enrollzy.com/courses, the general course list) to the website's top menu, right after
-- UNIVERSITIES (9 Nov 2026). Safe to import more than once. Editable later in CRM > Frontend Setup > Header links.
SET NAMES utf8mb4;

INSERT INTO header_links (parent_id, title, url, sort_order, status, created_at, updated_at)
SELECT NULL, 'COURSES', 'https://enrollzy.com/courses', 2, 1, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT title, parent_id FROM header_links) h WHERE h.title = 'COURSES' AND h.parent_id IS NULL);

-- the items after it move one place down (only while they still have their old place)
UPDATE header_links SET sort_order = 3, updated_at = NOW() WHERE parent_id IS NULL AND title IN ('BOARDING SCHOOLS', 'INTEGRATED COACHING') AND sort_order = 2;
UPDATE header_links SET sort_order = 4, updated_at = NOW() WHERE parent_id IS NULL AND title = 'CAREER ROADMAP' AND sort_order = 3;
UPDATE header_links SET sort_order = 5, updated_at = NOW() WHERE parent_id IS NULL AND title = 'TOP EXAMS' AND sort_order = 4;
UPDATE header_links SET sort_order = 6, updated_at = NOW() WHERE parent_id IS NULL AND title = 'SCHOLARSHIPS' AND sort_order = 5;
