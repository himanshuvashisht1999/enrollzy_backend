-- Phase 2a: programmes for name-only institutes from official counselling data already on live (CSAB 2026 / JoSAA, UCEED)
-- Safe to import twice: a programme is added only if the institute has no active programme for that course yet
SET NAMES utf8mb4;
START TRANSACTION;
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-5502', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-9cad', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-9909', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-d128', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-f3db', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1294, 'B.Tech Biotechnology', 'b-tech-biotechnology-104f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 1294)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1294 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1588, 'B.Tech Computer Science and Engineering Artificial Intelligence and Data Science', 'btech-computer-science-and-engineering-artificial-intelligence-and-data-science-fa67', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 1588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-60d6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-3a38', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    4633, 'B.Tech Electronics and Communication Engineering (VLSI Design and Technology)', 'b-tech-electronics-and-communication-engineering-vlsi-design-and-technology-91a5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 4633)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 4633 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-adee', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6433, 'B.Tech + M.Tech (Dual Degree) in Chemical Engineering', 'btech-mtech-dual-degree-in-chemical-engineering-9e69', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6433)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6433 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6438, 'Integrated M.Sc in Chemistry', 'integrated-msc-in-chemistry-b5e2', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '41', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6438)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6438 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6462, 'B.Tech in Electrical and Electronics Engineering (Electric Mobility)', 'btech-in-electrical-and-electronics-engineering-electric-mobility-ad22', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6462)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6462 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6487, 'Integrated M.Sc in Mathematics', 'integrated-msc-in-mathematics-6cd9', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 15, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6487)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6487 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6496, 'B.Tech + M.Tech (Dual Degree) in Metallurgical and Materials Engineering', 'btech-mtech-dual-degree-in-metallurgical-and-materials-engineering-d81b', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 16, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6496)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6496 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6501, 'Integrated M.Sc in Physics', 'integrated-msc-in-physics-749f', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 17, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-warangal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6501)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6501 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-14ee', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-8d4e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-5b95', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-d123', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-d23b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-43bc', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-64f3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-89a8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6419, 'B.Tech + M.Tech (Dual Degree) in Engineering and Computational Mechanics', 'btech-mtech-dual-degree-in-engineering-and-computational-mechanics-d60b', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6419)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6419 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6460, 'B.Tech in Electrical Engineering with E Mobility', 'btech-in-electrical-engineering-with-e-mobility-5a51', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6460)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6460 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6472, 'B.Tech in Energy and Electrical Vehicle Engineering', 'btech-in-energy-and-electrical-vehicle-engineering-9fc1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6472)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6472 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6490, 'B.Tech + M.Tech (Dual Degree) in Mathematics and Data Science', 'btech-mtech-dual-degree-in-mathematics-and-data-science-076e', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6490)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6490 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6503, 'Bachelor of Planning', 'bachelor-of-planning-e11d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'maulana-azad-national-institute-of-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6503)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6503 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-ddc7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-50dd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-5ba5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-ec34', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-26d7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1294, 'B.Tech Biotechnology', 'b-tech-biotechnology-13ea', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 1294)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1294 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-b965', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-8431', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5715, 'B.Tech in Materials Engineering', 'b-tech-in-materials-engineering-bb5b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 5715)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5715 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6474, 'B.Tech in Engineering and Computational Mechanics', 'btech-in-engineering-and-computational-mechanics-7d24', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'motilal-nehru-national-institute-of-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6474)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6474 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-8765', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-392b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-2d86', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    469, 'B.Tech – Electronics and Instrumentation Engineering', 'btech-electronics-and-instrumentation-engineering-f8b5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 469)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 469 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-1e16', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-85d2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1361, 'B.Sc + M.Sc Chemistry (Dual Degree)', 'bsc-msc-chemistry-dual-degree-7699', '[\"exm:16\"]', 'Regular', '5 Years', '1', '20', '41', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 1361)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1361 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-cc9c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    4170, 'B.Tech Production Engineering', 'btech-production-engineering-78ea', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 4170)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 4170 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6431, 'B.Tech in Biotechnology and Biochemical Engineering', 'btech-in-biotechnology-and-biochemical-engineering-84ac', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 6431)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6431 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6442, 'B.Tech + M.Tech (Dual Degree) in Computational Mathematics', 'btech-mtech-dual-degree-in-computational-mathematics-5172', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 6442)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6442 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6473, 'B.Tech + M.Tech (Dual Degree) in Engineering Physics', 'btech-mtech-dual-degree-in-engineering-physics-33e0', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 6473)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6473 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6485, 'B.Sc + M.Sc (Dual Degree) in Mathematics and Computing', 'bsc-msc-dual-degree-in-mathematics-and-computing-ac44', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 6485)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6485 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6499, 'B.Sc + M.Sc (Dual Degree) in Physics', 'bsc-msc-dual-degree-in-physics-4806', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 6499)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6499 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-b81d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-1d74', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-abc3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-de70', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-1420', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1608, 'B.Tech VLSI Design and Technology', 'btech-vlsi-design-and-technology-ffcd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 1608)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1608 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3144, 'B.Tech Aerospace Engineering', 'btech-aerospace-engineering-db28', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 3144)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3144 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-ecf7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-37a2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-0b48', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-17db', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-a039', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-36c9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1294, 'B.Tech Biotechnology', 'b-tech-biotechnology-f155', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1294)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1294 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-d6fd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-34b6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-938f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6430, 'B.Tech + M.Tech (Dual Degree) in Biotechnology', 'btech-mtech-dual-degree-in-biotechnology-77f4', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6430)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6430 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6433, 'B.Tech + M.Tech (Dual Degree) in Chemical Engineering', 'btech-mtech-dual-degree-in-chemical-engineering-fab1', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6433)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6433 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6438, 'Integrated M.Sc in Chemistry', 'integrated-msc-in-chemistry-d658', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '41', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-durgapur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6438)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6438 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-7b95', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-goa' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-171d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-goa' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-cdd1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-goa' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-2f7e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-goa' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-6391', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-goa' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-8c17', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-97b0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-07c0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-fc4d', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-799d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-08c5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    696, 'B.Tech (Engineering Physics)', 'btech-engineering-physics-d519', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 696)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 696 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-d38f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-952a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5841, 'B.Tech in Materials Science and Engineering', 'btech-in-materials-science-and-engineering-d870', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 5841)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5841 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6448, 'B.Tech + M.Tech (Dual Degree) in Computer Science and Engineering', 'btech-mtech-dual-degree-in-computer-science-and-engineering-e1ec', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6448)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6448 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6465, 'B.Tech + M.Tech (Dual Degree) in Electronics and Communication Engineering', 'btech-mtech-dual-degree-in-electronics-and-communication-engineering-b7cf', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-hamirpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6465)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6465 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-b426', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-213d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-6bcb', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-b23a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-7fd3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-1c33', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2084, 'B.Tech Mining Engineering', 'b-tech-mining-engineering-7b42', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '102', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 2084)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2084 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-290a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-5e07', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6413, 'B.Tech in Artificial Intelligence', 'btech-in-artificial-intelligence-a5d1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6413)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6413 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6443, 'B.Tech in Computational and Data Science', 'btech-in-computational-and-data-science-ea06', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-karnataka-surathkal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6443)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6443 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-49af', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-meghalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-4c31', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-meghalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-8b27', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-meghalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-487e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-meghalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-8f23', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-meghalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-84c5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-nagaland' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-3ead', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-nagaland' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-7765', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-nagaland' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-3ddb', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-nagaland' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    469, 'B.Tech – Electronics and Instrumentation Engineering', 'btech-electronics-and-instrumentation-engineering-43d8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-nagaland' AND EXISTS (SELECT 1 FROM courses WHERE id = 469)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 469 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-6693', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-nagaland' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-d8da', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-0538', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-f771', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-e883', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    93, 'B. Tech in Electronics Engineering (VLSI Design and Technology)', 'b-tech-electronics-engineering-vlsi-design-and-technology-0274', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 93)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 93 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-1c64', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-53e4', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-d9e9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6435, 'B.Tech + M.Tech (Dual Degree) in Chemical Technology', 'btech-mtech-dual-degree-in-chemical-technology-b076', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6435)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6435 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6440, 'B.Tech + M.Tech (Dual Degree) in Civil Engineering with Specialization in Construction Technology and Management', 'btech-mtech-dual-degree-in-civil-engineering-with-specialization-in-construction-technology-and-management-401f', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6440)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6440 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6450, 'B.Tech + M.Tech (Dual Degree) in Computer Science and Engineering with Specialization in Cyber Security', 'btech-mtech-dual-degree-in-computer-science-and-engineering-with-specialization-in-cyber-security-6a68', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6450)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6450 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6451, 'B.Tech + M.Tech (Dual Degree) in Computer Science and Engineering with Specialization in Data Science', 'btech-mtech-dual-degree-in-computer-science-and-engineering-with-specialization-in-data-science-d752', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6451)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6451 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6461, 'B.Tech + M.Tech (Dual Degree) in Electrical Engineering with Specialization In Power System Engineering', 'btech-mtech-dual-degree-in-electrical-engineering-with-specialization-in-power-system-engineering-b43d', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6461)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6461 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6468, 'B.Tech + M.Tech (Dual Degree) in Electronics and Communication Engineering with Specialization in Microelectronics and VLSI System Design', 'btech-mtech-dual-degree-in-electronics-and-communication-engineering-with-specialization-in-microelectronics-and-vlsi-system-design-21c9', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6468)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6468 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6484, 'B.Tech + M.Tech (Dual Degree) in Material Science and Engineering', 'btech-mtech-dual-degree-in-material-science-and-engineering-0722', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 15, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6484)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6484 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6489, 'B.Tech + M.Tech (Dual Degree) in Mathematics and Computing Technology', 'btech-mtech-dual-degree-in-mathematics-and-computing-technology-da3b', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 16, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6489)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6489 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6492, 'B.Tech + M.Tech (Dual Degree) in Mechanical Engineering with Specialization in Manufacturing and Industrial Engineering', 'btech-mtech-dual-degree-in-mechanical-engineering-with-specialization-in-manufacturing-and-industrial-engineering-521b', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 17, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6492)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6492 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6495, 'B.Tech in Mechatronics and Automation Engineering', 'btech-in-mechatronics-and-automation-engineering-027f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 18, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 6495)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6495 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-b27c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-puducherry' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-fe4f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-puducherry' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-29cc', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-puducherry' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-ba44', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-puducherry' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-a0a8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-puducherry' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-9475', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-7d8b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-44d4', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-3af8', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-ecfe', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-62a2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-4d27', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1294, 'B.Tech Biotechnology', 'b-tech-biotechnology-dfbd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1294)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1294 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2084, 'B.Tech Mining Engineering', 'b-tech-mining-engineering-4a2b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '102', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2084)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2084 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-3836', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-314c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6087, 'B.Tech in Biomedical Engineering', 'b-tech-in-biomedical-engineering-ec8e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '105', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6087)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6087 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-d79d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-sikkim' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-42ec', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-sikkim' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-b50d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-sikkim' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-5e05', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-sikkim' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1129, 'B.Tech Artificial Intelligence & Machine Learning', 'btech-artificial-intelligence-machine-learning-735e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-sikkim' AND EXISTS (SELECT 1 FROM courses WHERE id = 1129)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1129 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-a863', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-sikkim' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-643e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-arunachal-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-e6b0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-arunachal-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-688f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-arunachal-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-be35', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-arunachal-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-49f4', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-arunachal-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5584, 'B.Tech in Biosciences and Bioengineering', 'b-tech-in-biosciences-and-bioengineering-4fa9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-arunachal-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 5584)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5584 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-893e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-e4a2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-da39', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-de89', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1389, 'B.Tech Production and Industrial Engineering', 'btech-production-and-industrial-engineering-228f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1389)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1389 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-c285', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-e433', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6474, 'B.Tech in Engineering and Computational Mechanics', 'btech-in-engineering-and-computational-mechanics-5627', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-jamshedpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6474)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6474 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-06ae', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-7206', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-dbf0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-3069', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-2dfd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-7f2b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-52ea', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1129, 'B.Tech Artificial Intelligence & Machine Learning', 'btech-artificial-intelligence-machine-learning-500e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 1129)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1129 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1389, 'B.Tech Production and Industrial Engineering', 'btech-production-and-industrial-engineering-3cad', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 1389)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1389 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-41b9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-cd2c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6439, 'B.Tech + M.Tech (Dual Degree) in Civil Engineering', 'btech-mtech-dual-degree-in-civil-engineering-dc7b', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6439)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6439 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6448, 'B.Tech + M.Tech (Dual Degree) in Computer Science and Engineering', 'btech-mtech-dual-degree-in-computer-science-and-engineering-7333', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6448)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6448 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6459, 'B.Tech + M.Tech (Dual Degree) in Electrical Engineering', 'btech-mtech-dual-degree-in-electrical-engineering-2d59', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6459)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6459 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6465, 'B.Tech + M.Tech (Dual Degree) in Electronics and Communication Engineering', 'btech-mtech-dual-degree-in-electronics-and-communication-engineering-77a0', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 15, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6465)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6465 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6479, 'B.Tech in Industrial Internet of Things', 'btech-in-industrial-internet-of-things-227a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 16, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6479)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6479 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6491, 'B.Tech + M.Tech (Dual Degree) in Mechanical Engineering', 'btech-mtech-dual-degree-in-mechanical-engineering-3f74', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 17, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6491)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6491 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6497, 'B.Tech in Microelectronics and VLSI Engineering', 'btech-in-microelectronics-and-vlsi-engineering-ae19', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 18, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6497)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6497 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6506, 'B.Tech in Robotics and Automation', 'btech-in-robotics-and-automation-82bb', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 19, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6506)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6506 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6507, 'B.Tech in Sustainable Energy Technologies', 'btech-in-sustainable-energy-technologies-08df', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 20, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-kurukshetra' AND EXISTS (SELECT 1 FROM courses WHERE id = 6507)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6507 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-c9b1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-8b2d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-285b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-39d2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-cc8e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6439, 'B.Tech + M.Tech (Dual Degree) in Civil Engineering', 'btech-mtech-dual-degree-in-civil-engineering-f897', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6439)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6439 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6448, 'B.Tech + M.Tech (Dual Degree) in Computer Science and Engineering', 'btech-mtech-dual-degree-in-computer-science-and-engineering-bbe2', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6448)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6448 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6459, 'B.Tech + M.Tech (Dual Degree) in Electrical Engineering', 'btech-mtech-dual-degree-in-electrical-engineering-ae8a', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6459)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6459 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6465, 'B.Tech + M.Tech (Dual Degree) in Electronics and Communication Engineering', 'btech-mtech-dual-degree-in-electronics-and-communication-engineering-d144', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6465)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6465 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6491, 'B.Tech + M.Tech (Dual Degree) in Mechanical Engineering', 'btech-mtech-dual-degree-in-mechanical-engineering-a9c9', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6491)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6491 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-3f2a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-mizoram' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-9a67', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-mizoram' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-3fe5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-mizoram' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-c664', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-mizoram' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-53af', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-mizoram' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-1317', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-mizoram' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6434, 'B.Tech in Chemical Science and Technology', 'btech-in-chemical-science-and-technology-74ae', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-mizoram' AND EXISTS (SELECT 1 FROM courses WHERE id = 6434)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6434 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-2245', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-ebba', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-a500', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-07c0', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    469, 'B.Tech – Electronics and Instrumentation Engineering', 'btech-electronics-and-instrumentation-engineering-a1f3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 469)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 469 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-ffbf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-e4e7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    696, 'B.Tech (Engineering Physics)', 'btech-engineering-physics-46f2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 696)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 696 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1294, 'B.Tech Biotechnology', 'b-tech-biotechnology-2266', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 1294)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1294 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2084, 'B.Tech Mining Engineering', 'b-tech-mining-engineering-fd6a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '102', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 2084)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2084 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-f31e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2416, 'B.Tech Ceramic Engineering', 'btech-ceramic-engineering-a5ac', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 2416)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2416 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-9b4a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-9c5d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6085, 'B.Tech + M.Tech Dual Degree in Mining Engineering', 'b-tech-plus-m-tech-dual-degree-in-mining-engineering-fa11', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '102', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 15, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6085)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6085 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6087, 'B.Tech in Biomedical Engineering', 'b-tech-in-biomedical-engineering-7d92', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '105', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 16, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6087)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6087 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6413, 'B.Tech in Artificial Intelligence', 'btech-in-artificial-intelligence-85ec', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 17, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6413)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6413 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6432, 'B.Tech in Ceramic Engineering + M.Tech in Industrial Ceramic (Dual Degree)', 'btech-in-ceramic-engineering-mtech-in-industrial-ceramic-dual-degree-a777', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 18, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6432)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6432 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6433, 'B.Tech + M.Tech (Dual Degree) in Chemical Engineering', 'btech-mtech-dual-degree-in-chemical-engineering-a2f3', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 19, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6433)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6433 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6438, 'Integrated M.Sc in Chemistry', 'integrated-msc-in-chemistry-86af', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '41', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 20, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6438)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6438 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6476, 'B.Tech in Food Process Engineering', 'btech-in-food-process-engineering-7010', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '48', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 21, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6476)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6476 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6478, 'B.Tech in Industrial Design', 'btech-in-industrial-design-a934', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '58', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 22, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6478)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6478 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6483, 'Integrated M.Sc in Life Science', 'integrated-msc-in-life-science-338e', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '67', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 23, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6483)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6483 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6496, 'B.Tech + M.Tech (Dual Degree) in Metallurgical and Materials Engineering', 'btech-mtech-dual-degree-in-metallurgical-and-materials-engineering-8d3f', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 24, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-rourkela' AND EXISTS (SELECT 1 FROM courses WHERE id = 6496)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6496 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-e17c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-silchar' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-babe', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-silchar' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-9e2f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-silchar' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    469, 'B.Tech – Electronics and Instrumentation Engineering', 'btech-electronics-and-instrumentation-engineering-47c2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-silchar' AND EXISTS (SELECT 1 FROM courses WHERE id = 469)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 469 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-904f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-silchar' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-8b30', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-silchar' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-33b1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-a614', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-8214', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-e87d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-c488', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-094b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-38dd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-6808', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-c498', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-uttarakhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-0855', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-uttarakhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-d839', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-uttarakhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-f281', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-uttarakhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-8544', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-uttarakhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-b4b9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-754a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-8984', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-3e32', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-cbe6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    696, 'B.Tech (Engineering Physics)', 'btech-engineering-physics-363c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 696)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 696 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1079, 'B.Tech in Electronics and VLSI Engineering', 'btech-in-electronics-and-vlsi-engineering-8a43', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 1079)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1079 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-b2ba', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-8c70', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6413, 'B.Tech in Artificial Intelligence', 'btech-in-artificial-intelligence-71d1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 6413)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6413 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6414, 'Integrated B.Tech + M.Tech in Artificial Intelligence', 'integrated-btech-mtech-in-artificial-intelligence-41e9', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 6414)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6414 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6437, 'Integrated B.Sc + M.Sc in Chemistry', 'integrated-bsc-msc-in-chemistry-aaa5', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '41', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 6437)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6437 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6477, 'B.Tech in Industrial Chemistry', 'btech-in-industrial-chemistry-5e1b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '41', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 6477)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6477 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6486, 'Integrated B.Sc + M.Sc in Mathematics', 'integrated-bsc-msc-in-mathematics-d6be', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 6486)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6486 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6500, 'Integrated B.Sc + M.Sc in Physics', 'integrated-bsc-msc-in-physics-76f3', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 15, NOW(), NOW()
FROM organisations o WHERE o.slug = 'sardar-vallabhbhai-national-institute-of-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 6500)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6500 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-bdfd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-53cd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-edf0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-b653', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    93, 'B. Tech in Electronics Engineering (VLSI Design and Technology)', 'b-tech-electronics-engineering-vlsi-design-and-technology-7dca', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 93)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 93 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-db75', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-9692', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    696, 'B.Tech (Engineering Physics)', 'btech-engineering-physics-dd1c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 696)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 696 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1588, 'B.Tech Computer Science and Engineering Artificial Intelligence and Data Science', 'btech-computer-science-and-engineering-artificial-intelligence-and-data-science-f0cd', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2084, 'B.Tech Mining Engineering', 'b-tech-mining-engineering-b284', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '102', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2084)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2084 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-2d4d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-acd2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-59b0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6436, 'B.Tech in Chemical Technology (Bioprocess Technology)', 'btech-in-chemical-technology-bioprocess-technology-3699', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'visvesvaraya-national-institute-of-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6436)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6436 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-dbc0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-176e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-92c9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-b53e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-6584', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1294, 'B.Tech Biotechnology', 'b-tech-biotechnology-ec3b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 1294)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1294 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-c1c5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-d558', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technology-andhra-pradesh' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-9edf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-d46a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-ffcd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-6285', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-552d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-3b7d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2084, 'B.Tech Mining Engineering', 'b-tech-mining-engineering-d8f1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '102', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2084)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2084 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-ad6a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3098, 'B.Tech Electronics and Telecommunication Engineering', 'btech-electronics-and-telecommunication-engineering-37a3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3098)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3098 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3144, 'B.Tech Aerospace Engineering', 'btech-aerospace-engineering-08da', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3144)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3144 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-40be', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6410, 'Integrated M.Sc in Applied Geology', 'integrated-msc-in-applied-geology-86d4', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '45', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6410)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6410 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6438, 'Integrated M.Sc in Chemistry', 'integrated-msc-in-chemistry-60d6', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '41', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 13, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6438)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6438 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6501, 'Integrated M.Sc in Physics', 'integrated-msc-in-physics-ce6b', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 14, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-engineering-science-and-technology-shibpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6501)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6501 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-5982', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kota' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-ef0a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kota' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6086, 'B.Tech in Artificial Intelligence and Data Engineering', 'b-tech-in-artificial-intelligence-and-data-engineering-0091', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kota' AND EXISTS (SELECT 1 FROM courses WHERE id = 6086)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6086 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-014b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-guwahati' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-bea1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-guwahati' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6464, 'B.Tech in Electronics Communication and Artificial Intelligence', 'btech-in-electronics-communication-and-artificial-intelligence-77a0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-guwahati' AND EXISTS (SELECT 1 FROM courses WHERE id = 6464)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6464 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-49f8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kalyani' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1588, 'B.Tech Computer Science and Engineering Artificial Intelligence and Data Science', 'btech-computer-science-and-engineering-artificial-intelligence-and-data-science-4f5a', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kalyani' AND EXISTS (SELECT 1 FROM courses WHERE id = 1588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-2322', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kalyani' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-506f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kalyani' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-2d39', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-sonepat' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-5a61', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-sonepat' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1586, 'B.Tech Computer Science and Engineering Artificial Intelligence', 'btech-computer-science-and-engineering-artificial-intelligence-2432', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-sonepat' AND EXISTS (SELECT 1 FROM courses WHERE id = 1586)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1586 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6444, 'B.Tech in Computer Science and Engineering (Data Science and Analytics)', 'btech-in-computer-science-and-engineering-data-science-and-analytics-e0c3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-sonepat' AND EXISTS (SELECT 1 FROM courses WHERE id = 6444)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6444 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-fe51', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-una' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-3759', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-una' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1596, 'B.Tech Computer Science and Engineering Data Science', 'btech-computer-science-and-engineering-data-science-0d6e', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-una' AND EXISTS (SELECT 1 FROM courses WHERE id = 1596)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1596 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-abb6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-una' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-04cb', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-sri-city' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-869c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-sri-city' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-1f2d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-sri-city' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-5ae8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-1228', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-c803', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-bd96', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-dae1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6411, 'B.Tech in Applied and Computational Physics', 'btech-in-applied-and-computational-physics-ac10', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara' AND EXISTS (SELECT 1 FROM courses WHERE id = 6411)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6411 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6413, 'B.Tech in Artificial Intelligence', 'btech-in-artificial-intelligence-da7f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara' AND EXISTS (SELECT 1 FROM courses WHERE id = 6413)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6413 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-2897', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-e0e4', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6418, 'B.Tech + MBA (Dual Degree) in Information Technology - Business Informatics', 'btech-mba-dual-degree-in-information-technology-business-informatics-efc4', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '28', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6418)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6418 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6465, 'B.Tech + M.Tech (Dual Degree) in Electronics and Communication Engineering', 'btech-mtech-dual-degree-in-electronics-and-communication-engineering-7b33', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6465)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6465 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6480, 'B.Tech + M.Tech (Dual Degree) in Information Technology', 'btech-mtech-dual-degree-in-information-technology-8eb7', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6480)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6480 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6481, 'B.Tech in Information Technology - Business Informatics', 'btech-in-information-technology-business-informatics-0bde', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '28', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6481)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6481 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-bef8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-76f6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    696, 'B.Tech (Engineering Physics)', 'btech-engineering-physics-93d2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 696)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 696 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1586, 'B.Tech Computer Science and Engineering Artificial Intelligence', 'btech-computer-science-and-engineering-artificial-intelligence-602d', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 1586)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1586 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-c007', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6420, 'B.Tech in Mechanical Engineering + M.Tech in AI and Robotics (Dual Degree)', 'btech-in-mechanical-engineering-mtech-in-ai-and-robotics-dual-degree-429e', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 6420)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6420 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6427, 'B.Tech in Electronics and Communication Engineering + M.Tech in Communication Systems (Dual Degree)', 'btech-in-electronics-and-communication-engineering-mtech-in-communication-systems-dual-degree-322c', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 6427)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6427 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6428, 'B.Tech in Electronics and Communication Engineering + M.Tech in Microelectronics and VLSI Systems (Dual Degree)', 'btech-in-electronics-and-communication-engineering-mtech-in-microelectronics-and-vlsi-systems-dual-degree-0199', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 6428)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6428 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6448, 'B.Tech + M.Tech (Dual Degree) in Computer Science and Engineering', 'btech-mtech-dual-degree-in-computer-science-and-engineering-3405', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 6448)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6448 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6457, 'B.Tech in Design Engineering', 'btech-in-design-engineering-0404', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '58', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 6457)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6457 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6508, 'B.Tech in Smart Manufacturing', 'btech-in-smart-manufacturing-e841', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram' AND EXISTS (SELECT 1 FROM courses WHERE id = 6508)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6508 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-4bf9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-7666', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-55b6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6508, 'B.Tech in Smart Manufacturing', 'btech-in-smart-manufacturing-841d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6508)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6508 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-9f84', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-senapati-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1588, 'B.Tech Computer Science and Engineering Artificial Intelligence and Data Science', 'btech-computer-science-and-engineering-artificial-intelligence-and-data-science-f921', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-senapati-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-aab9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-senapati-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-d403', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-senapati-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6452, 'B.Tech in Computer Science and Engineering with specialization in Quantum Technologies', 'btech-in-computer-science-and-engineering-with-specialization-in-quantum-technologies-aeb7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-senapati-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6452)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6452 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6470, 'B.Tech in Electronics and Communication Engineering with specialization in VLSI and Embedded Systems', 'btech-in-electronics-and-communication-engineering-with-specialization-in-vlsi-and-embedded-systems-3804', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-senapati-manipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6470)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6470 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-72af', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-tiruchirappalli' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1588, 'B.Tech Computer Science and Engineering Artificial Intelligence and Data Science', 'btech-computer-science-and-engineering-artificial-intelligence-and-data-science-19de', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-tiruchirappalli' AND EXISTS (SELECT 1 FROM courses WHERE id = 1588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-e321', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-tiruchirappalli' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    4633, 'B.Tech Electronics and Communication Engineering (VLSI Design and Technology)', 'b-tech-electronics-and-communication-engineering-vlsi-design-and-technology-65b5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-tiruchirappalli' AND EXISTS (SELECT 1 FROM courses WHERE id = 4633)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 4633 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-08b8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-lucknow' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1074, 'B.Tech in Computer Science and Artificial Intelligence', 'btech-in-computer-science-and-artificial-intelligence-1b46', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-lucknow' AND EXISTS (SELECT 1 FROM courses WHERE id = 1074)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1074 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6445, 'B.Tech in Computer Science', 'btech-in-computer-science-1b0e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-lucknow' AND EXISTS (SELECT 1 FROM courses WHERE id = 6445)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6445 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6447, 'B.Tech in Computer Science and Business', 'btech-in-computer-science-and-business-4fdf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '28', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-lucknow' AND EXISTS (SELECT 1 FROM courses WHERE id = 6447)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6447 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-f3ce', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-dharwad' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-1791', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-dharwad' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6415, 'B.Tech in Artificial Intelligence and Computing', 'btech-in-artificial-intelligence-and-computing-ed89', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-dharwad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6415)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6415 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6455, 'B.Tech in Data Science and Artificial Intelligence', 'btech-in-data-science-and-artificial-intelligence-5daa', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-dharwad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6455)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6455 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-e0bf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-345a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6416, 'B.Tech + M.Tech (Dual Degree) in Artificial Intelligence and Data Science', 'btech-mtech-dual-degree-in-artificial-intelligence-and-data-science-b3bb', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 6416)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6416 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6448, 'B.Tech + M.Tech (Dual Degree) in Computer Science and Engineering', 'btech-mtech-dual-degree-in-computer-science-and-engineering-e846', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 6448)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6448 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6465, 'B.Tech + M.Tech (Dual Degree) in Electronics and Communication Engineering', 'btech-mtech-dual-degree-in-electronics-and-communication-engineering-672f', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 6465)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6465 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6469, 'B.Tech in Electronics and Communication Engineering with specialization in Design and Manufacturing', 'btech-in-electronics-and-communication-engineering-with-specialization-in-design-and-manufacturing-6680', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 6469)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6469 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6491, 'B.Tech + M.Tech (Dual Degree) in Mechanical Engineering', 'btech-mtech-dual-degree-in-mechanical-engineering-2c64', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 6491)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6491 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6493, 'B.Tech in Mechanical Engineering with specialization in Design and Manufacturing', 'btech-in-mechanical-engineering-with-specialization-in-design-and-manufacturing-4091', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-design-and-manufacturing-kurnool' AND EXISTS (SELECT 1 FROM courses WHERE id = 6493)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6493 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-e681', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kottayam' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1588, 'B.Tech Computer Science and Engineering Artificial Intelligence and Data Science', 'btech-computer-science-and-engineering-artificial-intelligence-and-data-science-e429', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kottayam' AND EXISTS (SELECT 1 FROM courses WHERE id = 1588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-6758', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kottayam' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-43dc', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kottayam' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-897e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-kottayam' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-2422', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1588, 'B.Tech Computer Science and Engineering Artificial Intelligence and Data Science', 'btech-computer-science-and-engineering-artificial-intelligence-and-data-science-834c', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 1588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-cd3b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-fd15', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6467, 'B.Tech in Electronics and Communication Engineering (with Specialization of Embedded Systems and Internet of Things)', 'btech-in-electronics-and-communication-engineering-with-specialization-of-embedded-systems-and-internet-of-things-25c1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 6467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-d5c5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-7bab', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1601, 'B.Tech Electronics and Communication Engineering Internet of Things', 'btech-electronics-and-communication-engineering-internet-of-things-5c8c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 1601)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1601 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-d31d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6444, 'B.Tech in Computer Science and Engineering (Data Science and Analytics)', 'btech-in-computer-science-and-engineering-data-science-and-analytics-b7a5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6444)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6444 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6446, 'B.Tech in Computer Science and Engineering (Human Computer Interaction and Gaming Technology)', 'btech-in-computer-science-and-engineering-human-computer-interaction-and-gaming-technology-56c8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-nagpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6446)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6446 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-865b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-pune' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-aa85', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-pune' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-3ca1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-pune' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6453, 'B.Tech in Cyber Security', 'btech-in-cyber-security-7ef2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-pune' AND EXISTS (SELECT 1 FROM courses WHERE id = 6453)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6453 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6498, 'B.Tech in Microelectronics and VLSI Design', 'btech-in-microelectronics-and-vlsi-design-8e1d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-pune' AND EXISTS (SELECT 1 FROM courses WHERE id = 6498)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6498 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-8283', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhagalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-7a4c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhagalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-5d95', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhagalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6495, 'B.Tech in Mechatronics and Automation Engineering', 'btech-in-mechatronics-and-automation-engineering-518d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhagalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6495)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6495 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-114a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-f8dd', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1586, 'B.Tech Computer Science and Engineering Artificial Intelligence', 'btech-computer-science-and-engineering-artificial-intelligence-cb03', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 1586)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1586 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-4fd7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1596, 'B.Tech Computer Science and Engineering Data Science', 'btech-computer-science-and-engineering-data-science-91d0', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 1596)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1596 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-8e58', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-d91f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6449, 'B.Tech in Computer Science and Engineering (Cyber Physical System)', 'btech-in-computer-science-and-engineering-cyber-physical-system-285c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6449)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6449 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6502, 'B.Tech in Physics and Computational Engineering', 'btech-in-physics-and-computational-engineering-5c89', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '42', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6502)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6502 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-9e7d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-4496', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-b9b7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-7c8d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-ab7b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-surat' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-3617', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-8768', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-raichur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-8bd7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-raichur' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-88c5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-raichur' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-de9a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara-international-campus-diu' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-7861', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara-international-campus-diu' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-0145', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara-international-campus-diu' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6413, 'B.Tech in Artificial Intelligence', 'btech-in-artificial-intelligence-f588', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-information-technology-vadodara-international-campus-diu' AND EXISTS (SELECT 1 FROM courses WHERE id = 6413)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6413 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-3d1d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'assam-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    843, 'B.Tech Agricultural Engineering', 'btech-agricultural-engineering-233f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '104', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'assam-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 843)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 843 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-eda8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'assam-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-08a5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gurukula-kangri-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-9aeb', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gurukula-kangri-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-839b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gurukula-kangri-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-9553', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gurukula-kangri-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6506, 'B.Tech in Robotics and Automation', 'btech-in-robotics-and-automation-18c7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gurukula-kangri-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6506)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6506 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-cf5f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'institute-of-infrastructure-technology-research-and-management' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-362e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'institute-of-infrastructure-technology-research-and-management' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-e37c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'institute-of-infrastructure-technology-research-and-management' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1838, 'B.Tech Computer Engineering', 'b-tech-computer-engineering-c25c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'institute-of-infrastructure-technology-research-and-management' AND EXISTS (SELECT 1 FROM courses WHERE id = 1838)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1838 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-00de', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-ab83', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-ac09', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-fddf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-3cc9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-58b4', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-1d2a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1389, 'B.Tech Production and Industrial Engineering', 'btech-production-and-industrial-engineering-5f00', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 1389)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1389 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-f853', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6409, 'B.Tech in Animation and VFX', 'btech-in-animation-and-vfx-39e3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '58', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'guru-ghasidas-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6409)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6409 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1586, 'B.Tech Computer Science and Engineering Artificial Intelligence', 'btech-computer-science-and-engineering-artificial-intelligence-da2f', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'university-of-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 1586)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1586 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-4a57', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'university-of-allahabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-98d6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-aurangabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6463, 'B.Tech in Electronic Engineering', 'btech-in-electronic-engineering-04b7', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-aurangabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 6463)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6463 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-1d9c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-advanced-manufacturing-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-4a55', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-advanced-manufacturing-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1389, 'B.Tech Production and Industrial Engineering', 'btech-production-and-industrial-engineering-a937', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-advanced-manufacturing-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 1389)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1389 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-735d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-advanced-manufacturing-technology-ranchi' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-2ea3', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'school-of-planning-and-architecture-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6503, 'Bachelor of Planning', 'bachelor-of-planning-85d8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'school-of-planning-and-architecture-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6503)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6503 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-dbf4', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'school-of-planning-and-architecture-new-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6503, 'Bachelor of Planning', 'bachelor-of-planning-13d5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'school-of-planning-and-architecture-new-delhi' AND EXISTS (SELECT 1 FROM courses WHERE id = 6503)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6503 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-fac9', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'school-of-planning-and-architecture-vijayawada' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6503, 'Bachelor of Planning', 'bachelor-of-planning-2152', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'school-of-planning-and-architecture-vijayawada' AND EXISTS (SELECT 1 FROM courses WHERE id = 6503)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6503 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-ba63', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-8aa5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-909b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-4f9f', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    444, 'B.Tech in Robotics and AI', 'btech-in-robotics-and-ai-ddf1', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 444)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 444 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    588, 'B Tech Food Technology', 'b-tech-food-technology-5fda', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '48', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-3002', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1294, 'B.Tech Biotechnology', 'b-tech-biotechnology-8b86', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '38', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 1294)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1294 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-9795', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-945f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5572, 'B.Des', 'b-des-65f3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '47', '58', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'shri-mata-vaishno-devi-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 5572)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5572 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-85da', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-cb6c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6455, 'B.Tech in Data Science and Artificial Intelligence', 'btech-in-data-science-and-artificial-intelligence-0dc0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6455)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6455 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-1b94', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-a29c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-afd2', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    93, 'B. Tech in Electronics Engineering (VLSI Design and Technology)', 'b-tech-electronics-engineering-vlsi-design-and-technology-bf99', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '74', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 93)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 93 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-a15a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1389, 'B.Tech Production and Industrial Engineering', 'btech-production-and-industrial-engineering-a629', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 1389)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1389 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1586, 'B.Tech Computer Science and Engineering Artificial Intelligence', 'btech-computer-science-and-engineering-artificial-intelligence-8bec', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 1586)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1586 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1596, 'B.Tech Computer Science and Engineering Data Science', 'btech-computer-science-and-engineering-data-science-0ecc', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 1596)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1596 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-58ba', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3144, 'B.Tech Aerospace Engineering', 'btech-aerospace-engineering-49bf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 3144)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3144 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-4b97', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 11, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-a919', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 12, NOW(), NOW()
FROM organisations o WHERE o.slug = 'punjab-engineering-college' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-9596', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'international-institute-of-information-technology-bhubaneswar' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-e35a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'international-institute-of-information-technology-bhubaneswar' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-5c45', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'international-institute-of-information-technology-bhubaneswar' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3098, 'B.Tech Electronics and Telecommunication Engineering', 'btech-electronics-and-telecommunication-engineering-ddc5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'international-institute-of-information-technology-bhubaneswar' AND EXISTS (SELECT 1 FROM courses WHERE id = 3098)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3098 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-4daf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-institute-of-technology-kokrajar' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-54a3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-institute-of-technology-kokrajar' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1375, 'B.Tech Food Engineering and Technology', 'btech-food-engineering-and-technology-8104', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '48', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-institute-of-technology-kokrajar' AND EXISTS (SELECT 1 FROM courses WHERE id = 1375)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1375 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2421, 'B.Tech Instrumentation Engineering', 'btech-instrumentation-engineering-d7f5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-institute-of-technology-kokrajar' AND EXISTS (SELECT 1 FROM courses WHERE id = 2421)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2421 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-6b43', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-institute-of-technology-kokrajar' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-503d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-95dc', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-63d5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-3666', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    469, 'B.Tech – Electronics and Instrumentation Engineering', 'btech-electronics-and-instrumentation-engineering-ecef', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 469)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 469 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    617, 'B.Tech in Chemical Engineering', 'btech-in-chemical-engineering-0abe', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 617)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 617 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    639, 'B.Tech in Artificial Intelligence & Data Science', 'btech-in-artificial-intelligence-and-data-science-e01a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 639)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 639 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-3f5c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 8, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-f831', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 9, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6494, 'B.Tech in Mechatronics Engineering', 'btech-in-mechatronics-engineering-7f6b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 10, NOW(), NOW()
FROM organisations o WHERE o.slug = 'puducherry-technological-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 6494)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6494 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-f1de', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'ghani-khan-choudhury-institute-of-engineering-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    588, 'B Tech Food Technology', 'b-tech-food-technology-d11a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '48', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'ghani-khan-choudhury-institute-of-engineering-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-1c50', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'ghani-khan-choudhury-institute-of-engineering-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-3199', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'ghani-khan-choudhury-institute-of-engineering-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6441, 'B.Tech in Civil and Environmental Engineering', 'btech-in-civil-and-environmental-engineering-6c12', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'ghani-khan-choudhury-institute-of-engineering-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 6441)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6441 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6398, 'B.Tech in Food Technology and Management', 'btech-in-food-technology-and-management-38f0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '48', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-food-technology-entrepreneurship-and-management-kundli' AND EXISTS (SELECT 1 FROM courses WHERE id = 6398)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6398 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    588, 'B Tech Food Technology', 'b-tech-food-technology-c6f9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '48', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-food-technology-entrepreneurship-and-management-thanjavur' AND EXISTS (SELECT 1 FROM courses WHERE id = 588)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 588 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-2a55', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-regional-institute-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-92a9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-regional-institute-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-4340', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-regional-institute-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-5e2b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-regional-institute-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    843, 'B.Tech Agricultural Engineering', 'btech-agricultural-engineering-dcd9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '104', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-regional-institute-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 843)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 843 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-53b5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-regional-institute-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6399, 'B.Tech in Handloom and Textile Technology', 'btech-in-handloom-and-textile-technology-a08d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '101', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-handloom-technology-varanasi' AND EXISTS (SELECT 1 FROM courses WHERE id = 6399)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6399 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-43ce', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'chhattisgarh-swami-vivekanand-technical-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-ec08', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'chhattisgarh-swami-vivekanand-technical-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1586, 'B.Tech Computer Science and Engineering Artificial Intelligence', 'btech-computer-science-and-engineering-artificial-intelligence-a123', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'chhattisgarh-swami-vivekanand-technical-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 1586)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1586 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1596, 'B.Tech Computer Science and Engineering Data Science', 'btech-computer-science-and-engineering-data-science-4e56', '[\"exm:16\"]', 'Regular', '4 Years', '1', NULL, NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'chhattisgarh-swami-vivekanand-technical-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 1596)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1596 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1404, 'Integrated M.Tech Chemical Engineering', 'integrated-mtech-chemical-engineering-b32a', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '100', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'institute-of-chemical-technology-mumbai-indianoil-odisha-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 1404)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1404 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    642, 'B.Tech in Information Technology', 'btech-information-technology-92a4', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '27', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-hill-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 642)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 642 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-3f14', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-hill-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6087, 'B.Tech in Biomedical Engineering', 'b-tech-in-biomedical-engineering-e99f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '105', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-hill-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 6087)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6087 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6471, 'B.Tech in Energy Engineering', 'btech-in-energy-engineering-cd1d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'north-eastern-hill-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 6471)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6471 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-2d53', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jammu' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1595, 'B.Tech Computer Science and Engineering Cyber Security', 'btech-computer-science-and-engineering-cyber-security-dac0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jammu' AND EXISTS (SELECT 1 FROM courses WHERE id = 1595)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1595 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-5558', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jammu' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-2421', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jammu' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6466, 'B.Tech in Electronics and Communication Engineering (Avionics)', 'btech-in-electronics-and-communication-engineering-avionics-4744', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jammu' AND EXISTS (SELECT 1 FROM courses WHERE id = 6466)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6466 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-a55c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-harisingh-gour-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    810, 'B.Tech (Aeronautical Engineering)', 'btech-aeronautical-engineering-0d53', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '72', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-harisingh-gour-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 810)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 810 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1375, 'B.Tech Food Engineering and Technology', 'btech-food-engineering-and-technology-5319', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '48', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-harisingh-gour-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 1375)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1375 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-5ec0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-harisingh-gour-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6454, 'B.Tech in Dairy Engineering', 'btech-in-dairy-engineering-8daa', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '133', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-harisingh-gour-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6454)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6454 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6475, 'B.Tech in Fashion and Apparel Engineering', 'btech-in-fashion-and-apparel-engineering-ea15', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '101', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'dr-harisingh-gour-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6475)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6475 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-4d36', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-haryana' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-dd8b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-haryana' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-069c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-haryana' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6504, 'B.Tech in Printing and Packaging Technology', 'btech-in-printing-and-packaging-technology-0fea', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-haryana' AND EXISTS (SELECT 1 FROM courses WHERE id = 6504)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6504 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-aecf', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-deoghar-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-23fc', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-deoghar-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-5187', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-deoghar-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-0b03', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-deoghar-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-4a07', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-deoghar-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6488, 'Integrated M.Sc in Mathematics and Computing', 'integrated-msc-in-mathematics-and-computing-a84d', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-deoghar-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 6488)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6488 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-d5d6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-caeb', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-bd0d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    467, 'B. Tech – Electrical and Electronics Engineering', 'b-tech-electrical-and-electronics-engineering-15fa', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 467)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 467 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-3df9', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-9ca0', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6488, 'Integrated M.Sc in Mathematics and Computing', 'integrated-msc-in-mathematics-and-computing-8af9', '[\"exm:16\"]', 'Regular', '5 Years', '1', '48', '43', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'birla-institute-of-technology-patna-off-campus' AND EXISTS (SELECT 1 FROM courses WHERE id = 6488)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6488 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6399, 'B.Tech in Handloom and Textile Technology', 'btech-in-handloom-and-textile-technology-44c6', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '101', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-handloom-technology-salem' AND EXISTS (SELECT 1 FROM courses WHERE id = 6399)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6399 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6400, 'B.Tech in Artificial Intelligence and Data Science (Transportation and Logistics)', 'btech-in-artificial-intelligence-and-data-science-transportation-and-logistics-9c0b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6400)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6400 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6401, 'B.Tech in Aviation Engineering', 'btech-in-aviation-engineering-e618', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '23', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6401)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6401 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6402, 'B.Tech in Civil Engineering (Rail Engineering)', 'btech-in-civil-engineering-rail-engineering-dd57', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6402)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6402 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6403, 'B.Tech in Electrical Engineering (Rail Engineering)', 'btech-in-electrical-engineering-rail-engineering-339b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6403)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6403 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6404, 'B.Tech in Electronics and Communication Engineering (Rail Engineering)', 'btech-in-electronics-and-communication-engineering-rail-engineering-1ec3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6404)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6404 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6405, 'B.Tech in Mechanical Engineering (Rail Engineering)', 'btech-in-mechanical-engineering-rail-engineering-06c5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6405)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6405 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6406, 'B.Tech in Maritime Engineering', 'btech-in-maritime-engineering-e5f5', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '106', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'gati-shakti-vishwavidyalaya' AND EXISTS (SELECT 1 FROM courses WHERE id = 6406)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6406 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-9c59', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jharkhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-05ab', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jharkhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-787a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jharkhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5590, 'B.Tech in Metallurgical and Materials Engineering', 'b-tech-in-metallurgical-and-materials-engineering-bb49', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '103', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-jharkhand' AND EXISTS (SELECT 1 FROM courses WHERE id = 5590)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5590 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-911a', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-ropar' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    4633, 'B.Tech Electronics and Communication Engineering (VLSI Design and Technology)', 'b-tech-electronics-and-communication-engineering-vlsi-design-and-technology-296c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-ropar' AND EXISTS (SELECT 1 FROM courses WHERE id = 4633)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 4633 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    11, 'B.Tech in Computer Science & Engineering', 'btech-in-computer-science-and-engineering-825e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-patna' AND EXISTS (SELECT 1 FROM courses WHERE id = 11)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 11 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3154, 'B.Tech CSE (IoT and Cyber Security including Blockchain Technology)', 'btech-cse-iot-and-cyber-security-including-blockchain-technology-5580', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-ajmer' AND EXISTS (SELECT 1 FROM courses WHERE id = 3154)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3154 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6407, 'B.Tech in Electronics and Communication Engineering with Minor in Wearable Electronics', 'btech-in-electronics-and-communication-engineering-with-minor-in-wearable-electronics-932d', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-gorakhpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6407)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6407 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6408, 'B.Tech in Computer Science and Engineering with Minor in AI and ML', 'btech-in-computer-science-and-engineering-with-minor-in-ai-and-ml-8b40', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-gorakhpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 6408)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6408 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3144, 'B.Tech Aerospace Engineering', 'btech-aerospace-engineering-dc57', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'rajiv-gandhi-national-aviation-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 3144)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3144 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6412, 'B.Tech in Artificial Intelligence and Data Science - Aviation Systems', 'btech-in-artificial-intelligence-and-data-science-aviation-systems-66b3', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '23', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'rajiv-gandhi-national-aviation-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 6412)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6412 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6466, 'B.Tech in Electronics and Communication Engineering (Avionics)', 'btech-in-electronics-and-communication-engineering-avionics-676e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'rajiv-gandhi-national-aviation-university' AND EXISTS (SELECT 1 FROM courses WHERE id = 6466)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6466 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    59, 'Bachelor of Architecture', 'bachelor-of-architecture-afd8', '[\"exm:16\"]', 'Regular', '5 Years', '1', '58', '62', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'islamic-university-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 59)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 59 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-ddda', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'islamic-university-of-science-and-technology' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    30, 'B.Tech in Mechanical Engineering', 'btech-in-mechanical-engineering-121b', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 30)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 30 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    32, 'B.Tech in Civil Engineering', 'btech-civil-engineering-7100', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '19', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 32)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 32 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-2052', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1129, 'B.Tech Artificial Intelligence & Machine Learning', 'btech-artificial-intelligence-machine-learning-3090', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 1129)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1129 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-a48e', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6458, 'B.Tech in Digital Manufacturing and IoT', 'btech-in-digital-manufacturing-and-iot-4426', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 6, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6458)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6458 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6506, 'B.Tech in Robotics and Automation', 'btech-in-robotics-and-automation-f86f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '18', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 7, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND EXISTS (SELECT 1 FROM courses WHERE id = 6506)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6506 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    615, 'B.Tech Electrical Engineering', 'btech-electrical-engineering-ee-5a6c', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '20', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-karnataka' AND EXISTS (SELECT 1 FROM courses WHERE id = 615)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 615 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-854f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-karnataka' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    2128, 'B.Tech in Mathematics and Computing', 'btech-in-mathematics-and-computing-0768', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 3, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-karnataka' AND EXISTS (SELECT 1 FROM courses WHERE id = 2128)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 2128 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    3680, 'B.Tech Electronics and Communication Engineering', 'btech-electronics-and-communication-engineering-e5d8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', NULL, 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 4, NOW(), NOW()
FROM organisations o WHERE o.slug = 'central-university-of-karnataka' AND EXISTS (SELECT 1 FROM courses WHERE id = 3680)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 3680 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-f955', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-agartala' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-e1eb', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-aizawl' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    6482, 'B.Tech in Internet of Things (IoT)', 'btech-in-internet-of-things-iot-fdb8', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '21', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 2, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-aizawl' AND EXISTS (SELECT 1 FROM courses WHERE id = 6482)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 6482 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-daae', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-imphal' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-ae8f', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-calicut' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-6363', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-kohima' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    1593, 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning-e639', '[\"exm:16\"]', 'Regular', '4 Years', '1', '48', '17', 'Admission is on the JEE Main rank through JoSAA counselling; seats left vacant after JoSAA are offered in the CSAB special rounds.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'national-institute-of-electronics-and-information-technology-srinagar' AND EXISTS (SELECT 1 FROM courses WHERE id = 1593)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 1593 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5572, 'B.Des', 'b-des-8d15', '[\"exm:17\"]', 'Regular', '4 Years', '1', '47', '58', 'Admission is on the UCEED rank through the UCEED B.Des. seat allotment run by IIT Bombay.', 1, 5, NOW(), NOW()
FROM organisations o WHERE o.slug = 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur' AND EXISTS (SELECT 1 FROM courses WHERE id = 5572)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5572 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5572, 'B.Des', 'b-des-cffd', '[\"exm:17\"]', 'Regular', '4 Years', '1', '47', '58', 'Admission is on the UCEED rank through the UCEED B.Des. seat allotment run by IIT Bombay.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-technology-hyderabad' AND EXISTS (SELECT 1 FROM courses WHERE id = 5572)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5572 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5572, 'B.Des', 'b-des-ddeb', '[\"exm:17\"]', 'Regular', '4 Years', '1', '47', '58', 'Admission is on the UCEED rank through the UCEED B.Des. seat allotment run by IIT Bombay.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-technology-indore' AND EXISTS (SELECT 1 FROM courses WHERE id = 5572)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5572 AND x.status = 1);
INSERT INTO organisation_courses (organisation_id, campus_id, course_id, academic_unit_name, slug, entrance_exam_ids, mode, duration, program_level_id, stream_offered_id, discipline_id, admission_process, status, sort_order, created_at, updated_at)
SELECT o.id, (SELECT c.id FROM campuses c WHERE c.organisation_id = o.id AND c.deleted_at IS NULL AND c.status = 1 AND COALESCE(c.campus_role, '') <> 'study_centre'
        ORDER BY (c.campus_role = 'main') DESC, (c.campus_name LIKE '%(Main)%') DESC, c.sort_order, c.created_at LIMIT 1),
    5572, 'B.Des', 'b-des-d547', '[\"exm:17\"]', 'Regular', '4 Years', '1', '47', '58', 'Admission is on the UCEED rank through the UCEED B.Des. seat allotment run by IIT Bombay.', 1, 1, NOW(), NOW()
FROM organisations o WHERE o.slug = 'indian-institute-of-technology-guwahati' AND EXISTS (SELECT 1 FROM courses WHERE id = 5572)
  AND NOT EXISTS (SELECT 1 FROM organisation_courses x WHERE x.organisation_id = o.id AND x.course_id = 5572 AND x.status = 1);
COMMIT;
-- Check: programmes on these institutes
SELECT COUNT(DISTINCT o.id) institutes_with_programmes, COUNT(p.id) programmes FROM organisations o JOIN organisation_courses p ON p.organisation_id = o.id AND p.status = 1 WHERE o.slug IN ('national-institute-of-technology-warangal', 'maulana-azad-national-institute-of-technology-bhopal', 'motilal-nehru-national-institute-of-technology-allahabad', 'national-institute-of-technology-agartala', 'national-institute-of-technology-delhi', 'national-institute-of-technology-durgapur', 'national-institute-of-technology-goa', 'national-institute-of-technology-hamirpur', 'national-institute-of-technology-karnataka-surathkal', 'national-institute-of-technology-meghalaya', 'national-institute-of-technology-nagaland', 'national-institute-of-technology-patna', 'national-institute-of-technology-puducherry', 'national-institute-of-technology-raipur', 'national-institute-of-technology-sikkim', 'national-institute-of-technology-arunachal-pradesh', 'national-institute-of-technology-jamshedpur', 'national-institute-of-technology-kurukshetra', 'national-institute-of-technology-manipur', 'national-institute-of-technology-mizoram', 'national-institute-of-technology-rourkela', 'national-institute-of-technology-silchar', 'national-institute-of-technology-srinagar', 'national-institute-of-technology-uttarakhand', 'sardar-vallabhbhai-national-institute-of-technology-surat', 'visvesvaraya-national-institute-of-technology-nagpur', 'national-institute-of-technology-andhra-pradesh', 'indian-institute-of-engineering-science-and-technology-shibpur', 'indian-institute-of-information-technology-kota', 'indian-institute-of-information-technology-guwahati', 'indian-institute-of-information-technology-kalyani', 'indian-institute-of-information-technology-sonepat', 'indian-institute-of-information-technology-una', 'indian-institute-of-information-technology-sri-city', 'indian-institute-of-information-technology-vadodara', 'indian-institute-of-information-technology-allahabad', 'indian-institute-of-information-technology-design-and-manufacturing-kancheepuram', 'pdpm-indian-institute-of-information-technology-design-and-manufacturing-jabalpur', 'indian-institute-of-information-technology-senapati-manipur', 'indian-institute-of-information-technology-tiruchirappalli', 'indian-institute-of-information-technology-lucknow', 'indian-institute-of-information-technology-dharwad', 'indian-institute-of-information-technology-design-and-manufacturing-kurnool', 'indian-institute-of-information-technology-kottayam', 'indian-institute-of-information-technology-ranchi', 'indian-institute-of-information-technology-nagpur', 'indian-institute-of-information-technology-pune', 'indian-institute-of-information-technology-bhagalpur', 'indian-institute-of-information-technology-bhopal', 'indian-institute-of-information-technology-surat', 'indian-institute-of-information-technology-agartala', 'indian-institute-of-information-technology-raichur', 'indian-institute-of-information-technology-vadodara-international-campus-diu', 'assam-university', 'gurukula-kangri-vishwavidyalaya', 'institute-of-infrastructure-technology-research-and-management', 'guru-ghasidas-vishwavidyalaya', 'university-of-allahabad', 'national-institute-of-electronics-and-information-technology-aurangabad', 'national-institute-of-advanced-manufacturing-technology-ranchi', 'school-of-planning-and-architecture-bhopal', 'school-of-planning-and-architecture-new-delhi', 'school-of-planning-and-architecture-vijayawada', 'shri-mata-vaishno-devi-university', 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur', 'punjab-engineering-college', 'international-institute-of-information-technology-bhubaneswar', 'central-institute-of-technology-kokrajar', 'puducherry-technological-university', 'ghani-khan-choudhury-institute-of-engineering-and-technology', 'national-institute-of-food-technology-entrepreneurship-and-management-kundli', 'national-institute-of-food-technology-entrepreneurship-and-management-thanjavur', 'north-eastern-regional-institute-of-science-and-technology', 'indian-institute-of-handloom-technology-varanasi', 'chhattisgarh-swami-vivekanand-technical-university', 'institute-of-chemical-technology-mumbai-indianoil-odisha-campus', 'north-eastern-hill-university', 'central-university-of-jammu', 'dr-harisingh-gour-vishwavidyalaya', 'central-university-of-haryana', 'birla-institute-of-technology-deoghar-off-campus', 'birla-institute-of-technology-patna-off-campus', 'indian-institute-of-handloom-technology-salem', 'gati-shakti-vishwavidyalaya', 'central-university-of-jharkhand', 'national-institute-of-electronics-and-information-technology-ropar', 'national-institute-of-electronics-and-information-technology-patna', 'national-institute-of-electronics-and-information-technology-ajmer', 'national-institute-of-electronics-and-information-technology-gorakhpur', 'rajiv-gandhi-national-aviation-university', 'islamic-university-of-science-and-technology', 'national-institute-of-technical-teachers-training-and-research-bhopal', 'central-university-of-karnataka', 'national-institute-of-electronics-and-information-technology-agartala', 'national-institute-of-electronics-and-information-technology-aizawl', 'national-institute-of-electronics-and-information-technology-imphal', 'national-institute-of-electronics-and-information-technology-calicut', 'national-institute-of-electronics-and-information-technology-kohima', 'national-institute-of-electronics-and-information-technology-srinagar', 'indian-institute-of-technology-hyderabad', 'indian-institute-of-technology-indore', 'indian-institute-of-technology-guwahati');
