-- UCEED 2025 B.Des opening and closing ranks, Rounds I-V, from IIT Bombay's own PDFs (BDES2025_Seat_Allotment_Round_1..5.pdf). 16 Nov 2026. Safe to import twice. Needs no upload.
SET NAMES utf8mb4;
START TRANSACTION;
-- ------------------------------------------------------------ 2025 cycle (completed, public, not current)
INSERT INTO cns_cycles (counselling_id, year, session_label, cycle_status, status_note, timezone, is_current, is_public, reservation_policy, willingness_options, source_url, last_verified_at, created_at, updated_at)
SELECT (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1), 2025, 'B.Des. 2025-26', 'completed', 'Completed. Opening and closing ranks of all five rounds from IIT Bombay''s seat allotment PDFs (BDES2025_Seat_Allotment_Round_1..5).', 'Asia/Kolkata', 0, 1,
  (SELECT reservation_policy FROM cns_cycles WHERE id = (SELECT cy.id FROM cns_cycles cy WHERE cy.counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1)), '["freeze","float"]', 'https://www.uceed.iitb.ac.in/2025/assets/downloads/docs/BDES2025_Seat_Allotment_Round_1.pdf', NOW(), NOW(), NOW()
FROM DUAL WHERE (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_cycles WHERE counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND year = 2025 AND deleted_at IS NULL);
SET @cy25 := (SELECT id FROM cns_cycles WHERE counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND year = 2025 AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_rounds (cycle_id, name, round_type_id, sort_order, round_status, fresh_registration_allowed, choices_carry_forward, willingness_options, instructions, source_url, last_verified_at, created_at, updated_at)
SELECT @cy25, 'Round I', (SELECT round_type_id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy WHERE cy.counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round I' AND deleted_at IS NULL LIMIT 1), 1, 'completed', 0, 1, '["freeze","float"]', 'Seat allotment: 21 April 2025. Fee payment and acceptance: 21-29 April 2025, 6:00 pm. Withdrawal / exit: 30 April - 11 May 2025, 6:00 pm.', 'https://www.uceed.iitb.ac.in/2025/assets/downloads/docs/BDES2025_Seat_Allotment_Round_1.pdf', NOW(), NOW(), NOW()
FROM DUAL WHERE @cy25 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_rounds WHERE cycle_id = @cy25 AND name = 'Round I' AND deleted_at IS NULL);
INSERT INTO cns_rounds (cycle_id, name, round_type_id, sort_order, round_status, fresh_registration_allowed, choices_carry_forward, willingness_options, instructions, source_url, last_verified_at, created_at, updated_at)
SELECT @cy25, 'Round II', (SELECT round_type_id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy WHERE cy.counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round II' AND deleted_at IS NULL LIMIT 1), 2, 'completed', 0, 1, '["freeze","float"]', 'Seat allotment: 19 May 2025. Fee payment and acceptance: 19-27 May 2025, 6:00 pm. Withdrawal / exit: 28 May - 9 June 2025, 6:00 pm.', 'https://www.uceed.iitb.ac.in/2025/assets/downloads/docs/BDES2025_Seat_Allotment_Round_2.pdf', NOW(), NOW(), NOW()
FROM DUAL WHERE @cy25 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_rounds WHERE cycle_id = @cy25 AND name = 'Round II' AND deleted_at IS NULL);
INSERT INTO cns_rounds (cycle_id, name, round_type_id, sort_order, round_status, fresh_registration_allowed, choices_carry_forward, willingness_options, instructions, source_url, last_verified_at, created_at, updated_at)
SELECT @cy25, 'Round III', (SELECT round_type_id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy WHERE cy.counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round III' AND deleted_at IS NULL LIMIT 1), 3, 'completed', 0, 1, '["freeze","float"]', 'Seat allotment: 10 June 2025. Fee payment and acceptance: 10-14 June 2025, 6:00 pm. Withdrawal / exit: 15-19 June 2025, 6:00 pm.', 'https://www.uceed.iitb.ac.in/2025/assets/downloads/docs/BDES2025_Seat_Allotment_Round_3.pdf', NOW(), NOW(), NOW()
FROM DUAL WHERE @cy25 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_rounds WHERE cycle_id = @cy25 AND name = 'Round III' AND deleted_at IS NULL);
INSERT INTO cns_rounds (cycle_id, name, round_type_id, sort_order, round_status, fresh_registration_allowed, choices_carry_forward, willingness_options, instructions, source_url, last_verified_at, created_at, updated_at)
SELECT @cy25, 'Round IV', (SELECT round_type_id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy WHERE cy.counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round IV' AND deleted_at IS NULL LIMIT 1), 4, 'completed', 0, 1, '["freeze","float"]', 'Seat allotment: 24 June 2025. Fee payment and acceptance: 24-28 June 2025, 6:00 pm. Withdrawal / exit: 29 June - 1 July 2025, 6:00 pm.', 'https://www.uceed.iitb.ac.in/2025/assets/downloads/docs/BDES2025_Seat_Allotment_Round_4.pdf', NOW(), NOW(), NOW()
FROM DUAL WHERE @cy25 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_rounds WHERE cycle_id = @cy25 AND name = 'Round IV' AND deleted_at IS NULL);
INSERT INTO cns_rounds (cycle_id, name, round_type_id, sort_order, round_status, fresh_registration_allowed, choices_carry_forward, willingness_options, instructions, source_url, last_verified_at, created_at, updated_at)
SELECT @cy25, 'Round V', (SELECT round_type_id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy WHERE cy.counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round V' AND deleted_at IS NULL LIMIT 1), 5, 'completed', 0, 1, '["freeze","float"]', 'Seat allotment: 3 July 2025. Fee payment and acceptance: 3-9 July 2025, 6:00 pm. Seat acceptance fees paid in Rounds III-V are not refunded.', 'https://www.uceed.iitb.ac.in/2025/assets/downloads/docs/BDES2025_Seat_Allotment_Round_5.pdf', NOW(), NOW(), NOW()
FROM DUAL WHERE @cy25 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_rounds WHERE cycle_id = @cy25 AND name = 'Round V' AND deleted_at IS NULL);
INSERT INTO cns_participants (cycle_id, organisation_id, campus_id, course_id, quota_id, institute_type, institute_code, created_at, updated_at)
SELECT @cy25, p.organisation_id, p.campus_id, p.course_id, p.quota_id, p.institute_type, p.institute_code, NOW(), NOW() FROM cns_participants p
WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy WHERE cy.counselling_id = (SELECT id FROM cns_counsellings WHERE slug = 'uceed-bdes-admission-seat-allotment' AND deleted_at IS NULL ORDER BY id LIMIT 1) AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND @cy25 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_participants x WHERE x.cycle_id = @cy25 AND x.organisation_id = p.organisation_id AND x.course_id = p.course_id AND x.quota_id <=> p.quota_id);
SET @exam := (SELECT id FROM exm_exams WHERE slug = 'uceed' AND deleted_at IS NULL ORDER BY id LIMIT 1);
-- ------------------------------------------------------------ Round I
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2025 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round I' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 5, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 35, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 6, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 9, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 8, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 77, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 15, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 44, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 25, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 18, 52, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 5, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 42, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 3, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 10, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 56, 80, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 49, 54, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 54, 91, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 47, 51, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 26, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 78, 144, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 21, 30, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 45, 78, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 30, 42, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round II
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2025 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round II' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 1, 1, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 5, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 35, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 6, 6, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 6, 9, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 8, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 81, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 15, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 15, 45, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 18, 52, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 5, 16, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 42, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 3, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 10, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 56, 83, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 19, 22, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 49, 54, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 54, 96, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 47, 51, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 26, 29, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 78, 162, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 21, 30, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 55, 82, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 30, 42, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round III
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2025 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round III' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 5, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 41, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 15, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 8, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 90, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 50, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 23, 58, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 44, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 3, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 10, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 67, 99, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 23, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 52, 61, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 87, 104, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 51, 55, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 26, 33, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 78, 202, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 11, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 38, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 56, 93, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 31, 46, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round IV
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2025 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round IV' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 5, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 41, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 15, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 8, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 91, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 50, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 23, 61, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 44, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 3, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 10, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 67, 100, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 4, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 23, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 52, 61, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 23, 24, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 87, 105, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 51, 55, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 26, 33, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 78, 231, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 11, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 39, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 56, 99, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 31, 47, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
-- ------------------------------------------------------------ Round V
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2025 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name = 'Round V' AND deleted_at IS NULL ORDER BY id LIMIT 1);
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 1, 14, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 4, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 2, 2, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 5, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 2, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 15, 41, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 7, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 15, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 16, 28, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 8, 8, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 19, 96, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 5, 5, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 7, 21, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 50, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 27, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 1, 7, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 23, 61, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 44, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 3, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 10, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 67, 119, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 8, 8, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 22, 23, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 52, 61, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 31, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 13, 13, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 87, 111, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 17, 18, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 51, 56, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 3, 3, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 26, 33, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 9, 12, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'air', 93, 267, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 1, 'category_rank', 11, 11, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 24, 39, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 63, 104, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 36, 51, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_cutoffs (round_id, exam_id, organisation_id, course_id, quota_id, category_id, gender, pwd, rank_type, opening_value, closing_value, created_at, updated_at)
SELECT @r, @exam, o.id, k.id, qu.id, ca.id, NULL, 0, 'category_rank', 14, 19, NOW(), NOW() FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @r IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_cutoffs x WHERE x.round_id = @r AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender IS NULL AND x.pwd = 0) LIMIT 1;
UPDATE cns_rounds SET round_status = 'completed', updated_at = NOW() WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2025 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND name LIKE 'Round %' AND round_status <> 'completed';
COMMIT;
SELECT r.name, COUNT(x.id) cutoffs FROM cns_rounds r LEFT JOIN cns_cutoffs x ON x.round_id = r.id WHERE r.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2025 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) GROUP BY r.id ORDER BY r.sort_order;
