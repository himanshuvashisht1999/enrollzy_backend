-- 26 Nov 2026: About text (and Osmania's founding year) for 3 hidden universities that had none.
-- Sources: osmania.ac.in/aboutus.php, kgmu.org/kgmu_history.php, UGC university lists, NAAC list (14-08-2025), NIRF 2025.
-- University of Madras: its website refuses automated reading, so its text uses only official national data.
-- Fills empty fields only. Safe to import more than once. The universities stay hidden until switched on.
SET NAMES utf8mb4;

UPDATE organisations SET established_year = 1917 WHERE slug = 'osmania-university' AND (established_year IS NULL OR established_year = 0);

UPDATE organisations SET about_university = '<p><strong>Osmania University</strong>, Hyderabad, was founded in 1917 by a royal charter (firman) of Nawab Osman Ali Khan, the seventh Nizam of Hyderabad, after whom it is named. It is the seventh-oldest university in India and the third-oldest in South India.</p><p>The university began with Urdu as its medium of instruction, including for medicine and engineering, and moved to English in 1948. It shifted to its present campus in 1934, and the Arts College building opened in 1938. Undergraduate and postgraduate programmes started in 1925 and Ph.D. programmes in 1938.</p><p>Osmania is a State university of Telangana, recognised by the UGC under Sections 2(f) and 12B. In NIRF 2025 it ranked 53rd overall, 30th among universities and 7th among state public universities.</p>'
WHERE slug = 'osmania-university' AND (about_university IS NULL OR TRIM(about_university) = '') AND (about_organisation IS NULL OR TRIM(about_organisation) = '');

UPDATE organisations SET about_university = '<p>The <strong>University of Madras</strong>, Chennai, was established in 1857. It is a State university of Tamil Nadu, recognised by the UGC under Sections 2(f) and 12B.</p><p>In NIRF 2025 it ranked 68th overall, 38th among universities and 18th among state public universities.</p>'
WHERE slug = 'university-of-madras' AND (about_university IS NULL OR TRIM(about_university) = '') AND (about_organisation IS NULL OR TRIM(about_organisation) = '');

UPDATE organisations SET about_university = '<p><strong>King George''s Medical University (KGMU)</strong>, Lucknow, traces its origin to 1905, when the visit of the Prince of Wales (later King George V) led to plans for a medical college to mark the occasion. The first medical session began in October 1911, and King George''s Hospital opened in January 1914.</p><p>The college became part of Lucknow University in 1921. On 16 September 2002 an Act of the Uttar Pradesh government upgraded it to a university, and it has carried the name King George''s Medical University since October 2003. It has faculties of Medical Sciences, Dental Sciences, Nursing, and Allied and Healthcare Sciences.</p><p>KGMU is accredited A++ by NAAC (CGPA 3.67, second cycle, August 2025) and is recognised by the UGC under Sections 2(f) and 12B. In NIRF 2025 it ranked 8th in Medical, 7th in Dental and 83rd overall.</p>'
WHERE slug = 'king-georges-medical-university' AND (about_university IS NULL OR TRIM(about_university) = '') AND (about_organisation IS NULL OR TRIM(about_organisation) = '');
