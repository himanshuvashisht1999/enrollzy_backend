-- 10 Nov 2026 cleanup. Safe to import more than once; every change checks the old value first, so a second import changes nothing.
-- Part 1: UCEED was listed twice. Keep the existing CRM page (/exam/uceed), move the new page's course links to it,
--         and soft-delete the new page (deleted_at is set, nothing is erased).
-- Part 2: correct the existing UCEED 2027 page against uceed.iitb.ac.in (registration extended to 5 Nov, late fee 6-10 Nov 5 pm,
--         admit card until the exam, B.Des. application shown as admission not registration, seat allotment rounds, age rule, US$ fees).
-- Part 3: JEE Main exists once (/exam/joint-entrance-examination-main); the header menu still linked the old -mains address
--         (which only redirects) and spelt it "JEE Mains". Point the menu to the real address and use the official name.
SET NAMES utf8mb4;

-- ============================================================ Part 1: duplicate UCEED
SET @old := (SELECT id FROM exm_exams WHERE slug = 'uceed' AND deleted_at IS NULL ORDER BY id LIMIT 1);
SET @new := (SELECT id FROM exm_exams WHERE slug = 'undergraduate-common-entrance-examination-for-design' AND deleted_at IS NULL ORDER BY id LIMIT 1);
UPDATE courses
SET common_entrance_exams = IF(common_entrance_exams LIKE CONCAT('%"exm:', @old, '"%'),
        JSON_REMOVE(common_entrance_exams, JSON_UNQUOTE(JSON_SEARCH(common_entrance_exams, 'one', CONCAT('exm:', @new)))),
        REPLACE(common_entrance_exams, CONCAT('"exm:', @new, '"'), CONCAT('"exm:', @old, '"'))),
    updated_at = NOW()
WHERE @old IS NOT NULL AND @new IS NOT NULL AND common_entrance_exams LIKE CONCAT('%"exm:', @new, '"%');
UPDATE exm_exams SET slug = CONCAT(slug, '-deleted-', id), deleted_at = NOW(), updated_at = NOW() WHERE id = @new AND @old IS NOT NULL;

-- ============================================================ Part 2: existing UCEED 2027 page (times are stored in UTC = IST - 5:30)
SET @cy := (SELECT c.id FROM exm_cycles c WHERE c.exam_id = @old AND c.year = 2027 AND c.deleted_at IS NULL ORDER BY c.id LIMIT 1);
SET @t_reg := (SELECT id FROM exm_event_types WHERE slug = 'registration');
SET @t_late := (SELECT id FROM exm_event_types WHERE slug = 'late-fee-window');
SET @t_admit := (SELECT id FROM exm_event_types WHERE slug = 'admit-card');
SET @t_seat := (SELECT id FROM exm_event_types WHERE slug = 'seat-processing');

-- regular-fee registration: 31 Oct -> 5 Nov 2026, 11:59 pm
UPDATE exm_cycle_events SET end_at = '2026-11-05 18:29:00',
    note = REPLACE(note, 'Last date with regular fee: 31 October 2026.', 'Last date with regular fee: 5 November 2026 (extended on 31 October from 31 October 2026).'), updated_at = NOW()
WHERE cycle_id = @cy AND event_type_id = @t_reg AND label = 'Registration (regular fee)' AND end_at = '2026-10-31 18:29:00';
-- late fee: 1-6 Nov -> 6 Nov to 10 Nov 2026, 5:00 pm
UPDATE exm_cycle_events SET start_at = '2026-11-05 18:30:00', end_at = '2026-11-10 11:30:00',
    note = REPLACE(note, 'at 5:00 pm on 6 November 2026.', 'at 5:00 pm on 10 November 2026 (moved from 1-6 November by the extension of 31 October; no further extension).'), updated_at = NOW()
WHERE cycle_id = @cy AND event_type_id = @t_late AND label = 'Late fee registration' AND start_at = '2026-10-31 18:30:00' AND end_at = '2026-11-06 11:30:00';
-- admit card: available until the exam (17 Jan, 9:00 am); 8 Jan 5 pm is only the last date to report a discrepancy (already in the note)
UPDATE exm_cycle_events SET end_at = '2027-01-17 03:30:00', updated_at = NOW()
WHERE cycle_id = @cy AND event_type_id = @t_admit AND label = 'Admit card download' AND end_at = '2027-01-08 11:30:00';
-- the B.Des. common application is an admission step, not UCEED registration (the status box said "Registration starts 15 Mar 2027")
UPDATE exm_cycle_events SET event_type_id = @t_seat, updated_at = NOW()
WHERE cycle_id = @cy AND event_type_id = @t_reg AND label = 'B.Des. admission application' AND @t_seat IS NOT NULL;
-- seat allotment rounds I-V (tentative, from the admission schedule page)
INSERT INTO exm_cycle_events (cycle_id, applies_to_all_stages, event_type_id, label, sort_order, start_at, end_at, date_precision, manual_status, link_url, note, source_url, created_at, updated_at)
SELECT @cy, 1, @t_seat, 'B.Des. seat allotment rounds I to V', (SELECT COALESCE(MAX(sort_order), 0) + 1 FROM exm_cycle_events WHERE cycle_id = @cy),
    '2027-04-20 18:30:00', '2027-07-13 12:30:00', 'tentative', NULL, 'https://www.uceed.iitb.ac.in/2027/admission-schedule.html',
    'Round I 21 Apr (seat fee by 29 Apr, 6 PM), II 19 May (by 27 May), III 14 Jun (by 18 Jun), IV 25 Jun (by 3 Jul), V 9 Jul 2027 (by 13 Jul, 6 PM). Seat acceptance fee Rs 65,000 for GEN/EWS/OBC-NCL and Rs 20,000 for SC/ST/PwD. Dates are tentative.',
    'https://www.uceed.iitb.ac.in/2027/admission-schedule.html', NOW(), NOW()
