-- Online admission partners: all 38 universities of the partner sheet + their missing online programmes (15 Nov 2026).
-- Built by database/online_partners/build_online_partner_sql.php from the universities' own online portals (research/out_*.json).
-- Online programmes have no campus and no department (campus_id / department_id NULL). Safe to import twice.
-- Import AFTER db_changes_2026_11_15_online_partners.sql (row 26, the is_online_partner column) and AFTER uploading the logo files.
SET NAMES utf8mb4;

-- 1. D. Y. Patil University, Navi Mumbai (online only)
INSERT INTO organisations (name, slug, organisation_type_id, status, is_online_partner, short_name, established_year, university_type, ownership_type, head_office_location, official_website, about_university, logo_url, created_at, updated_at)
SELECT 'D. Y. Patil University, Navi Mumbai', 'dy-patil-university-navi-mumbai', 1, 1, 1, 'DYPU Navi Mumbai', NULL, 'Deemed', 'Private', 'Navi Mumbai, Maharashtra', 'https://dypatil.edu/', '<p>D. Y. Patil University, Navi Mumbai is a deemed-to-be university founded by the philanthropist and educationist Dr. D. Y. Patil, now led by President Dr. Vijay D. Patil. Its School of Online Learning offers UGC-DEB entitled online BBA, BCA, MBA and MCA programmes with live lectures, recorded sessions, e-learning content and a digital library. Exams are computer-based at designated centres across India, and its portal says corporate partners such as Marriott, IBM and Genpact take part in its programmes.</p>', 'media/universities/logo_dypu_navi_mumbai_2ec5c25c.png', NOW(), NOW()
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM organisations WHERE slug = 'dy-patil-university-navi-mumbai');

-- 2. every sheet university is an online admission partner and shown on the site (11 were switched off)
UPDATE organisations SET is_online_partner = 1, status = 1 WHERE organisation_type_id = 1 AND slug IN ('graphic-era', 'jagannath-university', 'chandigarh-university', 'amity-university', 'sharda-university', 'uttaranchal-university', 'kurukshetra-university', 'lovely-professional-university', 'university-of-petroleum-and-energy-studies', 'dy-patil-university-pune', 'ajeenkya-dy-patil-university', 'vivekananda-global-university', 'gla-university', 'sikkim-manipal-university', 'manipal-university-jaipur', 'amrita-vishwa-vidyapeetham', 'shoolini-university', 'andhra-university', 'nmims-deemed-to-be-university', 'dy-patil-university-navi-mumbai', 'parul-university', 'op-jindal-university', 'assam-down-town-university', 'alliance-university', 'christt', 'bennett-university', 'vellore-institute-of-technology', 'jain-university', 'bharathidasan-university', 'vignan-university', 'vistas-university', 'central-university-of-tamil-nadu', 'kalasalingam-academy-of-research-and-education', 'mohan-babu-university', 'northcap-university', 'jayee-institute-of-information-technology', 'sgt-university');
UPDATE organisations SET name = 'Uttaranchal University' WHERE slug = 'uttaranchal-university' AND BINARY name = 'Uttaranchal university';
UPDATE organisations SET name = 'Shoolini University' WHERE slug = 'shoolini-university' AND BINARY name = 'Shoolini university';
UPDATE organisations SET name = 'Chandigarh University' WHERE slug = 'chandigarh-university' AND BINARY name = 'Chandigarh university';
UPDATE organisations SET name = 'O.P. Jindal Global University' WHERE slug = 'op-jindal-university' AND BINARY name = 'OP Jindal university';
UPDATE organisations SET official_website = 'https://www.jagannathuniversity.org/' WHERE slug = 'jagannath-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.sharda.ac.in/' WHERE slug = 'sharda-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.uudoon.in/' WHERE slug = 'uttaranchal-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://kuk.ac.in/' WHERE slug = 'kurukshetra-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.lpu.in/' WHERE slug = 'lovely-professional-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://dpu.edu.in/' WHERE slug = 'dy-patil-university-pune' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://adypu.edu.in/' WHERE slug = 'ajeenkya-dy-patil-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.vgu.ac.in/' WHERE slug = 'vivekananda-global-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.gla.ac.in/' WHERE slug = 'gla-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.smu.edu.in/' WHERE slug = 'sikkim-manipal-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://shooliniuniversity.com/' WHERE slug = 'shoolini-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.andhrauniversity.edu.in/' WHERE slug = 'andhra-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://nmims.edu/' WHERE slug = 'nmims-deemed-to-be-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://adtu.in/' WHERE slug = 'assam-down-town-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.bennett.edu.in/' WHERE slug = 'bennett-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://vit.ac.in/' WHERE slug = 'vellore-institute-of-technology' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://vignanonline.com/' WHERE slug = 'vignan-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.amity.edu/' WHERE slug = 'amity-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://jgu.edu.in/' WHERE slug = 'op-jindal-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://cutn.ac.in/' WHERE slug = 'central-university-of-tamil-nadu' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://vistas.ac.in/' WHERE slug = 'vistas-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.kalasalingam.ac.in/' WHERE slug = 'kalasalingam-academy-of-research-and-education' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.mbu.asia/' WHERE slug = 'mohan-babu-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.ncuindia.edu/' WHERE slug = 'northcap-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://www.jiit.ac.in/' WHERE slug = 'jayee-institute-of-information-technology' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET official_website = 'https://sgtuniversity.ac.in/' WHERE slug = 'sgt-university' AND (official_website IS NULL OR official_website = '');
UPDATE organisations SET logo_url = 'media/universities/logo_241_9f88aa56.png' WHERE slug = 'bennett-university' AND (logo_url IS NULL OR logo_url = '');
UPDATE organisations SET logo_url = 'media/universities/logo_243_aa24b1a8.png' WHERE slug = 'vistas-university' AND (logo_url IS NULL OR logo_url = '');
UPDATE organisations SET logo_url = 'media/universities/logo_244_c3ad5cde.png' WHERE slug = 'mohan-babu-university' AND (logo_url IS NULL OR logo_url = '');
UPDATE organisations SET logo_url = 'media/universities/logo_245_fb707317.png' WHERE slug = 'northcap-university' AND (logo_url IS NULL OR logo_url = '');
UPDATE organisations SET logo_url = 'media/universities/logo_246_ca97d4d4.png' WHERE slug = 'jayee-institute-of-information-technology' AND (logo_url IS NULL OR logo_url = '');
UPDATE organisations SET logo_url = 'media/universities/logo_247_05db28cc.png' WHERE slug = 'sgt-university' AND (logo_url IS NULL OR logo_url = '');

