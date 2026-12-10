-- thin-2026-12-10: switch off 44 college course pages for courses the college does not offer (owner, 10 Dec 2026).
-- Checked on each college's official website (current course list / prospectus) and cross-checked on other sites;
-- see Thin_pages_report.xlsx > Removed courses. The rows are not deleted: status goes 1 -> 0, so the page stops showing.
-- A row is switched off only when exactly one active row matches the page; every switched-off id is logged in
-- thin_removed_courses. Safe to run more than once. Undo this batch:
--   UPDATE organisation_courses SET status = 1 WHERE id IN (SELECT id FROM thin_removed_courses WHERE batch = 'thin-2026-12-10');
-- Made by make_removals.php. Works on MySQL 5.6+ and MariaDB (no REGEXP_REPLACE, no CREATE ... SELECT; every table has a primary key).
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS thin_removed_courses (
  id BIGINT UNSIGNED NOT NULL, batch VARCHAR(40) NOT NULL, college_slug VARCHAR(191) NOT NULL, page_slug VARCHAR(191) NOT NULL,
  reason VARCHAR(500) NULL, removed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY (id, batch)
);
DROP TABLE IF EXISTS thin_rm_list;
CREATE TABLE thin_rm_list (rid INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY, college_slug VARCHAR(191) NOT NULL, page_slug VARCHAR(191) NOT NULL, reason VARCHAR(500) NULL);
INSERT INTO thin_rm_list (college_slug, page_slug, reason) VALUES
('dav-college', 'bsc-bioinformatics', 'B.Sc. (Bio-informatics (Hons)): Not on the official courses page or in the 2026-27 prospectus course list. The only B.Sc. (Hons) is Biotechnology; Bioinformatics appears only in Panjab University''s generic eligibility table.'),
('dav-college', 'bvoc-in-hospital-administration-and-management', 'Bvoc In Hospital Administration And Management: The official course list has only two B.Voc programmes, Medical Lab Technology and Food Science & Technology.'),
('dav-college', 'msc-information-technology', 'M.Sc. (Information Technology): Not on the official courses page or in the 2026-27 prospectus. The only computer PG programme is PGDCA.'),
('dav-college', 'pg-diploma-in-cosmetology-and-beauty-care', 'Pg Diploma In Cosmetology And Beauty Care: Only a one-year Diploma in Cosmetology and Beauty Care after Class 12 is offered (already listed); no PG diploma appears.'),
('dav-college', 'pg-diploma-in-food-processing-and-quality-control', 'Pg Diploma In Food Processing And Quality Control: Not on the official courses page or in the 2026-27 prospectus. The only PG diplomas are PGDCA, PGDMC and PGDMM.'),
('dav-college', 'pg-diploma-in-hospital-management', 'Pg Diploma In Hospital Management: Not on the official courses page or in the 2026-27 prospectus. The only PG diplomas are PGDCA, PGDMC and PGDMM.'),
('dav-college', 'pg-diploma-in-labour-and-personnel-management', 'Pg Diploma In Labour And Personnel Management: Not on the official courses page or in the 2026-27 prospectus. The only PG diplomas are PGDCA, PGDMC and PGDMM.'),
('dav-college', 'pg-diploma-in-tele-sales-and-medical-representative', 'Pg Diploma In Tele Sales And Medical Representative: Not on the official courses page or in the 2026-27 prospectus. The only PG diplomas are PGDCA, PGDMC and PGDMM.'),
('dav-college', 'msc-hons-biotechnology', 'M.Sc. (Hons.) Biotechnology: The college offers one M.Sc. Biotechnology (40 seats), with no Hons variant. This page is the same programme as msc-biotechnology.'),
('goswami-ganesh-dutta-sanatan-dharma-college', 'bvoc-in-agri-business-and-agrarian-entrepreneurship', 'Bvoc In Agri Business And Agrarian Entrepreneurship: The official site''s DDU Kaushal Kendra menu lists seven B.Voc programmes (Fashion, Food Processing, Hardware & Networking, Retail, Logistics, MLT, Media) and none in Agri-Business. It is also missing from the 2026-27 handbook, so it appears discontinued.'),
('dev-samaj-college-for-women-ferozepur-city', 'bvoc-in-food-processing', 'Bvoc In Food Processing: The official Admissions 2026 list and Courses Offered page give five B.Voc programmes (Beauty & Aesthetics, Textile & Fashion Tech, Hospital Admin, Hospitality & Tourism, Nutrition & Dietetics), with no Food Processing.'),
('dev-samaj-college-for-women-ferozepur-city', 'bvoc-software-development', 'B.Voc. (in Software Development): Not on the official Admissions 2026 list, the Courses Offered page or the IT department page. Computing courses are BCA, B.Sc. Computer Science and M.Sc. IT only.'),
('dev-samaj-college-for-women-ferozepur-city', 'post-graduate-diploma-in-computer-applications-pgdca', 'PGDCA: Not on the official Admissions 2026 list, the Courses Offered page or the IT department page, and third-party course lists for this college don''t show PGDCA either.'),
('post-graduate-government-college-for-girls', 'ba-in-information-technology', 'B.A. (Information Technology): The 2026-27 official prospectus course and seat list has B.A. with subject combinations, but no Information Technology subject or course. The nearest subject is ''Computer Science & Applications''.'),
('post-graduate-government-college-for-girls', 'bachelor-of-science-in-information-technology', 'B.Sc. (Information Technology): Not in the 2026-27 official course and seat list. The B.Sc. combinations offer Computer Science and Application, not IT.'),
('post-graduate-government-college-for-girls', 'bsc-in-microbiology', 'B.Sc. (Micro): Microbiology is not one of the 21 B.Sc. combinations for 2026-27. It appears only as a minor stream inside B.Sc. Biotechnology Hons (semesters III-IV), not as a course of its own.'),
('post-graduate-government-college-for-girls', 'm-com', 'M.Com.: The 2026-27 ''Courses offered and number of seats'' list names only three master''s courses: M.A. Political Science, Public Administration and Sociology.'),
('post-graduate-government-college-for-girls', 'ma-in-english', 'M.A. (English): Not among the three master''s courses in the 2026-27 official seat list.'),
('post-graduate-government-college-for-girls', 'msc-botany', 'M.Sc. (Botany): No M.Sc. course is in the 2026-27 official seat list.'),
('post-graduate-government-college-for-girls', 'msc-information-technology', 'M.Sc. (Information Technology): Not in the 2026-27 official seat list, fee structure or admission schedules. Its only mention is a past M.Sc. (IT) university position holder, which suggests the course has been phased out.'),
('post-graduate-government-college-for-girls', 'msc-microbiology', 'M.Sc. (Mbt): No M.Sc. course is in the 2026-27 official seat list.'),
('post-graduate-government-college-for-girls', 'msc-zoology', 'M.Sc. (Zoology): Not in the 2026-27 official seat list. Zoology is offered only as a Ph.D., subject to faculty availability.'),
('post-graduate-government-college-for-girls', 'pg-diploma-in-mass-communication', 'PGDMC: Not anywhere in the 2026-27 official course and seat list or fee structure.'),
('govt-college-for-girls', 'msc-information-technology', 'M.Sc. (Information Technology): The official Prospectus 2026-27 lists every course with seats and fees, and M.Sc. IT is not among them. The computer course the college does offer is PGDCA, which is already listed.'),
('khalsa-college-for-women-sidhwan-khurd', 'msc-mathematics', 'M.Sc. (Mathematics): The official site''s full course menu lists M.A. History/English/Political Science/Punjabi, M.Com., M.Sc. IT, PGDCA and PGDMC as postgraduate courses. There is no M.Sc. Mathematics.'),
('khalsa-college-for-women-sidhwan-khurd', 'msc-physics', 'M.Sc. (Physics): Not in the official site''s full postgraduate course list. The only M.Sc. offered is M.Sc. IT.'),
('national-pg-college', 'bba-ms', 'BBA (Ms): The college has no programme called BBA (MS). Its B.B.A. sits under the Faculty of Management Science, so ''BBA (MS)'' looks like the same B.B.A. course with the faculty name added.'),
('jamal-mohamed-college', 'bachelor-of-science-in-information-technology', 'B.Sc. Information Technology: The 2026-27 programmes list has no plain B.Sc. IT; the only IT degree is B.Sc. Information Technology with Cyber Security, already listed.'),
('national-college', 'bsc-biochemistry', 'B.Sc. Biochemistry: Not in the aided or unaided UG lists (nor PG/Ph.D.) on the official general instructions page.'),
('avvm-sri-pushpam-college', 'bachelor-of-physical-education-and-sports-bpes', 'B.P.E.S.: No B.P.E.S. on the official programmes page; the physical education degree is B.Sc. Physical Education, Health Education & Sports, already listed.'),
('srinivasan-college-of-arts-and-science', 'b-com-bank-management', 'B.Com. Bank Management: Only B.Com. and B.Com. (CA) appear in the UG list and arts department list; no Bank Management.'),
('srinivasan-college-of-arts-and-science', 'ba-criminology-and-police-administration', 'Ba Criminology And Police Administration: No B.A.; the UG list has one combined B.Sc. Forensic Science, Criminology and Police Administration, which is our B.Sc. Forensic Science page.'),
('adm-college-for-women', 'bsc-hons-botany', 'B.Sc. Botany: Not in the official UG list; Botany appears only as an eligibility subject for B.Sc. Zoology.'),
('dhanalakshmi-srinivasan-college-of-arts-science-for-women', 'bsc-data-science', 'B.Sc. Data Science: Not in the official UG list or departments; only B.Sc. AI & ML (already listed).'),
('dhanalakshmi-srinivasan-college-of-arts-science-for-women', 'bsc-forensic-science', 'B.Sc. Forensic Science: Not in the official programmes or departments pages.'),
('dhanalakshmi-srinivasan-college-of-arts-science-for-women', 'bsc-hons-nutrition-and-dietetics', 'B.Sc. Nutrition and Dietetics: Not in the official programmes or departments pages.'),
('meenakshi-ramasamy-arts-and-science-college', 'bca-bachelor-of-computer-applications', 'BCA: The college''s full UG list (15 programmes, checked 2026-12-10) has no BCA; the only computing UG course is B.Sc Computer Science, which is already listed.'),
('meenakshi-ramasamy-arts-and-science-college', 'bsc-hons-artificial-intelligence-and-machine-learning', 'Bsc Hons Artificial Intelligence And Machine Learning: No AI/ML programme in the college''s full UG or PG list (checked 2026-12-10).'),
('sri-saradha-college-for-women', 'ba-history', 'B.A. History: College''s own Self Declaration lists it as closed in 2023-24, and it is not on the current courses page.'),
('sri-saradha-college-for-women', 'bsc-biotechnology', 'B.Sc. Biotechnology: Not on the current courses page, and the Self Declaration does not list it at all (neither taught nor closed).'),
('sri-saradha-college-for-women', 'bsc-hons-botany', 'B.Sc. Botany: College''s own Self Declaration lists it as closed in 2023-24, and it is not on the current courses page.'),
('sri-saradha-college-for-women', 'bsc-hons-zoology', 'B.Sc. Zoology: College''s own Self Declaration lists it as closed in 2023-24, and it is not on the current courses page.'),
('thanthai-periyar-government-arts-and-science-college', 'ba-english-literature', 'B.A. English Literature: The college runs a single B.A. English programme (Shift I and II); this page is the same course as the B.A. English page already listed.'),
('kunthavai-naacchiyaar-government-arts-college-for-women', 'bba-retail-management', 'BBA Retail Management: Not in the college''s UG programme list or its 2026-27 sanctioned-seat list (vacancy report 02-07-2026); only a general B.B.A. is offered, which is already listed.');

