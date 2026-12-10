-- Phase 1: institute basics for universities and colleges (fills empty fields only; safe to import twice)
-- Sources: each institute's official website and the UGC university lists (ugc.gov.in), read 11 Nov 2026
SET NAMES utf8mb4;
START TRANSACTION;
-- campuses named "(Main)" become the main campus where the institute has none marked
UPDATE campuses c JOIN organisations o ON o.id = c.organisation_id SET c.campus_role = 'main'
WHERE o.status = 1 AND o.organisation_type_id IN (1, 2) AND c.deleted_at IS NULL AND c.campus_role IS NULL AND c.campus_name LIKE '%(Main)%'
  AND o.id NOT IN (SELECT organisation_id FROM (SELECT organisation_id FROM campuses WHERE campus_role = 'main' AND deleted_at IS NULL) x);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://geu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://geu.ac.in/admissions/admissions-overview', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'graphic-era' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://geu.ac.in/', campus_website), updated_at = NOW() WHERE id = '6a319ec1-c3f8-4070-8f30-5152a7411400';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.uudoon.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://uudoon.in/admissions/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'uttaranchal-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.uudoon.in/', campus_website), updated_at = NOW() WHERE id = '74106844-2ecd-4ded-ba83-ce892aea405f';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://shooliniuniversity.com/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://shooliniuniversity.com/shoolini-admission', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'shoolini-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://shooliniuniversity.com/', campus_website), updated_at = NOW() WHERE id = '6fcc1b2d-8b66-4428-9778-b7756b51ca03';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.cuchd.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.cuchd.in/admissions/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'chandigarh-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.cuchd.in/', campus_website), updated_at = NOW() WHERE id = '07985905-d41c-4ef5-9e1b-19692cba4a24';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.lpu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.lpu.in/admission/admissions.php', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'lovely-professional-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.lpu.in/', campus_website), updated_at = NOW() WHERE id = 'd67d3d73-4a79-4175-89f0-c61979138bac';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.dpu.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.dpu.edu.in/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'dy-patil-university-pune' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.dpu.edu.in/', campus_website), updated_at = NOW() WHERE id = '49437806-a611-4b43-be94-45dc030c12dc';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.jainuniversity.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.jainuniversity.ac.in/admission', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'jain-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.jainuniversity.ac.in/', campus_website), updated_at = NOW() WHERE id = 'cdb58585-8964-437a-ac11-333f9095f63e';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://vignan.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.vignan.ac.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'vignan-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://vignan.ac.in/', campus_website), updated_at = NOW() WHERE id = 'fd1d822f-671c-42d9-8bdb-d5e38c1f4984';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.gla.ac.in', official_website),
    updated_at = NOW()
WHERE slug = 'gla-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://www.gla.ac.in', campus_website), updated_at = NOW() WHERE id = 'cb1d0e55-4d52-4f8e-a95d-1e010c5143ea';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://amity.edu', official_website),
    updated_at = NOW()
WHERE slug = 'amity-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://amity.edu', campus_website), updated_at = NOW() WHERE id = '0d71ea76-3650-4d93-a77f-88e5faf8f8f1';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.amrita.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.amrita.edu/admissions/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'amrita-vishwa-vidyapeetham' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.amrita.edu/', campus_website), updated_at = NOW() WHERE id = '6fd01ea2-14cc-41d7-8c10-a94807550f1c';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.kuk.ac.in', official_website),
    updated_at = NOW()
WHERE slug = 'kurukshetra-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://www.kuk.ac.in', campus_website), updated_at = NOW() WHERE id = '5d035506-ff90-47c0-b5e1-c80c3f178807';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.andhrauniversity.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://audoa.andhrauniversity.edu.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'andhra-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.andhrauniversity.edu.in/', campus_website), updated_at = NOW() WHERE id = '7f5fd513-96c0-4a34-baea-573948e1ee78';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.sharda.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.sharda.ac.in/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'sharda-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.sharda.ac.in/', campus_website), updated_at = NOW() WHERE id = '15a1b1dc-4623-4f7b-a9c4-b372497491f7';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.vgu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://vgu.ac.in/admission', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'vivekananda-global-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.vgu.ac.in/', campus_website), updated_at = NOW() WHERE id = 'a8e52fda-dd0d-42a1-8153-4a4c8729dbf1';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://paruluniversity.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.paruluniversity.ac.in/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'parul-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://paruluniversity.ac.in/', campus_website), updated_at = NOW() WHERE id = 'f9c4cae4-f03e-42d2-8b49-8b4e4081e015';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nmims.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nmims.edu/admission', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'nmims-deemed-to-be-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.nmims.edu/', campus_website), updated_at = NOW() WHERE id = 'a43ce1c1-07c6-48ac-9fe4-9e7e2a0894ec';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.galgotiasuniversity.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.galgotiasuniversity.edu.in/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'galgotiya-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.galgotiasuniversity.edu.in/', campus_website), updated_at = NOW() WHERE id = '022a1ab4-2826-4816-9b66-4680447d1bf7';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.upes.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.upes.ac.in/apply', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'university-of-petroleum-and-energy-studies' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.upes.ac.in/', campus_website), updated_at = NOW() WHERE id = 'f8946380-78e3-4e17-9345-635c0f76e250';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://christuniversity.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://christuniversity.in/admission-home', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'christt' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://christuniversity.in/', campus_website), updated_at = NOW() WHERE id = 'bacfdf6a-2ecf-4c2d-b585-1616765b934a';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.alliance.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://alliance.edu.in/admissions/', admission_portal_url),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Private', ownership_type),
    updated_at = NOW()
WHERE slug = 'alliance-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.alliance.edu.in/', campus_website), updated_at = NOW() WHERE id = 'd4c8564d-4fcc-4d3b-8fd5-c246f4f3b338';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.manipal.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://apply.manipal.edu/login', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'manipal-academy-of-higher-education-1' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.manipal.edu/', campus_website), updated_at = NOW() WHERE id = 'cb61d869-1b15-4128-84fc-63820face688';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.jmi.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.jmi.ac.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'jamia-millia-islamia-1' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.jmi.ac.in/', campus_website), updated_at = NOW() WHERE id = '5f3376a9-c92c-4e4d-9128-6390321b95ac';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.bhu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.bhu.ac.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'banaras-hindu-university-1' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.bhu.ac.in/', campus_website), updated_at = NOW() WHERE id = 'f17cdd1a-ce24-43b7-9f8f-4275846074cf';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.amu.ac.in', official_website),
    updated_at = NOW()
WHERE slug = 'aligarh-muslim-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://www.amu.ac.in', campus_website), updated_at = NOW() WHERE id = 'f56ffaff-7150-4d64-aa20-b4dd62374cc0';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.saveetha.com/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.saveetha.com/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'saveetha-institute-of-medical-and-technical-sciences' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.saveetha.com/', campus_website), updated_at = NOW() WHERE id = '2129c3b7-86b9-426a-846a-8558bbff4c1c';
UPDATE campuses SET campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 372, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://vit.ac.in/', campus_website), updated_at = NOW() WHERE id = 'a358378a-4f1e-4b09-aadf-6b1d783f1a9c';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nusrlranchi.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nusrlranchi.ac.in/ug_admission/', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2010),
    updated_at = NOW()
WHERE slug = 'national-university-of-study-and-research-in-law' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, pincode)
SELECT 'f4a72ad5-e663-485d-a2ec-c923c41bdf31', 1, o.id, o.name, 'national-university-of-study-and-research-in-law-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Nagri, Bukru, Kanke Pithoria Road, Kanke', 'Ranchi', 'Jharkhand', 'registrar@nusrlranchi.ac.in', 'https://nusrlranchi.ac.in/', '834006' FROM organisations o
WHERE o.slug = 'national-university-of-study-and-research-in-law' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'f4a72ad5-e663-485d-a2ec-c923c41bdf31' OR c.slug = 'national-university-of-study-and-research-in-law-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nluassam.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nluassam.ac.in/admission_notice_2026.php', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2009),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) K. V. S. Sarma', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'national-law-university-and-judicial-academy-assam' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT 'c2c5fa36-5f21-441f-a49e-6c2d073840cd', 1, o.id, o.name, 'national-law-university-and-judicial-academy-assam-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Hajo Road, Amingaon', 'Guwahati', 'Assam', 'https://nluassam.ac.in/', '+91-361-2738891', '781031' FROM organisations o
WHERE o.slug = 'national-law-university-and-judicial-academy-assam' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'c2c5fa36-5f21-441f-a49e-6c2d073840cd' OR c.slug = 'national-law-university-and-judicial-academy-assam-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://dsnlu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://dsnlu.ac.in/', admission_portal_url),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. D. Surya Prakasa Rao', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'damodaram-sanjivayya-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'dcbe71fe-9232-4d99-a524-3c083d097513', 1, o.id, o.name, 'damodaram-sanjivayya-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Nyayaprastha, Sabbavaram', 'Visakhapatnam', 'Andhra Pradesh', 'dsnluvsp@gmail.com', 'https://dsnlu.ac.in/', '+91-8924-248216', '531035' FROM organisations o
WHERE o.slug = 'damodaram-sanjivayya-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'dcbe71fe-9232-4d99-a524-3c083d097513' OR c.slug = 'damodaram-sanjivayya-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://tnnlu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.tnnlu.ac.in/TNNLU-AVS-2026-27', admission_portal_url),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) V.S. Elizabeth', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'tamil-nadu-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_website, campus_contact_numbers, full_address)
SELECT '7ac1e7ce-eab3-48c3-abe6-b90bff785188', 1, o.id, o.name, 'tamil-nadu-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Tiruchirappalli', 'Tamil Nadu', 'https://tnnlu.ac.in/', '+91-9150020867, +91-9150020868', 'Navalur Kuttapattu,Srirangam Taluk,Tiruchirapalli' FROM organisations o
WHERE o.slug = 'tamil-nadu-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '7ac1e7ce-eab3-48c3-abe6-b90bff785188' OR c.slug = 'tamil-nadu-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://mnlumumbai.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://mnlumumbai.edu.in/admission.php', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2014),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Dilip Ukey', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'maharashtra-national-law-university-mumbai' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '6f87c2c4-66e1-4c0c-a3ba-b53971fff930', 1, o.id, o.name, 'maharashtra-national-law-university-mumbai-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'CETTM MTNL Building, Technology Street, Hiranandani Gardens, Powai', 'Mumbai', 'Maharashtra', 'nlumumbai@mnlumumbai.edu.in', 'https://mnlumumbai.edu.in/', '+91-22-25703188, +91-22-25703289', '400076', 35 FROM organisations o
WHERE o.slug = 'maharashtra-national-law-university-mumbai' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6f87c2c4-66e1-4c0c-a3ba-b53971fff930' OR c.slug = 'maharashtra-national-law-university-mumbai-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nlunagpur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.nlunagpur.ac.in/admi_undergraduate_course.php', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2014),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Jyoti Bhakare', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'maharashtra-national-law-university-nagpur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '498c29a2-7799-4619-a8f0-6621afeea965', 1, o.id, o.name, 'maharashtra-national-law-university-nagpur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Near Village Waranga, Dongargaon (Butibori)', 'Nagpur', 'Maharashtra', 'https://www.nlunagpur.ac.in/', '+91-712-2812605, +91-9112032233', '441108' FROM organisations o
WHERE o.slug = 'maharashtra-national-law-university-nagpur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '498c29a2-7799-4619-a8f0-6621afeea965' OR c.slug = 'maharashtra-national-law-university-nagpur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.mnlua.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'maharashtra-national-law-university-chhatrapati-sambhajinagar' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT 'bd52eab6-c1e0-488e-a551-7c771f05a0a1', 1, o.id, o.name, 'maharashtra-national-law-university-chhatrapati-sambhajinagar-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'https://www.mnlua.ac.in/', 'Paithan Road, Kanchanwadi, Aurangabad', '431005', 'Maharashtra' FROM organisations o
WHERE o.slug = 'maharashtra-national-law-university-chhatrapati-sambhajinagar' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'bd52eab6-c1e0-488e-a551-7c771f05a0a1' OR c.slug = 'maharashtra-national-law-university-chhatrapati-sambhajinagar-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.hpnlu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.hpnlu.ac.in/page.aspx?page=87', admission_portal_url),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Priti Saxena', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'himachal-pradesh-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_website, campus_contact_numbers, full_address, pincode)
SELECT '865bcf74-ced9-45cd-ac76-ba24d37bbcb1', 1, o.id, o.name, 'himachal-pradesh-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Shimla', 'Himachal Pradesh', 'https://www.hpnlu.ac.in/', '+91-7018321505, +91-8219512604', 'Himachal Pradesh National Law University, Ghandal. Sub Tehsil Dhami, Shimla, Himachal Pradesh-171014Sub-Tehsil Dhami,Shimla', '171014' FROM organisations o
WHERE o.slug = 'himachal-pradesh-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '865bcf74-ced9-45cd-ac76-ba24d37bbcb1' OR c.slug = 'himachal-pradesh-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.mpdnlu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.mpdnlu.ac.in/clat-Admissions-2024.php', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2018),
    updated_at = NOW()
WHERE slug = 'dharmashastra-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '11ba1687-86e1-4eaa-af10-f2f4ac3cd038', 1, o.id, o.name, 'dharmashastra-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'BRBRAITT Campus, South Civil Lines, Ridge Road', 'Jabalpur', 'Madhya Pradesh', 'info@mpdnlu.ac.in', 'https://www.mpdnlu.ac.in/', '+91-761-2600070, +91-761-2990209', '482001' FROM organisations o
WHERE o.slug = 'dharmashastra-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '11ba1687-86e1-4eaa-af10-f2f4ac3cd038' OR c.slug = 'dharmashastra-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://dbranlu.ac.in', official_website),
    established_year = COALESCE(NULLIF(established_year, 0), 2012),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Devinder Singh', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'dr-br-ambedkar-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, pincode)
