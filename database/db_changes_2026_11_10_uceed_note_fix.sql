-- UCEED 2027 registration note: tidy the wording added by db_changes_2026_11_10_uceed_jee_cleanup.sql. Safe to import more than once.
SET NAMES utf8mb4;
UPDATE exm_cycle_events v JOIN exm_cycles c ON c.id = v.cycle_id JOIN exm_exams e ON e.id = c.exam_id AND e.slug = 'uceed' AND e.deleted_at IS NULL
SET v.note = REPLACE(v.note, '5 November 2026 (extended on 31 October from 31 October 2026).', '5 November 2026 (extended from 31 October).'), v.updated_at = NOW()
WHERE c.year = 2027 AND v.label = 'Registration (regular fee)' AND v.note LIKE '%extended on 31 October from 31 October 2026%';
SELECT ROW_COUNT() AS notes_fixed;
