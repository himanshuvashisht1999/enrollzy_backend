-- Fix (12 Nov 2026): a college that took several department Ph.D.s from its university showed "Doctor of Philosophy" many
-- times (the copies had no name of their own). Each such copy is named after its source department, e.g.
-- "Doctor of Philosophy (Civil Engineering)". Only unnamed copies at constituent colleges that repeat are touched. Safe to import twice.
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE organisation_courses x
JOIN organisations o ON o.id = x.organisation_id AND o.organisation_type_id = 2 AND o.legal_entity_type = 'constituent_college'
JOIN (SELECT organisation_id, course_id FROM organisation_courses WHERE academic_unit_name IS NULL AND status = 1 GROUP BY organisation_id, course_id HAVING COUNT(*) > 1) dup
     ON dup.organisation_id = x.organisation_id AND dup.course_id = x.course_id
JOIN organisation_courses p ON p.organisation_id = o.affiliating_organisation_id AND p.course_id = x.course_id
     AND x.slug = LEFT(CONCAT(COALESCE(NULLIF(p.slug, ''), CONCAT('programme-', p.id)), '-', SUBSTRING(MD5(CONCAT(x.organisation_id, '|', p.id)), 1, 5)), 250)
JOIN departments d ON d.id = p.department_id
JOIN courses k ON k.id = x.course_id
SET x.academic_unit_name = CONCAT(k.name, ' (', TRIM(SUBSTRING_INDEX(REPLACE(d.department_name, 'Department of ', ''), ' (', 1)), ')'),
    x.updated_at = NOW()
WHERE x.academic_unit_name IS NULL AND x.status = 1;
-- the same programme taught at two campuses of the university (SOA Kalinganagar and Phulnakhara): add the campus town
UPDATE organisation_courses x
JOIN organisations o ON o.id = x.organisation_id AND o.organisation_type_id = 2 AND o.legal_entity_type = 'constituent_college'
JOIN (SELECT organisation_id, course_id, academic_unit_name FROM organisation_courses WHERE status = 1 AND academic_unit_name IS NOT NULL GROUP BY organisation_id, course_id, academic_unit_name HAVING COUNT(*) > 1) dup
     ON dup.organisation_id = x.organisation_id AND dup.course_id = x.course_id AND dup.academic_unit_name = x.academic_unit_name
JOIN organisation_courses p ON p.organisation_id = o.affiliating_organisation_id AND p.course_id = x.course_id
     AND x.slug = LEFT(CONCAT(COALESCE(NULLIF(p.slug, ''), CONCAT('programme-', p.id)), '-', SUBSTRING(MD5(CONCAT(x.organisation_id, '|', p.id)), 1, 5)), 250)
JOIN campuses cp ON cp.id = p.campus_id
SET x.academic_unit_name = CONCAT(x.academic_unit_name, ' – ', TRIM(SUBSTRING_INDEX(cp.city, ' (', 1)), ' campus'), x.updated_at = NOW()
WHERE x.status = 1 AND COALESCE(cp.city, '') <> '';
COMMIT;