SELECT 'affa6124-8b51-4971-ade0-bba864b10dec', 1, o.id, o.name, 'dr-br-ambedkar-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Plot No. 5, Rajiv Gandhi Education City, Rai', 'Sonipat', 'Haryana', 'http://dbranlu.ac.in', '131021' FROM organisations o
WHERE o.slug = 'dr-br-ambedkar-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'affa6124-8b51-4971-ade0-bba864b10dec' OR c.slug = 'dr-br-ambedkar-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nlutripura.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nlutripura.ac.in/ug-pg-admission-for-ay-2026-27/', admission_portal_url),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Yogesh Pratap Singh', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'national-law-university-tripura' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'bb589625-1e66-45f8-a52f-f939b57d5ece', 1, o.id, o.name, 'national-law-university-tripura-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Narayanpur Bazar, West Tripura', 'Tripura', 'contact@nlutripura.ac.in', 'https://www.nlutripura.ac.in/', '+91-381-2915078', '799015' FROM organisations o
WHERE o.slug = 'national-law-university-tripura' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'bb589625-1e66-45f8-a52f-f939b57d5ece' OR c.slug = 'national-law-university-tripura-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.rpnlup.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.rpnlup.ac.in/admission_process.php', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2020),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Senior Prof. Usha Tandon', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'dr-rajendra-prasad-national-law-university-prayagraj' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '91c227aa-85aa-4157-a738-500c68a3db2a', 1, o.id, o.name, 'dr-rajendra-prasad-national-law-university-prayagraj-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Gaddopur, Phaphamau', 'Prayagraj', 'Uttar Pradesh', 'https://www.rpnlup.ac.in/', '+91-532-2990413, +91-532-2990414, +91-532-2990415', '211013' FROM organisations o
WHERE o.slug = 'dr-rajendra-prasad-national-law-university-prayagraj' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '91c227aa-85aa-4157-a738-500c68a3db2a' OR c.slug = 'dr-rajendra-prasad-national-law-university-prayagraj-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiuler.com/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Private', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Private', ownership_type),
    updated_at = NOW()
WHERE slug = 'india-international-university-of-legal-education-and-research' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT 'cc1f4638-faae-4a72-a5a1-6100d6e2d5d9', 1, o.id, o.name, 'india-international-university-of-legal-education-and-research-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'https://www.iiuler.com/', 'Upasnagar, sancoale, Airport Road, South Goa', '403710', 'Goa' FROM organisations o
WHERE o.slug = 'india-international-university-of-legal-education-and-research' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'cc1f4638-faae-4a72-a5a1-6100d6e2d5d9' OR c.slug = 'india-international-university-of-legal-education-and-research-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nlumeg.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.nlumeg.ac.in', admission_portal_url),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Indrajit Dube', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'national-law-university-meghalaya' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '6284ee98-a7f0-4a30-a64f-556c585233c1', 1, o.id, o.name, 'national-law-university-meghalaya-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Mayurbhanj Complex, Nongthymmai', 'Shillong', 'Meghalaya', 'reg@nlumeg.ac.in', 'https://www.nlumeg.ac.in/', '+91-364-3507700, +91-364-2914005, +91-6909372781', '793014' FROM organisations o
WHERE o.slug = 'national-law-university-meghalaya' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6284ee98-a7f0-4a30-a64f-556c585233c1' OR c.slug = 'national-law-university-meghalaya-main-campus');
UPDATE organisations SET director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Ms. Tanu Kashyap', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-fashion-technology' AND organisation_type_id IN (1, 2);
UPDATE organisations SET director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Ramneek Kaur Majithia', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-design-haryana' AND organisation_type_id IN (1, 2);
UPDATE organisations SET director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. Vidya Rakesh', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-design-madhya-pradesh' AND organisation_type_id IN (1, 2);
UPDATE campuses SET full_address = IF(TRIM(COALESCE(full_address, '')) = '', 'Acharpura', full_address), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 29, campus_area_acres), updated_at = NOW() WHERE id = '56d862ba-cfb8-465e-86b2-93e32a7934e1';
UPDATE organisations SET vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. P. Arulmozhivarman', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'vit-ap-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://vitap.ac.in/', campus_website), updated_at = NOW() WHERE id = 'f4636b14-5987-41eb-8252-b25991d7b78c';
UPDATE organisations SET vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Satish Kumar Modh', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'vit-bhopal-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://vitbhopal.ac.in/', campus_website), updated_at = NOW() WHERE id = 'e4c5bac0-f45a-4e1d-be95-e4d26d0b71cf';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.soa.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.admission.soa.ac.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'siksha-o-anusandhan' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@soa.ac.in', campus_email), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.soa.ac.in/', campus_website), updated_at = NOW() WHERE id = '9423b154-5c92-48f0-8154-e5ea59296a75';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://kiit.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'kiit-kalinga-institute-of-industrial-technology' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://kiit.ac.in/', campus_website), updated_at = NOW() WHERE id = '85186ccc-6c2e-48c5-9653-2373fafd0faf';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.annauniv.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://cfa.annauniv.edu/cfa/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'anna-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.annauniv.edu/', campus_website), updated_at = NOW() WHERE id = '734e7478-ff38-4a6b-a3fa-ffe21946a51e';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.siu.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.siu.edu.in/admissions/overview', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'symbiosis-international' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.siu.edu.in/', campus_website), updated_at = NOW() WHERE id = '5c71c348-45af-4ff2-8109-8540c150cee9';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.thapar.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.thapar.edu/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'thapar-institute-of-engineering-technology' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admissions@thapar.edu', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '1800-202-4100', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.thapar.edu/', campus_website), updated_at = NOW() WHERE id = '1e5b5d30-db06-4e69-a2ff-0a43f01fbb0d';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.kluniversity.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.kluniversity.in/admissions/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Private', ownership_type),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'KL Deemed to be University, run by the Koneru Lakshmaiah Education Foundation, is located at Vaddeswaram in Guntur district, Andhra Pradesh. It began in 1980-81 as KL College of Engineering and was recognised as a deemed university in 2009. It offers programmes in engineering, science, arts, commerce, pharmacy, law, architecture and agriculture.', about_university),
    updated_at = NOW()
WHERE slug = 'kl-deemed-to-be-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.kluniversity.in/', campus_website), updated_at = NOW() WHERE id = '3d8632e0-1095-4035-88b6-1d3d11cee8ae';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.cusat.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.cusat.ac.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'cochin-university-of-science-and-technology' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.cusat.ac.in/', campus_website), updated_at = NOW() WHERE id = '0064ed1e-6098-47a2-9b08-0768d358f7a7';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://puchd.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.puchd.ac.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'panjab-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-172-2534818, +91-172-2534866, 1800-180-2065', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://puchd.ac.in/', campus_website), updated_at = NOW() WHERE id = '8d22b9e3-8506-4a6b-bb24-90214b858d13';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.bdu.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'bharathidasan-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.bdu.ac.in/', campus_website), updated_at = NOW() WHERE id = '0271c2a5-af70-416e-ae54-994155b767d1';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.bbau.ac.in', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.bbau.ac.in/admissionsug2026.aspx', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'babasaheb-bhimrao-ambedkar-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admission@bbau.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '1800-180-5789, +91-522-2440821', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://www.bbau.ac.in', campus_website), updated_at = NOW() WHERE id = 'def3b437-81d0-44bb-82b3-add9b3ac588d';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.jamiahamdard.edu', official_website),
    updated_at = NOW()
WHERE slug = 'jamia-hamdard' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://www.jamiahamdard.edu', campus_website), updated_at = NOW() WHERE id = '593cfd69-97a3-4400-97d8-1e8f5af704d8';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.mmmut.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.mmmut.ac.in/ug_admission.aspx', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'madan-mohan-malaviya-university-of-technology' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.mmmut.ac.in/', campus_website), updated_at = NOW() WHERE id = '0f302e9f-1df0-4b01-b632-94e638119bf9';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.chitkara.edu.in', official_website),
    updated_at = NOW()
WHERE slug = 'chitkara-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://www.chitkara.edu.in', campus_website), updated_at = NOW() WHERE id = '0618e435-17ea-4525-9187-3a3914219333';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.bitmesra.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://bitmesra.ac.in/admission/1/department/11', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'birla-institute-of-technology-mesra' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'registrar@bitmesra.ac.in', campus_email), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.bitmesra.ac.in/', campus_website), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '1800-345-7057, 1800-345-7058', campus_contact_numbers), updated_at = NOW() WHERE id = '50e85c7b-d0e3-4a91-baa6-0a7ab0b03499';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.ipu.ac.in', official_website),
    updated_at = NOW()
WHERE slug = 'guru-gobind-singh-indraprastha-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'http://www.ipu.ac.in', campus_website), updated_at = NOW() WHERE id = 'b73dd6b5-475b-407c-b586-da5f3263bd3a';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.lkouniv.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.lkouniv.ac.in/en/page/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'university-of-lucknow' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.lkouniv.ac.in/', campus_website), updated_at = NOW() WHERE id = '998f6f94-cb27-4048-8210-3abae1ab3a0b';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.jagannathuniversity.org/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://jagannathuniversity.org/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'jagannath-university-1' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.jagannathuniversity.org/', campus_website), updated_at = NOW() WHERE id = 'f6072e60-5c2f-4b0e-bda8-89a4110bbb52';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://adypu.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.adypu.edu.in/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'ajeenkya-dy-patil-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://adypu.edu.in/', campus_website), updated_at = NOW() WHERE id = 'b9f93340-f071-4fa0-b59e-60f42d4301da';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.bmu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.bmu.ac.in/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'baba-mastnath-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 250, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.bmu.ac.in/', campus_website), updated_at = NOW() WHERE id = 'c4fd23a2-5aa2-47f4-b97d-7f7df92748f8';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iima.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iima.ac.in/academics/mba/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-ahmedabad' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 107, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iima.ac.in/', campus_website), updated_at = NOW() WHERE id = '7fdf7134-5302-492b-b55b-007def466a7e';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimb.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iimb.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-bangalore' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@iimb.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-80-26993000, +91-80-26582450', campus_contact_numbers), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '560076', pincode), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimb.ac.in/', campus_website), updated_at = NOW() WHERE id = '31775b84-85d0-40c1-9edc-c950746e2e23';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitm.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iiitm.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'atal-bihari-vajpayee-indian-institute-of-information-technology-and-management-gwalior' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'registrar@iiitm.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '0751-2449801, 0751-2449816, 0751-2449704', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iiitm.ac.in/', campus_website), updated_at = NOW() WHERE id = '9168182a-5f99-4292-9614-af847120a09b';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.bimtech.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.bimtech.ac.in/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'birla-institute-of-management-technology' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admission@bimtech.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-120-6843000, 1800-5723-999', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.bimtech.ac.in/', campus_website), updated_at = NOW() WHERE id = 'd92ecfaf-46b8-4dcb-bbbe-f37d7194b7eb';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.bmu.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.bmu.edu.in/admission/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'bml-munjal-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@bmu.edu.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '1800-103-6888', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.bmu.edu.in/', campus_website), updated_at = NOW() WHERE id = '6731443f-87a4-4b44-9156-26cf6229eafe';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.fsm.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.fsm.ac.in/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'fore-school-of-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-11-41242424, +91-11-46485500', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.fsm.ac.in/', campus_website), updated_at = NOW() WHERE id = '6e3e9cd1-02bb-4cf7-9d7d-9308c7680ec0';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.gim.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://gim.ac.in/admission/overview', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'goa-institute-of-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admin@gim.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '0832-6916015', campus_contact_numbers), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 50, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.gim.ac.in/', campus_website), updated_at = NOW() WHERE id = 'b3a57e96-c84d-4d2a-9873-d09f8ba0b9f0';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.greatlakes.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.greatlakes.edu.in/gurgaon/pgpm/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'great-lakes-institute-of-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 7, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.greatlakes.edu.in/', campus_website), updated_at = NOW() WHERE id = 'e9a6d2a0-0234-4565-a61d-0ab947e9b1f9';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.ifheindia.org/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.ifheindia.org/home/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'icfai-foundation-for-higher-education' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-8417-226663, +91-8417-226662, 1800-599-0767', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.ifheindia.org/', campus_website), updated_at = NOW() WHERE id = 'cc702ed0-cc50-4a29-adb1-5a05d24779e4';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iift.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iift.ac.in/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-foreign-trade' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-11-3914-7200, +91-11-2685-3956', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iift.ac.in/', campus_website), updated_at = NOW() WHERE id = '5605318e-ecfb-4b57-b3eb-cf8cf8c5c2a3';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimamritsar.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iimamritsar.ac.in/academics/mba/admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-amritsar' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admissions@iimamritsar.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '0183-282040', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimamritsar.ac.in/', campus_website), updated_at = NOW() WHERE id = 'deba70e1-b72f-4d88-9411-af1aa1fe32db';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimbg.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iimbg.ac.in/admissions/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2015),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-bodh-gaya' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'director_office@iimbg.ac.in', campus_email), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimbg.ac.in/', campus_website), updated_at = NOW() WHERE id = '0a5bcf28-bbba-4f29-9c81-38b6ad22c953';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimcal.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-calcutta' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-33-2467-8310, +91-33-2467-9178, +91-33-2453-5037', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimcal.ac.in/', campus_website), updated_at = NOW() WHERE id = '2c425112-ea59-4923-afe0-1624b2c789c4';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimidr.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-indore' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-731-2439666, +91-731-2439800', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimidr.ac.in/', campus_website), updated_at = NOW() WHERE id = '4182b607-7bf2-44f3-90de-ad84ef780cb2';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimj.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iimj.ac.in/programs/admission_policy.php', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-jammu' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimj.ac.in/', campus_website), updated_at = NOW() WHERE id = '1e4d50dd-2c69-4bd7-8c8a-0d18d4aad877';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimkashipur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iimkashipur.ac.in/academics/mba/mba-admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-kashipur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@iimkashipur.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-7088270882, 7900444090', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimkashipur.ac.in/', campus_website), updated_at = NOW() WHERE id = '1bb21a3c-19b6-47e7-88ea-5aef0e5685dd';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimk.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iimk.ac.in/international-admission-programmes', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-kozhikode' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-495-2809100', campus_contact_numbers), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 112.5, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimk.ac.in/', campus_website), updated_at = NOW() WHERE id = '7239a3d9-22aa-44cc-a7cf-9e3f0803cf83';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiml.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iiml.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-lucknow' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admission@iiml.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-522-2734101, +91-522-2734111, +91-522-6696001', campus_contact_numbers), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 200, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iiml.ac.in/', campus_website), updated_at = NOW() WHERE id = '0a372c7d-dd9b-4457-9d4f-c6b3b1e9c3d2';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimmumbai.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iimmumbai.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-mumbai' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimmumbai.ac.in/', campus_website), updated_at = NOW() WHERE id = '2bdc6fef-7aff-4211-9e52-4fb7d5ef0a57';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimnagpur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iimnagpur.ac.in/admissions/mba/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-nagpur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@iimnagpur.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '0712-287-0315', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimnagpur.ac.in/', campus_website), updated_at = NOW() WHERE id = 'd7244a84-ff8f-41d8-81de-b42513b98020';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimraipur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iimraipur.ac.in/admission/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-raipur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'directoroffice@iimraipur.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-771-2474600', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimraipur.ac.in/', campus_website), updated_at = NOW() WHERE id = '19b68944-d97e-4f93-a1e6-8f31f26388d2';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimranchi.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iimranchi.ac.in/admissions/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-ranchi' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimranchi.ac.in/', campus_website), updated_at = NOW() WHERE id = 'e754fb2b-516b-45e1-bc0d-6206801f28b7';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimrohtak.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.iimrohtak.ac.in/SignUp/pgp-2026-28', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-rohtak' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admin@iimrohtak.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-1262-228500', campus_contact_numbers), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '124010', pincode), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 200, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimrohtak.ac.in/', campus_website), updated_at = NOW() WHERE id = '4ab85cc3-4ec1-4fe3-8503-9dbf09d33cd9';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iimsambalpur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iimsambalpur.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-sambalpur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@iimsambalpur.ac.in', campus_email), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '110070', pincode), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iimsambalpur.ac.in/', campus_website), updated_at = NOW() WHERE id = '9196995b-a650-4c29-947a-91cf0023ee69';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimshillong.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iimshillong.ac.in/admission-process/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-shillong' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-364-230-8000', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimshillong.ac.in/', campus_website), updated_at = NOW() WHERE id = 'b4239a99-8d4d-4eeb-8a11-56134335d277';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimsirmaur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.iimsirmaur.ac.in/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-sirmaur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimsirmaur.ac.in/', campus_website), updated_at = NOW() WHERE id = 'b9065440-1362-4f23-85a5-c6f74d131d88';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimtrichy.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iimtrichy.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-tiruchirappalli' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'pgpbmoffice@iimtrichy.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-44-2225-5565, +91-44-2225-5566', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimtrichy.ac.in/', campus_website), updated_at = NOW() WHERE id = 'b1bf0b99-f5c4-478d-82b6-6d307edc46ed';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.iimu.ac.in/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-udaipur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-294-2477100', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimu.ac.in/', campus_website), updated_at = NOW() WHERE id = 'f7e8c7cb-a288-41c6-ac37-1935a2dde7bd';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iimv.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.iimv.ac.in/welcome', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-management-visakhapatnam' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@iimv.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-891-2824400', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iimv.ac.in/', campus_website), updated_at = NOW() WHERE id = 'fb335942-8052-4a08-a136-6430d9ae14e7';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iitb.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitb.ac.in/admissions/why-iitb', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-bombay' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-22-2572-2545', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iitb.ac.in/', campus_website), updated_at = NOW() WHERE id = 'b53f71ab-ed61-41e7-b338-c2a0b46867fc';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://home.iitd.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://academics.iitd.ac.in/ug-admissions/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Rangan Banerjee', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-delhi' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@iitd.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-11-2659-7135', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://home.iitd.ac.in/', campus_website), updated_at = NOW() WHERE id = '573df103-b056-4a6e-8761-5a803eed19a9';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iitism.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitism.ac.in/jeea', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Sukumar Mishra', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-indian-school-of-mines-dhanbad' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iitism.ac.in/', campus_website), updated_at = NOW() WHERE id = 'c86bb16c-98b7-4961-a920-387c969ef1d9';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iitj.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-jodhpur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iitj.ac.in/', campus_website), updated_at = NOW() WHERE id = 'dad325fd-9363-494e-a6ac-3cd034a23357';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iitk.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitk.ac.in/doaa/pgadmission/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-kanpur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-512-259-4999, +91-512-259-0151', campus_contact_numbers), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 1055, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iitk.ac.in/', campus_website), updated_at = NOW() WHERE id = '8b3054fe-2649-458a-9ad3-33458f0ec25d';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iitkgp.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitkgp.ac.in/navpage/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-kharagpur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-3222-255221', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iitkgp.ac.in/', campus_website), updated_at = NOW() WHERE id = '2ea3f71e-0f87-487d-92b2-5e96d18773c0';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iitm.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitm.ac.in/', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. V. Kamakoti', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-madras' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 618, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iitm.ac.in/', campus_website), updated_at = NOW() WHERE id = '3e40b024-6619-4cc3-9333-7ff8959def1f';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iitr.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iitr.ac.in/Academics/Admission.html', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Kamal Kishore Pant', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-roorkee' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'registrar@iitr.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-1332-285311', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://iitr.ac.in/', campus_website), updated_at = NOW() WHERE id = '924aa5a3-2ca9-430f-95ed-6c8b73166b3d';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://imibh.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.imi.edu/bhubaneswar/', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. Amit Sareen', director_name),
    updated_at = NOW()
