-- Switch off 4 scholarships that have no current, officially published application (decision 8 Nov 2026).
-- Safe to run more than once; nothing is deleted. Switch any back on in CRM > Scholarships when an official scheme reopens.
--   Begum Hazrat Mahal National Scholarship: not on NSP 2026-27, last official notice 2018-19, MAEF site gone
--   AYUSH Scholarship Scheme: the Ministry of Ayush lists no student scholarship (only a research grant under AYURGYAN)
--   Reliance Foundation Youth Sports: a sports competition; no published grant amount, eligibility or application
--   JSW Sports Excellence Program: a training programme; no published amount, eligibility or application
UPDATE scholarships SET status = 0, updated_at = NOW()
 WHERE slug IN ('begum-hazrat-mahal-national-scholarship-bhmns', 'ayush-scholarship-scheme',
                'reliance-foundation-youth-sports-rfys-grant', 'jsw-sports-excellence-program');
UPDATE mega_menus SET status = 0
 WHERE url REGEXP '/scholarship-detail/(begum-hazrat-mahal-national-scholarship-bhmns|ayush-scholarship-scheme|reliance-foundation-youth-sports-rfys-grant|jsw-sports-excellence-program)/?$';

-- check: all four should show status 0
SELECT slug, status FROM scholarships
 WHERE slug IN ('begum-hazrat-mahal-national-scholarship-bhmns', 'ayush-scholarship-scheme', 'reliance-foundation-youth-sports-rfys-grant', 'jsw-sports-excellence-program');
