-- 30 Nov 2026 (owner: "Clear fixes first"): online-courses audit, LPU format.
-- 1) 13 online courses that the universities do not offer online (re-checked on their official sites 30 Nov 2026) are switched off
--    (status 0, nothing deleted); every page that disappears gets a 301 to the closest real course (redirect rule).
-- 2) 3 course descriptions copied from another course are corrected (LPU #253, #260 from lpuonline.com; Chandigarh #214 'MCA' -> 'MBA').
-- Import ONLY this file (no code upload). Safe to run more than once.

-- ---------- 1. switch off
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 282 AND `course_id` = 255 AND `status` = 1; -- jain-university / mba-ai-for-international-finance: onlinejain.com lists 16 MBA electives; no "AI for International Finance" (only AI for Finance)
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 283 AND `course_id` = 256 AND `status` = 1; -- jain-university / mba-ai-for-marketing: onlinejain.com: no MBA "AI for Marketing" elective
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 284 AND `course_id` = 257 AND `status` = 1; -- jain-university / mba-ai-for-human-resources: onlinejain.com: no MBA "AI for Human Resources" elective
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 297 AND `course_id` = 267 AND `status` = 1; -- jain-university / mcom-international-finance: onlinejain.com M.Com: only Accounting & Finance, AI for International Finance, Professional Accounting & Finance
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 3930 AND `course_id` = 143 AND `status` = 1; -- mohan-babu-university / bcom-hons-integrated-us-cpa-corporate-finance: mbuonline.asia: online B.Com only, no B.Com (Hons) with US CPA
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 22645 AND `course_id` = 6341 AND `status` = 1; -- nmims-deemed-to-be-university / diploma-in-management: online.nmims.edu lists no Diploma in Management
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 3116 AND `course_id` = 212 AND `status` = 1; -- op-jindal-university / executive-mba: JGU online list has no Executive MBA
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 3085 AND `course_id` = 638 AND `status` = 1; -- op-jindal-university / msc-information-technology: JGU online list has no M.Sc IT
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 3117 AND `course_id` = 678 AND `status` = 1; -- op-jindal-university / master-of-library-and-information-science: "MasterClass Series on Urban Systems..." not on JGU online list (and linked to the MLIS course)
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 189 AND `course_id` = 212 AND `status` = 1; -- uttaranchal-university / executive-mba: Uttaranchal Executive MBA is blended learning, not online (uudoon.in); campus EMBA row stays
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 22682 AND `course_id` = 6343 AND `status` = 1; -- jamia-hamdard / ba-islamic-studies: Jamia Hamdard CDOE online list: MA Islamic Studies, no BA Islamic Studies
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 21077 AND `course_id` = 6200 AND `status` = 1; -- indian-institute-of-technology-jodhpur / b-s-in-applied-ai-and-data-science: IIT Jodhpur BS list has no Applied AI and Data Science
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 20401 AND `course_id` = 5483 AND `status` = 1; -- international-management-institute-new-delhi / online-pgdm: IMI New Delhi lists no online PGDM (only IMI Kolkata / Bhubaneswar)

-- ---------- 301s for the pages that disappear
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/jain-university/courses/mba-ai-for-international-finance', '/university-detail/jain-university/courses/mba-ai-for-finance', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #282 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/jain-university/courses/mba-ai-for-international-finance');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/jain-university/mba-ai-for-international-finance', '/online-degrees/jain-university/mba-ai-for-finance', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #282 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/jain-university/mba-ai-for-international-finance');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/jain-university/courses/mba-ai-for-marketing', '/university-detail/jain-university/courses/mba-marketing', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #283 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/jain-university/courses/mba-ai-for-marketing');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/jain-university/mba-ai-for-marketing', '/online-degrees/jain-university/mba-marketing', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #283 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/jain-university/mba-ai-for-marketing');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/jain-university/courses/mba-ai-for-human-resources', '/university-detail/jain-university/courses/mba-human-resource-management', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #284 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/jain-university/courses/mba-ai-for-human-resources');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/jain-university/mba-ai-for-human-resources', '/online-degrees/jain-university/mba-human-resource-management', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #284 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/jain-university/mba-ai-for-human-resources');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/jain-university/courses/mcom-international-finance', '/university-detail/jain-university/courses/mcom-ai-for-international-finance', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #297 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/jain-university/courses/mcom-international-finance');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/jain-university/mcom-international-finance', '/online-degrees/jain-university/mcom-ai-for-international-finance', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #297 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/jain-university/mcom-international-finance');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/mohan-babu-university/courses/bcom-hons-integrated-us-cpa-corporate-finance', '/university-detail/mohan-babu-university/courses/bcom-computer-applications', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3930 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/mohan-babu-university/courses/bcom-hons-integrated-us-cpa-corporate-finance');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/mohan-babu-university/bcom-hons-integrated-us-cpa-corporate-finance', '/online-degrees/mohan-babu-university/bcom-computer-applications', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3930 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/mohan-babu-university/bcom-hons-integrated-us-cpa-corporate-finance');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/nmims-deemed-to-be-university/courses/diploma-in-management', '/university-detail/nmims-deemed-to-be-university/courses', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #22645 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/nmims-deemed-to-be-university/courses/diploma-in-management');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/nmims-deemed-to-be-university/diploma-in-management', '/online-degrees/nmims-deemed-to-be-university', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #22645 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/nmims-deemed-to-be-university/diploma-in-management');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/op-jindal-university/courses/executive-mba', '/university-detail/op-jindal-university/courses/mba-online', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3116 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/op-jindal-university/courses/executive-mba');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/op-jindal-university/executive-mba', '/online-degrees/op-jindal-university/mba-online', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3116 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/op-jindal-university/executive-mba');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/op-jindal-university/courses/msc-information-technology', '/university-detail/op-jindal-university/courses', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3085 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/op-jindal-university/courses/msc-information-technology');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/op-jindal-university/msc-information-technology', '/online-degrees/op-jindal-university', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3085 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/op-jindal-university/msc-information-technology');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/op-jindal-university/courses/master-of-library-and-information-science', '/university-detail/op-jindal-university/courses', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3117 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/op-jindal-university/courses/master-of-library-and-information-science');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/op-jindal-university/master-of-library-and-information-science', '/online-degrees/op-jindal-university', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #3117 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/op-jindal-university/master-of-library-and-information-science');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/uttaranchal-university/executive-mba', '/online-degrees/uttaranchal-university/mba-online', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #189 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/uttaranchal-university/executive-mba');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/jamia-hamdard/courses/ba-islamic-studies', '/university-detail/jamia-hamdard/courses/ma-islamic-studies', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #22682 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/jamia-hamdard/courses/ba-islamic-studies');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/jamia-hamdard/ba-islamic-studies', '/online-degrees/jamia-hamdard/ma-islamic-studies', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #22682 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/jamia-hamdard/ba-islamic-studies');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/indian-institute-of-technology-jodhpur/courses/b-s-in-applied-ai-and-data-science', '/university-detail/indian-institute-of-technology-jodhpur/courses/bs-management-and-technology', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #21077 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/indian-institute-of-technology-jodhpur/courses/b-s-in-applied-ai-and-data-science');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/indian-institute-of-technology-jodhpur/b-s-in-applied-ai-and-data-science', '/online-degrees/indian-institute-of-technology-jodhpur/bs-management-and-technology', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #21077 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/indian-institute-of-technology-jodhpur/b-s-in-applied-ai-and-data-science');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/international-management-institute-new-delhi/courses/online-pgdm', '/university-detail/international-management-institute-new-delhi', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #20401 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/international-management-institute-new-delhi/courses/online-pgdm');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/international-management-institute-new-delhi/online-pgdm', '/university-detail/international-management-institute-new-delhi', 301, 'exact', 1, 0, '30 Nov 2026 audit: online course #20401 not offered online by the university', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/international-management-institute-new-delhi/online-pgdm');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/international-management-institute-new-delhi', '/university-detail/international-management-institute-new-delhi', 301, 'exact', 1, 0, '30 Nov 2026 audit: IMI New Delhi has no online course any more', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/international-management-institute-new-delhi');

