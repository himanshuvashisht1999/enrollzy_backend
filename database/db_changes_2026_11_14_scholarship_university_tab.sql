-- Scholarships: universities' own scholarships (scholarships.organisation_id), state values cleaned, duplicate Pragati merged.
-- Re-runnable. Import BEFORE uploading the website files of the university Scholarships tab, and BEFORE
-- db_changes_2026_11_14_university_own_scholarships.sql (which uses the new column).
SET NAMES utf8mb4;

-- 1. the university / college that runs a scholarship itself (in-house scholarship)
ALTER TABLE scholarships ADD COLUMN IF NOT EXISTS organisation_id BIGINT UNSIGNED NULL AFTER provider_url,
  ADD INDEX IF NOT EXISTS scholarships_organisation_id_index (organisation_id);
INSERT INTO migrations (migration, batch) SELECT '2026_11_14_130000_add_organisation_id_to_scholarships', t.b
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 b FROM migrations) t
  WHERE NOT EXISTS (SELECT 1 FROM migrations m WHERE m.migration = '2026_11_14_130000_add_organisation_id_to_scholarships');

-- 2. state field: "No" / "None" mean no state rule; long sentences belong in other conditions (already there) -> All India
UPDATE scholarship_eligibilities SET state = 'All India', updated_at = NOW()
  WHERE TRIM(state) IN ('No', 'None', 'none', 'Nil', 'N/A', 'NA', 'Any', 'All', 'Open to all States & Union Territories', 'Open to all States and Union Territories')
     OR (scholarship_id IN (SELECT id FROM scholarships WHERE slug IN ('navodaya-vidyalaya-merit-scholarship-2026-free-residential-education', 'icar-national-talent-scholarship-nts'))
         AND state NOT IN ('All India'));

-- 3. Pragati had two records: keep the complete one (pragati-scholarship), switch off the short 2026 copy, move its menu link and "featured"
UPDATE scholarships SET featured = 1, updated_at = NOW() WHERE slug = 'pragati-scholarship' AND featured = 0
  AND EXISTS (SELECT 1 FROM (SELECT featured FROM scholarships WHERE slug = 'pragati-scholarship-girls-2026') x WHERE x.featured = 1);
UPDATE scholarships SET status = 0, featured = 0, updated_at = NOW() WHERE slug = 'pragati-scholarship-girls-2026';
UPDATE mega_menus SET url = REPLACE(url, '/scholarship-detail/pragati-scholarship-girls-2026', '/scholarship-detail/pragati-scholarship')
  WHERE url LIKE '%/scholarship-detail/pragati-scholarship-girls-2026' AND title LIKE '%Pragati%';
-- the "AICTE Swanath Scholarship Scheme" menu item pointed at the Pragati page (Swanath is a different scheme with no page yet): switched off
UPDATE mega_menus SET status = 0 WHERE title = 'AICTE Swanath Scholarship Scheme' AND url LIKE '%/scholarship-detail/pragati-scholarship%';

-- check: SELECT slug, status, featured FROM scholarships WHERE slug LIKE 'pragati%'; SELECT DISTINCT state FROM scholarship_eligibilities;
