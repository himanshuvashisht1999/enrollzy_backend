-- 26 Nov 2026: CRM > SEO > Global Defaults > "Maximum title length" (65) and "Maximum description length" (0 = off).
-- Longer titles / descriptions are shortened on the website. Safe to run more than once.
-- Import order: AFTER uploading the CRM + website files of 26 Nov (SEO audit batch 1).
ALTER TABLE seo_defaults ADD COLUMN IF NOT EXISTS title_max_length SMALLINT UNSIGNED NOT NULL DEFAULT 65 AFTER title_format;
ALTER TABLE seo_defaults ADD COLUMN IF NOT EXISTS description_max_length SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER title_max_length;
INSERT INTO migrations (migration, batch)
SELECT '2026_11_26_200000_add_length_limits_to_seo_defaults', t.b FROM (SELECT COALESCE(MAX(batch), 0) + 1 AS b FROM migrations) t
WHERE NOT EXISTS (SELECT 1 FROM migrations WHERE migration = '2026_11_26_200000_add_length_limits_to_seo_defaults');
SELECT title_max_length, description_max_length FROM seo_defaults;