WHERE slug = 'international-management-institute-bhubaneswar' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'imibhinfo@imibh.edu.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91 6370954600', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://imibh.edu.in/', campus_website), updated_at = NOW() WHERE id = '128bdbca-53bc-4ec8-b861-ec541d5282ac';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://imik.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.imi.edu/kolkata', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. Mohua Banerjee', director_name),
    updated_at = NOW()
WHERE slug = 'international-management-institute-kolkata' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admission.imik@imi-k.edu.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91 8697147008', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://imik.edu.in/', campus_website), updated_at = NOW() WHERE id = 'b6e8ccf4-77f1-4a77-b56f-56032c5866cd';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.imi.edu/delhi/', official_website),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. Jones Mathew', director_name),
    updated_at = NOW()
WHERE slug = 'international-management-institute-new-delhi' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'imiinfo@imi.edu', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-11-47194100', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.imi.edu/delhi/', campus_website), updated_at = NOW() WHERE id = '7d7ee5fe-4cdd-4b58-a8df-65b716831d8b';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.imt.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'http://imt.edu/admissions/pgdm/', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Atish Chattopadhyay', director_name),
    updated_at = NOW()
WHERE slug = 'institute-of-management-technology-ghaziabad' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admissions@imt.edu', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91 120 4083200, +91 120 2827895', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.imt.edu/', campus_website), updated_at = NOW() WHERE id = '2b94411f-40a6-4f9a-8fe8-34881a7146a3';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.imthyderabad.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://imthyderabad.edu.in/admissions/pgdm', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'institute-of-management-technology-hyderabad' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.imthyderabad.edu.in/', campus_website), updated_at = NOW() WHERE id = 'fa8a4bcf-942a-4af9-8b7c-2714b6a17344';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.imtnagpur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.imtnagpur.ac.in/admissions/', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. Rajneesh Chauhan', director_name),
    updated_at = NOW()
WHERE slug = 'institute-of-management-technology-nagpur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'contact@imtnag.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-712-2805000, +91 7722001204', campus_contact_numbers), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 27, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.imtnagpur.ac.in/', campus_website), updated_at = NOW() WHERE id = '770383c3-944e-4ec5-b34d-21655c8f0ad1';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.jimsrohini.org/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.jimsrohini.org/admissionprocedure.aspx', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'jagan-institute-of-management-studies' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91 11 45184000, +91 98710 97501', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.jimsrohini.org/', campus_website), updated_at = NOW() WHERE id = '107d227b-d3d2-456d-b0a8-9ab2e1dc5f73';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.jaipuria.ac.in/lucknow/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.jaipuria.ac.in/lucknow/admissions/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'jaipuria-institute-of-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'lucknow@jaipuria.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '0522 2394296, 0522 2394297', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.jaipuria.ac.in/lucknow/', campus_website), updated_at = NOW() WHERE id = '38bc7013-1546-4407-9aa7-cdc60aada4b7';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.liba.edu/', official_website),
    updated_at = NOW()
WHERE slug = 'loyola-institute-of-business-administration' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.liba.edu/', campus_website), updated_at = NOW() WHERE id = 'efcc6b9b-253d-44a5-96e8-d6256f030ba2';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.manage.gov.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.manage.gov.in/pgdmABM/pgdmABM.asp', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'national-institute-of-agricultural-extension-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'helpline@manage.gov.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '040-24594509', campus_contact_numbers), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 42, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.manage.gov.in/', campus_website), updated_at = NOW() WHERE id = '73fd37c3-b8cf-4b2f-b75d-18f7022f1d8e';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://jaipur.manipal.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.jaipur.manipal.edu/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'manipal-university-jaipur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'admissions@jaipur.manipal.edu', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '18001020128', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://jaipur.manipal.edu/', campus_website), updated_at = NOW() WHERE id = '388ed2d0-8153-4828-b095-8134e1cbbeb3';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.mdi.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://mdi.ac.in/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'management-development-institute-gurgaon' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'mdiwebsite@mdi.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-124-4560000', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.mdi.ac.in/', campus_website), updated_at = NOW() WHERE id = '16bf58ab-b52c-4bf5-9e7d-804c9c2634c2';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.mica.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.mica.ac.in/admissions/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'mica' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-271-768-8250', campus_contact_numbers), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '380058', pincode), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 19, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.mica.ac.in/', campus_website), updated_at = NOW() WHERE id = '93fc6693-92fc-4895-b913-898222d6f7c6';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.mnit.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://mnit.ac.in/students/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. N. P. Padhy', director_name),
    updated_at = NOW()
WHERE slug = 'malaviya-national-institute-of-technology-jaipur' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.mnit.ac.in/', campus_website), updated_at = NOW() WHERE id = 'd341891a-a131-47d5-9e6f-005112c282e3';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.ndimdelhi.org/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.ndimdelhi.org/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'new-delhi-institute-of-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@ndimdelhi.org', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '011-40111000, +91-11-29965136', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.ndimdelhi.org/', campus_website), updated_at = NOW() WHERE id = '5f65b13c-de8a-4946-b198-9ce63ae8bde4';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nirmauni.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admissions.nirmauni.ac.in/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'nirma-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'exe_registrar@nirmauni.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-79-71652000, +91-2717-241900', campus_contact_numbers), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '382481', pincode), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://nirmauni.ac.in/', campus_website), updated_at = NOW() WHERE id = '6d0716b7-9b56-4f7b-8c5c-4e86987da784';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitc.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nitc.ac.in/admissions-ug', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Prasad Krishna', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-calicut' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 285, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://nitc.ac.in/', campus_website), updated_at = NOW() WHERE id = '2f4bc2d5-8745-4aa0-b832-8d9a04661ec0';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitt.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.nitt.edu/home/admissions/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. G. Aghila', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-tiruchirappalli' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-431-2503000, +91-431-2504000', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.nitt.edu/', campus_website), updated_at = NOW() WHERE id = '3d8c31c8-5cf4-4fc0-98bf-9f1332a32be0';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://pdeu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.pdeu.ac.in/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'pandit-deendayal-energy-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://pdeu.ac.in/', campus_website), updated_at = NOW() WHERE id = '4173d1e5-fa7c-4067-b47a-a7ebac896ab7';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.rajagiribusinessschool.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.rajagiribusinessschool.edu.in/admissions/admission-process', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Kishore Gopalakrishna Pillai', director_name),
    updated_at = NOW()
WHERE slug = 'rajagiri-business-school' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '91-484-2426554', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.rajagiribusinessschool.edu.in/', campus_website), updated_at = NOW() WHERE id = 'dd5e318d-64a5-4167-9ed7-2a72a17cec5e';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.somaiya.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://apply.somaiya.edu/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'somaiya-vidyavihar-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.somaiya.edu/', campus_website), updated_at = NOW() WHERE id = 'f4e1a884-4a0a-4d21-a8d4-cf14d31b3c13';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.spjimr.org/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.spjimr.org/admissions/', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Varun Nagaraj', director_name),
    updated_at = NOW()
