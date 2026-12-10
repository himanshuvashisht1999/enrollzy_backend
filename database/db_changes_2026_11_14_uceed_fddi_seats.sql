-- Seat figures for UCEED and FDDI counselling from the official sites (uceed.iitb.ac.in, fddiindia.com). 13 Nov 2026. Safe to import twice.
SET NAMES utf8mb4;
START TRANSACTION;
-- UCEED 2026: 245 B.Des seats at 7 institutes (https://www.uceed.iitb.ac.in/2026/seat-allotment.html)
SET @r := (SELECT id FROM cns_rounds WHERE cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'uceed-bdes-admission-seat-allotment' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND deleted_at IS NULL ORDER BY sort_order, id LIMIT 1);
INSERT INTO cns_seat_matrix_versions (round_id, version_no, label, source_url, imported_at, is_live, row_count, created_at, updated_at)
SELECT @r, COALESCE((SELECT MAX(v.version_no) FROM cns_seat_matrix_versions v WHERE v.round_id = @r), 0) + 1, 'UCEED 2026 B.Des Seat Matrix', 'https://www.uceed.iitb.ac.in/2026/seat-allotment.html', NOW(), 0, 0, NOW(), NOW()
FROM DUAL WHERE @r IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_versions v WHERE v.round_id = @r AND v.label = 'UCEED 2026 B.Des Seat Matrix');
SET @v := (SELECT id FROM cns_seat_matrix_versions WHERE round_id = @r AND label = 'UCEED 2026 B.Des Seat Matrix' ORDER BY id LIMIT 1);
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 14 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 4 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 9 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 5 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 3 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-bombay' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 7 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 6 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 3 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 2 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-delhi' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 22 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 5 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 14 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 8 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 4 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 12 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 3 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 7 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 5 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 6 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 2 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 3 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 3 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-indore' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 8 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 2 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 5 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 2 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 2 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'indian-institute-of-technology-roorkee' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 25 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'General' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 7 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'EWS' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 17 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'OBC-NCL' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 9 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 1, 1 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'SC' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 1) LIMIT 1;
INSERT INTO cns_seat_matrix_rows (version_id, organisation_id, course_id, quota_id, category_id, gender, pwd, seats)
SELECT @v, o.id, k.id, qu.id, ca.id, NULL, 0, 5 FROM organisations o, courses k, cns_quotas qu, cns_categories ca
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND k.slug = 'b-des' AND qu.name = 'All India' AND ca.name = 'ST' AND @v IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM cns_seat_matrix_rows x WHERE x.version_id = @v AND x.organisation_id = o.id AND x.course_id = k.id AND x.quota_id = qu.id AND x.category_id = ca.id AND x.gender <=> NULL AND x.pwd = 0) LIMIT 1;
UPDATE cns_seat_matrix_versions v SET v.row_count = (SELECT COUNT(*) FROM cns_seat_matrix_rows x WHERE x.version_id = v.id),
  v.is_live = IF(EXISTS (SELECT 1 FROM (SELECT id FROM cns_seat_matrix_versions WHERE round_id = @r AND is_live = 1) o WHERE o.id <> v.id), v.is_live, 1), v.updated_at = NOW() WHERE v.id = @v;
-- FDDI 2026-27: regular seats per programme, all 12 campuses together (https://fddiindia.com/programmes-offered&-seat-structures); 10% NRI / industry-sponsored seats are extra
UPDATE cns_participants p JOIN courses k ON k.id = p.course_id SET p.total_seats = 680, p.updated_at = NOW() WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND k.slug = 'bdes-footwear-design-and-production';
UPDATE cns_participants p JOIN courses k ON k.id = p.course_id SET p.total_seats = 660, p.updated_at = NOW() WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND k.slug = 'bdes-fashion-design';
UPDATE cns_participants p JOIN courses k ON k.id = p.course_id SET p.total_seats = 290, p.updated_at = NOW() WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND k.slug = 'bdes-leather-lifestyle-and-product-design';
UPDATE cns_participants p JOIN courses k ON k.id = p.course_id SET p.total_seats = 240, p.updated_at = NOW() WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND k.slug = 'bba-retail-management';
UPDATE cns_participants p JOIN courses k ON k.id = p.course_id SET p.total_seats = 80, p.updated_at = NOW() WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND k.slug = 'mdes-footwear-design-and-production';
UPDATE cns_participants p JOIN courses k ON k.id = p.course_id SET p.total_seats = 60, p.updated_at = NOW() WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND k.slug = 'mdes-fashion-design';
UPDATE cns_participants p JOIN courses k ON k.id = p.course_id SET p.total_seats = 370, p.updated_at = NOW() WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1) AND k.slug = 'mba-retail-management';
COMMIT;
SELECT (SELECT SUM(s.seats) FROM cns_seat_matrix_rows s JOIN cns_seat_matrix_versions v ON v.id = s.version_id WHERE v.label = 'UCEED 2026 B.Des Seat Matrix') AS uceed_2026_seats,
  (SELECT SUM(p.total_seats) FROM cns_participants p WHERE p.cycle_id = (SELECT cy.id FROM cns_cycles cy JOIN cns_counsellings c ON c.id = cy.counselling_id WHERE c.slug = 'fddi-counselling' AND cy.year = 2026 AND cy.deleted_at IS NULL ORDER BY cy.id LIMIT 1)) AS fddi_2026_seats;
