-- 30 Nov 2026 (owner): LPU online courses checked against lpuonline.com and the UGC-DEB 2026-27 list.
-- Row organisation_courses #245 (LPU, Online) was linked to the master course "BBA in Digital Marketing" (#138),
-- but all its text is about the MBA in Digital Marketing, and LPU Online has no BBA specialisations.
-- LPU Online does offer MBA in Digital Marketing (2 years, Rs 50,000 / semester, Rs 40,400 after LPU's discount:
-- https://www.lpuonline.com/online-mba-digital-marketing), which Enrollzy was missing.
-- Fix: relink the row to the master course "MBA Digital Marketing" (#228) with the official duration, fees and link,
-- and 301 the two old BBA addresses to the new MBA ones (redirect rule).
-- Import ONLY this file (no code upload needed). Safe to run more than once.

UPDATE `organisation_courses`
SET `course_id` = 228,
    `duration` = '2 Years',
    `total_fees` = 200000.00,
    `fee_after_scholarship` = 161600.00,
    `fees` = '₹2,00,000 total (₹1,61,600 after scholarship)',
    `program_url` = 'https://www.lpuonline.com/online-mba-digital-marketing',
    `updated_at` = NOW()
WHERE `id` = 245
  AND `organisation_id` = (SELECT o.`id` FROM `organisations` o WHERE o.`slug` = 'lovely-professional-university')
  AND `course_id` = 138
  AND NOT EXISTS (SELECT 1 FROM (SELECT `id` FROM `organisation_courses` WHERE `organisation_id` = 69 AND `course_id` = 228) AS x);

INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/lovely-professional-university/courses/bba-in-digital-marketing',
       '/university-detail/lovely-professional-university/courses/mba-digital-marketing', 301, 'exact', 1, 0,
       '30 Nov 2026: LPU online row was MBA Digital Marketing, wrongly linked to BBA in Digital Marketing', NOW(), NOW()
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/lovely-professional-university/courses/bba-in-digital-marketing');

INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/lovely-professional-university/bba-in-digital-marketing',
       '/online-degrees/lovely-professional-university/mba-digital-marketing', 301, 'exact', 1, 0,
       '30 Nov 2026: LPU online row was MBA Digital Marketing, wrongly linked to BBA in Digital Marketing', NOW(), NOW()
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/lovely-professional-university/bba-in-digital-marketing');

-- check: should show course 228, 2 Years, 200000.00 / 161600.00, and 2 redirect rows
SELECT oc.`id`, oc.`course_id`, c.`name`, oc.`duration`, oc.`total_fees`, oc.`fee_after_scholarship`, oc.`program_url`
FROM `organisation_courses` oc JOIN `courses` c ON c.`id` = oc.`course_id` WHERE oc.`id` = 245;
SELECT `from_path`, `to_url`, `status_code` FROM `seo_redirects` WHERE `from_path` LIKE '%lovely-professional-university%digital-marketing';
