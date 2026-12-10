-- One office address everywhere (10 Nov 2026): the footer address is final.
--   SCO 210-211, 401, 4th Floor, Sector 34A, Chandigarh, 160022
-- CRM > Contact Us still had the old "Workaholics Work Zone, SCO 364-365-366, Second Floor" address, which the new
-- Contact Us page shows. This replaces it (and its old map link) only where the old address is still there, so it is
-- safe to import more than once and never touches an address you have typed in since.
SET NAMES utf8mb4;

UPDATE contact_us_details
   SET address_head_office = 'SCO 210-211, 401, 4th Floor, Sector 34A, Chandigarh, 160022',
       map_embed_url = 'https://www.google.com/maps/search/?api=1&query=SCO+210-211%2C+Sector+34A%2C+Chandigarh+160022',
       updated_at = NOW()
 WHERE address_head_office LIKE '%364-365%' OR address_head_office LIKE '%Workaholics%' OR address_head_office LIKE '%Workzone%';

-- footer address (Site Settings), only if it still has the old one
UPDATE settings
   SET address = 'SCO 210-211, 401, 4th Floor, Sector 34A, Chandigarh, 160022', updated_at = NOW()
 WHERE address LIKE '%364-365%' OR address LIKE '%Workaholics%' OR address LIKE '%Workzone%';

-- policy pages, only if any still has the old one
UPDATE pages
   SET content = REPLACE(REPLACE(content, 'Workaholics Work Zone, SCO 364-365-366, SECOND FLOOR', 'SCO 210-211, 401, 4th Floor'), 'Workaholics Workzone, SCO 364-365-366 Second Floor', 'SCO 210-211, 401, 4th Floor'), updated_at = NOW()
 WHERE content LIKE '%364-365%';

-- check: the first query should show the new address; the second should return no rows
SELECT address_head_office, map_embed_url FROM contact_us_details WHERE id = 1;
SELECT 'contact_us_details' AS place, id FROM contact_us_details WHERE CONCAT_WS(' ', address_head_office, address_regional_office) LIKE '%364-365%'
UNION ALL SELECT 'settings', id FROM settings WHERE address LIKE '%364-365%'
UNION ALL SELECT 'pages', id FROM pages WHERE content LIKE '%364-365%'
UNION ALL SELECT 'seo_organization_settings', id FROM seo_organization_settings WHERE CONCAT_WS(' ', address_line_1, address_line_2) LIKE '%364-365%';