WHERE slug = 's-p-jain-institute-of-management-and-research' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@spjimr.org', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '022 61454200, 022 61460200', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.spjimr.org/', campus_website), updated_at = NOW() WHERE id = 'df723f5e-5f1d-4823-9350-b3f7a40cc53f';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.srmist.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.srmist.edu.in/admissions/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'srm-institute-of-science-and-technology' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-44-27417000, +91-44-27417777', campus_contact_numbers), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '603203', pincode), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.srmist.edu.in/', campus_website), updated_at = NOW() WHERE id = 'f1bbfeac-fd66-4610-90e9-c896d19fd5fd';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.tsm.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.tsm.ac.in', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'thiagarajar-school-of-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'contact@tsm.ac.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '0452-2486900', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.tsm.ac.in/', campus_website), updated_at = NOW() WHERE id = '9c407286-edba-4436-bbca-12c00bc8fe3d';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://tsu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://tsu.ac.in/admission/mba/admissions-notice', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'tribhuvan-sahkari-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-2692-239925, +91-2692-221645', campus_contact_numbers), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '388001', pincode), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://tsu.ac.in/', campus_website), updated_at = NOW() WHERE id = '2a12ba34-27a3-454f-b886-76e3acf8ce44';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.welingkar.org/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'http://pgdm2027-29.welingkar.org/weschool/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'prin-l-n-welingkar-institute-of-management-development-and-research' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-22-2419-8300, +91-22-2419-8400', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.welingkar.org/', campus_website), updated_at = NOW() WHERE id = '501724c5-7e4a-4b89-9340-9bb21b8e8140';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://xim.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://xim.edu.in/admission/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'xim-university' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'info@xim.edu.in', campus_email), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-674-237-7700', campus_contact_numbers), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://xim.edu.in/', campus_website), updated_at = NOW() WHERE id = '25df0420-9e50-4464-ac94-67fba98329fd';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.xlri.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.xlri.ac.in/academic-programmes/admission-procedure/overview/xat', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'xlri-xavier-school-of-management' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-657-665-3333', campus_contact_numbers), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 40, campus_area_acres), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.xlri.ac.in/', campus_website), updated_at = NOW() WHERE id = '91fae91c-bb51-4f8d-98e3-fe81b82a7242';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitj.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nitj.ac.in/admissions/admissions_nitj.html', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'dr-b-r-ambedkar-national-institute-of-technology-jalandhar' AND organisation_type_id IN (1, 2);
UPDATE campuses SET campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.nitj.ac.in/', campus_website), updated_at = NOW() WHERE id = 'bfd8ea13-45b5-4a3c-aeda-557ae6844abe';
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitw.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-warangal' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.manit.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.manit.ac.in/admission-section', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'maulana-azad-national-institute-of-technology-bhopal' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.mnnit.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.mnnit.ac.in/index.php/admission', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nita.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nita.ac.in/UserPanel/DisplayPage.aspx?page=sc&ItemID=cgk', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. S. K. Patra', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-agartala' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '75b5aa7f-c47f-4d97-ae27-666e4dd6fa5a', 1, o.id, o.name, 'national-institute-of-technology-agartala-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Jirania, West Tripura', 'Tripura', 'director@nita.ac.in', 'https://www.nita.ac.in/', '+91-381-254-6630', '799046' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-agartala' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '75b5aa7f-c47f-4d97-ae27-666e4dd6fa5a' OR c.slug = 'national-institute-of-technology-agartala-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitdelhi.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nitdelhi.ac.in/academics/services/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2010),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Binod Kumar Kanaujia', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Delhi is an autonomous National Institute of Technology under the Ministry of Education, Government of India, started in 2010 and declared an Institution of National Importance. It runs from a campus on GT Karnal Road in Delhi. The institute offers undergraduate, postgraduate and doctoral programmes in engineering, science, management and humanities.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-delhi' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT 'a1eaf335-dcbd-440b-af10-0a504e0ed444', 1, o.id, o.name, 'national-institute-of-technology-delhi-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Plot No. FA7, Zone P1, GT Karnal Road', 'Delhi', 'Delhi', 'secretary@nitdelhi.ac.in', 'https://nitdelhi.ac.in/', '+91-11-3386-1005, +91-11-3386-1001', '110036', 51 FROM organisations o
WHERE o.slug = 'national-institute-of-technology-delhi' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'a1eaf335-dcbd-440b-af10-0a504e0ed444' OR c.slug = 'national-institute-of-technology-delhi-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitdgp.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nitdgp.ac.in/p/admission-2026', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1960),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Arvind Choubey', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Durgapur, formerly Regional Engineering College Durgapur, was set up in 1960 and is a fully government-funded technological institute run by an autonomous Board of Governors. It is one of the National Institutes of Technology and is now an Institution of National Importance. It awards degrees in engineering, computer applications, science and management.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-durgapur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, campus_email, campus_website, campus_contact_numbers, campus_area_acres)
SELECT 'efc25e3b-371e-4a33-afae-2b8a9b3bc7aa', 1, o.id, o.name, 'national-institute-of-technology-durgapur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Durgapur', 'registrar@nitdgp.ac.in', 'https://nitdgp.ac.in/', '+91-343-2546397, +91-343-2545290', 187 FROM organisations o
WHERE o.slug = 'national-institute-of-technology-durgapur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'efc25e3b-371e-4a33-afae-2b8a9b3bc7aa' OR c.slug = 'national-institute-of-technology-durgapur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitgoa.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.nitgoa.ac.in/admissions/josaa.html', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2010),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. O. R. Jaiswal', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Goa is an autonomous National Institute of Technology under the Ministry of Education, established in 2010 by an Act of Parliament and declared an Institution of National Importance. Its campus is at Cuncolim in South Goa. It offers B.Tech, M.Tech and Ph.D programmes in engineering and allied fields.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-goa' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, pincode)
SELECT '6d56b21f-f36f-463d-ae41-2d4aaaec0442', 1, o.id, o.name, 'national-institute-of-technology-goa-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Kottamoll Plateau, Cuncolim Municipal Area, Salcete Taluka, South Goa District', 'Cuncolim', 'Goa', 'director@nitgoa.ac.in', 'https://www.nitgoa.ac.in/', '403703' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-goa' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6d56b21f-f36f-463d-ae41-2d4aaaec0442' OR c.slug = 'national-institute-of-technology-goa-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nith.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nith.ac.in/admissions-nith', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-hamirpur' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitk.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1960),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. B Ravi', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NITK Surathkal began in 1960 as the Karnataka Regional Engineering College and became a National Institute of Technology in 2002. It is an Institution of National Importance under the NITSER Act 2007 and is located on NH 66 at Surathkal near Mangalore. It offers undergraduate, postgraduate and doctoral programmes through its engineering, science and management departments.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-karnataka-surathkal' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '08f6a7af-cf20-48f5-a438-4079e4e3b35b', 1, o.id, o.name, 'national-institute-of-technology-karnataka-surathkal-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'NH 66, Srinivasnagar, Surathkal', 'Mangalore', 'Karnataka', 'info@nitk.edu.in', 'https://www.nitk.ac.in/', '+91-824-247-4000', '575025' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '08f6a7af-cf20-48f5-a438-4079e4e3b35b' OR c.slug = 'national-institute-of-technology-karnataka-surathkal-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitm.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.nitm.ac.in/page_details.php?page=admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Pinakeswar Mahanta', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Meghalaya is one of the National Institutes of Technology set up under the NIT Act 2007 (amended 2012) as an Institution of National Importance, fully funded by the Ministry of Education. Its permanent campus is at Sohra in the East Khasi Hills of Meghalaya. It offers engineering and science programmes.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-meghalaya' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'dea56321-d3bb-442c-a2f3-54aec4a493ef', 1, o.id, o.name, 'national-institute-of-technology-meghalaya-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Saitsohpen, Sohra, East Khasi Hills District', 'Sohra', 'Meghalaya', 'registrar@nitm.ac.in', 'https://www.nitm.ac.in/', '+91-364-250-1294', '793108' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-meghalaya' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'dea56321-d3bb-442c-a2f3-54aec4a493ef' OR c.slug = 'national-institute-of-technology-meghalaya-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitnagaland.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2010),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) A. Elayaperumal', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Nagaland is an Institute of National Importance under the Ministry of Education, located at Chumukedima near Dimapur in Nagaland. It began functioning in 2010, initially mentored by NIT Silchar, and now runs from its own permanent campus. It offers engineering, science and humanities programmes at undergraduate, postgraduate and doctoral level.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-nagaland' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '766fcea8-f44c-4c99-aa45-cb9c8bd7efd7', 1, o.id, o.name, 'national-institute-of-technology-nagaland-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Chumukedima, Dimapur', 'Chumukedima', 'Nagaland', 'https://www.nitnagaland.ac.in/', '+91-3862-241801', '797103', 291 FROM organisations o
WHERE o.slug = 'national-institute-of-technology-nagaland' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '766fcea8-f44c-4c99-aa45-cb9c8bd7efd7' OR c.slug = 'national-institute-of-technology-nagaland-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitp.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Pradip K. Jain', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Patna is an Institution of National Importance under the Ministry of Education, Government of India, located on Ashok Rajpath in Patna, Bihar. It offers engineering, architecture, science and humanities programmes at undergraduate, postgraduate and doctoral level.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-patna' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, pincode)
SELECT '124d6128-406d-44c4-a588-ed2dbfd8d1e5', 1, o.id, o.name, 'national-institute-of-technology-patna-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Ashok Rajpath, Mahendru', 'Patna', 'Bihar', 'https://www.nitp.ac.in/', '800005' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-patna' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '124d6128-406d-44c4-a588-ed2dbfd8d1e5' OR c.slug = 'national-institute-of-technology-patna-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitsikkim.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nitsikkimadm.samarth.edu.in/jee/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-sikkim' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '989cd30b-67a4-45ac-ae3e-ec825e56f38c', 1, o.id, o.name, 'national-institute-of-technology-sikkim-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Barfung Block, Ravangla Sub-Division, District Namchi', 'Ravangla', 'Sikkim', 'https://nitsikkim.ac.in/', '+91-7479013180', '737139' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-sikkim' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '989cd30b-67a4-45ac-ae3e-ec825e56f38c' OR c.slug = 'national-institute-of-technology-sikkim-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitap.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2010),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Mohan V Aware', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Arunachal Pradesh is an Institute of National Importance set up by the Government of India under the NIT Act in 2010. It is located at Jote in the Papum Pare district of Arunachal Pradesh and offers technical programmes in engineering and sciences.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-arunachal-pradesh' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '2f3f5c0a-a08e-4ff2-a200-c1b4c4787302', 1, o.id, o.name, 'national-institute-of-technology-arunachal-pradesh-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Jote, District Papum Pare', 'Jote', 'Arunachal Pradesh', 'https://www.nitap.ac.in/', '+91-360-2954549', '791113' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-arunachal-pradesh' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '2f3f5c0a-a08e-4ff2-a200-c1b4c4787302' OR c.slug = 'national-institute-of-technology-arunachal-pradesh-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitjsr.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-jamshedpur' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitkkr.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Brahmjit Singh', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-kurukshetra' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'd0bb73de-1a45-4aab-a556-275f0640538d', 1, o.id, o.name, 'national-institute-of-technology-kurukshetra-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Kurukshetra', 'Haryana', 'registrar@nitkkr.ac.in', 'https://nitkkr.ac.in/', '+91-1744-233208', '136119' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'd0bb73de-1a45-4aab-a556-275f0640538d' OR c.slug = 'national-institute-of-technology-kurukshetra-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitmanipur.ac.in/', official_website),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. D V L N Somayajulu', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-manipur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '5f7cf198-410c-4454-a757-7e1ef23eb785', 1, o.id, o.name, 'national-institute-of-technology-manipur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Langol', 'Imphal', 'Manipur', 'https://nitmanipur.ac.in/', '+91-385-2445812, +91-385-2413031', '795004' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-manipur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '5f7cf198-410c-4454-a757-7e1ef23eb785' OR c.slug = 'national-institute-of-technology-manipur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitmz.ac.in/', official_website),
    established_year = COALESCE(NULLIF(established_year, 0), 2010),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. S. Sundar', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-mizoram' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '54a3cda2-2700-49f4-aec5-a2431fcd5e6a', 1, o.id, o.name, 'national-institute-of-technology-mizoram-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Chaltlang', 'Aizawl', 'Mizoram', 'https://nitmz.ac.in/', '+91-389-2391236, +91-389-2391774, +91-389-2391699', '796012' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-mizoram' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '54a3cda2-2700-49f4-aec5-a2431fcd5e6a' OR c.slug = 'national-institute-of-technology-mizoram-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitrkl.ac.in/', official_website),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. K. Umamaheshwar Rao', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-rourkela' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '81ebb261-2c09-4072-aa99-de97b4d9b9cc', 1, o.id, o.name, 'national-institute-of-technology-rourkela-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Rourkela', 'Odisha', 'registrar@nitrkl.ac.in', 'https://www.nitrkl.ac.in/', '+91-661-2462020, +91-661-2462002', '769008' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-rourkela' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '81ebb261-2c09-4072-aa99-de97b4d9b9cc' OR c.slug = 'national-institute-of-technology-rourkela-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nits.ac.in/', official_website),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Dilip Kumar Baidya', director_name),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-silchar' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_website, campus_contact_numbers, campus_area_acres)
SELECT 'ca6f0305-9c18-4baf-aa79-7034d0e489c5', 1, o.id, o.name, 'national-institute-of-technology-silchar-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Silchar', 'Assam', 'https://www.nits.ac.in/', '+91-3842-224797', 540 FROM organisations o
WHERE o.slug = 'national-institute-of-technology-silchar' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'ca6f0305-9c18-4baf-aa79-7034d0e489c5' OR c.slug = 'national-institute-of-technology-silchar-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitsri.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-srinagar' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nituk.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nituk.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2009),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Karunesh Kumar Shukla', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIT Uttarakhand is a national institute of technology set up under an Act of Parliament in 2009 at Srinagar in the Garhwal region of Uttarakhand. It offers undergraduate, postgraduate and doctoral programmes in technical subjects.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-uttarakhand' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, pincode)
SELECT 'f2beec60-a14d-4f5f-a404-3acc24462a5b', 1, o.id, o.name, 'national-institute-of-technology-uttarakhand-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Srinagar (Garhwal), Pauri Garhwal', 'Srinagar', 'Uttarakhand', 'nituttarakhand@nituk.ac.in', 'https://www.nituk.ac.in/', '246174' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-uttarakhand' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'f2beec60-a14d-4f5f-a404-3acc24462a5b' OR c.slug = 'national-institute-of-technology-uttarakhand-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.svnit.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.svnit.ac.in/web/admission.php', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, pincode)
SELECT 'ac445ad0-3383-44fa-a053-375078d3f56a', 1, o.id, o.name, 'sardar-vallabhbhai-national-institute-of-technology-surat-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Ichchhanath', 'Surat', 'Gujarat', 'https://www.svnit.ac.in/', '395007' FROM organisations o
WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'ac445ad0-3383-44fa-a053-375078d3f56a' OR c.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://vnit.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://vnit.ac.in/section/academics/admission/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1960),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Prem Lal Patel', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'VNIT Nagpur is an engineering and research institute in Nagpur, Maharashtra, founded in 1960 and recognised as an Institute of National Importance. It offers undergraduate, postgraduate and doctoral programmes in engineering, architecture and applied sciences.', about_university),
    updated_at = NOW()
