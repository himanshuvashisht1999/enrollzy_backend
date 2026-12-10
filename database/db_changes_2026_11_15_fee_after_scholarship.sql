-- Programme fee after scholarship (15 Nov 2026): new column organisation_courses.fee_after_scholarship
-- (CRM: programme edit > "Total Fee After Scholarship (₹)"). total_fees stays the regular fee; the website shows both.
-- Shoolini Online's own fee table (shoolini.online): regular fee, scholarship every student gets, fee after scholarship.
-- Safe to import twice. Import BEFORE uploading the CRM and website files.
SET NAMES utf8mb4;

ALTER TABLE organisation_courses ADD COLUMN IF NOT EXISTS fee_after_scholarship DECIMAL(10,2) NULL AFTER total_fees;

INSERT INTO migrations (migration, batch) SELECT '2026_11_15_110000_add_fee_after_scholarship_to_organisation_courses', t.b
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 b FROM migrations) t
  WHERE NOT EXISTS (SELECT 1 FROM migrations m WHERE m.migration = '2026_11_15_110000_add_fee_after_scholarship_to_organisation_courses');

UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id AND o.slug = 'shoolini-university'
  JOIN courses c ON c.id = oc.course_id
  JOIN (SELECT 'bba-bachelor-of-business-administration' s, 135000 reg, 115000 aft UNION ALL
        SELECT 'bca-bachelor-of-computer-applications', 135000, 115000 UNION ALL
        SELECT 'bcom-hons', 120000, 90000 UNION ALL
        SELECT 'master-of-business-administration', 200000, 158000 UNION ALL
        SELECT 'master-of-computer-applications-mca', 200000, 150000 UNION ALL
        SELECT 'ma-in-english', 84000, 60000 UNION ALL
        SELECT 'ma-journalism-and-mass-communication', 133333, 80000) f ON f.s = c.slug
  SET oc.total_fees = f.reg, oc.fee_after_scholarship = f.aft
  WHERE oc.mode LIKE '%online%' AND oc.campus_id IS NULL;

SELECT c.name, oc.total_fees AS regular_fee, oc.fee_after_scholarship FROM organisation_courses oc
  JOIN organisations o ON o.id = oc.organisation_id AND o.slug = 'shoolini-university' JOIN courses c ON c.id = oc.course_id
  WHERE oc.mode LIKE '%online%' ORDER BY c.name;
