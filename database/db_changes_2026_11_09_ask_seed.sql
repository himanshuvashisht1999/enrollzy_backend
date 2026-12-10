-- Ask Enrollzy starter questions and answers (9 Nov 2026), posted as "Enrollzy Counsellor" (admin) and
-- marked "Checked by Enrollzy". 101 questions. Safe to import more than once.
-- Made by database/community/build_ask_seed_sql.php from database/community/ask_enrollzy_seed.php.
SET NAMES utf8mb4;

-- Categories
INSERT INTO community_categories (name, slug, description, created_at, updated_at)
SELECT 'Careers', 'careers', 'Questions about careers: what the work is like and how to get there.', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM community_categories WHERE slug = 'careers');
INSERT INTO community_categories (name, slug, description, created_at, updated_at)
SELECT 'Entrance Exams', 'entrance-exams', 'Entrance exams for college and professional courses.', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM community_categories WHERE slug = 'entrance-exams');
INSERT INTO community_categories (name, slug, description, created_at, updated_at)
SELECT 'School & Olympiads', 'school-olympiads', 'School years: Olympiads, scholarships, school entrance tests, streams and activities.', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM community_categories WHERE slug = 'school-olympiads');
INSERT INTO community_categories (name, slug, description, created_at, updated_at)
SELECT 'College & Courses', 'college-courses', 'Choosing courses and colleges after Class 12 and after graduation.', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM community_categories WHERE slug = 'college-courses');
INSERT INTO community_categories (name, slug, description, created_at, updated_at)
SELECT 'Government Jobs', 'government-jobs', 'Government, defence and public sector jobs.', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM community_categories WHERE slug = 'government-jobs');

