-- UCEED 2026 B.Des opening and closing ranks, Rounds I-V, from uceed.iitb.ac.in (BDES2026_Seat_Allotment_Round_1..5.pdf). 13 Nov 2026. Safe to import twice. Needs no upload.
SET NAMES utf8mb4;
START TRANSACTION;
SET @exam := (SELECT id FROM exm_exams WHERE slug = 'uceed' AND deleted_at IS NULL ORDER BY id LIMIT 1);
-- ------------------------------------------------------------ Round I
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round I' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 17, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 31, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 77, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 44, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 40, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 41, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 4, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 42, 66, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 18, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 36, 48, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 20, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 12, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 59, 90, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 20, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 37, 51, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 17, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 91, 142, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 11, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 21, 29, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 52, 70, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 28, 37, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round II
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round II' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 17, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 31, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 77, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 44, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 40, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 41, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 4, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 42, 66, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 18, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 36, 48, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 20, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 12, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 59, 90, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 20, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 46, 52, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 17, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 91, 145, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 11, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 21, 29, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 53, 72, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 28, 37, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round III
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round III' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 15, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 17, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 32, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 77, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 46, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 42, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 45, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 4, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 47, 68, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 36, 49, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 20, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 12, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 59, 90, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 20, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 47, 53, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 17, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 91, 149, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 11, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 31, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 56, 78, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 28, 38, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 18, 25, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round IV
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round IV' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 15, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 17, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 32, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 77, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 46, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 42, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 47, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 4, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 47, 68, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 36, 49, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 20, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 12, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 59, 90, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 20, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 50, 54, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 17, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 91, 150, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 18, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 33, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 56, 78, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 28, 40, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 18, 26, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round V
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round V' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 8, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 17, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 32, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 10, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 78, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 46, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 42, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 30, 49, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 4, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 47, 84, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 36, 57, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 20, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 18, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 59, 93, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 20, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 50, 56, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 25, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 17, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 99, 171, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 19, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 43, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 58, 86, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 29, 44, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 31, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
UPDATE cns_rounds SET round_status = 'completed', updated_at = NOW() WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name LIKE 'Round %' AND round_status <> 'completed';
COMMIT;
SELECT r.name, COUNT(x.id) cutoffs FROM cns_rounds r LEFT JOIN cns_cutoffs x ON x.round_id = r.id WHERE r.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) GROUP BY r.id ORDER BY r.sort_order;