WHERE slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'd6201958-3b4b-42e7-a7c3-b76d392d666f', 1, o.id, o.name, 'visvesvaraya-national-institute-of-technology-nagpur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'South Ambazari Road', 'Nagpur', 'Maharashtra', 'registrar_office@vnit.ac.in', 'https://vnit.ac.in/', '+91-712-2801370, +91-712-2801359', '440010' FROM organisations o
WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'd6201958-3b4b-42e7-a7c3-b76d392d666f' OR c.slug = 'visvesvaraya-national-institute-of-technology-nagpur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nitandhra.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technology-andhra-pradesh' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '5ea61e44-986a-4711-acfb-20732b9958b5', 1, o.id, o.name, 'national-institute-of-technology-andhra-pradesh-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Near National Highway No. 16, Kadakatla, Tadepalligudem, West Godavari District', 'Tadepalligudem', 'Andhra Pradesh', 'administration@nitandhra.ac.in', 'https://www.nitandhra.ac.in/', '+91-8818-235072, +91-8818-235073', '534101' FROM organisations o
WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '5ea61e44-986a-4711-acfb-20732b9958b5' OR c.slug = 'national-institute-of-technology-andhra-pradesh-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiests.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2014),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, pincode)
SELECT '4f52ac8a-d8cf-4218-ad03-6466d0f9e8e0', 1, o.id, o.name, 'indian-institute-of-engineering-science-and-technology-shibpur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Botanic Garden, Howrah', 'Howrah', 'West Bengal', 'https://www.iiests.ac.in/', '711103' FROM organisations o
WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '4f52ac8a-d8cf-4218-ad03-6466d0f9e8e0' OR c.slug = 'indian-institute-of-engineering-science-and-technology-shibpur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitkota.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2013),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'N. P. Padhy', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-kota' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitg.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iiitg.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2013),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Sarat Kumar Patra', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'IIIT Guwahati is an institute of national importance set up under an Act of Parliament, located at Bongora, Guwahati, Assam, and started in 2013. It offers B.Tech, M.Tech and PhD programmes, mainly in computer science and electronics and communication engineering.', about_university),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-guwahati' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, pincode, campus_area_acres)
SELECT 'ad249817-d77d-41a2-a25b-8dc2d22b5a3b', 1, o.id, o.name, 'indian-institute-of-information-technology-guwahati-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Bongora', 'Guwahati', 'Assam', 'registrar@iiitg.ac.in', 'https://www.iiitg.ac.in/', '781015', 67 FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-guwahati' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'ad249817-d77d-41a2-a25b-8dc2d22b5a3b' OR c.slug = 'indian-institute-of-information-technology-guwahati-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iiitkalyani.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iiitkalyani.ac.in/admissions-', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Suman Chakraborty', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-kalyani' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitu.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-una' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iiits.ac.in/', official_website),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. S. R. Mahadeva Prasanna', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-sri-city' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiita.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1999),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'IIIT Allahabad was established in 1999 as a centre for information technology education and research. It was given deemed university status in 2000 and is now governed by the IIIT Act. It is located at Jhalwa, Prayagraj, and offers IT-focused undergraduate, postgraduate and doctoral programmes.', about_university),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-allahabad' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '2733e99e-0724-459a-aa88-948f6c2b4c05', 1, o.id, o.name, 'indian-institute-of-information-technology-allahabad-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Devghat, Jhalwa', 'Prayagraj', 'contact@iiita.ac.in', 'https://www.iiita.ac.in/', '+91-532-2922000, +91-532-2922025', '211012', 100 FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-allahabad' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '2733e99e-0724-459a-aa88-948f6c2b4c05' OR c.slug = 'indian-institute-of-information-technology-allahabad-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitdm.ac.in/', official_website),
    established_year = COALESCE(NULLIF(established_year, 0), 2007),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Anupam Shukla', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres, state)
SELECT '48317a2a-ee6a-402d-a836-c409ec910e76', 1, o.id, o.name, 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Melakottaiyur, Off Vandalur-Kelambakkam Road', 'Chennai', 'office@iiitdm.ac.in', 'https://www.iiitdm.ac.in/', '+91-44-27476300', '600127', 51, 'Tamil Nadu' FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '48317a2a-ee6a-402d-a836-c409ec910e76' OR c.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitdmj.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, campus_website, pincode)
SELECT '544a2aad-a536-4aae-a459-ab2d35c2ec8a', 1, o.id, o.name, 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Dumna Airport Road, Khamaria', 'https://www.iiitdmj.ac.in/', '482005' FROM organisations o
WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '544a2aad-a536-4aae-a459-ab2d35c2ec8a' OR c.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitmanipur.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-senapati-manipur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, campus_website, pincode)
SELECT '7a6f5d9d-c2fd-4bfd-a4d0-ac3dbc158a99', 1, o.id, o.name, 'indian-institute-of-information-technology-senapati-manipur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Mantripukhri', 'Imphal', 'https://www.iiitmanipur.ac.in/', '795002' FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-senapati-manipur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '7a6f5d9d-c2fd-4bfd-a4d0-ac3dbc158a99' OR c.slug = 'indian-institute-of-information-technology-senapati-manipur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iiitl.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-lucknow' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, campus_website, pincode)
SELECT '637f5035-cd0d-4fab-ad52-f16c52265f25', 1, o.id, o.name, 'indian-institute-of-information-technology-lucknow-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Lucknow', 'https://iiitl.ac.in/', '226002' FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-lucknow' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '637f5035-cd0d-4fab-ad52-f16c52265f25' OR c.slug = 'indian-institute-of-information-technology-lucknow-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitdwd.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. S. R. Mahadeva Prasanna', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-dharwad' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '7126a7f1-ed9f-451e-a421-f8678d87576d', 1, o.id, o.name, 'indian-institute-of-information-technology-dharwad-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Ittigatti Road, near Sattur Colony', 'Dharwad', 'Karnataka', 'info@iiitdwd.ac.in', 'https://www.iiitdwd.ac.in/', '+91-836-2250879', '580009' FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-dharwad' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '7126a7f1-ed9f-451e-a421-f8678d87576d' OR c.slug = 'indian-institute-of-information-technology-dharwad-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitk.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '0d63ef1f-a51c-4b8c-a921-173bae15e124', 1, o.id, o.name, 'indian-institute-of-information-technology-design-and-manufacturing-kurnool-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Jagannathagattu Hill, Dinnedevarapadu Village', 'Kurnool', 'Andhra Pradesh', 'https://www.iiitk.ac.in/', '+91-8518-289114', '518008' FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '0d63ef1f-a51c-4b8c-a921-173bae15e124' OR c.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitkottayam.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-kottayam' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitranchi.ac.in/', official_website),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Rajeev Srivastava', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-ranchi' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iiitp.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-pune' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iiitbh.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iiitbh.ac.in/btech-admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2017),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Madhusudan Singh', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'IIIT Bhagalpur is an institute for information technology education set up in public-private partnership mode, with the Government of India, the Government of Bihar and BELTRON as partners. It began its first academic session in August 2017 and now works from its permanent campus at Sabour, Bhagalpur, Bihar. It offers B.Tech, M.Tech and PhD programmes in computer science, electronics, mechatronics and related areas.', about_university),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-bhagalpur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT 'd48e8a1f-27f0-4c2a-a602-ee6892d6ceac', 1, o.id, o.name, 'indian-institute-of-information-technology-bhagalpur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Sabour, Bhagalpur', 'Bhagalpur', 'Bihar', 'admission@iiitbh.ac.in', 'https://iiitbh.ac.in/', '+91-641-2201064, +91-8957894601, +91-7571083103', '813210', 50 FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-bhagalpur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'd48e8a1f-27f0-4c2a-a602-ee6892d6ceac' OR c.slug = 'indian-institute-of-information-technology-bhagalpur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iiitagartala.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iiitagartala.ac.in/admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2018),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Abhay Kumar', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'IIIT Agartala is a public-private partnership information technology institute in Tripura, set up in 2018. It was declared an Institution of National Importance by an Act of Parliament from February 2020 and currently operates from its mentor institute\'s campus at NIT Agartala, Jirania.', about_university),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-agartala' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'fbd74a2f-2ddd-4daa-a691-eec8c75f17b4', 1, o.id, o.name, 'indian-institute-of-information-technology-agartala-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'NIT Agartala Campus, Jirania, Tripura (W)', 'Tripura', 'director.office@iiitagartala.ac.in', 'https://iiitagartala.ac.in/', '9362256763', '799046' FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-agartala' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'fbd74a2f-2ddd-4daa-a691-eec8c75f17b4' OR c.slug = 'indian-institute-of-information-technology-agartala-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitr.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iiitr.ac.in/admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'IIIT Raichur is an Institution of National Importance in Karnataka that began functioning in August 2019. It runs from a campus at Wadavatti on Gadwal Road, Raichur, and offers B.Tech programmes in computer science, AI and data science, and mathematics and computing, along with PhD programmes.', about_university),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-information-technology-raichur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers)
SELECT '79721529-ace5-488c-a03c-bb55cfc5b15b', 1, o.id, o.name, 'indian-institute-of-information-technology-raichur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Wadavatti, Gadwal Road', 'Raichur', 'Karnataka', 'info@iiitr.ac.in', 'https://www.iiitr.ac.in/', '+91-91083-92729' FROM organisations o
WHERE o.slug = 'indian-institute-of-information-technology-raichur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '79721529-ace5-488c-a03c-bb55cfc5b15b' OR c.slug = 'indian-institute-of-information-technology-raichur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.aus.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.ausexamination.ac.in/admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1994),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Rajive Mohan Pant', vice_chancellor_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Assam University is a Central University established under the Assam (Central) University Act, 1989, and began operating in 1994. Its main campus is at Dargakona near Silchar, with another campus at Diphu. It has schools covering languages, arts, sciences, management, engineering, law, education and social sciences.', about_university),
    updated_at = NOW()
WHERE slug = 'assam-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_website, campus_area_acres, full_address, pincode)
SELECT '86b1a5d4-4418-45f7-aad7-e0675a667806', 1, o.id, o.name, 'assam-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Silchar', 'Assam', 'http://www.aus.ac.in/', 600, 'Silchar, Dargakona, Cachar', '788001' FROM organisations o
WHERE o.slug = 'assam-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '86b1a5d4-4418-45f7-aad7-e0675a667806' OR c.slug = 'assam-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.gkv.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.gkv.ac.in/admissions/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1902),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Gurukula Kangri is a deemed university at Haridwar, Uttarakhand, founded in 1902 to revive the ancient Gurukula system of education. It is funded by the UGC and Government of India and offers programmes in science, engineering, management, Vedic literature, Indian philosophy and culture.', about_university),
    updated_at = NOW()
WHERE slug = 'gurukula-kangri-vishwavidyalaya' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '47637f11-2355-422d-afc4-b56262aabdea', 1, o.id, o.name, 'gurukula-kangri-vishwavidyalaya-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'P.O. Gurukula Kangri, Kankhal', 'Haridwar', 'Uttarakhand', 'https://www.gkv.ac.in/', '+91-93094-55455, +91-73007-61343', '249404' FROM organisations o
WHERE o.slug = 'gurukula-kangri-vishwavidyalaya' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '47637f11-2355-422d-afc4-b56262aabdea' OR c.slug = 'gurukula-kangri-vishwavidyalaya-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://iitram.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iitram.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'IITRAM is an autonomous university established by the Government of Gujarat in Ahmedabad and inaugurated in October 2013. It offers undergraduate, postgraduate and PhD programmes in basic sciences, civil, electrical and computer science, mechanical and aerospace engineering, and humanities.', about_university),
    updated_at = NOW()
WHERE slug = 'institute-of-infrastructure-technology-research-and-management' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '052a2217-99e6-4a80-aa38-dc67581919c5', 1, o.id, o.name, 'institute-of-infrastructure-technology-research-and-management-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Near Khokhara Circle, Maninagar (East)', 'Ahmedabad', 'Gujarat', 'office@iitram.ac.in', 'https://iitram.ac.in/', '+91-79-6777-5488, +91-63589-15997, +91-63589-15996', '380026' FROM organisations o
WHERE o.slug = 'institute-of-infrastructure-technology-research-and-management' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '052a2217-99e6-4a80-aa38-dc67581919c5' OR c.slug = 'institute-of-infrastructure-technology-research-and-management-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://ggu.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'guru-ghasidas-vishwavidyalaya' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_website, full_address, pincode)
SELECT 'b20151d9-eccf-4378-a9ef-5a67de19d89a', 1, o.id, o.name, 'guru-ghasidas-vishwavidyalaya-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Bilaspur', 'Chhattisgarh', 'https://ggu.ac.in/', 'Main Campus,Koni,Bilaspur', '495009' FROM organisations o
WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'b20151d9-eccf-4378-a9ef-5a67de19d89a' OR c.slug = 'guru-ghasidas-vishwavidyalaya-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://allduniv.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://allduniv.ac.in/student/admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Sangita Srivastava', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'university-of-allahabad' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT 'c45a772e-cbab-47f4-aa01-0bf60da55bdd', 1, o.id, o.name, 'university-of-allahabad-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Senate House Campus, University Road, Old Katra', 'Prayagraj', 'Uttar Pradesh', 'https://allduniv.ac.in/', '0532-2461083', '211002' FROM organisations o
WHERE o.slug = 'university-of-allahabad' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'c45a772e-cbab-47f4-aa01-0bf60da55bdd' OR c.slug = 'university-of-allahabad-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://niamt.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    updated_at = NOW()
WHERE slug = 'national-institute-of-advanced-manufacturing-technology-ranchi' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT 'effacf97-a763-4150-a2a8-d084b0b15e6a', 1, o.id, o.name, 'national-institute-of-advanced-manufacturing-technology-ranchi-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'https://niamt.ac.in/', 'Near Kanchnatoli, Hatia, Ranchi', '834003', 'Jharkhand' FROM organisations o
WHERE o.slug = 'national-institute-of-advanced-manufacturing-technology-ranchi' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'effacf97-a763-4150-a2a8-d084b0b15e6a' OR c.slug = 'national-institute-of-advanced-manufacturing-technology-ranchi-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.spabhopal.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.spabhopal.ac.in/Admission.aspx', admission_portal_url),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2008),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Kailasa Rao M', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'The School of Planning and Architecture, Bhopal was established in 2008 by the Ministry of Education, Government of India, as a centrally funded technical institution. It is a residential campus at Bhauri, Bhopal, Madhya Pradesh. It offers degree programmes in architecture and planning at undergraduate, postgraduate and doctoral levels.', about_university),
    updated_at = NOW()
WHERE slug = 'school-of-planning-and-architecture-bhopal' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '6d0374df-9ef7-4b21-a4b2-8711aadd875f', 1, o.id, o.name, 'school-of-planning-and-architecture-bhopal-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Neelbad Road, Bhauri', 'Bhopal', 'Madhya Pradesh', 'registrar@spabhopal.ac.in', 'https://www.spabhopal.ac.in/', '+91-755-2526800, +91-755-2526837', '462030', 70 FROM organisations o
WHERE o.slug = 'school-of-planning-and-architecture-bhopal' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6d0374df-9ef7-4b21-a4b2-8711aadd875f' OR c.slug = 'school-of-planning-and-architecture-bhopal-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://spa.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://spa.ac.in/en/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1955),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Dr. Virendra Kumar Paul', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'The School of Planning and Architecture, New Delhi is an Institution of National Importance for education in architecture, planning and design. It began in 1955 as a School of Town and Country Planning and was renamed in 1959. It offers bachelor, master and doctoral programmes at its campus in Indraprastha Estate, New Delhi.', about_university),
    updated_at = NOW()
