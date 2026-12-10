-- Fixes from official sources (14 Nov 2026). Safe to import twice. Upload the one logo file (see the end) first.
-- 1. Dr. Ram Manohar Lohia Institute of Medical Sciences, Lucknow: its own Act (Dr. Ram Manohar Lohia Institute of Medical Sciences
--    Act, 2015 = U.P. Act No. 41 of 2018, published on www.drrmlims.ac.in/about/act_rmlims) makes it a body corporate that "shall
--    function as a University established under a State Act" and awards its own degrees (sections 3(2), 9, 37). It was listed as an
--    affiliated college of the University of Lucknow; it now gets its own university page (organisation type 1, State, Government).
-- 2. Jaipuria Institute of Management: fees re-read on www.jaipuria.ac.in/fees/ (PGDM batch 2027-29) and
--    /fellow-program-in-management/ (FPM batch 2026-30, self-sponsored column). Indore FPM showed the Lucknow fee; PGDM Retail
--    Management and Service Management are no longer offered (pages removed, not in the programme menu) -> hidden (status 0).
-- 3. Fee-detail texts that only said the fee "could not be verified" (43 programmes) are cleared: they carry no information and
--    sometimes contradicted a fee shown next to them.
SET NAMES utf8mb4;
START TRANSACTION;

-- 1. Dr. RMLIMS
UPDATE organisations SET
    organisation_type_id = 1,
    affiliating_organisation_id = NULL,
    legal_entity_type = NULL,
    name = 'Dr. Ram Manohar Lohia Institute of Medical Sciences',
    short_name = COALESCE(NULLIF(short_name, ''), 'Dr. RMLIMS'),
    slug = 'dr-ram-manohar-lohia-institute-of-medical-sciences',
    university_type = 'State',
    ownership_type = 'Government',
    degree_awarding_authority = COALESCE(NULLIF(degree_awarding_authority, ''), 'Dr. Ram Manohar Lohia Institute of Medical Sciences (U.P. Act No. 41 of 2018)'),
    official_website = COALESCE(NULLIF(official_website, ''), 'https://www.drrmlims.ac.in/'),
    head_office_location = COALESCE(NULLIF(head_office_location, ''), 'Vibhuti Khand, Gomti Nagar, Lucknow, Uttar Pradesh'),
    established_year = IF(COALESCE(established_year, 0) = 0, 2006, established_year),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '', '<p>Dr. Ram Manohar Lohia Institute of Medical Sciences (Dr. RMLIMS) is a government medical institute in Vibhuti Khand, Gomti Nagar, Lucknow, set up by the Government of Uttar Pradesh. It began as a satellite centre of SGPGI for super-speciality care and has worked as an autonomous institution since 2006. The Dr. Ram Manohar Lohia Institute of Medical Sciences Act, 2015 (U.P. Act No. 41 of 2018) made it a body corporate that functions as a university and awards its own degrees. It teaches MBBS, MD, MS, DM, MCh, nursing and PhD programmes alongside its super-speciality hospital.</p>', about_university),
    updated_at = NOW()
WHERE slug IN ('dr-r-m-l-institute-of-medical-sciences', 'dr-ram-manohar-lohia-institute-of-medical-sciences') AND organisation_type_id IN (1, 2);

-- 3. placeholder fee texts (before the Jaipuria texts below are written)
UPDATE organisation_courses SET fees_structure = NULL, updated_at = NOW() WHERE fees_structure LIKE '%could not be verified%';

-- 2. Jaipuria
SET @jp = (SELECT id FROM organisations WHERE slug = 'jaipuria-institute-of-management');
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id LEFT JOIN campuses cp ON cp.id = p.campus_id
SET p.fees = '₹15,25,000 for the 2-year course', p.total_fees = 1525000, p.updated_at = NOW(),
    p.fees_structure = '<p>PGDM batch 2027-29, Lucknow campus: year 1 ₹7,70,000, year 2 ₹7,55,000, total ₹15,25,000, paid in six trimester instalments. Hostel is extra, and a refundable security deposit of ₹15,000 is paid with the first instalment.</p>'
WHERE p.organisation_id = @jp AND c.slug IN ('post-graduate-diploma-in-management', 'pgdm-in-financial-services') AND cp.campus_name = 'Jaipuria – Lucknow Campus (Main)';
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id LEFT JOIN campuses cp ON cp.id = p.campus_id
SET p.fees = '₹16,50,000 for the 2-year course', p.total_fees = 1650000, p.updated_at = NOW(),
    p.fees_structure = '<p>PGDM batch 2027-29, Noida campus: year 1 ₹8,30,000, year 2 ₹8,20,000, total ₹16,50,000, paid in six trimester instalments. Hostel is extra, and a refundable security deposit of ₹15,000 is paid with the first instalment.</p>'
