-- 3 Dec 2026 (owner): O.P. Jindal Global University online MBA wording.
-- JGU itself offers one online MBA (MBA in Business Analytics, 1 year, on JGU Online); its two other one-year online MBAs come through its partner upGrad.
-- Only the O.P. Jindal online MBA row changes. Safe to run twice. Old values are in organisation_courses_bak_20261203_omba (from the first Online MBA fix).
SET NAMES utf8mb4;

UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '12 Months', oc.total_fees = 200000, oc.fees = 'Total ₹2,00,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>O.P. Jindal Global University offers one online MBA itself: the <strong>MBA in Business Analytics</strong> on JGU Online, 1 year (12 months), ₹2,00,000 (₹25,000 on accepting the offer + ₹75,000 before the batch starts + ₹1,00,000 later).</p><p>Its two other one-year online MBAs are offered through its partner upGrad: the <strong>MBA in 7 Specializations</strong> (Finance, HRM, Marketing, Strategy &amp; Leadership, Supply Chain &amp; Operations, AI for Business, Digital Finance) and the <strong>MBA in Business &amp; Law</strong>, each ₹2,00,000 including taxes, EMI from ₹16,251 a month.</p><p>Source: JGU Online (jguonline.edu.in) for the MBA in Business Analytics, and upGrad, JGU''s partner (upgrad.com), for the other two; checked 3 Dec 2026. Fees can change; confirm before paying.</p>',
  oc.eligibility = '<p>MBA in Business Analytics (JGU Online): a bachelor''s degree in any discipline with at least 50% marks and relevant work experience.</p><p>MBA in 7 Specializations and MBA in Business &amp; Law (through upGrad): a bachelor''s degree; applicants with less than 50% marks take an online JMAT test.</p>',
  oc.updated_at = NOW()
WHERE o.slug = 'op-jindal-university' AND c.slug = 'mba-online'
  AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- check: one row, 12 Months, 200000
SELECT o.slug, c.slug AS course, oc.duration, oc.total_fees, LEFT(oc.fees_structure, 120) AS note_start
FROM organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id
WHERE o.slug = 'op-jindal-university' AND c.slug = 'mba-online';
