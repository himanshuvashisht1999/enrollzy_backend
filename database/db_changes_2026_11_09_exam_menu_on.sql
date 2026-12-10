-- Switches the Top Exams mega-menu links back on for CUET PG, NEET PG, XAT, MAT and CMAT (9 Nov 2026). They were
-- switched off on launch day (db_changes_2026_11_08_launch_cleanup.sql) because these exam pages did not exist; the
-- exams were added by db_changes_2026_11_09_exams_pg.sql. A link is switched on only while its exam is published.
-- Safe to import more than once. Undo in CRM > Frontend Setup > Mega menu.
SET NAMES utf8mb4;

UPDATE mega_menus m
JOIN exm_exams e ON m.url LIKE CONCAT('%/exam/', e.slug)
SET m.status = 1, m.updated_at = NOW()
WHERE m.status = 0
  AND e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.is_archived = 0
  AND e.slug IN ('common-university-entrance-test-postgraduate', 'national-eligibility-cum-entrance-test-postgraduate',
                 'xavier-aptitude-test', 'management-aptitude-test', 'common-management-admission-test');

-- check: every menu link to these five exams and whether it is on
SELECT m.id, m.header_link_id, m.title, m.status, m.url FROM mega_menus m
WHERE m.url REGEXP 'exam/(common-university-entrance-test-postgraduate|national-eligibility-cum-entrance-test-postgraduate|xavier-aptitude-test|management-aptitude-test|common-management-admission-test)$'
ORDER BY m.header_link_id, m.id;
