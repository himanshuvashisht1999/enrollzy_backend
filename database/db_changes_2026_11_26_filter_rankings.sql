-- 26 Nov 2026 (SEO audit): CRM > Filter pages > "Ranking" + "Show top": a filter page lists the ranked institutions in rank order.
-- Safe to run more than once. Import order: AFTER uploading the CRM + website files of 26 Nov (SEO audit batch 2).
ALTER TABLE filtered_pages ADD COLUMN IF NOT EXISTS ranking_category_id INT UNSIGNED NULL AFTER course_id;
ALTER TABLE filtered_pages ADD COLUMN IF NOT EXISTS ranking_limit SMALLINT UNSIGNED NULL AFTER ranking_category_id;
INSERT INTO migrations (migration, batch)
SELECT '2026_11_26_210000_add_ranking_to_filtered_pages', t.b FROM (SELECT COALESCE(MAX(batch), 0) + 1 AS b FROM migrations) t
WHERE NOT EXISTS (SELECT 1 FROM migrations WHERE migration = '2026_11_26_210000_add_ranking_to_filtered_pages');
SELECT COUNT(*) AS filter_pages, SUM(ranking_category_id IS NOT NULL) AS ranking_pages FROM filtered_pages;