FROM DUAL WHERE @cy IS NOT NULL AND @t_seat IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM exm_cycle_events WHERE cycle_id = @cy AND label = 'B.Des. seat allotment rounds I to V');

-- fee notes still gave the old dates
UPDATE exm_fees SET note = REPLACE(note, 'registration till 31 Oct 2026. Late fee (1–6 Nov 2026)', 'registration till 5 Nov 2026. Late fee (6–10 Nov 2026, till 5 PM)'), updated_at = NOW()
WHERE cycle_id = @cy AND note LIKE '%registration till 31 Oct 2026. Late fee (1–6 Nov 2026)%';
-- the US$ 200 / 250 rows were printed as Rs 200 / 250 (fee range "Rs 200 - 4,000"); both amounts stay in the fee FAQ and the fee table text
DELETE FROM exm_fees WHERE cycle_id = @cy AND currency = 'USD' AND amount IN (200, 250);

-- age: born on or after 1 Oct 2002 means at most 23 on 30 Sep 2026 ("at most 24 on 1 Oct 2026" let in some people born before 1 Oct 2002)
UPDATE exm_eligibilities SET age_max = 23, age_as_of = '2026-09-30', updated_at = NOW()
WHERE cycle_id = @cy AND age_max = 24 AND age_as_of = '2026-10-01';

-- FAQ, about text and the "How to register" table
UPDATE exm_faqs SET answer = REPLACE(REPLACE(answer, '1 October to 31 October 2026.', '1 October to 5 November 2026 (extended from 31 October).'),
        'until 6 November 2026, 5:00 pm.', '6 to 10 November 2026, until 5:00 pm.'), updated_at = NOW()
WHERE cycle_id = @cy AND (answer LIKE '%1 October to 31 October 2026.%' OR answer LIKE '%until 6 November 2026, 5:00 pm.%');
UPDATE exm_exams SET about = REPLACE(REPLACE(about, 'runs from 1 to 31 October 2026 with the regular fee', 'runs from 1 October to 5 November 2026 (extended from 31 October) with the regular fee'),
        'and until 6 November 2026 (5:00 pm) with a late fee', 'and from 6 to 10 November 2026 (until 5:00 pm) with a late fee'), updated_at = NOW()
WHERE id = @old AND (about LIKE '%runs from 1 to 31 October 2026 with the regular fee%' OR about LIKE '%and until 6 November 2026 (5:00 pm) with a late fee%');
-- (these values are stored JSON-encoded by the CRM, so they are decoded, edited and encoded again)
UPDATE exm_custom_values v JOIN exm_custom_fields f ON f.id = v.field_id AND f.exam_id = @old
SET v.value = JSON_QUOTE(REPLACE(REPLACE(REPLACE(JSON_UNQUOTE(v.value), '<td>31 October 2026</td>', '<td>5 November 2026 (extended from 31 October)</td>'),
        '<td>6 November 2026, 5:00 pm</td>', '<td>10 November 2026, 5:00 pm</td>'), 'Late fee (1–6 November 2026)', 'Late fee (6–10 November 2026)')), v.updated_at = NOW()
WHERE JSON_TYPE(v.value) = 'STRING' AND (JSON_UNQUOTE(v.value) LIKE '%<td>31 October 2026</td>%' OR JSON_UNQUOTE(v.value) LIKE '%<td>6 November 2026, 5:00 pm</td>%'
    OR JSON_UNQUOTE(v.value) LIKE '%Late fee (1–6 November 2026)%');

-- ============================================================ Part 3: JEE Main menu links
UPDATE mega_menus SET title = 'JEE Main', updated_at = NOW()
WHERE title = 'JEE Mains' AND url LIKE '%/exam/joint-entrance-examination-mains';
UPDATE mega_menus SET url = REPLACE(url, '/exam/joint-entrance-examination-mains', '/exam/joint-entrance-examination-main'), updated_at = NOW()
WHERE url LIKE '%/exam/joint-entrance-examination-mains';

-- ============================================================ check
SELECT e.id, e.slug, e.deleted_at IS NULL AS live, (SELECT COUNT(*) FROM courses c WHERE c.common_entrance_exams LIKE CONCAT('%"exm:', e.id, '"%')) AS courses_linked
FROM exm_exams e WHERE e.slug = 'uceed' OR e.slug LIKE 'undergraduate-common-entrance-examination-for-design%';
SELECT COUNT(*) AS menu_links_still_on_old_jee_address FROM mega_menus WHERE url LIKE '%/exam/joint-entrance-examination-mains';