DROP TABLE IF EXISTS thin_rm_hits;
CREATE TABLE thin_rm_hits (hid INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY, college_slug VARCHAR(191) NOT NULL, page_slug VARCHAR(191) NOT NULL, reason VARCHAR(500) NULL, id BIGINT UNSIGNED NOT NULL);
INSERT INTO thin_rm_hits (college_slug, page_slug, reason, id)
SELECT r.college_slug, r.page_slug, r.reason, p.id
FROM thin_rm_list r
JOIN organisations o ON CONVERT(o.slug USING utf8mb4) COLLATE utf8mb4_unicode_ci = CONVERT(r.college_slug USING utf8mb4) COLLATE utf8mb4_unicode_ci
JOIN organisation_courses p ON p.organisation_id = o.id AND p.status = 1
LEFT JOIN courses k ON k.id = p.course_id
WHERE (CONVERT(k.slug USING utf8mb4) COLLATE utf8mb4_unicode_ci = CONVERT(r.page_slug USING utf8mb4) COLLATE utf8mb4_unicode_ci AND (SELECT COUNT(*) FROM organisation_courses p2 WHERE p2.organisation_id = o.id AND p2.status = 1 AND p2.course_id = p.course_id) = 1)
   OR CONVERT(REPLACE(TRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(LOWER(REPLACE(REPLACE(REPLACE(TRIM(COALESCE(NULLIF(TRIM(p.academic_unit_name), ''), k.name)), '.', ''), '&', ' and '), '+', ' plus ')), '(', ' '), ')', ' '), ',', ' '), '/', ' '), '-', ' '), '''', ' '), '"', ' '), ':', ' '), ';', ' '), '_', ' '), '[', ' '), ']', ' '), '|', ' '), '!', ' '), '?', ' '), '*', ' '), '#', ' '), '@', ' '), '%', ' '), '=', ' '), '~', ' '), '\\', ' '), '	', ' '), '–', ' '), '—', ' '), '’', ' '), '‘', ' '), '“', ' '), '”', ' '), '  ', ' '), '  ', ' '), '  ', ' '), '  ', ' '), '  ', ' ')), ' ', '-') USING utf8mb4) COLLATE utf8mb4_unicode_ci = CONVERT(r.page_slug USING utf8mb4) COLLATE utf8mb4_unicode_ci;

INSERT IGNORE INTO thin_removed_courses (id, batch, college_slug, page_slug, reason)
SELECT MIN(id), 'thin-2026-12-10', college_slug, page_slug, MIN(reason) FROM thin_rm_hits GROUP BY college_slug, page_slug HAVING COUNT(*) = 1;

UPDATE organisation_courses p JOIN thin_removed_courses t ON t.id = p.id AND t.batch = 'thin-2026-12-10' SET p.status = 0;

-- Pages that did not match exactly one row (left alone; check these by hand in CRM > Organisations > Courses):
SELECT r.college_slug, r.page_slug, COUNT(h.id) AS matching_rows
FROM thin_rm_list r LEFT JOIN thin_rm_hits h ON h.college_slug = r.college_slug AND h.page_slug = r.page_slug
GROUP BY r.college_slug, r.page_slug HAVING COUNT(h.id) <> 1;

DROP TABLE IF EXISTS thin_rm_hits;
DROP TABLE IF EXISTS thin_rm_list;