WHERE slug = 'school-of-planning-and-architecture-new-delhi' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'dda37fdb-c183-48f3-a56b-2e3c93e56fa3', 1, o.id, o.name, 'school-of-planning-and-architecture-new-delhi-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), '4-Block-B, Indraprastha Estate', 'New Delhi', 'Delhi', 'registrar@spa.ac.in', 'https://spa.ac.in/', '+91-11-2370-2375, +91-11-2370-2376, +91-11-2370-2395', '110002' FROM organisations o
WHERE o.slug = 'school-of-planning-and-architecture-new-delhi' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'dda37fdb-c183-48f3-a56b-2e3c93e56fa3' OR c.slug = 'school-of-planning-and-architecture-new-delhi-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.spav.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.spav.ac.in/spavadmissions.php', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Institution of National Importance (Autonomous)', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2008),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Dr. Ramesh Srikonda', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'The School of Planning and Architecture, Vijayawada is an Institution of National Importance under the Ministry of Education, Government of India, established in 2008. It is located at Vijayawada in Andhra Pradesh. It offers undergraduate, postgraduate and doctoral programmes in architecture and planning.', about_university),
    updated_at = NOW()
WHERE slug = 'school-of-planning-and-architecture-vijayawada' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '89257dd9-aee5-4c61-a64a-53565432cb8f', 1, o.id, o.name, 'school-of-planning-and-architecture-vijayawada-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Survey No.4/4, ITI Road', 'Vijayawada', 'Andhra Pradesh', 'https://www.spav.ac.in/', '+91-866-2469449, +91-866-2469451', '520008' FROM organisations o
WHERE o.slug = 'school-of-planning-and-architecture-vijayawada' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '89257dd9-aee5-4c61-a64a-53565432cb8f' OR c.slug = 'school-of-planning-and-architecture-vijayawada-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://smvdu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.smvdu.ac.in/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1999),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Pragati Kumar', vice_chancellor_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Shri Mata Vaishno Devi University was set up under an Act of the J&K State Legislature in 1999 as a fully residential technical university. It is located at Katra in Jammu and Kashmir and is recognised by UGC. It offers engineering, management, science and other programmes.', about_university),
    updated_at = NOW()
WHERE slug = 'shri-mata-vaishno-devi-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT 'dedfc322-b42d-4d0a-a962-fcc8f48db86a', 1, o.id, o.name, 'shri-mata-vaishno-devi-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Kakryal, Katra', 'Katra', 'Jammu and Kashmir', 'info@smvdu.ac.in', 'https://smvdu.ac.in/', '+91-1991-285524, +91-9419068924', '182320', 470 FROM organisations o
WHERE o.slug = 'shri-mata-vaishno-devi-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'dedfc322-b42d-4d0a-a962-fcc8f48db86a' OR c.slug = 'shri-mata-vaishno-devi-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiitnr.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT '60af5898-8110-4096-af38-8a64f8e4e7f4', 1, o.id, o.name, 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'https://www.iiitnr.ac.in/', 'Plot No.-7, Sector 24,Near Purkhoti, Muktangan,Naya Raipur', '493661', 'Chhattisgarh' FROM organisations o
WHERE o.slug = 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '60af5898-8110-4096-af38-8a64f8e4e7f4' OR c.slug = 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://pec.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://pec.ac.in/admissions', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1921),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Bhola Ram Gurjar', vice_chancellor_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Punjab Engineering College is a deemed-to-be university at Sector 12, Chandigarh, run as a grant-in-aid institution under the Union Territory administration. Its roots go back to a Lahore engineering college of 1921, it moved to the present campus in 1953 and became a deemed university in 2003. It offers engineering, architecture and design programmes.', about_university),
    updated_at = NOW()
WHERE slug = 'punjab-engineering-college' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '3600399c-2d07-4e92-af75-80cdf1a14ad0', 1, o.id, o.name, 'punjab-engineering-college-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Sector 12', 'Chandigarh', 'Chandigarh', 'registrar@pec.edu.in', 'https://pec.ac.in/', '+91-172-2753055', '160012', 146 FROM organisations o
WHERE o.slug = 'punjab-engineering-college' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '3600399c-2d07-4e92-af75-80cdf1a14ad0' OR c.slug = 'punjab-engineering-college-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iiit-bh.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iiit-bh.ac.in/Admission/b-tech/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2006),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'IIIT Bhubaneswar was established by the Government of Odisha in 2006 as an institute for information technology and related areas. It was converted into a unitary university by the Government of Odisha in January 2014. It is located at Gothapatna, Bhubaneswar.', about_university),
    updated_at = NOW()
WHERE slug = 'international-institute-of-information-technology-bhubaneswar' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '4f44ad60-ec90-4101-a853-30f6aae1148f', 1, o.id, o.name, 'international-institute-of-information-technology-bhubaneswar-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Gothapatna, PO: Malipada', 'Bhubaneswar', 'Odisha', 'info@iiit-bh.ac.in', 'https://www.iiit-bh.ac.in/', '+91-674-2653300, +91-674-2653304', '751003' FROM organisations o
WHERE o.slug = 'international-institute-of-information-technology-bhubaneswar' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '4f44ad60-ec90-4101-a853-30f6aae1148f' OR c.slug = 'international-institute-of-information-technology-bhubaneswar-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.cit.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://admission.cit.ac.in/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2006),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Devendra Jalihal', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Central Institute of Technology Kokrajhar was established on 6 December 2006 in the Bodoland Territorial Area of Assam under a settlement between the Government of India, the Assam Government and the Bodo organisations. It is an autonomous society run under a Board of Governors. It offers diploma, degree and higher programmes in technology and related fields.', about_university),
    updated_at = NOW()
WHERE slug = 'central-institute-of-technology-kokrajar' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '0b6ec7d1-7992-4711-ac85-f676ae95a3da', 1, o.id, o.name, 'central-institute-of-technology-kokrajar-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Rangalikhata/Balagaon, Kokrajhar (BTAD)', 'Kokrajhar', 'Assam', 'director@cit.ac.in', 'https://www.cit.ac.in/', '+91-3661-277279', '783370' FROM organisations o
WHERE o.slug = 'central-institute-of-technology-kokrajar' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '0b6ec7d1-7992-4711-ac85-f676ae95a3da' OR c.slug = 'central-institute-of-technology-kokrajar-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://ptuniv.edu.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'puducherry-technological-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT 'e320b3ff-f016-4aa0-aadd-10f0e87e7977', 1, o.id, o.name, 'puducherry-technological-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'https://ptuniv.edu.in/', 'Pillaichavady, Puducherry', '605014', 'Puducherry' FROM organisations o
WHERE o.slug = 'puducherry-technological-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'e320b3ff-f016-4aa0-aadd-10f0e87e7977' OR c.slug = 'puducherry-technological-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.gkciet.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'ghani-khan-choudhury-institute-of-engineering-and-technology' AND organisation_type_id IN (1, 2);
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://niftem-t.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://niftem-t.ac.in/admission.php', admission_portal_url),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. V. Palanimuthu', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NIFTEM-T at Thanjavur is a research and education institution under the Ministry of Food Processing Industries, Government of India. It grew out of a post-harvest processing research centre started in 1967, which became a national institute in 2008. It offers programmes in food technology and related areas.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-food-technology-entrepreneurship-and-management-thanjavur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '97a5537d-bcb7-40ef-a0a8-de1341f12ed1', 1, o.id, o.name, 'national-institute-of-food-technology-entrepreneurship-and-management-thanjavur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Pudukkottai Road', 'Thanjavur', 'Tamil Nadu', 'info@iifpt.edu.in', 'https://niftem-t.ac.in/', '+91-4362-228155', '613005' FROM organisations o
WHERE o.slug = 'national-institute-of-food-technology-entrepreneurship-and-management-thanjavur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '97a5537d-bcb7-40ef-a0a8-de1341f12ed1' OR c.slug = 'national-institute-of-food-technology-entrepreneurship-and-management-thanjavur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nerist.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nerist.ac.in/result-admission/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1984),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Narendranath S', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'NERIST is a science and technology institute at Nirjuli near Itanagar in Arunachal Pradesh, funded and controlled by the Ministry of Education, Government of India. It began in the early 1980s as a North Eastern Council project and became a deemed-to-be-university in 2005. It offers diploma, degree, postgraduate and doctoral programmes in engineering, agriculture and forestry.', about_university),
    updated_at = NOW()
WHERE slug = 'north-eastern-regional-institute-of-science-and-technology' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '6b168734-d5f0-43c3-a732-287cf99191c2', 1, o.id, o.name, 'north-eastern-regional-institute-of-science-and-technology-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Nirjuli (Itanagar)', 'Itanagar', 'Arunachal Pradesh', 'registrar@nerist.ac.in', 'https://nerist.ac.in/', '+91-360-2257584, +91-360-2258534', '791109' FROM organisations o
WHERE o.slug = 'north-eastern-regional-institute-of-science-and-technology' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6b168734-d5f0-43c3-a732-287cf99191c2' OR c.slug = 'north-eastern-regional-institute-of-science-and-technology-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iihtvaranasi.edu.in/', official_website),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-handloom-technology-varanasi' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '95e75454-eed8-4e3c-a69b-495e5e7a4acb', 1, o.id, o.name, 'indian-institute-of-handloom-technology-varanasi-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Chowkaghat', 'Varanasi', 'Uttar Pradesh', 'https://www.iihtvaranasi.edu.in/', '+91-542-2203833', '221002' FROM organisations o
WHERE o.slug = 'indian-institute-of-handloom-technology-varanasi' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '95e75454-eed8-4e3c-a69b-495e5e7a4acb' OR c.slug = 'indian-institute-of-handloom-technology-varanasi-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://csvtu.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2005),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. Arun Arora', vice_chancellor_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Chhattisgarh Swami Vivekanand Technical University at Bhilai was set up by the Chhattisgarh State Legislature under Act No. 25 of 2004 and started on 21 January 2005. It is a state technical university for technical education in Chhattisgarh. Its permanent campus covers about 250 acres near Bhilai.', about_university),
    updated_at = NOW()
WHERE slug = 'chhattisgarh-swami-vivekanand-technical-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_email, campus_website, campus_contact_numbers, campus_area_acres, full_address, pincode)
SELECT '496605f7-abf6-46b7-a724-6ba2373b3769', 1, o.id, o.name, 'chhattisgarh-swami-vivekanand-technical-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Bhilai', 'Chhattisgarh', 'registrar@csvtu.ac.in', 'https://csvtu.ac.in/', '+91-788-2200062, +91-788-2445009', 250, 'North Park Avenue , Sector-8Bhilai, DurgChatisgarh', '490009' FROM organisations o
WHERE o.slug = 'chhattisgarh-swami-vivekanand-technical-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '496605f7-abf6-46b7-a724-6ba2373b3769' OR c.slug = 'chhattisgarh-swami-vivekanand-technical-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nehu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nehu.ac.in/admission/announcement', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1973),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'North-Eastern Hill University was established under the North-Eastern Hill University Act of 1973, passed by Parliament. Its main campus is at Shillong, Meghalaya, with a second campus at Tura set up in 1996. It runs teaching and research programmes for the north-eastern region.', about_university),
    updated_at = NOW()
WHERE slug = 'north-eastern-hill-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '73ee251f-d2aa-4d38-a4c2-9b8bd14e8131', 1, o.id, o.name, 'north-eastern-hill-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Umshing Mawkynroh', 'Shillong', 'Meghalaya', 'https://nehu.ac.in/', '+91-364-2721777, +91-364-2307930', '793022' FROM organisations o
WHERE o.slug = 'north-eastern-hill-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '73ee251f-d2aa-4d38-a4c2-9b8bd14e8131' OR c.slug = 'north-eastern-hill-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://cujammu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://cujammu.ac.in/en/index_admissions/', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2011),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Sanjeev Jain', vice_chancellor_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Central University of Jammu is a central university set up under the Central Universities Act, 2009, with its campus at Rahya-Suchani (Bagla) in Samba district, Jammu. It began functioning in August 2011 when its first Vice-Chancellor was appointed. It offers undergraduate, postgraduate and doctoral programmes.', about_university),
    updated_at = NOW()
WHERE slug = 'central-university-of-jammu' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'fd616b8d-7467-4865-ab9c-49b5e4a5f7bc', 1, o.id, o.name, 'central-university-of-jammu-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Bagla (Rahya Suchani), Samba', 'Jammu', 'Jammu and Kashmir', 'registrar@cujammu.ac.in', 'https://cujammu.ac.in/', '+91-8082197957', '181143' FROM organisations o
WHERE o.slug = 'central-university-of-jammu' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'fd616b8d-7467-4865-ab9c-49b5e4a5f7bc' OR c.slug = 'central-university-of-jammu-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://dhsgsu.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://dhsgsu.edu.in/index.php/en/admissions/admission-2026-27', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Nagesh Dubey (Officiating)', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'dr-harisingh-gour-vishwavidyalaya' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '271e666a-29c4-445a-a984-dbaa9b587f10', 1, o.id, o.name, 'dr-harisingh-gour-vishwavidyalaya-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Gour Nagar, Patharia Hills', 'Sagar', 'Madhya Pradesh', 'vc@dhsgsu.edu.in', 'https://dhsgsu.edu.in/', '+91-7582-264796', '470003' FROM organisations o
WHERE o.slug = 'dr-harisingh-gour-vishwavidyalaya' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '271e666a-29c4-445a-a984-dbaa9b587f10' OR c.slug = 'dr-harisingh-gour-vishwavidyalaya-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.cuh.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.cuh.ac.in/admission.aspx', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Tankeshwar Kumar', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'central-university-of-haryana' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT 'e434e2b2-01a6-4f0d-a233-80c14ca7304b', 1, o.id, o.name, 'central-university-of-haryana-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Jant-Pali, Mahendergarh', 'Mahendergarh', 'Haryana', 'https://www.cuh.ac.in/', '+91-1285-260201', '123031' FROM organisations o
WHERE o.slug = 'central-university-of-haryana' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'e434e2b2-01a6-4f0d-a233-80c14ca7304b' OR c.slug = 'central-university-of-haryana-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://bitmesra.ac.in/bitdeoghar', official_website),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Dr. Swapan Kumar Ghorai', director_name),
    updated_at = NOW()
