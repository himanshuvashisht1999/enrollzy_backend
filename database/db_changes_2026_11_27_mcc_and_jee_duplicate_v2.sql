-- 27 Nov 2026 (v2: the first file stopped at the homepage tabs step with "Illegal mix of collations"; every text comparison now
-- names its collation, so it works whatever collation a column or the import connection uses. Import this whole file; the
-- parts that already ran are skipped or repeat harmlessly).
-- Two data fixes. Database only (no file upload before or after). Safe to import more than once.
--
-- 1. MCC (Medical Counselling Committee) counselling: official website and registration portal were neet.nta.nic.in (NTA's NEET
--    exam site); MCC's own site is https://mcc.nic.in/ (checked 27 Nov 2026). It was linked to a test exam
--    ("test-civil-services-exam-dummy"); now NEET UG (primary: MBBS / BDS counselling) and NEET PG (additional: MD / MS / PG diploma).
--    The counselling stays hidden as it is now; switch it on in the CRM when its rounds are filled.
-- 2. Duplicate JEE Main record "joint-entrance-examination-mains" (not public; its address already redirects to
--    /exam/joint-entrance-examination-main): every link to it is moved to the live JEE Main record, then it is removed
--    (soft delete: deleted_at, recoverable). A 301 redirect is added in SEO > Redirects so the old address keeps working.
SET NAMES utf8mb4;

-- ---------------------------------------------------------------- 1. MCC
SET @mcc := (SELECT id FROM cns_counsellings WHERE slug = 'mcc' AND deleted_at IS NULL LIMIT 1);
SET @dummy := (SELECT id FROM exm_exams WHERE slug = 'test-civil-services-exam-dummy' LIMIT 1);
SET @neet_ug := (SELECT id FROM exm_exams WHERE slug = 'national-eligibility-cum-entrance-test-undergraduate' AND deleted_at IS NULL LIMIT 1);
SET @neet_pg := (SELECT id FROM exm_exams WHERE slug = 'national-eligibility-cum-entrance-test-postgraduate' AND deleted_at IS NULL LIMIT 1);

UPDATE cns_counsellings SET official_website = 'https://mcc.nic.in/', updated_at = NOW()
WHERE id = @mcc AND (official_website IS NULL OR official_website LIKE '%neet.nta.nic.in%' COLLATE utf8mb4_bin OR official_website = '');
UPDATE cns_counsellings SET registration_portal_url = 'https://mcc.nic.in/', updated_at = NOW()
WHERE id = @mcc AND (registration_portal_url IS NULL OR registration_portal_url LIKE '%neet.nta.nic.in%' COLLATE utf8mb4_bin OR registration_portal_url = '');

-- the test exam link becomes NEET UG (primary)
UPDATE cns_counselling_exams SET exam_id = @neet_ug, role = 'primary', updated_at = NOW()
WHERE counselling_id = @mcc AND exam_id = @dummy AND @neet_ug IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM (SELECT counselling_id, exam_id FROM cns_counselling_exams) x WHERE x.counselling_id = @mcc AND x.exam_id = @neet_ug);
DELETE FROM cns_counselling_exams WHERE counselling_id = @mcc AND exam_id = @dummy AND @dummy IS NOT NULL;
INSERT INTO cns_counselling_exams (counselling_id, exam_id, role, sort_order, created_at, updated_at)
SELECT @mcc, @neet_ug, 'primary', 1, NOW(), NOW() FROM DUAL
WHERE @mcc IS NOT NULL AND @neet_ug IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_counselling_exams WHERE counselling_id = @mcc AND exam_id = @neet_ug);
INSERT INTO cns_counselling_exams (counselling_id, exam_id, role, sort_order, created_at, updated_at)
SELECT @mcc, @neet_pg, 'additional', 2, NOW(), NOW() FROM DUAL
WHERE @mcc IS NOT NULL AND @neet_pg IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_counselling_exams WHERE counselling_id = @mcc AND exam_id = @neet_pg);