-- 1. How do I become a doctor in India? Is NEET UG the only way into MBBS?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a doctor in India? Is NEET UG the only way into MBBS?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 303 MINUTE, NOW() - INTERVAL 303 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a doctor in India? Is NEET UG the only way into MBBS?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'To become a doctor you need an MBBS degree. Take Physics, Chemistry and Biology in Class 11 and 12, then appear for NEET UG, the single national entrance test for MBBS, BDS and AYUSH courses. Your NEET UG rank decides your college through counselling: MCC counselling for All India Quota and deemed universities, and your state\'s counselling for state quota seats. MBBS takes about 5.5 years including a one-year internship. Start NCERT Biology early, practise past NEET papers, and keep a backup plan such as B.Sc Nursing, BPT or Pharmacy.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a doctor in India? Is NEET UG the only way into MBBS?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 2. Is NEET UG required for BDS, BAMS, BHMS and B.Sc Nursing too?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'Is NEET UG required for BDS, BAMS, BHMS and B.Sc Nursing too?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 300 MINUTE, NOW() - INTERVAL 300 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is NEET UG required for BDS, BAMS, BHMS and B.Sc Nursing too?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'NEET UG is required for MBBS, BDS and all AYUSH courses (BAMS, BHMS, BUMS, BSMS). For B.Sc Nursing, many central institutions and several states now admit through NEET UG, while some universities and AIIMS run their own nursing entrance tests. Always check the admission notice of the college or state you are targeting. Even if you are not aiming for MBBS, a decent NEET UG score keeps many medical and allied health options open.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is NEET UG required for BDS, BAMS, BHMS and B.Sc Nursing too?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 3. After MBBS, how do I become a specialist doctor (MD / MS)?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'After MBBS, how do I become a specialist doctor (MD / MS)?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 297 MINUTE, NOW() - INTERVAL 297 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'After MBBS, how do I become a specialist doctor (MD / MS)?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'After MBBS and the compulsory internship, you appear for NEET PG. Your NEET PG rank decides the MD, MS or DNB seat and specialty you can get through counselling. MD and MS courses take 3 years. For super-specialties such as cardiology (DM) or neurosurgery (MCh), you then take NEET SS after your MD or MS. Choose your specialty by interest and work-life balance, not only by rank, because you will practise it for decades.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'After MBBS, how do I become a specialist doctor (MD / MS)?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 4. What is the difference between B.Pharm and D.Pharm, and how do I become a pharmacist?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'What is the difference between B.Pharm and D.Pharm, and how do I become a pharmacist?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 294 MINUTE, NOW() - INTERVAL 294 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the difference between B.Pharm and D.Pharm, and how do I become a pharmacist?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'D.Pharm is a 2-year diploma that lets you register as a pharmacist and run or work in a pharmacy. B.Pharm is a 4-year degree that also opens jobs in pharma companies, research, quality control and drug regulation. Admission is through state CETs, CUET UG or the university\'s own process, with PCB or PCM in Class 12. For M.Pharm, GPAT scores are widely used. Pharm.D is a 6-year clinical pharmacy course if you want to work closely with patients in hospitals.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the difference between B.Pharm and D.Pharm, and how do I become a pharmacist?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 5. How do I become a nurse? Is B.Sc Nursing a good career?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a nurse? Is B.Sc Nursing a good career?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 291 MINUTE, NOW() - INTERVAL 291 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a nurse? Is B.Sc Nursing a good career?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Take PCB in Class 12 (with English), then do B.Sc Nursing (4 years) or GNM (a 3-year diploma). Many institutions admit to B.Sc Nursing through NEET UG, and AIIMS and some universities run their own entrance. B.Sc Nursing gives better growth: hospital nurse, nurse educator, M.Sc Nursing, and jobs abroad after clearing the destination country\'s licensing exam. Demand for trained nurses is strong in India and overseas, so it is a stable career choice.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a nurse? Is B.Sc Nursing a good career?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 6. How do I become a physiotherapist and what is the scope of BPT?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a physiotherapist and what is the scope of BPT?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 288 MINUTE, NOW() - INTERVAL 288 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a physiotherapist and what is the scope of BPT?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Do BPT (Bachelor of Physiotherapy), about 4.5 years including internship, after Class 12 with PCB. Admission is through state CETs, NEET UG at some colleges, or university entrance tests. Physiotherapists work in hospitals, sports teams, rehabilitation centres and their own clinics. An MPT in sports, orthopaedic or neuro physiotherapy helps you specialise and earn more. The field is growing because of sports injuries, ageing and lifestyle problems.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a physiotherapist and what is the scope of BPT?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 7. How do I become a veterinary doctor?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a veterinary doctor?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 285 MINUTE, NOW() - INTERVAL 285 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a veterinary doctor?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'You need a BVSc & AH degree, about 5.5 years including internship, after Class 12 with PCB. A share of seats in veterinary colleges is filled through NEET UG by the Veterinary Council of India, and the rest through state counselling or state entrance tests. Vets work in animal hospitals, dairy and poultry, wildlife, research, the army\'s veterinary corps and state animal husbandry departments, or run their own clinic.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a veterinary doctor?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 8. How can I become a psychologist in India?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How can I become a psychologist in India?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 282 MINUTE, NOW() - INTERVAL 282 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How can I become a psychologist in India?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Start with a BA or B.Sc in Psychology (CUET UG is used by many universities), then an MA or M.Sc in Psychology. Counselling psychologists can practise after a master\'s with supervised training. To become a licensed clinical psychologist you need an M.Phil in Clinical Psychology or the newer professional course recognised by the RCI (Rehabilitation Council of India). CUET PG is used for many master\'s admissions. Schools, hospitals, companies and NGOs all hire psychologists and counsellors.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How can I become a psychologist in India?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 9. What is the difference between JEE Main and JEE Advanced?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'What is the difference between JEE Main and JEE Advanced?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 279 MINUTE, NOW() - INTERVAL 279 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the difference between JEE Main and JEE Advanced?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'JEE Main, conducted by NTA, is for admission to NITs, IIITs and other centrally funded institutes, and many states also use it. It is also the qualifier for JEE Advanced. Only the top candidates in JEE Main (about 2.5 lakh) can take JEE Advanced, which is conducted by the IITs and is the only way into IIT B.Tech programmes. JEE Advanced is tougher and tests deeper concepts. Prepare for both together: strong NCERT plus problem practice serves both.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the difference between JEE Main and JEE Advanced?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 10. How do I become an engineer? Which exams should I take after PCM?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become an engineer? Which exams should I take after PCM?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 276 MINUTE, NOW() - INTERVAL 276 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become an engineer? Which exams should I take after PCM?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'With PCM in Class 12, the main route is B.Tech or BE. Exams to take: JEE Main (NITs, IIITs and many states), JEE Advanced (IITs), BITSAT (BITS Pilani), and your state\'s CET for state colleges. Private universities also run their own tests. Choose the branch by interest: computer science, electronics, mechanical, civil and electrical all have good careers. After B.Tech you can work, take GATE for M.Tech or PSU jobs, or do an MBA.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become an engineer? Which exams should I take after PCM?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 11. Is BITSAT easier than JEE Main, and should I give both?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'Is BITSAT easier than JEE Main, and should I give both?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 273 MINUTE, NOW() - INTERVAL 273 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is BITSAT easier than JEE Main, and should I give both?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'BITSAT is a computer-based test by BITS Pilani for its Pilani, Goa and Hyderabad campuses. It has more questions in less time, so speed matters more than in JEE Main, and it includes English and logical reasoning. Yes, give both: JEE Main opens NITs and IIITs, BITSAT opens BITS, and the syllabus overlaps a lot, so the same preparation works. Practise BITSAT mock tests for speed in the last month.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is BITSAT easier than JEE Main, and should I give both?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 12. How do I become a software developer? Is B.Tech necessary?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a software developer? Is B.Tech necessary?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 270 MINUTE, NOW() - INTERVAL 270 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a software developer? Is B.Tech necessary?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'B.Tech in Computer Science is the most common route, through JEE Main or state CETs. BCA followed by MCA (through NIMCET or university tests) is another good route, and many B.Sc graduates also become developers. Companies care about skills: programming, data structures, projects and internships. Learn one language well (Python, Java or JavaScript), build projects, contribute to GitHub, and do internships. A degree helps for campus placements, but skills get you hired and promoted.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a software developer? Is B.Tech necessary?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 13. How do I become a data scientist or AI engineer?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a data scientist or AI engineer?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 267 MINUTE, NOW() - INTERVAL 267 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a data scientist or AI engineer?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'A strong base in maths, statistics and programming is the key. Common routes: B.Tech in Computer Science or AI & Data Science (through JEE Main or state CETs), or a B.Sc in Statistics, Mathematics or Data Science (through CUET UG). Learn Python, SQL, statistics and machine learning, and build projects with real datasets. For research roles, an M.Tech (through GATE) or a master\'s in data science helps. Data and AI is one of the fastest-growing fields, but it rewards real skills over certificates.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a data scientist or AI engineer?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 14. How do I become an engineer in a PSU like NTPC, ONGC or IOCL after B.Tech?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become an engineer in a PSU like NTPC, ONGC or IOCL after B.Tech?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 264 MINUTE, NOW() - INTERVAL 264 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become an engineer in a PSU like NTPC, ONGC or IOCL after B.Tech?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Most engineering PSUs recruit graduate engineer trainees through GATE scores. Take GATE in your branch, then apply to PSU recruitments that accept GATE (NTPC, IOCL, ONGC, PGCIL, BHEL and others), followed by an interview or group discussion. A few PSUs hold their own exams. PSU jobs offer good pay, job security and benefits. Start GATE preparation in the third year of B.Tech and keep your college marks decent, as some PSUs have minimum percentage rules.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become an engineer in a PSU like NTPC, ONGC or IOCL after B.Tech?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 15. Is GATE useful only for M.Tech, or for jobs too?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'Is GATE useful only for M.Tech, or for jobs too?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 261 MINUTE, NOW() - INTERVAL 261 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is GATE useful only for M.Tech, or for jobs too?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'GATE is useful for both. A good GATE score gets you into M.Tech or MS programmes at IITs, NITs and IISc, often with a monthly stipend. Many PSUs also hire engineers using GATE scores. Some PhD programmes and research positions use it too. The score is valid for three years. If you are unsure between a job and higher studies, GATE keeps both doors open.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is GATE useful only for M.Tech, or for jobs too?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 16. How do I become a scientist at ISRO or DRDO?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a scientist at ISRO or DRDO?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 258 MINUTE, NOW() - INTERVAL 258 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a scientist at ISRO or DRDO?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Scientists at ISRO and DRDO are mostly engineers or science postgraduates. Routes: B.Tech or BE from a good college (JEE Main, JEE Advanced), or B.S/M.S at IISERs (through the IISER Aptitude Test, IAT) and the Indian Institute of Space Science and Technology. ISRO recruits through ISRO ICRB exams and campus selection; DRDO recruits through its own exams and GATE scores. An M.Tech or PhD (GATE helps) improves your chances for research roles.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a scientist at ISRO or DRDO?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 17. What is the IISER Aptitude Test (IAT) and who should take it?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'What is the IISER Aptitude Test (IAT) and who should take it?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 255 MINUTE, NOW() - INTERVAL 255 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the IISER Aptitude Test (IAT) and who should take it?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'IAT is the entrance test for the 5-year BS-MS programmes at the IISERs, and it is also used by some other science institutes. Take it if you love basic sciences (physics, chemistry, biology, mathematics) and are interested in research. You need science in Class 12. IISERs offer strong research exposure, which is a great base for becoming a scientist, a professor, or for higher studies abroad.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the IISER Aptitude Test (IAT) and who should take it?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 18. What is the scope of biotechnology and how do I become a biotechnologist?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'What is the scope of biotechnology and how do I become a biotechnologist?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 252 MINUTE, NOW() - INTERVAL 252 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the scope of biotechnology and how do I become a biotechnologist?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'You can do a B.Tech in Biotechnology (through JEE Main or state CETs) or a B.Sc in Biotechnology (through CUET UG or university tests). For master\'s programmes, GAT-B is used by many biotechnology institutes. Biotechnologists work in pharmaceutical and vaccine companies, research labs, agriculture, food and diagnostics. Research roles usually need an M.Sc or M.Tech and often a PhD. Choose this field if you enjoy biology and lab work.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the scope of biotechnology and how do I become a biotechnologist?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 19. How do I become an agricultural scientist? Is B.Sc Agriculture a good choice?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become an agricultural scientist? Is B.Sc Agriculture a good choice?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 249 MINUTE, NOW() - INTERVAL 249 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become an agricultural scientist? Is B.Sc Agriculture a good choice?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'B.Sc Agriculture (4 years) is a good choice, with admissions through CUET UG (including ICAR seats) and state agriculture university tests, with PCB, PCM or PCMB in Class 12. For a master\'s, the ICAR AIEEA PG route is used. Agricultural scientists work at ICAR institutes, state agriculture departments, seed and fertiliser companies, agri-startups and banks (agriculture officer posts). With food security and agri-tech growing, the scope is good.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become an agricultural scientist? Is B.Sc Agriculture a good choice?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 20. How can I become an architect?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How can I become an architect?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 246 MINUTE, NOW() - INTERVAL 246 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How can I become an architect?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'You need a B.Arch degree (5 years) recognised by the Council of Architecture. Take PCM in Class 12, then appear for NATA (accepted by most architecture colleges) and/or JEE Main Paper 2 (for B.Arch at NITs and other central institutes). Architects design buildings, interiors and cities; you can work with firms, start your own practice, or do M.Arch to specialise. Drawing skills, creativity and an eye for space matter a lot.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How can I become an architect?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 21. How do I become a designer? Which design entrance exams are there?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a designer? Which design entrance exams are there?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 243 MINUTE, NOW() - INTERVAL 243 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a designer? Which design entrance exams are there?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Main design entrance exams: NID DAT (National Institute of Design), NIFT (fashion and related design), UCEED (B.Des at IITs), and CEED for M.Des. Many private universities run their own design tests. Any stream can apply to most design courses. These exams test drawing, creativity, observation and visual thinking, so practise sketching regularly and build a small portfolio. Designers work in product, UX/UI, fashion, communication, interiors and animation.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a designer? Which design entrance exams are there?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 22. How do I become a Chartered Accountant (CA) after Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a Chartered Accountant (CA) after Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 240 MINUTE, NOW() - INTERVAL 240 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a Chartered Accountant (CA) after Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Register with ICAI and take the CA Foundation exam after Class 12; any stream can apply, though commerce helps. Then come CA Intermediate, articleship (practical training with a CA firm) and CA Final. Graduates can enter directly at the Intermediate level under certain conditions. CA is demanding and has a low pass rate, but it is highly respected, with careers in audit, tax, finance and consulting. Consistent study and good articleship make the difference.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a Chartered Accountant (CA) after Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 23. What does a Company Secretary (CS) do, and how do I start?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'What does a Company Secretary (CS) do, and how do I start?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 237 MINUTE, NOW() - INTERVAL 237 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What does a Company Secretary (CS) do, and how do I start?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'A Company Secretary handles company law compliance, board meetings, corporate governance and legal filings. The course is run by ICSI. You start with CSEET (the CS Executive Entrance Test) after Class 12, then CS Executive and CS Professional, with practical training. CS works well with a B.Com or law degree. Listed companies must appoint a Company Secretary, so demand is steady.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What does a Company Secretary (CS) do, and how do I start?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 24. How do I become a bank officer through IBPS PO or SBI PO?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a bank officer through IBPS PO or SBI PO?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 234 MINUTE, NOW() - INTERVAL 234 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a bank officer through IBPS PO or SBI PO?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Graduates from any stream can apply. The main exams are IBPS PO (for many public sector banks), SBI PO (for State Bank of India), and RBI Grade B (for officer posts at the Reserve Bank, which is more competitive). These exams have a prelims, a mains and an interview, testing reasoning, quantitative aptitude, English, general awareness and banking knowledge. Start with past papers, practise mock tests regularly, and read the news for current affairs.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a bank officer through IBPS PO or SBI PO?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 25. How can I become an economist?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How can I become an economist?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 231 MINUTE, NOW() - INTERVAL 231 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How can I become an economist?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Study a BA or B.Sc in Economics (through CUET UG at central universities), then an MA or M.Sc in Economics (CUET PG and university tests). Strong maths and statistics help a lot. Economists work in banks, the RBI, research institutes, consulting firms, think tanks and international organisations. The UPSC Indian Economic Service (IES) is the government route for economists. A PhD is needed for teaching and senior research roles.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How can I become an economist?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 26. How do I become a finance or investment analyst? Is CFA worth it?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a finance or investment analyst? Is CFA worth it?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 228 MINUTE, NOW() - INTERVAL 228 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a finance or investment analyst? Is CFA worth it?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'A finance analyst usually has a B.Com, BBA Finance or Economics degree, followed by an MBA in Finance (through CAT or other MBA exams) and/or the CFA charter. CFA, run by the CFA Institute, has three levels and is well respected for investment research, portfolio management and equity analysis. Excel, financial modelling and accounting skills matter. CFA is worth it if you are sure about an investment career, as it takes years of study.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a finance or investment analyst? Is CFA worth it?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 27. How do I become a manager through an MBA? Should I take CAT or XAT?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a manager through an MBA? Should I take CAT or XAT?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 225 MINUTE, NOW() - INTERVAL 225 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a manager through an MBA? Should I take CAT or XAT?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'CAT is the main exam for the IIMs and many top B-schools. XAT is used by XLRI and others, and MAT and CMAT by many more colleges. You need a graduation degree in any stream. After the exam there is usually a written ability test and/or a group discussion and interview. Work experience helps at many top colleges. If you are in Class 12 now, look at IPMAT for 5-year integrated management programmes at IIM Indore and IIM Rohtak.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a manager through an MBA? Should I take CAT or XAT?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 28. What is IPMAT and how is it different from CAT?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'What is IPMAT and how is it different from CAT?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 222 MINUTE, NOW() - INTERVAL 222 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is IPMAT and how is it different from CAT?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'IPMAT is for students right after Class 12. It leads to a 5-year integrated BBA-MBA programme (IPM) at IIM Indore and IIM Rohtak, and JIPMAT is used by some other IIMs for similar programmes. CAT is for graduates and leads to a 2-year MBA or PGP. IPMAT tests quantitative ability and verbal ability. If you already know in Class 12 that you want a management career, IPMAT saves time and gives an IIM degree.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is IPMAT and how is it different from CAT?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 29. What is the scope of BBA and B.Com after Class 12 Commerce?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'What is the scope of BBA and B.Com after Class 12 Commerce?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 219 MINUTE, NOW() - INTERVAL 219 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the scope of BBA and B.Com after Class 12 Commerce?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'B.Com builds a base in accounting, tax and finance, which suits CA, CS, CMA, banking and finance jobs. BBA focuses on management, marketing, HR and entrepreneurship, which suits an MBA later or business roles. Admissions are through CUET UG at central universities, or tests like NPAT, SET and IPU CET at private and state universities. Add skills such as Excel, Tally, digital marketing or analytics during college to stand out.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the scope of BBA and B.Com after Class 12 Commerce?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 30. How do I become a hotel manager? Is hotel management a good career?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a hotel manager? Is hotel management a good career?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 216 MINUTE, NOW() - INTERVAL 216 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a hotel manager? Is hotel management a good career?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Take the NCHM JEE exam for the B.Sc in Hospitality and Hotel Administration at the Institutes of Hotel Management (IHMs). Private colleges also run their own tests. Hotel management prepares you for front office, food and beverage, housekeeping and kitchen operations, and later general management in hotels, cruise lines, airlines, events and restaurants. The work is hands-on and the hours can be long, but growth is good if you enjoy people and service.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a hotel manager? Is hotel management a good career?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 31. What is CLAT and how do I prepare for it?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'What is CLAT and how do I prepare for it?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 213 MINUTE, NOW() - INTERVAL 213 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is CLAT and how do I prepare for it?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'CLAT (Common Law Admission Test), run by the Consortium of National Law Universities, is for the 5-year integrated law programmes (BA LLB, BBA LLB) at most NLUs, and CLAT PG is for LLM. AILET is a separate test for NLU Delhi. CLAT tests English, current affairs, legal reasoning, logical reasoning and quantitative techniques, mostly through reading passages. Read newspapers daily, practise comprehension, and take regular mock tests. Many private law schools also accept CLAT or run their own tests.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is CLAT and how do I prepare for it?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 32. How do I become a lawyer after Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a lawyer after Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 210 MINUTE, NOW() - INTERVAL 210 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a lawyer after Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'You can do a 5-year integrated BA LLB or BBA LLB right after Class 12 (through CLAT, AILET, LSAT India or university tests), or a 3-year LLB after graduation (for example through the DU LLB entrance or MH CET Law). After your degree, you must pass the AIBE (All India Bar Examination) to practise in court. Lawyers work in litigation, law firms, companies, government and the judiciary. Internships during the course matter a lot.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a lawyer after Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 33. How do I become a judge in India?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a judge in India?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 207 MINUTE, NOW() - INTERVAL 207 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a judge in India?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'After an LLB, you can take the Judicial Services Exam conducted by state public service commissions or high courts to become a civil judge (junior division). It has prelims, mains and an interview, and covers law subjects in depth. Higher judicial posts come through promotion or the Higher Judicial Service exam for experienced advocates. Strong legal knowledge, writing skills and a few years of court practice help. CLAT PG and an LLM are useful if you also want an academic or corporate legal career.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a judge in India?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 34. How do I become an IAS or IPS officer? What is UPSC CSE?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'government-jobs'), 'How do I become an IAS or IPS officer? What is UPSC CSE?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 204 MINUTE, NOW() - INTERVAL 204 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become an IAS or IPS officer? What is UPSC CSE?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'IAS, IPS, IFS and other civil services officers are selected through the UPSC Civil Services Examination (CSE). You need a graduation degree in any stream and must meet the age limits. The exam has three stages: Prelims (objective), Mains (descriptive papers including an optional subject) and the Interview. State PSC exams recruit officers for state services in a similar way. Start with NCERTs, read a good newspaper daily, and plan for one to two years of focused preparation.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become an IAS or IPS officer? What is UPSC CSE?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 35. What are the main government exams after graduation?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'government-jobs'), 'What are the main government exams after graduation?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 201 MINUTE, NOW() - INTERVAL 201 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What are the main government exams after graduation?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Popular government exams for graduates include UPSC CSE (IAS, IPS), SSC CGL (central ministries and departments), IBPS PO and SBI PO (banks), RBI Grade B, RRB NTPC (railways), state PSC exams, CDS and AFCAT (defence), and UGC NET (for teaching). Choose based on your interest and strengths, because preparing for too many at once dilutes effort. Most of these share reasoning, aptitude, English and general awareness, so a common base helps.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What are the main government exams after graduation?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 36. What is SSC CGL and what jobs can I get through it?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'government-jobs'), 'What is SSC CGL and what jobs can I get through it?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 198 MINUTE, NOW() - INTERVAL 198 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is SSC CGL and what jobs can I get through it?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'SSC CGL (Combined Graduate Level), run by the Staff Selection Commission, recruits graduates for Group B and C posts in central government ministries and departments: income tax inspector, GST and customs inspector, assistant section officer, auditor, accountant and more. It has multiple tiers testing reasoning, quantitative aptitude, English and general awareness. For Class 12 pass students, SSC CHSL and RRB NTPC (railways) are similar options.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is SSC CGL and what jobs can I get through it?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 37. How do I become a defence officer in the Army, Navy or Air Force through NDA, CDS or AFCAT
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'government-jobs'), 'How do I become a defence officer in the Army, Navy or Air Force through NDA, CDS or AFCAT?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 195 MINUTE, NOW() - INTERVAL 195 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a defence officer in the Army, Navy or Air Force through NDA, CDS or AFCAT?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'After Class 12, take the NDA exam (by UPSC). The Army needs any stream, while the Navy and Air Force need Physics and Maths. Selected candidates train at the National Defence Academy. After graduation, you can take CDS (Combined Defence Services) for the IMA, Naval Academy, Air Force Academy or OTA, or AFCAT for the Air Force. Every route ends with the SSB interview, which tests personality, intelligence and leadership. Stay physically fit and work on communication skills.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a defence officer in the Army, Navy or Air Force through NDA, CDS or AFCAT?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 38. What is the SSB interview and how do I prepare for it?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'government-jobs'), 'What is the SSB interview and how do I prepare for it?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 192 MINUTE, NOW() - INTERVAL 192 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the SSB interview and how do I prepare for it?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'The SSB (Services Selection Board) interview is a 5-day assessment after NDA, CDS, AFCAT and other defence entries. It includes screening tests, psychological tests, group tasks, a personal interview and a conference. It checks officer-like qualities: leadership, reasoning, teamwork and confidence, not book knowledge. Prepare by staying fit, reading newspapers, practising group discussions, and being honest and natural. Many candidates clear it on the second or third attempt.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the SSB interview and how do I prepare for it?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 39. How do I become a Merchant Navy officer?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a Merchant Navy officer?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 189 MINUTE, NOW() - INTERVAL 189 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a Merchant Navy officer?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Take PCM in Class 12 with good marks in English, then appear for IMU CET (Indian Maritime University) for courses such as B.Sc Nautical Science or B.Tech Marine Engineering. Some DG Shipping approved institutes run their own tests. You must pass the medical fitness standards. Deck officers navigate ships, while marine engineers run the engine room. The pay is high, but you spend months at sea, so think about the lifestyle before choosing.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a Merchant Navy officer?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 40. How do I become a commercial pilot in India?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a commercial pilot in India?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 186 MINUTE, NOW() - INTERVAL 186 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a commercial pilot in India?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'You need a Commercial Pilot Licence (CPL) from DGCA. Requirements: Class 12 with Physics and Maths, a Class 1 medical, the DGCA CPL ground exams, and about 200 hours of flying at an approved flying school. IGRUA (Indira Gandhi Rashtriya Uran Akademi) is a government academy with its own entrance. Airline cadet programmes are another route. Pilot training is expensive, so check costs, scholarships and loans carefully. A BBA Aviation or B.Sc Aviation degree can be done alongside as a backup.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a commercial pilot in India?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 41. How do I become a school teacher? What are CTET and the State TETs?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a school teacher? What are CTET and the State TETs?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 183 MINUTE, NOW() - INTERVAL 183 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a school teacher? What are CTET and the State TETs?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'You need a B.Ed after graduation, or the new 4-year integrated ITEP (admission through NCET) right after Class 12. Then pass CTET (for central government schools such as KVs) or your State TET (for state government schools). Private schools also prefer TET-qualified teachers. Government school teaching jobs then come through recruitment exams by KVS, NVS or state boards. Good subject knowledge and classroom skills matter more than anything else.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a school teacher? What are CTET and the State TETs?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 42. How do I become a college professor or researcher? What is UGC NET?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a college professor or researcher? What is UGC NET?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 180 MINUTE, NOW() - INTERVAL 180 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a college professor or researcher? What is UGC NET?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Assistant professor posts need a master\'s degree and UGC NET (or CSIR NET for science subjects), and a PhD is increasingly expected. NET also qualifies you for a Junior Research Fellowship (JRF), which funds your PhD. Research careers are in universities, IITs, IISERs, CSIR labs and private R&D. Publish research, attend conferences, and choose a PhD supervisor carefully, as this shapes your academic career.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a college professor or researcher? What is UGC NET?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 43. How do I become a journalist? Which course should I take?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a journalist? Which course should I take?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 177 MINUTE, NOW() - INTERVAL 177 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a journalist? Which course should I take?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Do a BA in Journalism and Mass Communication (BJMC) or any degree, then a postgraduate course. The IIMC entrance is a well-known route for its PG diplomas in journalism. Many central universities admit through CUET UG and CUET PG. Journalism needs good writing, curiosity, a strong grasp of news, and comfort with digital tools such as video, social media and data. Start writing early: a college magazine, blog or internship builds your portfolio.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a journalist? Which course should I take?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 44. How can a student build a career in sports in India?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How can a student build a career in sports in India?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 174 MINUTE, NOW() - INTERVAL 174 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How can a student build a career in sports in India?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Start with school and district competitions, then state and national events. SAI (Sports Authority of India) runs training centres and selection trials, and Khelo India finds and funds young talent through its games and academies. Sports quota seats exist in many colleges and government jobs (railways, police, armed forces, PSUs). Combine training with education, take care of fitness and injuries, and think about allied careers such as coaching, physiotherapy or sports management too.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How can a student build a career in sports in India?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 45. Which Olympiad exams can my child take in Class 1 to 5?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Which Olympiad exams can my child take in Class 1 to 5?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 171 MINUTE, NOW() - INTERVAL 171 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which Olympiad exams can my child take in Class 1 to 5?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Primary students can take Olympiads in maths, science, English, general knowledge and computers. Many are run by private organisations through schools, and some state and national talent searches also have junior levels. Olympiads build reasoning and interest, not marks. Choose one or two subjects your child enjoys, use sample papers for practice, and keep it stress-free. At this age, the goal is curiosity and problem-solving, not ranks.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which Olympiad exams can my child take in Class 1 to 5?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 46. Is there any scholarship exam for primary school students?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Is there any scholarship exam for primary school students?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 168 MINUTE, NOW() - INTERVAL 168 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is there any scholarship exam for primary school students?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Most well-known government scholarship exams start later. For example, NMMS (National Means-cum-Merit Scholarship) is for Class 8 students from families within an income limit. In primary classes, a few state talent searches and Olympiads give merit awards or certificates. Use these years to build reading, maths basics and curiosity. That foundation helps much more in scholarship exams such as NMMS and later talent searches.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is there any scholarship exam for primary school students?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 47. How do I prepare my child for School Entrance Tests (Class 6 admission) like Sainik School
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'How do I prepare my child for School Entrance Tests (Class 6 admission) like Sainik School and Navodaya?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 165 MINUTE, NOW() - INTERVAL 165 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I prepare my child for School Entrance Tests (Class 6 admission) like Sainik School and Navodaya?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'For Class 6 admission, the main entrance tests are AISSEE for Sainik Schools, JNVST for Jawahar Navodaya Vidyalayas, and the CET for Rashtriya Military Schools. They test maths, mental ability or reasoning, and language, and AISSEE adds general knowledge and intelligence. Start in Class 4 or 5: build arithmetic speed, practise reasoning puzzles and solve past papers. Navodaya admission is mostly for rural students of the district, and Sainik Schools also include a medical check and interview.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I prepare my child for School Entrance Tests (Class 6 admission) like Sainik School and Navodaya?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 48. My child wants to join the defence forces. Is there a defence track from primary school?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'My child wants to join the defence forces. Is there a defence track from primary school?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 162 MINUTE, NOW() - INTERVAL 162 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'My child wants to join the defence forces. Is there a defence track from primary school?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes. The usual defence track starts with Sainik Schools or Rashtriya Military Schools (entrance at Class 6 or Class 9) and RIMC (Rashtriya Indian Military College, admission around Class 8). These schools prepare students for the NDA exam after Class 12. At primary level, focus on fitness, discipline, basic maths and English, and general awareness. Interest in NCC, sports and outdoor activities later also helps in the SSB interview.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'My child wants to join the defence forces. Is there a defence track from primary school?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 49. How can a young child build interest in science & technology?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'How can a young child build interest in science & technology?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 159 MINUTE, NOW() - INTERVAL 159 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How can a young child build interest in science & technology?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Simple experiments at home, science kits, visits to science centres and planetariums, and reading science storybooks work well. Coding basics through block-based tools (like Scratch), robotics clubs and science Olympiads add challenge. In middle school, the INSPIRE MANAK scheme encourages students to send their own science ideas. Let the child ask questions and explore; the habit of curiosity matters more than early marks.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How can a young child build interest in science & technology?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 50. My child is in Class 2 and still exploring different interests. What should we focus on?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'My child is in Class 2 and still exploring different interests. What should we focus on?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 156 MINUTE, NOW() - INTERVAL 156 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'My child is in Class 2 and still exploring different interests. What should we focus on?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'At this age, exploring many things is exactly right. Give your child a mix of reading, play, sports, music or art, and simple puzzles, and watch what they enjoy and stick with. Avoid heavy coaching or pressure for ranks. Reading habits, basic maths, curiosity and good health build the foundation for everything later. Interests and strengths become clearer around Class 6 to 8, and that is when specialised preparation makes sense.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'My child is in Class 2 and still exploring different interests. What should we focus on?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 51. Which sports activity is good for children in primary school?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Which sports activity is good for children in primary school?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 153 MINUTE, NOW() - INTERVAL 153 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which sports activity is good for children in primary school?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Choose a sports activity your child enjoys and can do regularly: swimming, athletics, football, badminton, skating, gymnastics or martial arts. Team sports build cooperation, while individual sports build focus. Two or three sessions a week is enough at this age. If your child shows real talent, look for school and district competitions, and later SAI and Khelo India trials. Sports also help concentration, health and confidence in studies.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which sports activity is good for children in primary school?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 52. Is coding & technology useful for a Class 3 child, and how should we start?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Is coding & technology useful for a Class 3 child, and how should we start?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 150 MINUTE, NOW() - INTERVAL 150 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is coding & technology useful for a Class 3 child, and how should we start?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes, if it stays fun. Start with block-based coding (Scratch or similar), logic games and simple robotics kits, which teach sequencing, patterns and problem-solving. Avoid long screen time and heavy courses. Short weekly sessions with small projects, like a game or animation, work best. Text-based programming (such as Python) can wait until around Class 6 or later.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is coding & technology useful for a Class 3 child, and how should we start?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 53. What is the Defence Services Examination route for a child who wants to be an officer?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'What is the Defence Services Examination route for a child who wants to be an officer?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 147 MINUTE, NOW() - INTERVAL 147 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the Defence Services Examination route for a child who wants to be an officer?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Children cannot take the Defence Services Examinations themselves until Class 12 (NDA) or graduation (CDS, AFCAT). What you can do earlier: prepare for Sainik School and RMS entrance tests (Class 6 and 9) and RIMC (around Class 8), keep the child fit, build maths and English, and encourage NCC and sports later. These schools give a strong start towards NDA and the SSB interview.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the Defence Services Examination route for a child who wants to be an officer?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 54. Are there sports opportunities and sports scholarships for school students?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Are there sports opportunities and sports scholarships for school students?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 144 MINUTE, NOW() - INTERVAL 144 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Are there sports opportunities and sports scholarships for school students?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes. School games under SGFI (School Games Federation of India), district and state championships, and Khelo India Youth Games are the main sports opportunities. Khelo India and SAI centres offer training, and some states give scholarships to talented young players. Good results also bring sports quota benefits in college admissions and some government jobs later. Keep proper certificates of every competition.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Are there sports opportunities and sports scholarships for school students?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 55. Which entrance exams can a Class 6 to 8 student prepare for?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Which entrance exams can a Class 6 to 8 student prepare for?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 141 MINUTE, NOW() - INTERVAL 141 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which entrance exams can a Class 6 to 8 student prepare for?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Useful entrance exams at this stage: Sainik School and RMS entrance for Class 9 admission, RIMC admission, NMMS (Class 8, a scholarship exam), Olympiads in maths, science and English, and state talent search exams. These build exam skills early. Don\'t overload the child: pick one or two, use school learning as the base, and practise past papers. Strong maths and reading are the real advantage.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which entrance exams can a Class 6 to 8 student prepare for?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 56. What is the NMMS scholarship exam for Class 8?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'What is the NMMS scholarship exam for Class 8?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 138 MINUTE, NOW() - INTERVAL 138 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the NMMS scholarship exam for Class 8?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'NMMS (National Means-cum-Merit Scholarship) is for Class 8 students in government and government-aided schools whose family income is within the limit. Selected students get a scholarship each year from Class 9 to 12, as long as they keep the required marks. The exam has a Mental Ability Test and a Scholastic Aptitude Test (science, maths, social science), conducted by each state. Apply through your school and check your state\'s notice for dates.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the NMMS scholarship exam for Class 8?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 57. Should my child join foundation courses preparation for JEE or NEET in Class 8 or 9?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Should my child join foundation courses preparation for JEE or NEET in Class 8 or 9?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 135 MINUTE, NOW() - INTERVAL 135 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Should my child join foundation courses preparation for JEE or NEET in Class 8 or 9?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Foundation courses can help if they strengthen concepts in maths and science without too much pressure. Pick one that focuses on understanding and problem-solving rather than drilling, and keep enough time for school, sports and rest. If your child doesn\'t yet know whether they want engineering or medicine, a general foundation in maths and science is better than early specialisation. Self-study with NCERT and good reference books also works well.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Should my child join foundation courses preparation for JEE or NEET in Class 8 or 9?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 58. How can my child improve aptitude and reasoning (aptitude building) for future exams?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'How can my child improve aptitude and reasoning (aptitude building) for future exams?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 132 MINUTE, NOW() - INTERVAL 132 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How can my child improve aptitude and reasoning (aptitude building) for future exams?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Aptitude building is about reasoning, number sense and reading speed. Solve puzzles and logical reasoning questions regularly, practise mental maths, read newspapers and storybooks, and do Olympiad or NMMS-type mental ability papers. Fifteen to twenty minutes a day is enough. These skills help in every competitive exam later, from JEE and NEET to CLAT, CAT and government exams.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How can my child improve aptitude and reasoning (aptitude building) for future exams?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 59. Which competitive exams are there for Class 8 to 10 students?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Which competitive exams are there for Class 8 to 10 students?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 129 MINUTE, NOW() - INTERVAL 129 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which competitive exams are there for Class 8 to 10 students?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Common competitive exams at this stage: Olympiads (maths, science, English, cyber), NMMS (Class 8), state talent search exams, Sainik School and RMS entrance (Class 9), and the INSPIRE MANAK idea competition. Some states also run their own scholarship tests. These don\'t decide careers, but they build confidence, exam temperament and problem-solving.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which competitive exams are there for Class 8 to 10 students?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 60. Are Olympiads useful for Class 9 and 10 students?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Are Olympiads useful for Class 9 and 10 students?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 126 MINUTE, NOW() - INTERVAL 126 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Are Olympiads useful for Class 9 and 10 students?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes, especially the national Olympiad programmes in mathematics and science conducted through HBCSE\'s stages. Strong performers can go on to international Olympiads, and some top institutes value Olympiad performance in admissions. Even without top ranks, Olympiad preparation deepens concepts that help in JEE and NEET. Balance it with board exam preparation in Class 10.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Are Olympiads useful for Class 9 and 10 students?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 61. Which skill development and certification courses are worth doing in school?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Which skill development and certification courses are worth doing in school?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 123 MINUTE, NOW() - INTERVAL 123 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which skill development and certification courses are worth doing in school?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Choose skill development courses that add real ability, not just a certificate: coding (Python, web basics), spoken English and communication, digital literacy, basic design or video editing, financial literacy, or a language. Many are free on government platforms such as SWAYAM and Skill India. One meaningful project, like an app, a small website or a science model, is worth more than many certificates.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which skill development and certification courses are worth doing in school?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 62. How important are sports and leadership activities for a student's profile?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'How important are sports and leadership activities for a student\'s profile?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 120 MINUTE, NOW() - INTERVAL 120 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How important are sports and leadership activities for a student\'s profile?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Very useful. Sports, NCC, student council, debates, MUNs, community service and clubs build leadership, teamwork and confidence. These count in defence SSB interviews, scholarships, foreign university applications and job interviews later. Pick two or three activities and stay with them for years, as depth matters more than a long list. Keep certificates and note what you achieved.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How important are sports and leadership activities for a student\'s profile?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 63. How should a student do stream selection after Class 10?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'How should a student do stream selection after Class 10?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 117 MINUTE, NOW() - INTERVAL 117 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How should a student do stream selection after Class 10?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Stream selection should follow interest and aptitude, not friends or pressure. PCM suits engineering, architecture, defence (Navy and Air Force), data and pure sciences. PCB suits medicine, pharmacy, biotechnology and allied health. PCMB keeps both open but is demanding. Commerce suits CA, CS, finance, banking and management. Arts/Humanities suits law, civil services, psychology, journalism, design and teaching. Take an aptitude test, talk to people in those careers, and check which subjects you enjoy most.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How should a student do stream selection after Class 10?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 64. What are the top career options after Class 10?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'What are the top career options after Class 10?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 114 MINUTE, NOW() - INTERVAL 114 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What are the top career options after Class 10?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Top career options depend on the stream you choose. Science (PCM) leads to engineering, architecture, defence, data science and research. Science (PCB) leads to medicine, nursing, pharmacy, physiotherapy and biotechnology. Commerce leads to CA, CS, banking, finance and business. Arts/Humanities leads to law, civil services, psychology, design, journalism and teaching. Diploma (polytechnic) and ITI courses are good routes into technical jobs. Use Class 11 and 12 to explore before you commit.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What are the top career options after Class 10?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 65. Which government exams can I take after Class 10 or Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'government-jobs'), 'Which government exams can I take after Class 10 or Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 111 MINUTE, NOW() - INTERVAL 111 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which government exams can I take after Class 10 or Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'After Class 10, ITI and polytechnic routes lead to technical government jobs (railways, PSU apprenticeships), and some state police and SSC MTS posts are open. After Class 12: NDA (defence officers), SSC CHSL, RRB NTPC (railways), state police constable or SI posts, and some state-level clerk exams. Many better posts need graduation, so continuing studies while preparing is usually smart.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which government exams can I take after Class 10 or Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 66. When should competitive exams preparation for JEE or NEET start?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'When should competitive exams preparation for JEE or NEET start?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 108 MINUTE, NOW() - INTERVAL 108 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'When should competitive exams preparation for JEE or NEET start?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Serious competitive exams preparation usually starts in Class 11, because JEE and NEET are based on the Class 11 and 12 syllabus. Classes 9 and 10 are good for building strong maths and science basics. Whether you join coaching or study on your own, NCERT books are the base for NEET and a big part of JEE. Plan for two years, revise regularly, and take mock tests in Class 12.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'When should competitive exams preparation for JEE or NEET start?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 67. What careers can I choose after PCM in Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What careers can I choose after PCM in Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 105 MINUTE, NOW() - INTERVAL 105 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What careers can I choose after PCM in Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'PCM opens engineering (B.Tech through JEE Main, JEE Advanced, BITSAT, state CETs), architecture (NATA), defence (NDA), merchant navy (IMU CET), pilot training, B.Sc in physics, maths, statistics or data science (CUET UG), BCA and computer applications, and even commerce, law and design courses. If you are unsure, B.Sc and BCA keep options open. Choose by interest, not just packages.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What careers can I choose after PCM in Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 68. What can I do after PCB if I don't get MBBS?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What can I do after PCB if I don\'t get MBBS?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 102 MINUTE, NOW() - INTERVAL 102 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What can I do after PCB if I don\'t get MBBS?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'PCB has many good options besides MBBS: BDS, AYUSH courses (BAMS, BHMS), B.Sc Nursing, BPT (physiotherapy), B.Pharm, veterinary science (BVSc), biotechnology, B.Sc in microbiology or genetics, allied health courses (operation theatre technology, radiology, lab technology, optometry), agriculture, and psychology. NEET UG is needed for some of these; others use CUET UG, state CETs or university tests. Many of these careers are well paid and in demand.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What can I do after PCB if I don\'t get MBBS?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 69. Is PCMB a good choice, and is it too much load?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Is PCMB a good choice, and is it too much load?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 99 MINUTE, NOW() - INTERVAL 99 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is PCMB a good choice, and is it too much load?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'PCMB keeps both engineering and medicine open, which suits students who haven\'t decided yet. But it means four tough subjects, and preparing for both JEE and NEET together is very demanding. Choose PCMB if you are strong in both maths and biology and want to keep options open through Class 11, then focus on one exam by Class 12. If you are clearly inclined to one side, PCM or PCB with a lighter fifth subject is easier.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is PCMB a good choice, and is it too much load?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 70. What are the career options in Commerce after Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What are the career options in Commerce after Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 96 MINUTE, NOW() - INTERVAL 96 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What are the career options in Commerce after Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Commerce leads to B.Com, BBA, Economics, CA (CA Foundation), CS (CSEET), CMA (CMA Foundation), banking and finance careers, MBA later, and law (BBA LLB through CLAT). IPMAT opens the IIM 5-year management programme. Admissions are mostly through CUET UG for central universities, and NPAT, SET or IPU CET for others. Maths in Class 12 helps for economics and some finance courses.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What are the career options in Commerce after Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 71. What are good career options in Arts/Humanities?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What are good career options in Arts/Humanities?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 93 MINUTE, NOW() - INTERVAL 93 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What are good career options in Arts/Humanities?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Arts/Humanities is a strong stream for law (BA LLB through CLAT), civil services (UPSC), psychology, journalism and mass communication, design (NID DAT, NIFT), teaching, social work, international relations, public policy, languages and economics. Admissions are mostly through CUET UG, CLAT, NPAT and university tests. Students who read widely and write well do very well in these careers.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What are good career options in Arts/Humanities?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 72. What is the vocational stream in school, and is it a good option?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What is the vocational stream in school, and is it a good option?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 90 MINUTE, NOW() - INTERVAL 90 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is the vocational stream in school, and is it a good option?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'The vocational stream lets students learn job skills (IT, retail, healthcare, automotive, beauty, agriculture and more) along with regular subjects, under the school board\'s or NSQF framework. It suits students who want an early start to work or a hands-on career. You can still go to college: many universities accept vocational students, and B.Voc degrees continue the same skills. It is a good option, not a fallback, if it matches your interest.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is the vocational stream in school, and is it a good option?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 73. Which international exams are needed to study abroad after Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Which international exams are needed to study abroad after Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 87 MINUTE, NOW() - INTERVAL 87 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which international exams are needed to study abroad after Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Common international exams: SAT or ACT (for many US universities), and an English test, either IELTS, TOEFL or PTE (for the US, UK, Canada, Australia and others). Some countries and universities don\'t need SAT but ask for strong Class 12 marks. Start in Class 11: research countries and costs, check scholarships, and take the tests early enough to retake if needed.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which international exams are needed to study abroad after Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 74. How can students get leadership & defence training like NCC in school?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'How can students get leadership & defence training like NCC in school?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 84 MINUTE, NOW() - INTERVAL 84 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How can students get leadership & defence training like NCC in school?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'NCC (National Cadet Corps) is the main leadership & defence training option in school and college. It offers drills, camps, adventure activities and certificates (B and C) that bring benefits in defence recruitment, such as special NCC entries and bonus marks in some selections. Scouts and Guides, student councils and adventure clubs also build leadership. Join NCC if your school or college has a unit, and attend camps regularly.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How can students get leadership & defence training like NCC in school?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 75. What are good government job opportunities after Class 12 and graduation?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What are good government job opportunities after Class 12 and graduation?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 81 MINUTE, NOW() - INTERVAL 81 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What are good government job opportunities after Class 12 and graduation?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'After Class 12: NDA, SSC CHSL, RRB NTPC, state police posts and some clerk exams. After graduation: UPSC CSE, SSC CGL, IBPS PO and SBI PO, RBI Grade B, CDS, AFCAT, state PSC exams, and teaching jobs through TET and recruitment exams. Engineers can also use GATE for PSU jobs. Government job opportunities are competitive, so prepare consistently with past papers and a fixed daily routine.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What are good government job opportunities after Class 12 and graduation?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 76. Which professional courses can I do after Class 12 besides engineering and medicine?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Which professional courses can I do after Class 12 besides engineering and medicine?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 78 MINUTE, NOW() - INTERVAL 78 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which professional courses can I do after Class 12 besides engineering and medicine?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Good professional courses after Class 12 include CA (through CA Foundation), CS (CSEET), CMA, law (BA LLB, BBA LLB through CLAT), architecture (B.Arch through NATA), design (B.Des through UCEED, NID DAT, NIFT), hotel management (NCHM JEE), pharmacy, nursing, physiotherapy and aviation. These lead to specific careers and often need registration with a professional body, so choose by genuine interest.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which professional courses can I do after Class 12 besides engineering and medicine?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 77. Can I switch streams after Class 12, for example from Science to Commerce or Arts?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Can I switch streams after Class 12, for example from Science to Commerce or Arts?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 75 MINUTE, NOW() - INTERVAL 75 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Can I switch streams after Class 12, for example from Science to Commerce or Arts?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes, you can switch streams after Class 12 in most cases. Science students can easily move to Commerce (B.Com, BBA, CA), Arts, law, design or management. Moving from Commerce or Arts into science courses like engineering or MBBS is not possible without the required science subjects, but computer applications (BCA, with maths at many colleges), data, design and management remain open. Check each course\'s subject requirements before you apply.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Can I switch streams after Class 12, for example from Science to Commerce or Arts?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 78. Which is better: B.Tech, B.Sc or BCA for a career in Computer Science?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Which is better: B.Tech, B.Sc or BCA for a career in Computer Science?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 72 MINUTE, NOW() - INTERVAL 72 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which is better: B.Tech, B.Sc or BCA for a career in Computer Science?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'B.Tech in Computer Science (through JEE Main or state CETs) has the strongest campus placements and engineering depth. BCA (3 years) followed by MCA (through NIMCET) is a solid, cheaper route into software jobs. A B.Sc in Computer Science or Data Science gives good theory and suits higher studies. Companies hire on skills, so whichever you choose, build projects, learn data structures, and do internships.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which is better: B.Tech, B.Sc or BCA for a career in Computer Science?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 79. Which medical and allied health courses can I take besides MBBS?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Which medical and allied health courses can I take besides MBBS?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 69 MINUTE, NOW() - INTERVAL 69 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which medical and allied health courses can I take besides MBBS?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Medical and allied health courses include BDS (dental), BHMS and BAMS (AYUSH), B.Sc Nursing, BPT (physiotherapy), B.Pharm and Pharm.D, BASLP (audiology and speech), optometry, B.Sc Operation Theatre Technology, radiology and imaging, medical lab technology, and nutrition. Some need NEET UG, others use state CETs or university tests. Allied health professionals are in high demand in hospitals and diagnostics.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which medical and allied health courses can I take besides MBBS?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 80. Which law entrance exams should I take after Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Which law entrance exams should I take after Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 66 MINUTE, NOW() - INTERVAL 66 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which law entrance exams should I take after Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'The main law entrance exams after Class 12 are CLAT (for NLUs), AILET (for NLU Delhi), LSAT India (accepted by several private law schools), and university tests such as SET for Symbiosis and IPU CET for GGSIPU law colleges. Some state universities admit through state law CETs. After graduation, the 3-year LLB has its own routes, such as the DU LLB entrance and MH CET Law. Most of these test reading, reasoning and current affairs.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which law entrance exams should I take after Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 81. Which design and creative courses can I take after Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Which design and creative courses can I take after Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 63 MINUTE, NOW() - INTERVAL 63 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which design and creative courses can I take after Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Design and creative courses include B.Des in product, communication, fashion, interior, UX/UI and textile design (through NID DAT, NIFT, UCEED and private university tests), BFA (fine arts), animation and VFX, photography and filmmaking. Students from any stream can apply to most of them. Build a small portfolio of sketches, photos or digital work, practise drawing and observation, and look at each institute\'s past papers.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which design and creative courses can I take after Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 82. Should I choose a regular or online study mode for graduation?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Should I choose a regular or online study mode for graduation?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 60 MINUTE, NOW() - INTERVAL 60 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Should I choose a regular or online study mode for graduation?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Choose your study mode by your situation. A regular (on-campus) degree gives labs, campus placements, internships and peer learning, which is best if you can attend full-time. An online or distance degree from a UGC-approved university is valid and suits working students or those who can\'t relocate, and it costs less. Check UGC-DEB approval for online programmes, and remember that some careers (like medicine and engineering labs) need regular study.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Should I choose a regular or online study mode for graduation?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 83. What is a dual degree programme and is it worth it?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What is a dual degree programme and is it worth it?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 57 MINUTE, NOW() - INTERVAL 57 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What is a dual degree programme and is it worth it?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'A dual degree programme combines two degrees in one integrated course, such as B.Tech + M.Tech, BS-MS, BBA-MBA or BA LLB. It saves about a year compared to doing them separately and gives deeper study. It is worth it if you are sure about the field, as switching mid-way is harder. Some universities also let you do two degrees together, one regular and one online, under UGC rules.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What is a dual degree programme and is it worth it?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 84. Which entrance exams are there for PG courses after graduation?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Which entrance exams are there for PG courses after graduation?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 54 MINUTE, NOW() - INTERVAL 54 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which entrance exams are there for PG courses after graduation?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Common entrance exams for PG courses: CAT, XAT, MAT and CMAT (MBA), GATE (M.Tech and M.Sc at some institutes), CUET PG (MA, M.Sc, M.Com at central universities), CLAT PG (LLM), NEET PG (MD, MS), JAM (M.Sc at IITs), CEED (M.Des), NIMCET (MCA) and GAT-B (biotechnology). Pick the PG course first, then prepare for its exam.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which entrance exams are there for PG courses after graduation?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 85. Is an MBA after B.Tech a good choice, or should I do M.Tech?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Is an MBA after B.Tech a good choice, or should I do M.Tech?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 51 MINUTE, NOW() - INTERVAL 51 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is an MBA after B.Tech a good choice, or should I do M.Tech?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'An MBA suits you if you want management, product, consulting or business roles. Working 2–3 years before the MBA helps at top colleges (through CAT or XAT). An M.Tech (through GATE) suits you if you enjoy technology deeply and want R&D, specialist engineering or teaching roles; it also opens PSU jobs through GATE. Choose by the work you want to do in ten years, not just the salary.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is an MBA after B.Tech a good choice, or should I do M.Tech?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 86. What PG courses can I do after graduation in Arts, Law or Social Sciences?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'What PG courses can I do after graduation in Arts, Law or Social Sciences?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 48 MINUTE, NOW() - INTERVAL 48 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What PG courses can I do after graduation in Arts, Law or Social Sciences?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Good options: MA (through CUET PG or university tests), LLM (through CLAT PG), Master of Social Work (MSW), MJMC in journalism and mass communication, M.Ed for teaching, public policy and development studies, and an MBA. UGC NET after your MA opens assistant professor posts and research fellowships. Choose a course that adds a clear skill or opens a specific career.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What PG courses can I do after graduation in Arts, Law or Social Sciences?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 87. Is B.Ed the only way to become a teacher, or can I join ITEP through NCET after Class 12?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'Is B.Ed the only way to become a teacher, or can I join ITEP through NCET after Class 12?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 45 MINUTE, NOW() - INTERVAL 45 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is B.Ed the only way to become a teacher, or can I join ITEP through NCET after Class 12?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'There are two routes. After graduation, you can do a 2-year B.Ed. Right after Class 12, you can join the 4-year Integrated Teacher Education Programme (ITEP), which gives a degree and B.Ed together; admission is through NCET, conducted by NTA. Either way, you then need CTET or your State TET to teach in most government schools. Choose ITEP if you are already sure you want to teach, as it saves a year.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is B.Ed the only way to become a teacher, or can I join ITEP through NCET after Class 12?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 88. Is a PhD necessary to become a professor, and how does CSIR NET help researchers?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'Is a PhD necessary to become a professor, and how does CSIR NET help researchers?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 42 MINUTE, NOW() - INTERVAL 42 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is a PhD necessary to become a professor, and how does CSIR NET help researchers?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'For an assistant professor post, the basic requirement is a master\'s degree with UGC NET, CSIR NET or a State Eligibility Test (SET). A PhD is not always compulsory for entry, but it is needed for promotions and senior posts and is strongly preferred by good universities. CSIR NET with JRF (Junior Research Fellowship) is important for science students: it pays a monthly fellowship during your PhD. Always check the current UGC rules and the university\'s notice.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is a PhD necessary to become a professor, and how does CSIR NET help researchers?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 89. What does a hotel or hospitality manager do, and how hard is NCHM JEE?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'What does a hotel or hospitality manager do, and how hard is NCHM JEE?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 39 MINUTE, NOW() - INTERVAL 39 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'What does a hotel or hospitality manager do, and how hard is NCHM JEE?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'A hotel or hospitality manager runs a department or a whole property: rooms, food and beverage, guest service, staff and budgets. Most start as management trainees after a hotel management degree and grow over several years. NCHM JEE, for the Institutes of Hotel Management, tests numerical ability, reasoning, English, general knowledge and an aptitude for service. It is not as tough as JEE or NEET; regular practice with past papers is usually enough.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'What does a hotel or hospitality manager do, and how hard is NCHM JEE?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 90. How should a student prepare for an Olympiad or a talent search exam?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'How should a student prepare for an Olympiad or a talent search exam?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 36 MINUTE, NOW() - INTERVAL 36 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How should a student prepare for an Olympiad or a talent search exam?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Start with the school syllabus and make sure the basics are strong. Then solve past papers of the Olympiad or talent search exam you are taking, because these exams test reasoning and application more than memory. Practise a little every day rather than cramming before the test. Analyse mistakes, not just scores. For younger children, keep it light and fun; the goal is thinking skills and confidence.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How should a student prepare for an Olympiad or a talent search exam?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 91. My child is still exploring and unsure about their interests in Class 5. How do we find th
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'My child is still exploring and unsure about their interests in Class 5. How do we find them?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 33 MINUTE, NOW() - INTERVAL 33 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'My child is still exploring and unsure about their interests in Class 5. How do we find them?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'That is completely normal at this age. Let your child try different things: a sport, music or art, a science club, coding, reading and puzzles. Notice what they keep going back to without being told, and what they are naturally good at. Talk to their teachers too. Avoid fixing a career path too early; interests often settle around Class 8 to 10, and a broad base keeps every option open.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'My child is still exploring and unsure about their interests in Class 5. How do we find them?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 92. Are online foundation courses for Class 6 to 8 worth the fees?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Are online foundation courses for Class 6 to 8 worth the fees?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 30 MINUTE, NOW() - INTERVAL 30 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Are online foundation courses for Class 6 to 8 worth the fees?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'A foundation course is worth it if your child needs structure and is genuinely interested in maths and science. Before paying, check the teachers\' quality, the batch size, doubt-clearing support and the study load. Ask for a free demo class. Avoid courses that push heavy JEE or NEET content too early. Many students do just as well with school, NCERT books and a good reference book, plus Olympiad practice.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Are online foundation courses for Class 6 to 8 worth the fees?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 93. Which free skill development courses can school students do online?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'school-olympiads'), 'Which free skill development courses can school students do online?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 27 MINUTE, NOW() - INTERVAL 27 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Which free skill development courses can school students do online?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Good free options include SWAYAM (school and college courses), Skill India Digital, and the free courses offered by many universities and tech companies. Useful skills for students: basic coding, spoken English and communication, computer basics, financial literacy and digital design. Pick one skill, finish the course, and make something with it, like a small project, a presentation or a website. That shows real skill, not just a certificate.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Which free skill development courses can school students do online?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 94. Can a PCMB student appear for both JEE Main and NEET UG?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Can a PCMB student appear for both JEE Main and NEET UG?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 24 MINUTE, NOW() - INTERVAL 24 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Can a PCMB student appear for both JEE Main and NEET UG?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes. A PCMB student is eligible for both JEE Main (with Physics, Chemistry and Maths) and NEET UG (with Physics, Chemistry and Biology). The challenge is time: the two exams need different preparation. Many students prepare for both in Class 11 and choose one main target in Class 12, keeping the other as a backup. Check that your exam dates do not clash and plan revision for both.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Can a PCMB student appear for both JEE Main and NEET UG?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 95. How early should I prepare for international exams like SAT and IELTS?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'How early should I prepare for international exams like SAT and IELTS?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 21 MINUTE, NOW() - INTERVAL 21 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How early should I prepare for international exams like SAT and IELTS?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Plan to take international exams by the middle of Class 12, so start preparing in Class 11. The SAT can be taken more than once, so an early first attempt leaves time to improve. IELTS, TOEFL or PTE usually need one to three months of preparation if your English is good. Check each university\'s deadlines and minimum scores, and keep time for applications, essays and scholarship forms.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How early should I prepare for international exams like SAT and IELTS?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 96. Are professional courses like CA, CS and CMA better than a regular degree?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Are professional courses like CA, CS and CMA better than a regular degree?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 18 MINUTE, NOW() - INTERVAL 18 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Are professional courses like CA, CS and CMA better than a regular degree?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Professional courses such as CA, CS and CMA lead to a specific career and a professional title, so they are valuable if you are sure about that field. They are tough and can take several years. A regular degree (B.Com, BBA, Economics) is broader and easier to switch from. Many students do both together: a B.Com with CA, CS or CMA. Choose by your interest and patience for long exams, not only by the salary.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Are professional courses like CA, CS and CMA better than a regular degree?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 97. Is a degree in online or distance study mode valid for government jobs?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Is a degree in online or distance study mode valid for government jobs?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 15 MINUTE, NOW() - INTERVAL 15 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is a degree in online or distance study mode valid for government jobs?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes, in most cases. Under UGC rules, a degree from a recognised university in online or distance study mode is treated as equal to a regular degree, as long as the university and the programme are approved by UGC-DEB for that mode. Some technical and professional courses, such as engineering and medicine, cannot be done in online mode. Always check the eligibility rules in the job notice.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is a degree in online or distance study mode valid for government jobs?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 98. Can I do two degrees at the same time? How does a dual degree work under UGC rules?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Can I do two degrees at the same time? How does a dual degree work under UGC rules?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 12 MINUTE, NOW() - INTERVAL 12 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Can I do two degrees at the same time? How does a dual degree work under UGC rules?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Under UGC guidelines, you can pursue two degrees at the same time: two full-time regular programmes if the class timings don\'t clash, or one regular and one online or distance programme, or two online or distance programmes, from recognised universities. This is different from an integrated dual degree programme (such as B.Tech + M.Tech), which is a single course that awards two degrees. Check your university\'s own rules before enrolling.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Can I do two degrees at the same time? How does a dual degree work under UGC rules?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 99. How do I become a professional sportsperson? Do Khelo India and SAI trials help?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'careers'), 'How do I become a professional sportsperson? Do Khelo India and SAI trials help?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 9 MINUTE, NOW() - INTERVAL 9 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'How do I become a professional sportsperson? Do Khelo India and SAI trials help?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes, they help a lot. Start with school, district and state competitions in one sport, with a good coach. Khelo India finds talented young players through its games and supports selected athletes with training and an allowance, and SAI (Sports Authority of India) selects trainees for its centres through trials. National-level results open sports quota seats in colleges and jobs in the railways, armed forces, police and PSUs. Keep studying alongside, take care of fitness and injuries, and keep every certificate.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'How do I become a professional sportsperson? Do Khelo India and SAI trials help?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 100. Is CAT or XAT better for an MBA, and which colleges accept them?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'entrance-exams'), 'Is CAT or XAT better for an MBA, and which colleges accept them?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 6 MINUTE, NOW() - INTERVAL 6 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Is CAT or XAT better for an MBA, and which colleges accept them?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Take both if you can, because they open different colleges. CAT is accepted by the IIMs and hundreds of other B-schools. XAT is conducted by XLRI and accepted by XLRI and many other good colleges, and it adds decision-making questions. The syllabus overlaps (quantitative ability, verbal ability, data interpretation and logical reasoning), so one preparation covers both. Check each college\'s accepted exams and cut-offs before you apply.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Is CAT or XAT better for an MBA, and which colleges accept them?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;