WHERE slug = 'birla-institute-of-technology-deoghar-off-campus' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_website)
SELECT '7d085b32-d615-4296-a8db-aee9cb9c2fce', 1, o.id, o.name, 'birla-institute-of-technology-deoghar-off-campus-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Deoghar', 'Jharkhand', 'https://bitmesra.ac.in/bitdeoghar' FROM organisations o
WHERE o.slug = 'birla-institute-of-technology-deoghar-off-campus' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '7d085b32-d615-4296-a8db-aee9cb9c2fce' OR c.slug = 'birla-institute-of-technology-deoghar-off-campus-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://bitmesra.ac.in/bitpatna', official_website),
    established_year = COALESCE(NULLIF(established_year, 0), 2006),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'The Patna campus of Birla Institute of Technology was established in 2006 on an initiative of the Government of Bihar. It is an off-campus of BIT Mesra located near the airport in Patna, Bihar. It offers B.Tech and integrated M.Sc. programmes along with other courses.', about_university),
    updated_at = NOW()
WHERE slug = 'birla-institute-of-technology-patna-off-campus' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, pincode)
SELECT '983c2494-9adc-464c-a3d0-324639afdece', 1, o.id, o.name, 'birla-institute-of-technology-patna-off-campus-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'PO BV College, Near JPNI Airport', 'Patna', 'Bihar', 'https://bitmesra.ac.in/bitpatna', '800014' FROM organisations o
WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '983c2494-9adc-464c-a3d0-324639afdece' OR c.slug = 'birla-institute-of-technology-patna-off-campus-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iihtsalem.edu.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iihtsalem.edu.in/admissions/', admission_portal_url),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Indian Institute of Handloom Technology, Salem works under the Office of the Development Commissioner for Handlooms, Ministry of Textiles, Government of India. It is located at Foulke\'s Compound, Thillai Nagar, Salem and focuses on handloom education, research and support to the handloom sector.', about_university),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-handloom-technology-salem' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT 'c3792f49-cd19-4350-a4d3-57ab7924a7c9', 1, o.id, o.name, 'indian-institute-of-handloom-technology-salem-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Foulke\'s Compound, Thillai Nagar', 'Salem', 'Tamil Nadu', 'iiht.tnslm@nic.in', 'https://www.iihtsalem.edu.in/', '+91-427-2296943', '636001', 40 FROM organisations o
WHERE o.slug = 'indian-institute-of-handloom-technology-salem' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'c3792f49-cd19-4350-a4d3-57ab7924a7c9' OR c.slug = 'indian-institute-of-handloom-technology-salem-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://gsv.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://gsv.ac.in/apply_for_admission', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Gati Shakti Vishwavidyalaya is a central university under the Ministry of Railways, established by an Act of Parliament and located at Lalbaug, Vadodara. It focuses on transport and logistics education, combining teaching, executive training and research.', about_university),
    updated_at = NOW()
WHERE slug = 'gati-shakti-vishwavidyalaya' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'b01c57ca-2dd3-43b6-ab88-d61ba5ea478f', 1, o.id, o.name, 'gati-shakti-vishwavidyalaya-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Lalbaug', 'Vadodara', 'Gujarat', 'info@gsv.ac.in', 'https://gsv.ac.in/', '+91-9313921040', '390004' FROM organisations o
WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'b01c57ca-2dd3-43b6-ab88-d61ba5ea478f' OR c.slug = 'gati-shakti-vishwavidyalaya-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.cuj.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://cuj.ac.in/admission-2026.php', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 2009),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Sarang Medhekar', vice_chancellor_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Central University of Jharkhand was created under the Central Universities Act, 2009 and began functioning on 1 March 2009. It is located near Ranchi and emphasises research in advanced technologies alongside relevant present-day education.', about_university),
    updated_at = NOW()
WHERE slug = 'central-university-of-jharkhand' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '4fb54bc1-cdf2-4bff-a531-b19bbdae6c10', 1, o.id, o.name, 'central-university-of-jharkhand-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Cheri-Manatu, Kamre', 'Ranchi', 'Jharkhand', 'pro@cuj.ac.in', 'https://www.cuj.ac.in/', '+91-9304953708', '835222' FROM organisations o
WHERE o.slug = 'central-university-of-jharkhand' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '4fb54bc1-cdf2-4bff-a531-b19bbdae6c10' OR c.slug = 'central-university-of-jharkhand-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nielit.gov.in/chandigarh/index.php', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    updated_at = NOW()
WHERE slug = 'national-institute-of-electronics-and-information-technology-ropar' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT 'e9518399-e08f-402f-ac29-82e909e18bac', 1, o.id, o.name, 'national-institute-of-electronics-and-information-technology-ropar-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'https://www.nielit.gov.in/chandigarh/index.php', 'Birla Farms, Bada Phull, Rupnagar, Ropar', '140001', 'Punjab' FROM organisations o
WHERE o.slug = 'national-institute-of-electronics-and-information-technology-ropar' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'e9518399-e08f-402f-ac29-82e909e18bac' OR c.slug = 'national-institute-of-electronics-and-information-technology-ropar-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.rgnau.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://rgnau.ac.in/en', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Bhrigu Nath Singh', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'rajiv-gandhi-national-aviation-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '6e15a510-039b-4c79-ae5a-65b967e9906e', 1, o.id, o.name, 'rajiv-gandhi-national-aviation-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Near Fursatganj Airfield, Fursatganj', 'Fursatganj', 'Uttar Pradesh', 'info@rgnau.ac.in', 'https://www.rgnau.ac.in/', '+91-5352-978065, +91-5352-978064', '229302' FROM organisations o
WHERE o.slug = 'rajiv-gandhi-national-aviation-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6e15a510-039b-4c79-ae5a-65b967e9906e' OR c.slug = 'rajiv-gandhi-national-aviation-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.islamicuniversity.edu.in', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'islamic-university-of-science-and-technology' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, state, campus_website, pincode, full_address)
SELECT '2de63bd1-c516-4b3c-a070-84d433dd20eb', 1, o.id, o.name, 'islamic-university-of-science-and-technology-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Jammu and Kashmir', 'http://www.islamicuniversity.edu.in', '192122', '1, University Avenue,Awantipora,Pulwama' FROM organisations o
WHERE o.slug = 'islamic-university-of-science-and-technology' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '2de63bd1-c516-4b3c-a070-84d433dd20eb' OR c.slug = 'islamic-university-of-science-and-technology-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nitttrbpl.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nitttrbpl.ac.in/admission.php', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Deemed', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1965),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Chandra Charu Tripathi', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'National Institute of Technical Teachers\' Training and Research, Bhopal was founded in 1965 by the Government of India\'s Ministry of Education and is located at Shamla Hills, Bhopal. It trains technical teachers and works to improve the technical education system.', about_university),
    updated_at = NOW()
WHERE slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '9a62c7b7-f372-4c5b-a198-0a9aff7a281d', 1, o.id, o.name, 'national-institute-of-technical-teachers-training-and-research-bhopal-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Shamla Hills', 'Bhopal', 'Madhya Pradesh', 'director@nitttrbpl.ac.in', 'https://nitttrbpl.ac.in/', '+91-755-2661600, +91-755-2661601, +91-755-2661602', '462002' FROM organisations o
WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '9a62c7b7-f372-4c5b-a198-0a9aff7a281d' OR c.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.cuk.ac.in', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'Central', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'central-university-of-karnataka' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, state, campus_website, pincode, full_address)
SELECT 'ac832d04-3c15-40b5-a473-abcfe23a3b81', 1, o.id, o.name, 'central-university-of-karnataka-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Karnataka', 'http://www.cuk.ac.in', '585311', 'Kadaganchi, Aland Road,Aland Taluk,Gulbarga' FROM organisations o
WHERE o.slug = 'central-university-of-karnataka' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'ac832d04-3c15-40b5-a473-abcfe23a3b81' OR c.slug = 'central-university-of-karnataka-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.rgpv.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.rgpv.ac.in/AboutRGTU/UTD_Admissions.aspx', admission_portal_url),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    established_year = COALESCE(NULLIF(established_year, 0), 1998),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Alok Sharma', vice_chancellor_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'Rajiv Gandhi Proudyogiki Vishwavidyalaya is the state technological university of Madhya Pradesh, set up by a state legislature act in 1998 and based in Bhopal. Besides its own teaching departments and schools, it is the affiliating university for engineering, pharmacy, MCA, architecture, design and polytechnic colleges. It offers undergraduate, postgraduate, doctoral and certificate programmes.', about_university),
    updated_at = NOW()
WHERE slug = 'rajiv-gandhi-proudyogiki-vishwavidyalaya' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '5eae6f8b-99b7-429b-aa11-307dea006d67', 1, o.id, o.name, 'rajiv-gandhi-proudyogiki-vishwavidyalaya-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Airport Bypass Road', 'Bhopal', 'Madhya Pradesh', 'ooregistrar@rgpv.ac.in', 'https://www.rgpv.ac.in/', '+91-755-2734913, +91-755-2678828, +91-755-4944401', '462033', 242 FROM organisations o
WHERE o.slug = 'rajiv-gandhi-proudyogiki-vishwavidyalaya' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '5eae6f8b-99b7-429b-aa11-307dea006d67' OR c.slug = 'rajiv-gandhi-proudyogiki-vishwavidyalaya-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://aktu.ac.in/', official_website),
    university_type = IF(TRIM(COALESCE(university_type, '')) = '', 'State', university_type),
    ownership_type = IF(TRIM(COALESCE(ownership_type, '')) = '', 'Government', ownership_type),
    updated_at = NOW()
WHERE slug = 'dr-apj-abdul-kalam-technical-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, state, campus_website, pincode, full_address)
SELECT '89299314-c984-4d8f-acd1-f524e637c024', 1, o.id, o.name, 'dr-apj-abdul-kalam-technical-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Uttar Pradesh', 'https://aktu.ac.in/', '226031', 'Jankipuram ExtensionJankipuram Extension Yojna,Lucknow' FROM organisations o
WHERE o.slug = 'dr-apj-abdul-kalam-technical-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '89299314-c984-4d8f-acd1-f524e637c024' OR c.slug = 'dr-apj-abdul-kalam-technical-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.iict.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iict.ac.in/SPOTAdmission2026-27.htm', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2001),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Rajeev Kumar Varshney', director_name),
    about_university = IF(TRIM(COALESCE(about_university, '')) = '' AND TRIM(COALESCE(about_organisation, '')) = '', 'The Indian Institute of Carpet Technology is a Ministry of Textiles institute at Bhadohi, Uttar Pradesh, that began functioning in 2001. It is affiliated to Dr. A.P.J. Abdul Kalam Technical University and approved by AICTE. It runs a B.Tech in carpet and textile technology along with short-term training, a testing laboratory and distance courses.', about_university),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-carpet-technology-bhadohi' AND organisation_type_id IN (1, 2);
UPDATE campuses SET full_address = IF(TRIM(COALESCE(full_address, '')) = '', 'Chauri Road', full_address), campus_email = IF(TRIM(COALESCE(campus_email, '')) = '', 'pstodirector@iict.ac.in', campus_email), campus_website = IF(TRIM(COALESCE(campus_website, '')) = '', 'https://www.iict.ac.in/', campus_website), campus_contact_numbers = IF(TRIM(COALESCE(campus_contact_numbers, '')) = '', '+91-9451951595, +91-8887656292, +91-9721450185', campus_contact_numbers), pincode = IF(TRIM(COALESCE(pincode, '')) = '', '221401', pincode), campus_area_acres = IF(COALESCE(campus_area_acres, 0) = 0, 10, campus_area_acres), updated_at = NOW() WHERE id = '86c5491e-5db2-42ba-9475-7e498ded81cf';
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iith.ac.in/pgadmissions/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-hyderabad' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, pincode)
SELECT 'ab5ab9b7-c337-4718-a3ab-a49cc4374ba0', 1, o.id, o.name, 'indian-institute-of-technology-hyderabad-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Kandi, Sangareddy', 'Sangareddy', 'Telangana', 'https://www.iith.ac.in/', '502284' FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'ab5ab9b7-c337-4718-a3ab-a49cc4374ba0' OR c.slug = 'indian-institute-of-technology-hyderabad-main-campus');
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitbbs.ac.in/index.php/home/academics/admission/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-bhubaneswar' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '314fe8e8-9155-4222-ad7a-a51403e86eff', 1, o.id, o.name, 'indian-institute-of-technology-bhubaneswar-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Argul, Khordha', 'Bhubaneswar', 'Odisha', 'registrar.office@iitbbs.ac.in', 'https://www.iitbbs.ac.in/', '+91-6747-134560, +91-6747-134561', '752051', 936 FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-bhubaneswar' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '314fe8e8-9155-4222-ad7a-a51403e86eff' OR c.slug = 'indian-institute-of-technology-bhubaneswar-main-campus');
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iiti.ac.in/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-indore' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT 'a1898c39-084b-47e3-a455-8d949050c02a', 1, o.id, o.name, 'indian-institute-of-technology-indore-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Khandwa Road, Simrol', 'Indore', 'Madhya Pradesh', 'administration@iiti.ac.in', 'https://www.iiti.ac.in/', '+91-731-6603117, +91-731-6603547', '453552', 501 FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-indore' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'a1898c39-084b-47e3-a455-8d949050c02a' OR c.slug = 'indian-institute-of-technology-indore-main-campus');
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT 'ef469c6c-8ba9-4431-aaca-17238f644518', 1, o.id, o.name, 'indian-institute-of-technology-ropar-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'http://www.iitrpr.ac.in', 'Nangal Road, Rupnagar', '140001', 'Punjab' FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-ropar' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'ef469c6c-8ba9-4431-aaca-17238f644518' OR c.slug = 'indian-institute-of-technology-ropar-main-campus');
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitp.ac.in/admissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-patna' AND organisation_type_id IN (1, 2);
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://iitg.ac.in/acad/admission/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-guwahati' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, city, state, campus_website, campus_contact_numbers, pincode)
SELECT 'ee6e1762-3557-47c2-ac07-03d698f3a213', 1, o.id, o.name, 'indian-institute-of-technology-guwahati-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Guwahati', 'Assam', 'https://www.iitg.ac.in/', '+91-361-2583000, +91-361-2690401', '781039' FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-guwahati' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'ee6e1762-3557-47c2-ac07-03d698f3a213' OR c.slug = 'indian-institute-of-technology-guwahati-main-campus');
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitdh.ac.in/jee-advanced', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Venkappayya R. Desai', director_name),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-dharwad' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, pincode)
SELECT '6e78b469-b58c-4a2c-a9d8-6e587b52cec0', 1, o.id, o.name, 'indian-institute-of-technology-dharwad-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Permanent Campus, Chikkamalligawad', 'Dharwad', 'Karnataka', 'pro@iitdh.ac.in', 'https://www.iitdh.ac.in/', '580011' FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-dharwad' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6e78b469-b58c-4a2c-a9d8-6e587b52cec0' OR c.slug = 'indian-institute-of-technology-dharwad-main-campus');
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'http://iitgoa.ac.in/undergraduate/', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-goa' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '5476f699-f6a1-4587-a7e5-ed1fbcd6927f', 1, o.id, o.name, 'indian-institute-of-technology-goa-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'At Goa College of Engineering Campus, Farmagudi, Ponda', 'Ponda', 'Goa', 'https://www.iitgoa.ac.in/', '+91-832-2490-894', '403401' FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-goa' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '5476f699-f6a1-4587-a7e5-ed1fbcd6927f' OR c.slug = 'indian-institute-of-technology-goa-main-campus');
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'http://iitmandi.ac.in/alladmissions', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-mandi' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '9390f1ec-c6a8-41fe-aec3-6b5fde41c294', 1, o.id, o.name, 'indian-institute-of-technology-mandi-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Kamand', 'Kamand', 'Himachal Pradesh', 'registrar@iitmandi.ac.in', 'https://www.iitmandi.ac.in/', '+91-1905-267015', '175005' FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-mandi' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '9390f1ec-c6a8-41fe-aec3-6b5fde41c294' OR c.slug = 'indian-institute-of-technology-mandi-main-campus');
UPDATE organisations SET admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.iitbhu.ac.in/dean/doaa/admission/pg', admission_portal_url),
    updated_at = NOW()