-- ---------------------------------------------------------------- 2. duplicate JEE Main
SET @keep := (SELECT id FROM exm_exams WHERE slug = 'joint-entrance-examination-main' AND deleted_at IS NULL LIMIT 1);
SET @dup := (SELECT id FROM exm_exams WHERE slug = 'joint-entrance-examination-mains' AND deleted_at IS NULL LIMIT 1);
SET @ok := (@keep IS NOT NULL AND @dup IS NOT NULL AND @keep <> @dup);
SET @from := CONCAT('"exm:', @dup, '"');
SET @to := CONCAT('"exm:', @keep, '"');

-- programmes' entrance exams and homepage stream tabs store exams as "exm:{id}" (JSON lists)
UPDATE organisation_courses SET entrance_exam_ids = REPLACE(CONVERT(entrance_exam_ids USING utf8mb4) COLLATE utf8mb4_bin, @from COLLATE utf8mb4_bin, @to COLLATE utf8mb4_bin)
WHERE @ok AND CONVERT(entrance_exam_ids USING utf8mb4) COLLATE utf8mb4_bin LIKE CONCAT('%', @from, '%') COLLATE utf8mb4_bin;
UPDATE organisation_courses SET entrance_exam_ids = REPLACE(CONVERT(entrance_exam_ids USING utf8mb4) COLLATE utf8mb4_bin, CONCAT(@to, ',', @to) COLLATE utf8mb4_bin, @to COLLATE utf8mb4_bin)
WHERE @ok AND CONVERT(entrance_exam_ids USING utf8mb4) COLLATE utf8mb4_bin LIKE CONCAT('%', @to, ',', @to, '%') COLLATE utf8mb4_bin;
UPDATE homepage_stream_tabs SET default_exams = REPLACE(CONVERT(default_exams USING utf8mb4) COLLATE utf8mb4_bin, @from COLLATE utf8mb4_bin, @to COLLATE utf8mb4_bin)
WHERE @ok AND CONVERT(default_exams USING utf8mb4) COLLATE utf8mb4_bin LIKE CONCAT('%', @from, '%') COLLATE utf8mb4_bin;
UPDATE homepage_stream_tabs SET default_exams = REPLACE(CONVERT(default_exams USING utf8mb4) COLLATE utf8mb4_bin, CONCAT(@to, ',', @to) COLLATE utf8mb4_bin, @to COLLATE utf8mb4_bin)
WHERE @ok AND CONVERT(default_exams USING utf8mb4) COLLATE utf8mb4_bin LIKE CONCAT('%', @to, ',', @to, '%') COLLATE utf8mb4_bin;

-- counsellings that use it (skip where the live record is already linked), cut-offs, eligibility scores, feeder exams, career roadmaps
UPDATE cns_counselling_exams SET exam_id = @keep, updated_at = NOW()
WHERE @ok AND exam_id = @dup
  AND counselling_id NOT IN (SELECT counselling_id FROM (SELECT counselling_id FROM cns_counselling_exams WHERE exam_id = @keep) x);
DELETE FROM cns_counselling_exams WHERE @ok AND exam_id = @dup;
UPDATE cns_cutoffs SET exam_id = @keep WHERE @ok AND exam_id = @dup;
UPDATE cns_eligibility_scores SET exam_id = @keep WHERE @ok AND exam_id = @dup;
UPDATE exm_exams SET feeder_exam_id = @keep WHERE @ok AND feeder_exam_id = @dup;
UPDATE career_roadmap_sub_modules SET exam_id = @keep WHERE @ok AND exam_id = @dup;

-- the old address keeps working (CRM > SEO > Redirects)
INSERT INTO seo_redirects (from_path, to_url, status_code, match_type, is_active, hits, note, created_at, updated_at)
SELECT '/exam/joint-entrance-examination-mains', '/exam/joint-entrance-examination-main', 301, 'exact', 1, 0, 'Duplicate JEE Main record removed 27 Nov 2026', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM seo_redirects WHERE from_path IN ('/exam/joint-entrance-examination-mains', 'exam/joint-entrance-examination-mains'));

-- remove the duplicate (soft delete, like the CRM's Delete button: recoverable by clearing deleted_at)
UPDATE exm_exams SET deleted_at = NOW(), updated_at = NOW() WHERE @ok AND id = @dup;