WHERE p.organisation_id = @jp AND c.slug IN ('post-graduate-diploma-in-management', 'pgdm-in-marketing') AND cp.campus_name = 'Jaipuria – Noida Campus';
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id LEFT JOIN campuses cp ON cp.id = p.campus_id
SET p.fees = '₹14,75,000 for the 2-year course', p.total_fees = 1475000, p.updated_at = NOW(),
    p.fees_structure = '<p>PGDM batch 2027-29, Jaipur campus: year 1 ₹7,50,000, year 2 ₹7,25,000, total ₹14,75,000, paid in six trimester instalments. Hostel is extra, and a refundable security deposit of ₹15,000 is paid with the first instalment.</p>'
WHERE p.organisation_id = @jp AND c.slug = 'post-graduate-diploma-in-management' AND cp.campus_name = 'Jaipuria – Jaipur Campus';
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id LEFT JOIN campuses cp ON cp.id = p.campus_id
SET p.fees = '₹13,50,000 for the 2-year course', p.total_fees = 1350000, p.updated_at = NOW(),
    p.fees_structure = '<p>PGDM batch 2027-29, Indore campus: year 1 ₹6,80,000, year 2 ₹6,70,000, total ₹13,50,000, paid in six trimester instalments. Hostel is extra, and a refundable security deposit of ₹15,000 is paid with the first instalment.</p>'
WHERE p.organisation_id = @jp AND c.slug = 'post-graduate-diploma-in-management' AND cp.campus_name = 'Jaipuria – Indore Campus';
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id LEFT JOIN campuses cp ON cp.id = p.campus_id
SET p.fees = '₹5,49,000 for the full programme', p.total_fees = 549000, p.updated_at = NOW(),
    p.fees_structure = '<p>FPM (doctoral) batch 2026-30, self-sponsored scholars: year 1 ₹2,00,000, year 2 ₹1,45,000, year 3 ₹1,54,000, year 4 ₹50,000, total ₹5,49,000. Jaipuria alumni pay a lower rate (₹4,35,250 in total) and institutional fellows pay no fee.</p>'
WHERE p.organisation_id = @jp AND c.slug = 'phd-in-management' AND (cp.campus_name = 'Jaipuria – Lucknow Campus (Main)' OR cp.campus_name = 'Jaipuria – Noida Campus' OR cp.campus_name = 'Jaipuria – Jaipur Campus');
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id LEFT JOIN campuses cp ON cp.id = p.campus_id
SET p.fees = '₹4,00,000 for the full programme', p.total_fees = 400000, p.updated_at = NOW(),
    p.fees_structure = '<p>FPM (doctoral) batch 2026-30, Indore campus, self-sponsored scholars: year 1 ₹1,46,000, year 2 ₹1,06,000, year 3 ₹1,12,000, year 4 ₹36,000, total ₹4,00,000. Jaipuria alumni pay a lower rate (₹3,16,000 in total) and institutional fellows pay no fee.</p>'
WHERE p.organisation_id = @jp AND c.slug = 'phd-in-management' AND cp.campus_name = 'Jaipuria – Indore Campus';
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id
SET p.fees_structure = '<p>Online PGDM: ₹1,75,000 for the 2-year programme, payable as ₹87,500 a year (a one-time payment option is also offered).</p>', p.updated_at = NOW()
WHERE p.organisation_id = @jp AND c.slug = 'online-pgdm' AND p.fees_structure IS NULL;
UPDATE organisation_courses p JOIN courses c ON c.id = p.course_id
SET p.status = 0, p.updated_at = NOW()
WHERE p.organisation_id = @jp AND c.slug IN ('pgdm-in-retail-management', 'pgdm-in-service-management');


-- Dr. RMLIMS logo: the round emblem from its own website header (www.drrmlims.ac.in/Assets/img/logo/logofull.jpg).
-- Upload media/upload_official_fixes/public/media/universities/logo_3900_4e660ce8.png to the CRM FIRST.
UPDATE organisations SET logo_url = 'media/universities/logo_3900_4e660ce8.png', updated_at = NOW() WHERE slug = 'dr-ram-manohar-lohia-institute-of-medical-sciences' AND TRIM(COALESCE(logo_url, '')) = '';
COMMIT;