-- ---------- 2. descriptions copied from another course
-- Chandigarh University #214 MBA Business Analytics: the text says "MCA Business Analytics" (9 times); the content itself is the MBA in Business Analytics.
UPDATE `organisation_courses`
SET `eligibility` = REPLACE(REPLACE(REPLACE(`eligibility`, 'traditional MCA programs', 'a general MBA'), 'focused only on software development', 'that stays with management theory'), 'MCA Business Analytics', 'MBA Business Analytics'),
    `admission_process` = REPLACE(REPLACE(REPLACE(`admission_process`, 'traditional MCA programs', 'a general MBA'), 'focused only on software development', 'that stays with management theory'), 'MCA Business Analytics', 'MBA Business Analytics'),
    `curriculum` = REPLACE(REPLACE(REPLACE(`curriculum`, 'traditional MCA programs', 'a general MBA'), 'focused only on software development', 'that stays with management theory'), 'MCA Business Analytics', 'MBA Business Analytics'),
    `placement_details` = REPLACE(`placement_details`, 'MCA Business Analytics', 'MBA Business Analytics'),
    `career_prospects` = REPLACE(`career_prospects`, 'MCA Business Analytics', 'MBA Business Analytics'),
    `updated_at` = NOW()
WHERE `id` = 214 AND `organisation_id` = 66
  AND CONCAT_WS(' ', `eligibility`, `admission_process`, `curriculum`, `placement_details`, `career_prospects`) LIKE '%MCA Business Analytics%';