-- 3. course pages the new programmes need (hidden from the course listing until they get their own guide)

-- 4. online programmes (no campus, no department); skipped when the university already has this course online
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.jagannathuniversity.org/faculties/management/bachelor-of-business-administration', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'jagannath-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.jagannathuniversity.org/faculties/management/bachelor-of-commerce', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'b-com' WHERE o.slug = 'jagannath-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.jagannathuniversity.org/faculties/management/ba-journalism-and-mass-communication', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'ba-in-journalism-and-mass-communication' WHERE o.slug = 'jagannath-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.jagannathuniversity.org/faculties/management/master-of-business-administration', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'jagannath-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.jagannathuniversity.org/faculties/management/ma-journalism-and-mass-communication', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'ma-journalism-and-mass-communication' WHERE o.slug = 'jagannath-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', NULL, '<p>Fee not published on programme page</p>', '<p>Class 12 pass.</p>', 'https://shardaonline.ai/programs/sharda/bba/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'sharda-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', NULL, '<p>Fee not published on programme page</p>', '<p>Class 12 pass.</p>', 'https://shardaonline.ai/programs/sharda/bca/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'sharda-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', NULL, '<p>Fee not published on programme page</p>', '<p>Graduation (bachelor&apos;s degree).</p>', 'https://shardaonline.ai/programs/sharda/mba/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'sharda-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', NULL, '<p>Fee not published on programme page</p>', '<p>BCA / B.Sc. (Computer Science) or equivalent.</p>', 'https://shardaonline.ai/programs/sharda/mca/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'sharda-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 120000, '<p>Total Program Fee INR 1,20,000 (INR 1,08,000 after 10% early-bird scholarship); Semester fee INR 20,000 (INR 18,000); includes exam fee of Rs. 2,500 per semester</p>', '<p>10+2 pass from a recognised board.</p>', 'https://www.onlineuu.in/bca.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'uttaranchal-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 60000, '<p>Lumpsum Rs 60,000; or Rs 15,000 per semester (incl. non-refundable registration fee of Rs 1,000 in sem 1)</p>', '<p>B.Com graduate, or graduate in any discipline with economics and/or mathematics, from a recognised university.</p>', 'https://www.kukonline.ac.in/online-mcom', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'm-com' WHERE o.slug = 'kurukshetra-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 125000, '<p>3 yrs: Rs 1,25,000 total; 4 yrs (Hons): Rs 1,65,400</p>', '<p>10+2 or equivalent from a recognised board in any stream (commerce, science, arts).</p>', 'https://www.dypatilonline.com/fee-structure.aspx', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'dy-patil-university-pune'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 128004, '<p>₹21,334 per semester x 6; exam fee ₹3,000 per semester; one-time application fee ₹1,500; site total payable ₹1,47,504</p>', '<p>Any qualifying examination (10+2) with at least 50% marks (45% for reserved categories).</p>', 'https://adypuonline.com/bba.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'ajeenkya-dy-patil-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 128004, '<p>₹21,334 per semester x 6; exam fee ₹3,000 per semester; one-time application fee ₹1,500; site total payable ₹1,47,504</p>', '<p>Students from any stream with at least 50% marks (45% for reserved categories).</p>', 'https://adypuonline.com/bca.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'ajeenkya-dy-patil-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 170000, '<p>₹42,500 per semester x 4; exam fee ₹3,000 per semester; one-time application fee ₹1,500; site total payable ₹1,83,500</p>', '<p>Bachelor&apos;s degree with at least 50% marks (45% for reserved categories).</p>', 'https://adypuonline.com/mba.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'ajeenkya-dy-patil-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 138000, '<p>₹34,500 per semester x 4; exam fee ₹3,000 per semester; one-time application fee ₹1,500; site total payable ₹1,51,500</p>', '<p>BCA or a bachelor&apos;s in computer science/engineering or equivalent; or B.Sc/B.Com/BA with mathematics at 10+2 or graduation (bridge courses may apply); at least 50% marks (45% reserved).</p>', 'https://adypuonline.com/mca.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'ajeenkya-dy-patil-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 132000, '<p>₹22,000 per semester; registration fee ₹1,000; total programme cost ₹1,32,000 (page also shows list-price total ₹1,12,200)</p>', '<p>Pass in 10+2 in any stream from a recognised board; no entrance exam or age limit.</p>', 'https://onlinevgu.com/programs/online-bca', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'vivekananda-global-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 88500, '<p>Per semester ₹14,750; per year ₹29,500; total course fee (3 years) ₹88,500; registration ₹500 and alumni fee ₹1,800 one-time; exam fee ₹1,500 per semester</p>', '<p>10+2 or equivalent from a recognised board in any stream.</p>', 'https://glaonline.com/admission/fee-structure', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'gla-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 60000, '<p>Per semester ₹10,000; per year ₹20,000; total course fee (3 years) ₹60,000; registration ₹500 and alumni fee ₹1,800 one-time; exam fee ₹1,500 per semester</p>', '<p>10+2 or equivalent from a recognised board in any stream.</p>', 'https://glaonline.com/admission/fee-structure', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bcom-hons' WHERE o.slug = 'gla-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.smu.edu.in/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'sikkim-manipal-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://shoolini.online/bajmc.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'ba-in-journalism-and-mass-communication' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 135000, '<p>Regular fee ₹1,35,000; scholarship ₹20,000; fee after scholarship ₹1,15,000 (₹16,292 per semester); application fee ₹500</p>', '<p>10+2 in any discipline with at least 40% marks.</p>', 'https://shoolini.online/bba.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 135000, '<p>Regular fee ₹1,35,000; scholarship ₹20,000; fee after scholarship ₹1,15,000; application fee ₹500</p>', '<p>10+2 in any discipline with at least 40% marks.</p>', 'https://shoolini.online/bca.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 120000, '<p>Regular fee ₹1,20,000; scholarship ₹30,000; fee after scholarship ₹90,000; application fee ₹500</p>', '<p>10+2 in any discipline with at least 40% marks.</p>', 'https://shoolini.online/bcom.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bcom-hons' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 200000, '<p>Regular fee ₹2,00,000; scholarship ₹42,000; fee after scholarship ₹1,58,000 (₹33,575 per semester); application fee ₹500</p>', '<p>Bachelor&apos;s degree with at least 50% marks (45% for reserved categories).</p>', 'https://shoolini.online/mba.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 200000, '<p>Regular fee ₹2,00,000; scholarship ₹50,000; fee after scholarship ₹1,50,000; application fee ₹500</p>', '<p>Bachelor&apos;s degree in any discipline with at least 50% marks (bridge course if no maths background).</p>', 'https://shoolini.online/mca.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 57200, '<p>Programme fee ₹14,300 per semester x 4 = ₹57,200; registration ₹1,000; exam fee ₹1,000 per semester</p>', '<p>Any 3-year bachelor&apos;s degree (with 10+2) with at least 50% marks (45% for reserved categories).</p>', 'https://onlineausde.andhrauniversity.edu.in/programme-detail/mba', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'andhra-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 71200, '<p>Programme fee ₹17,800 per semester x 4 = ₹71,200; application fee ₹1,000; exam fee ₹1,000 per semester</p>', '<p>BCA or bachelor&apos;s in computer science/engineering, or B.Sc/B.Com/BA with mathematics at 10+2 or graduation (bridge courses); at least 50% marks (45% reserved).</p>', 'https://onlineausde.andhrauniversity.edu.in/programme-detail/mca', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'andhra-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 52500, '<p>₹26,250 per year x 2 = ₹52,500; registration/exam fees extra; one section shows total programme fee ₹57,500</p>', '<p>Any bachelor&apos;s degree with 10+2 (APOSS, NIOS, ITI 2-year holders eligible).</p>', 'https://onlineausde.andhrauniversity.edu.in/programme-detail/ma-sociology', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'ma-in-sociology' WHERE o.slug = 'andhra-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 99000, '<p>INR 99,000 (entire programme) or INR 33,000 per year; Registration fee INR 1,100</p>', '<p>Passed 10+2 (HSC) in any stream from a recognised board with at least 35% marks.</p>', 'https://dypatiluniversityonline.com/general-faqs', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'dy-patil-university-navi-mumbai'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 132000, '<p>Full fee INR 1,32,000 (Indian students); or INR 44,000 per year (3 instalments) or INR 22,000 per semester (6 instalments); admission processing fee INR 1,100</p>', '<p>12th (any stream) with 40%+, or a 3-year polytechnic diploma with 50%+, from a recognised board.</p>', 'https://dypatiluniversityonline.com/bca-overview', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'dy-patil-university-navi-mumbai'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', NULL, '<p>Not published on the website (only a registration fee of INR 1,500 for master&apos;s programmes is mentioned in the cancellation policy)</p>', '<p>Bachelor&apos;s degree (3 or 4 years) from a recognised university; sessions start January and July.</p>', 'https://dypatiluniversityonline.com/mba-programs', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'dy-patil-university-navi-mumbai'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 140000, '<p>Full fee INR 1,40,000 (Indian students); or INR 70,000 per year (2 instalments) or INR 35,000 per semester (4 instalments); admission processing fee INR 1,500</p>', '<p>BCA / bachelor&apos;s in Computer Science, Engineering, B.Sc. or equivalent with Mathematics at 10+2 or graduation level, minimum 40% marks.</p>', 'https://dypatiluniversityonline.com/mca-overview', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'dy-patil-university-navi-mumbai'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 80000, '<p>Fee (Lump Sum) 80,000; EMI options available</p>', '<p>Passed 12th (any stream: Arts, Science or Commerce) from a recognised board; no age limit.</p>', 'https://paruluniversity.online/undergraduate/online-bca-program/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'parul-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 90000, '<p>Total course fee 90,000 (inclusive of all charges): INR 15,000 per semester x 6; application fee INR 1,000</p>', '<p>12th pass in any stream.</p>', 'https://adtuonline.in/bba.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'assam-down-town-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 90000, '<p>Total course fee 90,000 (inclusive of all charges): INR 15,000 per semester x 6; application fee INR 1,000</p>', '<p>12th pass in any stream.</p>', 'https://adtuonline.in/bca.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'assam-down-town-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 100000, '<p>Total course fee 1,00,000 one-time at admission (inclusive of all charges); application fee INR 1,000</p>', '<p>Bachelor&apos;s degree with at least 50% marks from a recognised university; 5% relaxation for reserved categories.</p>', 'https://adtuonline.in/mba.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'assam-down-town-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 90000, '<p>Total course fee 90,000 (inclusive of all charges): INR 22,500 per semester x 4; application fee INR 1,000</p>', '<p>Bachelor&apos;s degree from a recognised university.</p>', 'https://adtuonline.in/mca.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'assam-down-town-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 150000, '<p>Rs 25,000 / semester; 6 semesters</p>', '<p>Class XII with at least 50% marks.</p>', 'https://www.bennettonline.com/program/bba/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'bennett-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 210000, '<p>Rs 52,500 / semester; 4 semesters</p>', '<p>Graduate with at least 50% marks.</p>', 'https://www.bennettonline.com/program/mba/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'bennett-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '24 Months', 180000, '<p>Programme fee Rs 1,80,000; application fee Rs 1,200; Rs 10,000 payable at registration</p>', '<p>Graduate with at least 50% marks.</p>', 'https://programmes.vitonline.in/master-of-business-administration', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'vellore-institute-of-technology'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '24 Months', 160000, '<p>Programme fee Rs 1,60,000; application fee Rs 1,200; Rs 10,000 payable at registration</p>', '<p>Graduate with 50% marks and Mathematics at 10+2.</p>', 'https://programmes.vitonline.in/master-of-computer-application', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'vellore-institute-of-technology'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 120000, '<p>Total Fee Plan Rs 1,20,000 (Rs 20,000 per semester / Rs 40,000 per year); university registration Rs 1,000 and exam fee Rs 4,000 per year extra</p>', '<p>10+2 from a recognised board (State Board, CBSE, NIOS, IGCSE, IB, ICSE) with at least 50% aggregate.</p>', 'https://vignanonline.com/online-bba/marketing-and-analytics', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'vignan-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 120000, '<p>Total Fee Plan Rs 1,20,000 (Rs 20,000 per semester / Rs 40,000 per year); registration Rs 1,000 and exam fee Rs 4,000 per year extra</p>', '<p>10+2 recognised by State/Central Government with at least 50% aggregate.</p>', 'https://vignanonline.com/online-mca/data-science', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'vignan-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 110000, '<p>Total Fee Plan Rs 1,10,000 (Rs 27,500 per semester / Rs 55,000 per year); registration Rs 1,000 and exam fee Rs 4,000 per year extra</p>', '<p>Undergraduate degree of at least 3 years in any stream from a UGC-recognised university with at least 50% aggregate.</p>', 'https://vignanonline.com/online-mba/finance', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'vignan-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 110000, '<p>Total Fee Plan Rs 1,10,000 (Rs 27,500 per semester / Rs 55,000 per year); registration Rs 1,000 and exam fee Rs 4,000 per year extra</p>', '<p>Undergraduate degree of at least 3 years from a UGC-recognised university with at least 50% aggregate.</p>', 'https://vignanonline.com/online-mca/computer-science-and-it', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'vignan-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 95500, '<p>Program fees: Rs 16,500 per semester*; Rs 32,500 per year*; Rs 95,500 total (lumpsum) (Indian fees tab)</p>', '<p>10+2 or equivalent in any stream from a recognised board.</p>', 'https://www.vistasonlineedu.in/online-bba', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'vistas-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 123000, '<p>Program fees: Rs 32,500 per semester*; Rs 62,000 per year*; Rs 1,23,000 total (lumpsum)</p>', '<p>Bachelor&apos;s degree in any discipline from a recognised university.</p>', 'https://www.vistasonlineedu.in/online-mba', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'vistas-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.kalasalingam.ac.in/programs/bca/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'kalasalingam-academy-of-research-and-education'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.kalasalingam.ac.in/programs/bba/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'kalasalingam-academy-of-research-and-education'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.kalasalingam.ac.in/programs/b-com/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'b-com' WHERE o.slug = 'kalasalingam-academy-of-research-and-education'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.kalasalingam.ac.in/programs/mba/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'kalasalingam-academy-of-research-and-education'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.kalasalingam.ac.in/program-offer/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'msc-data-science' WHERE o.slug = 'kalasalingam-academy-of-research-and-education'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.kalasalingam.ac.in/programs/mca/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'kalasalingam-academy-of-research-and-education'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', c.duration, NULL, NULL, NULL, 'https://www.kalasalingam.ac.in/programs/ma-english/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'ma-in-english' WHERE o.slug = 'kalasalingam-academy-of-research-and-education'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', NULL, NULL, NULL, 'https://mbuonline.asia/online-bcom.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bcom-computer-applications' WHERE o.slug = 'mohan-babu-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 48000, '<p>Rs 16,000 per year x 3; Total fees = Rs 48,000/- (excluding exam fee Rs 150 per course; 3% yearly increase applies)</p>', '<p>10+2 with minimum 40% marks; minimum age 17 as on 30.06.2026.</p>', 'https://www.ncuonline.edu.in/programme/b-com/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'b-com' WHERE o.slug = 'northcap-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 72000, '<p>Rs 24,000 per year x 3; Total fees = Rs 72,000/- (excluding exam fee Rs 150 per course; 3% yearly increase applies)</p>', '<p>10+2 with minimum 40% marks; minimum age 17 as on 30.06.2026. Electives in Marketing, Finance, HR.</p>', 'https://www.ncuonline.edu.in/programme/bba/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'northcap-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 139000, '<p>Achieve Your BBA Degree in Just Rs 1,39,000/-</p>', '<p>10+2 passed in all subjects with at least 40% marks.</p>', 'https://www.jiitonline.com/academics/online-bba-programs/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'jayee-institute-of-information-technology'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 175000, '<p>The programme fee is Rs 1,75,000 (Complete Tuition Fee)</p>', '<p>Bachelor&apos;s degree (minimum 3 years) from a recognised institution with at least 40% aggregate and all subjects cleared.</p>', 'https://www.jiitonline.com/academics/online-mba-programs/', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'jayee-institute-of-information-technology'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 138000, '<p>Rs 23,000 per semester</p>', '<p>10+2 from a recognised board.</p>', 'https://sgtonline.in/bba.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-bachelor-of-business-administration' WHERE o.slug = 'sgt-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 138000, '<p>Rs 23,000 per semester</p>', '<p>12th pass.</p>', 'https://sgtonline.in/bca.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bca-bachelor-of-computer-applications' WHERE o.slug = 'sgt-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '3 Years', 123000, '<p>Rs 20,500 per semester</p>', '<p>12th pass (the page&apos;s FAQ wrongly mentions a bachelor&apos;s degree with Mathematics; the programme header says 12th pass).</p>', 'https://sgtonline.in/bcom.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'b-com' WHERE o.slug = 'sgt-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 140000, '<p>Rs 35,000 per semester</p>', '<p>Any graduation.</p>', 'https://sgtonline.in/mba.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-business-administration' WHERE o.slug = 'sgt-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 140000, '<p>Rs 35,000 per semester</p>', '<p>Any graduation.</p>', 'https://sgtonline.in/mca.html', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'master-of-computer-applications-mca' WHERE o.slug = 'sgt-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 84000, '<p>MA English Literature: regular ₹84,000, scholarship ₹24,000, payable ₹60,000. MAJMC: regular ₹1,33,333, scholarship ₹53,333, payable ₹80,000</p>', '<p>Bachelor&apos;s degree in any discipline with at least 40% marks.</p>', 'https://shoolini.online/ma_eng.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'ma-in-english' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '2 Years', 133333, '<p>MA English Literature: regular ₹84,000, scholarship ₹24,000, payable ₹60,000. MAJMC: regular ₹1,33,333, scholarship ₹53,333, payable ₹80,000</p>', '<p>Bachelor&apos;s degree in any discipline with at least 40% marks.</p>', 'https://shoolini.online/majmc.php', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'ma-journalism-and-mass-communication' WHERE o.slug = 'shoolini-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '24 Months', 275000, '<p>INR 2,75,000 listed (page shows one-time payment price Rs 2,53,000; annual Rs 1,37,500; EMI from Rs 10,885/month)</p>', '<p>The page lists only school certificates (10th, 12th) and AIU equivalence for foreign qualifications; a bachelor&apos;s degree is the expected entry for this master&apos;s programme but is not spelled out.</p>', 'https://amityonline.com/msc-in-data-science', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'msc-data-science' WHERE o.slug = 'amity-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');
INSERT INTO organisation_courses (organisation_id, campus_id, department_id, course_id, mode, duration, total_fees, fees_structure, eligibility, program_url, status, sort_order, created_at, updated_at)
SELECT o.id, NULL, NULL, c.id, 'Online', '36 Months', 250000, '<p>INR 2,50,000 listed (one-time payment Rs 2,20,000; annual Rs 83,340 listed; EMI from Rs 9,896/month)</p>', '<p>12th class pass (12 years of formal schooling) from a recognised board.</p>', 'https://amityonline.com/bba-data-analytics', 1, 1, NOW(), NOW()
  FROM organisations o JOIN courses c ON c.slug = 'bba-data-analytics' WHERE o.slug = 'amity-university'
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = c.id AND x.mode LIKE '%online%');

SELECT COUNT(*) AS online_partners FROM organisations WHERE is_online_partner = 1;
SELECT COUNT(*) AS online_programmes_no_campus FROM organisation_courses WHERE mode = 'Online' AND campus_id IS NULL AND status = 1;
