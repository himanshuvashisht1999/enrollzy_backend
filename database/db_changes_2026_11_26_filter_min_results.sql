-- 26 Nov 2026: SEO > Robots & Sitemap > "Minimum results for a filter page" (3). A filter landing page with fewer results says
-- noindex and stays out of the sitemap until it has enough. Safe to run more than once.
-- Import order: AFTER uploading the CRM + website files of 26 Nov (filter minimum + online course redesign).
ALTER TABLE seo_site_settings ADD COLUMN IF NOT EXISTS filter_min_results SMALLINT UNSIGNED NOT NULL DEFAULT 3 AFTER noindex_thin_pages;
INSERT INTO migrations (migration, batch) SELECT '2026_11_26_120000_add_filter_min_results_to_seo_site_settings', t.b FROM (SELECT COALESCE(MAX(batch), 0) + 1 AS b FROM migrations) t WHERE NOT EXISTS (SELECT 1 FROM migrations WHERE migration = '2026_11_26_120000_add_filter_min_results_to_seo_site_settings');
SELECT filter_min_results FROM seo_site_settings;