-- LPU #253 Online MBA in Logistics and Supply Chain Management: eligibility and admission text were about the MCA in Cybersecurity.
-- Facts from https://www.lpuonline.com/online-mba-logistics-and-supply-chain-management and the LPU Online MBA pages (30 Nov 2026).
UPDATE `organisation_courses`
SET `eligibility` = '<p>To join the Online MBA in Logistics and Supply Chain Management at LPU Online, you need one of these:</p><ul><li>A bachelor&rsquo;s degree in any discipline, or an equivalent qualification</li><li>Company Secretary (CS) from the Institute of Company Secretaries of India (ICSI)</li><li>Chartered Accountancy (CA) from the Institute of Chartered Accountants of India, or Cost and Management Accountancy (CMA) from the Institute of Cost Accountants of India</li></ul><p>LPU can change its admission conditions, so check the official LPU Online page before you apply.</p>',
    `admission_process` = '<p>Admission is done online on the LPU Online website (lpuonline.com):</p><ol><li>Fill in the application form and choose the MBA with the Logistics and Supply Chain Management specialisation.</li><li>Pay the one-time, non-refundable registration fee of &#8377;1,000.</li><li>Upload the documents LPU asks for, such as your graduation marksheets, for verification.</li><li>Create your DEB-ID on the UGC portal. UGC requires it for enrolment in every online programme.</li><li>Pay the first semester fee to confirm your seat.</li></ol><p>New batches start every six months. Each intake has its own last date, shown on the LPU Online website.</p>',
    `updated_at` = NOW()
WHERE `id` = 253 AND `organisation_id` = 69 AND `eligibility` LIKE '%Cybersecurity%';