-- 101. Should I take PCB in Class 11 if I am not sure about becoming a doctor?
INSERT INTO community_questions (user_id, admin_id, category_id, question_text, is_verified, status, is_active, views, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), (SELECT id FROM community_categories WHERE slug = 'college-courses'), 'Should I take PCB in Class 11 if I am not sure about becoming a doctor?', 1, 'approved', 1, 0,
       NOW() - INTERVAL 3 MINUTE, NOW() - INTERVAL 3 MINUTE FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM (SELECT question_text FROM community_questions) x WHERE x.question_text = 'Should I take PCB in Class 11 if I am not sure about becoming a doctor?');
INSERT INTO community_replies (user_id, admin_id, question_id, parent_id, content, status, is_active, created_at, updated_at)
SELECT NULL, (SELECT MIN(id) FROM `admin`), cq.id, NULL, 'Yes, PCB is a good choice if you enjoy biology, even if you are not sure about MBBS. Besides medicine, PCB leads to nursing, pharmacy, physiotherapy, veterinary science, biotechnology, microbiology, agriculture, nutrition, psychology and allied health courses, and many of these are well paid and in demand. What PCB closes is engineering and some maths-based courses, so if you might want those, consider PCMB or take maths as an extra subject.', 'approved', 1,
       cq.created_at + INTERVAL 1 MINUTE, cq.created_at + INTERVAL 1 MINUTE
FROM community_questions cq
WHERE cq.question_text = 'Should I take PCB in Class 11 if I am not sure about becoming a doctor?'
  AND NOT EXISTS (SELECT 1 FROM community_replies r WHERE r.question_id = cq.id AND r.admin_id IS NOT NULL)
ORDER BY cq.id LIMIT 1;
