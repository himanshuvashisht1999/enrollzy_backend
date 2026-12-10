-- 7 Dec 2026: SEO > Robots & Sitemap > "City nicknames". Wherever Page SEO uses {city} (college pages, college course pages),
-- titles and descriptions say "Tiruchirappalli (Trichy)", so the page is found under both names (GSC: "bsc aviation in trichy").
-- Safe to run more than once: the column is added only if missing, and the list is only filled while it is empty,
-- so later CRM edits are kept.
-- Import order: BEFORE uploading the CRM + website files of 7 Dec (city nicknames). The old files simply ignore the new column.
SET NAMES utf8mb4;

ALTER TABLE seo_site_settings ADD COLUMN IF NOT EXISTS city_aliases TEXT NULL AFTER noindex_urls;

UPDATE seo_site_settings SET city_aliases = '# 7 Dec 2026: official name = name people also search (both directions work)
Bengaluru = Bangalore
Mysuru = Mysore
Mangaluru = Mangalore
Belagavi = Belgaum
Hubballi = Hubli
Kalaburagi = Gulbarga
Vijayapura = Bijapur
Gurugram = Gurgaon
Prayagraj = Allahabad
Puducherry = Pondicherry
Thiruvananthapuram = Trivandrum
Kochi = Cochin
Kozhikode = Calicut
Thrissur = Trichur
Tiruchirappalli = Trichy
Thoothukudi = Tuticorin
Visakhapatnam = Vizag
Vadodara = Baroda', updated_at = NOW() WHERE city_aliases IS NULL OR TRIM(city_aliases) = '';

INSERT INTO migrations (migration, batch) SELECT '2026_12_07_180000_add_city_aliases_to_seo_site_settings', t.b FROM (SELECT COALESCE(MAX(batch), 0) + 1 AS b FROM migrations) t WHERE NOT EXISTS (SELECT 1 FROM migrations WHERE migration = '2026_12_07_180000_add_city_aliases_to_seo_site_settings');

SELECT LENGTH(city_aliases) - LENGTH(REPLACE(city_aliases, CHAR(10), '')) AS lines_after_note FROM seo_site_settings;