WHERE slug = 'indian-institute-of-technology-bhu-varanasi' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '666bdb67-2e4e-4b52-a987-37629968614f', 1, o.id, o.name, 'indian-institute-of-technology-palakkad-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Kanjikode', 'Palakkad', 'Kerala', 'info@iitpkd.ac.in', 'https://iitpkd.ac.in/', '+91-491-209-2013, +91-491-209-2001', '678623' FROM organisations o
WHERE o.slug = 'indian-institute-of-technology-palakkad' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '666bdb67-2e4e-4b52-a987-37629968614f' OR c.slug = 'indian-institute-of-technology-palakkad-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nls.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.nls.ac.in/admissions/', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 1988),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Sudhir Krishnaswamy', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'national-law-school-of-india-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '24bd2ff2-915c-466b-a6cf-59f82343a7d9', 1, o.id, o.name, 'national-law-school-of-india-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Gnana Bharathi Main Road, Opp NAAC, Teachers Colony, Nagarabhavi', 'Bengaluru', 'Karnataka', 'https://www.nls.ac.in/', '+91-80-2301-0000, +91-80-2321-3160, +91-80-2316-0533', '560072' FROM organisations o
WHERE o.slug = 'national-law-school-of-india-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '24bd2ff2-915c-466b-a6cf-59f82343a7d9' OR c.slug = 'national-law-school-of-india-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nalsar.ac.in/', official_website),
    established_year = COALESCE(NULLIF(established_year, 0), 1998),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Srikrishna Deva Rao', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'nalsar-university-of-law' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT '323e20c4-df82-4fa7-a3b1-fb58bb5f4888', 1, o.id, o.name, 'nalsar-university-of-law-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Justice City, Shamirpet', 'Hyderabad', 'Telangana', 'registrar@nalsar.ac.in', 'https://nalsar.ac.in/', '+91-40-2349-8104', '500101', 50 FROM organisations o
WHERE o.slug = 'nalsar-university-of-law' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '323e20c4-df82-4fa7-a3b1-fb58bb5f4888' OR c.slug = 'nalsar-university-of-law-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nliu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nliu.ac.in/admissions/', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 1997),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) S. Surya Prakash', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'national-law-institute-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT '197403eb-629e-4338-ad79-b85b5d11e779', 1, o.id, o.name, 'national-law-institute-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Kerwa Dam Road', 'Bhopal', 'Madhya Pradesh', 'https://nliu.ac.in/', '+91-755-2696965, +91-755-2696970', '462044' FROM organisations o
WHERE o.slug = 'national-law-institute-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '197403eb-629e-4338-ad79-b85b5d11e779' OR c.slug = 'national-law-institute-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nujs.edu/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.nujs.edu/home/admissions/admission-2026/', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 1999),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Nandimath Omprakash V.', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'the-west-bengal-national-university-of-juridical-sciences' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, campus_contact_numbers, pincode)
SELECT 'f7040e46-ad77-4d5e-a056-79d7650d05fe', 1, o.id, o.name, 'the-west-bengal-national-university-of-juridical-sciences-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Dr. Ambedkar Bhavan, 12, LB Block, Sector III, Salt Lake City', 'Kolkata', 'West Bengal', 'https://www.nujs.edu/', '+91-33-2569-4700', '700106' FROM organisations o
WHERE o.slug = 'the-west-bengal-national-university-of-juridical-sciences' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'f7040e46-ad77-4d5e-a056-79d7650d05fe' OR c.slug = 'the-west-bengal-national-university-of-juridical-sciences-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://nlujodhpur.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nlujodhpur.ac.in/university/admission-policy', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 1999),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Harpreet Kaur', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'national-law-university-jodhpur' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'e89510bc-3fc6-422a-a9b2-f6a7847f04a8', 1, o.id, o.name, 'national-law-university-jodhpur-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'NH-62, Nagour Road, Mandore', 'Jodhpur', 'Rajasthan', 'nlu-jod-rj@nic.in', 'https://nlujodhpur.ac.in/', '+91-291-2577530, +91-291-2577526', '342304' FROM organisations o
WHERE o.slug = 'national-law-university-jodhpur' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'e89510bc-3fc6-422a-a9b2-f6a7847f04a8' OR c.slug = 'national-law-university-jodhpur-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://hnlu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://hnlu.ac.in/admission-2026/', admission_portal_url),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. V.C. Vivekanandan', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'hidayatullah-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, campus_area_acres, full_address, pincode, state)
SELECT 'df4258a7-bbd0-43c9-ae6c-afaf085839b6', 1, o.id, o.name, 'hidayatullah-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'https://hnlu.ac.in/', 66, 'Nava Raipur Atal Nagar, RaipurChattisgarh-493661', '492002', 'Chhattisgarh' FROM organisations o
WHERE o.slug = 'hidayatullah-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'df4258a7-bbd0-43c9-ae6c-afaf085839b6' OR c.slug = 'hidayatullah-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.gnlu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://gnlu.ac.in/GNLU/Admissions', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2003),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) S. Shanthakumar', director_name),
    updated_at = NOW()
WHERE slug = 'gujarat-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode, campus_area_acres)
SELECT 'a2830de5-6b67-4b6a-afc0-40e088ee4fa9', 1, o.id, o.name, 'gujarat-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Attalika Avenue, Knowledge Corridor, Koba', 'Gandhinagar', 'Gujarat', 'contact@gnlu.ac.in', 'https://www.gnlu.ac.in/', '+91-79-2327-6611, +91-79-2327-6612', '382426', 50 FROM organisations o
WHERE o.slug = 'gujarat-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'a2830de5-6b67-4b6a-afc0-40e088ee4fa9' OR c.slug = 'gujarat-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.gnlus.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.gnlus.ac.in/admissions/', admission_portal_url),
    director_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) S. Shanthakumar', director_name),
    updated_at = NOW()
WHERE slug = 'gujarat-national-law-university-silvassa-campus' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '4ddf4643-3b2e-41f8-a078-d30a18aa553f', 1, o.id, o.name, 'gujarat-national-law-university-silvassa-campus-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Sachivalaya, Secretariat Building, Amli', 'Silvassa', 'Dadra & Nagar Haveli', 'contact@gnlus.ac.in', 'https://www.gnlus.ac.in/', '+91-260-2975500', '396230' FROM organisations o
WHERE o.slug = 'gujarat-national-law-university-silvassa-campus' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '4ddf4643-3b2e-41f8-a078-d30a18aa553f' OR c.slug = 'gujarat-national-law-university-silvassa-campus-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.rmlnlu.ac.in/', official_website),
    updated_at = NOW()
WHERE slug = 'dr-ram-manohar-lohiya-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '83c8659d-06bd-4929-a7c1-f0e965bce31e', 1, o.id, o.name, 'dr-ram-manohar-lohiya-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Sec-D1, LDA Colony, Kanpur Road Scheme', 'Lucknow', 'Uttar Pradesh', 'registrar@rmlnlu.ac.in', 'https://www.rmlnlu.ac.in/', '+91-522-2425902, +91-522-2425903', '226012' FROM organisations o
WHERE o.slug = 'dr-ram-manohar-lohiya-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '83c8659d-06bd-4929-a7c1-f0e965bce31e' OR c.slug = 'dr-ram-manohar-lohiya-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.rgnul.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.rgnul.ac.in/clat-admission', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2006),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Jai S. Singh', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'rajiv-gandhi-national-university-of-law' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT 'cafa5dbb-16dd-4224-accb-84580bcf81fa', 1, o.id, o.name, 'rajiv-gandhi-national-university-of-law-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Sidhuwal - Bhadson Road', 'Patiala', 'Punjab', 'info@rgnul.ac.in', 'https://www.rgnul.ac.in/', '+91-175-2391600, +91-175-2391601', '147006' FROM organisations o
WHERE o.slug = 'rajiv-gandhi-national-university-of-law' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'cafa5dbb-16dd-4224-accb-84580bcf81fa' OR c.slug = 'rajiv-gandhi-national-university-of-law-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.cnlu.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://www.cnlu.ac.in/admissions/', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2006),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. (Dr.) Faizan Mustafa', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'chanakya-national-law-university' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_website, pincode)
SELECT 'c0121acc-1bcf-4788-a1eb-35f59ae13940', 1, o.id, o.name, 'chanakya-national-law-university-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Near Jakkanpur Police Station, Nyaya Nagar, Mithapur', 'Patna', 'Bihar', 'https://www.cnlu.ac.in/', '800001' FROM organisations o
WHERE o.slug = 'chanakya-national-law-university' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = 'c0121acc-1bcf-4788-a1eb-35f59ae13940' OR c.slug = 'chanakya-national-law-university-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'http://www.nuals.ac.in', official_website),
    updated_at = NOW()
WHERE slug = 'the-national-university-of-advanced-legal-studies' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, campus_website, full_address, pincode, state)
SELECT '1726f070-bbac-4fb1-a846-9b7faeea1c70', 1, o.id, o.name, 'the-national-university-of-advanced-legal-studies-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'http://www.nuals.ac.in', 'HMT Colony P.O., Kalamassery, KochiKochi-682017, Kerala', '683503', 'Kerala' FROM organisations o
WHERE o.slug = 'the-national-university-of-advanced-legal-studies' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '1726f070-bbac-4fb1-a846-9b7faeea1c70' OR c.slug = 'the-national-university-of-advanced-legal-studies-main-campus');
UPDATE organisations SET official_website = IF(TRIM(COALESCE(official_website, '')) = '', 'https://www.nluo.ac.in/', official_website),
    admission_portal_url = IF(TRIM(COALESCE(admission_portal_url, '')) = '', 'https://nluo.ac.in/admission-cell/', admission_portal_url),
    established_year = COALESCE(NULLIF(established_year, 0), 2008),
    vice_chancellor_name = IF(TRIM(COALESCE(vice_chancellor_name, '')) = '' AND TRIM(COALESCE(director_name, '')) = '', 'Prof. Ved Kumari', vice_chancellor_name),
    updated_at = NOW()
WHERE slug = 'national-law-university-odisha' AND organisation_type_id IN (1, 2);
INSERT INTO campuses (id, sort_order, organisation_id, campus_name, slug, campus_type, campus_role, country, status, created_at, updated_at, full_address, city, state, campus_email, campus_website, campus_contact_numbers, pincode)
SELECT '6615100c-5632-4c07-ab02-8a913c72048a', 1, o.id, o.name, 'national-law-university-odisha-main-campus', 'Main', 'main', 'India', 1, NOW(), NOW(), 'Naraj Road, Sector-13, CDA', 'Cuttack', 'Odisha', 'registrar@nluo.ac.in', 'https://www.nluo.ac.in/', '+91-671-2338018', '753015' FROM organisations o
WHERE o.slug = 'national-law-university-odisha' AND o.organisation_type_id IN (1, 2)
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND COALESCE(c.campus_role, '') <> 'study_centre')
  AND NOT EXISTS (SELECT 1 FROM campuses c WHERE c.id = '6615100c-5632-4c07-ab02-8a913c72048a' OR c.slug = 'national-law-university-odisha-main-campus');
COMMIT;
-- Check: how many active universities / colleges now have each item
SELECT COUNT(*) institutes, SUM(TRIM(COALESCE(official_website, '')) <> '') website, SUM(TRIM(COALESCE(admission_portal_url, '')) <> '') admission_portal,
    SUM(TRIM(COALESCE(university_type, '')) <> '') type, SUM(TRIM(COALESCE(ownership_type, '')) <> '') ownership, SUM(established_year > 0) established,
    SUM(TRIM(COALESCE(vice_chancellor_name, '')) <> '' OR TRIM(COALESCE(director_name, '')) <> '') head, SUM(TRIM(COALESCE(about_university, '')) <> '' OR TRIM(COALESCE(about_organisation, '')) <> '') about,
    SUM(EXISTS (SELECT 1 FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre')) with_campus
    FROM organisations o WHERE o.status = 1 AND o.organisation_type_id IN (1, 2);
