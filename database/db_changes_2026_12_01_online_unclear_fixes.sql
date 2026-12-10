-- 1 Dec 2026: the 4 online courses that were unclear in the 30 Nov audit, re-checked on the official sites 1 Dec 2026: none is a
-- current fully-online programme, so they are switched off (status 0, nothing deleted) and their pages get 301s.
-- Import ONLY this file (no code upload). Safe to run more than once.

UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 22683 AND `course_id` = 6344 AND `status` = 1; -- Jamia Hamdard CDOE 2026 list: ADDRA is an ODL (distance) programme, not online
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 22684 AND `course_id` = 1150 AND `status` = 1; -- Jamia Hamdard CDOE 2026 list: Diploma in Professional Arabic is ODL (distance), not online
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 21560 AND `course_id` = 5670 AND `status` = 1; -- IMI Bhubaneswar online page has no PGDM in Data Science (its link is 404); only a general online PGDM
UPDATE `organisation_courses` SET `status` = 0, `updated_at` = NOW() WHERE `id` = 20301 AND `course_id` = 5525 AND `status` = 1; -- IIM Raipur: the Executive MBA HRM page is gone (404); only Batch 1-2 manuals (2024); admissions open for the general EMBA only

INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/jamia-hamdard/courses/advanced-diploma-drug-regulatory-affairs', '/university-detail/jamia-hamdard/courses', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/jamia-hamdard/courses/advanced-diploma-drug-regulatory-affairs');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/jamia-hamdard/advanced-diploma-drug-regulatory-affairs', '/online-degrees/jamia-hamdard', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/jamia-hamdard/advanced-diploma-drug-regulatory-affairs');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/jamia-hamdard/courses/diploma-in-arabic', '/university-detail/jamia-hamdard/courses', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/jamia-hamdard/courses/diploma-in-arabic');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/jamia-hamdard/diploma-in-arabic', '/online-degrees/jamia-hamdard', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/jamia-hamdard/diploma-in-arabic');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/international-management-institute-bhubaneswar/courses/pgdm-in-data-science', '/university-detail/international-management-institute-bhubaneswar/courses', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/international-management-institute-bhubaneswar/courses/pgdm-in-data-science');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/international-management-institute-bhubaneswar/pgdm-in-data-science', '/online-degrees/international-management-institute-bhubaneswar', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/international-management-institute-bhubaneswar/pgdm-in-data-science');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/university-detail/indian-institute-of-management-raipur/courses/executive-mba-in-human-resource-management', '/university-detail/indian-institute-of-management-raipur/courses', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/university-detail/indian-institute-of-management-raipur/courses/executive-mba-in-human-resource-management');
INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/indian-institute-of-management-raipur/executive-mba-in-human-resource-management', '/online-degrees/indian-institute-of-management-raipur', 301, 'exact', 1, 0, '1 Dec 2026 audit: online course not offered online', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/indian-institute-of-management-raipur/executive-mba-in-human-resource-management');

SELECT COUNT(*) AS switched_off FROM `organisation_courses` WHERE `id` IN (22683, 22684, 21560, 20301) AND `status` = 0;
SELECT COUNT(*) AS redirects FROM `seo_redirects` WHERE `note` = '1 Dec 2026 audit: online course not offered online';
