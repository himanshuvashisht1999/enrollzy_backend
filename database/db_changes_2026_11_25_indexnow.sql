-- 25 Nov 2026: IndexNow (Bing, Yandex, Seznam, Naver) for the website - switch, key and last result in CRM > SEO > Robots & Sitemap.
-- Safe to run more than once (MariaDB: ADD COLUMN IF NOT EXISTS). Import order: AFTER uploading the CRM + website files of 25 Nov
-- (the code works before it too; the IndexNow card appears once these columns exist). No key is set here: it is made when the
-- switch is turned on in the CRM.

ALTER TABLE `seo_site_settings`
    ADD COLUMN IF NOT EXISTS `indexnow_enabled` TINYINT(1) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS `indexnow_key` VARCHAR(64) NULL DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS `indexnow_last_at` TIMESTAMP NULL DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS `indexnow_last_result` VARCHAR(500) NULL DEFAULT NULL;

INSERT INTO migrations (migration, batch)
SELECT '2026_11_25_140000_add_indexnow_to_seo_site_settings', t.next_batch
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 AS next_batch FROM migrations) t
 WHERE NOT EXISTS (SELECT 1 FROM migrations WHERE migration = '2026_11_25_140000_add_indexnow_to_seo_site_settings');
