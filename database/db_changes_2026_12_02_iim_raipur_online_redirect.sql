-- 2 Dec 2026: IIM Raipur has no online course any more (its only one, Executive MBA HRM, was switched off on 1 Dec),
-- so its online page /online-degrees/indian-institute-of-management-raipur is now 404. Send it to the university page,
-- and point the 1 Dec course redirect straight there (no redirect chain). Same as IMI New Delhi on 30 Nov.
-- Import ONLY this file (no code upload). Safe to run more than once.

INSERT INTO `seo_redirects` (`from_path`, `to_url`, `status_code`, `match_type`, `is_active`, `hits`, `note`, `created_at`, `updated_at`)
SELECT '/online-degrees/indian-institute-of-management-raipur', '/university-detail/indian-institute-of-management-raipur', 301, 'exact', 1, 0, '2 Dec 2026 audit: IIM Raipur has no online course any more', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `seo_redirects` WHERE `from_path` = '/online-degrees/indian-institute-of-management-raipur');

UPDATE `seo_redirects` SET `to_url` = '/university-detail/indian-institute-of-management-raipur', `updated_at` = NOW()
WHERE `from_path` = '/online-degrees/indian-institute-of-management-raipur/executive-mba-in-human-resource-management'
  AND `to_url` <> '/university-detail/indian-institute-of-management-raipur';

SELECT `from_path`, `to_url`, `status_code`, `is_active` FROM `seo_redirects` WHERE `from_path` LIKE '/online-degrees/indian-institute-of-management-raipur%';
