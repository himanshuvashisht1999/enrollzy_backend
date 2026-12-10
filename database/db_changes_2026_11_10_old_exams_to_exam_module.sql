-- Retire the old Exams List (10 Nov 2026): programmes' entrance exams move to the Exam Module.
-- organisation_courses.entrance_exam_ids held ids of the old `exams` table (e.g. ["16"]). Each one becomes the
-- matching Exam Module exam, stored as "exm:{id}" (e.g. ["exm:13"]), the same format courses and homepage boxes use.
-- Old and new exams are matched by slug (JEE Main and CUET UG have slightly different slugs in the Exam Module),
-- or else by the same short name (e.g. "NEET UG").
-- Safe to import more than once: only bare old ids are converted. Nothing is deleted: the old tables stay as a backup.
SET NAMES utf8mb4;

DROP TEMPORARY TABLE IF EXISTS tmp_exam_map;
CREATE TEMPORARY TABLE tmp_exam_map AS
SELECT o.id AS old_id, o.name AS old_name,
       (SELECT n.id FROM exm_exams n
         WHERE n.deleted_at IS NULL AND n.is_archived = 0
           AND ((n.slug = o.slug
                OR n.slug = CASE o.slug
                              WHEN 'joint-entrance-examination-mains' THEN 'joint-entrance-examination-main'
                              WHEN 'joint-entrance-examination-main' THEN 'joint-entrance-examination-mains'
                              WHEN 'common-university-entrance-test' THEN 'common-university-entrance-test-undergraduate'
                              WHEN 'common-university-entrance-test-undergraduate' THEN 'common-university-entrance-test'
                              ELSE '' END)
                OR (o.short_name IS NOT NULL AND o.short_name <> '' AND UPPER(TRIM(n.short_name)) = UPPER(TRIM(o.short_name))))
         ORDER BY (n.slug = o.slug) DESC, (n.visibility = 'public') DESC, n.id
         LIMIT 1) AS new_id
  FROM exams o;

-- the match list: every old exam and the Exam Module exam it becomes (new_id empty = no match, left as it is)
SELECT m.old_id, m.old_name, m.new_id, n.name AS new_name FROM tmp_exam_map m LEFT JOIN exm_exams n ON n.id = m.new_id ORDER BY m.old_id;

-- convert: each pass converts one exam per programme, so it runs six times (a programme has at most four today)
UPDATE organisation_courses oc JOIN tmp_exam_map m ON m.new_id IS NOT NULL AND oc.entrance_exam_ids LIKE CONCAT('%"', m.old_id, '"%')
   SET oc.entrance_exam_ids = REPLACE(oc.entrance_exam_ids, CONCAT('"', m.old_id, '"'), CONCAT('"exm:', m.new_id, '"'));
UPDATE organisation_courses oc JOIN tmp_exam_map m ON m.new_id IS NOT NULL AND oc.entrance_exam_ids LIKE CONCAT('%"', m.old_id, '"%')
   SET oc.entrance_exam_ids = REPLACE(oc.entrance_exam_ids, CONCAT('"', m.old_id, '"'), CONCAT('"exm:', m.new_id, '"'));
UPDATE organisation_courses oc JOIN tmp_exam_map m ON m.new_id IS NOT NULL AND oc.entrance_exam_ids LIKE CONCAT('%"', m.old_id, '"%')
   SET oc.entrance_exam_ids = REPLACE(oc.entrance_exam_ids, CONCAT('"', m.old_id, '"'), CONCAT('"exm:', m.new_id, '"'));
UPDATE organisation_courses oc JOIN tmp_exam_map m ON m.new_id IS NOT NULL AND oc.entrance_exam_ids LIKE CONCAT('%"', m.old_id, '"%')
   SET oc.entrance_exam_ids = REPLACE(oc.entrance_exam_ids, CONCAT('"', m.old_id, '"'), CONCAT('"exm:', m.new_id, '"'));
UPDATE organisation_courses oc JOIN tmp_exam_map m ON m.new_id IS NOT NULL AND oc.entrance_exam_ids LIKE CONCAT('%"', m.old_id, '"%')
   SET oc.entrance_exam_ids = REPLACE(oc.entrance_exam_ids, CONCAT('"', m.old_id, '"'), CONCAT('"exm:', m.new_id, '"'));
UPDATE organisation_courses oc JOIN tmp_exam_map m ON m.new_id IS NOT NULL AND oc.entrance_exam_ids LIKE CONCAT('%"', m.old_id, '"%')
   SET oc.entrance_exam_ids = REPLACE(oc.entrance_exam_ids, CONCAT('"', m.old_id, '"'), CONCAT('"exm:', m.new_id, '"'));

-- check: programmes now on the Exam Module, and any still holding an old id (should be 0)
SELECT SUM(entrance_exam_ids LIKE '%"exm:%') AS programmes_on_exam_module,
       SUM(entrance_exam_ids REGEXP '"[0-9]+"') AS programmes_still_with_old_ids
  FROM organisation_courses WHERE entrance_exam_ids IS NOT NULL AND entrance_exam_ids NOT IN ('', '[]');

DROP TEMPORARY TABLE IF EXISTS tmp_exam_map;