-- LPU #260 Online MBA in International Business: eligibility, admission, curriculum and placement text were about the M.Com.
-- Facts from https://www.lpuonline.com/online-mba-international-business (30 Nov 2026): semester subjects, eligibility, job roles.
UPDATE `organisation_courses`
SET `eligibility` = '<p>To join the Online MBA in International Business at LPU Online, you need one of these:</p><ul><li>A bachelor&rsquo;s degree in any discipline, or an equivalent qualification</li><li>Company Secretary (CS) from the Institute of Company Secretaries of India (ICSI)</li><li>Chartered Accountancy (CA) from the Institute of Chartered Accountants of India, or Cost and Management Accountancy (CMA) from the Institute of Cost Accountants of India</li></ul><p>LPU can change its admission conditions, so check the official LPU Online page before you apply.</p>',
    `admission_process` = '<p>Admission is done online on the LPU Online website (lpuonline.com):</p><ol><li>Fill in the application form and choose the MBA with the International Business specialisation.</li><li>Pay the one-time, non-refundable registration fee of &#8377;1,000.</li><li>Upload the documents LPU asks for, such as your graduation marksheets, for verification.</li><li>Create your DEB-ID on the UGC portal. UGC requires it for enrolment in every online programme.</li><li>Pay the first semester fee to confirm your seat.</li></ol><p>New batches start every six months. Each intake has its own last date, shown on the LPU Online website.</p>',
    `curriculum` = '<p>The Online MBA in International Business runs for two years in four semesters. The first year builds core management subjects; the second year moves to international trade, economics and trade law. Classes are live and recorded, taught in English, with online proctored exams.</p><h4>Semester 1</h4><ul><li>Financial Reporting, Statements and Analysis</li><li>Managerial Economics</li><li>International Business Environment</li><li>Marketing Management</li><li>Organisational Behaviour and Human Resource Dynamics</li></ul><h4>Semester 2</h4><ul><li>Corporate Finance</li><li>Operations Management and Research</li><li>Business Analytics</li><li>Research Methodology</li><li>Legal Aspects of Business</li><li>Communication for Leaders</li></ul><h4>Semester 3</h4><ul><li>Export and Import Management</li><li>International Trade Logistics</li><li>International Economics</li><li>Corporate Strategy and Entrepreneurship</li><li>Generic Elective I</li><li>Seminar on Summer Training, or one more course from the generic elective basket</li></ul><h4>Semester 4</h4><ul><li>WTO and International Trade</li><li>India Foreign Trade Policy</li><li>International Trade Laws</li><li>Generic Elective II</li><li>Capstone Project</li></ul>',
    `placement_details` = '<p>LPU Online gives its online MBA students placement support, with a Professional Enhancement Programme to prepare for interviews and job listings through Jobs @ LPU Online.</p><p>Roles LPU lists for this specialisation:</p><ul><li>International Trade Policy Analyst</li><li>Global Strategy Consultant</li><li>International Business Analyst</li><li>Cross-Cultural Management Consultant</li><li>International Finance Manager</li><li>Global Supply Chain Manager</li></ul><p>Placement support helps you reach employers; it is not a job guarantee.</p>',
    `updated_at` = NOW()
WHERE `id` = 260 AND `organisation_id` = 69 AND `eligibility` LIKE '%M.Com%';

-- ---------- checks: 13 rows with status 0; 26 redirects; no "MCA" left in #214; new text in #253 / #260
SELECT COUNT(*) AS switched_off FROM `organisation_courses` WHERE `id` IN (282,283,284,297,3930,22645,3116,3085,3117,189,22682,21077,20401) AND `status` = 0;
SELECT COUNT(*) AS redirects_added FROM `seo_redirects` WHERE `note` LIKE '30 Nov 2026 audit:%';
SELECT `id`, (CONCAT_WS(' ', `eligibility`, `admission_process`, `curriculum`, `placement_details`, `career_prospects`) LIKE '%MCA%') AS still_mca, LEFT(REGEXP_REPLACE(`eligibility`, '<[^>]+>', ' '), 70) AS eligibility_start FROM `organisation_courses` WHERE `id` IN (214, 253, 260);
