-- PERMANENT: removes the retired old exam module's tables (10 Nov 2026). Cannot be undone without a backup.
-- Export these tables in phpMyAdmin first if you want a copy (Export > Custom > select them).
-- Before this, programmes were moved to the Exam Module (db_changes_2026_11_10_old_exams_to_exam_module.sql).
-- Kept: exam_categories (used by the Exam Module) and admission_routes (used by university / school / coaching pages);
-- only their links to the old `exams` table are removed. Safe to import more than once.
SET NAMES utf8mb4;

-- 1) the old single "entrance_exam_id" on programmes: move any value into entrance_exam_ids ("exm:{id}"), then clear it
DROP TEMPORARY TABLE IF EXISTS tmp_exam_map;
SET @has_exams := (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'exams');
SET @s := IF(@has_exams = 1,
  'CREATE TEMPORARY TABLE tmp_exam_map AS SELECT o.id AS old_id, (SELECT n.id FROM exm_exams n WHERE n.deleted_at IS NULL AND n.is_archived = 0 AND ((n.slug = o.slug OR n.slug = CASE o.slug WHEN ''joint-entrance-examination-mains'' THEN ''joint-entrance-examination-main'' WHEN ''joint-entrance-examination-main'' THEN ''joint-entrance-examination-mains'' WHEN ''common-university-entrance-test'' THEN ''common-university-entrance-test-undergraduate'' WHEN ''common-university-entrance-test-undergraduate'' THEN ''common-university-entrance-test'' ELSE '''' END) OR (o.short_name IS NOT NULL AND o.short_name <> '''' AND UPPER(TRIM(n.short_name)) = UPPER(TRIM(o.short_name)))) ORDER BY (n.slug = o.slug) DESC, (n.visibility = ''public'') DESC, n.id LIMIT 1) AS new_id FROM exams o',
  'CREATE TEMPORARY TABLE tmp_exam_map (old_id BIGINT, new_id BIGINT)');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

UPDATE organisation_courses oc JOIN tmp_exam_map m ON m.new_id IS NOT NULL AND oc.entrance_exam_id = m.old_id
   SET oc.entrance_exam_ids = CASE
         WHEN oc.entrance_exam_ids IS NULL OR oc.entrance_exam_ids IN ('', '[]', 'null') THEN CONCAT('["exm:', m.new_id, '"]')
         WHEN oc.entrance_exam_ids LIKE CONCAT('%"exm:', m.new_id, '"%') THEN oc.entrance_exam_ids
         ELSE CONCAT(LEFT(oc.entrance_exam_ids, CHAR_LENGTH(oc.entrance_exam_ids) - 1), ',"exm:', m.new_id, '"]') END;
UPDATE organisation_courses SET entrance_exam_id = NULL WHERE entrance_exam_id IS NOT NULL;
UPDATE admission_routes SET exam_id = NULL WHERE exam_id IS NOT NULL;
DROP TEMPORARY TABLE IF EXISTS tmp_exam_map;

-- 2) remove the links (foreign keys) from kept tables to the old tables
SET @old := 'exams,exam_sessions,exam_subjects,exam_stages,exam_selected_stages,exam_stage_interviews,exam_stage_mains,exam_stage_medicals,exam_stage_preliminaries,exam_stage_skills,dynamic_exams,dynamic_exam_sections,dynamic_counselling_sections,counsellings';
SET @s := (SELECT IFNULL(CONCAT('ALTER TABLE organisation_courses ', GROUP_CONCAT(CONCAT('DROP FOREIGN KEY `', CONSTRAINT_NAME, '`') SEPARATOR ', ')), 'SELECT 1')
             FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND FIND_IN_SET(REFERENCED_TABLE_NAME, @old));
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := (SELECT IFNULL(CONCAT('ALTER TABLE admission_routes ', GROUP_CONCAT(CONCAT('DROP FOREIGN KEY `', CONSTRAINT_NAME, '`') SEPARATOR ', ')), 'SELECT 1')
             FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'admission_routes' AND FIND_IN_SET(REFERENCED_TABLE_NAME, @old));
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- 3) drop the old tables
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS exam_stage_interviews, exam_stage_mains, exam_stage_medicals, exam_stage_preliminaries, exam_stage_skills,
                     exam_selected_stages, exam_subjects, exam_sessions, exam_stages,
                     dynamic_counselling_sections, counsellings, dynamic_exam_sections, dynamic_exams, exams;
SET FOREIGN_KEY_CHECKS = 1;

-- check: should list nothing
SELECT TABLE_NAME AS still_there FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND FIND_IN_SET(TABLE_NAME, @old);
