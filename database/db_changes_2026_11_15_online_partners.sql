-- Online admission partner universities (15 Nov 2026): organisations.is_online_partner. Ticked in the CRM
-- (Organisations > edit > "Enrollzy online admission partner?"); partners come first on enrollzy.com/online-degrees with a badge.
-- Safe to import twice. Import BEFORE (or right after) uploading the CRM files: the CRM shows the field only once the column exists.
SET NAMES utf8mb4;

ALTER TABLE organisations ADD COLUMN IF NOT EXISTS is_online_partner TINYINT(1) NOT NULL DEFAULT 0 AFTER is_top,
  ADD INDEX IF NOT EXISTS organisations_is_online_partner_index (is_online_partner);

INSERT INTO migrations (migration, batch) SELECT '2026_11_15_100000_add_is_online_partner_to_organisations', t.b
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 b FROM migrations) t
  WHERE NOT EXISTS (SELECT 1 FROM migrations m WHERE m.migration = '2026_11_15_100000_add_is_online_partner_to_organisations');

SELECT COUNT(*) AS partner_universities FROM organisations WHERE is_online_partner = 1;
