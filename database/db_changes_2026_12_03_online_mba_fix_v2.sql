-- 3 Dec 2026 v2: Online MBA data fix (all 51). Replaces v1: apostrophes stored plainly (v1 stored &apos; which showed as text in the FAQ) + O.P. Jindal short name JGU.
-- Report: docs/online-mba-data-audit-2026-12-03.md. Safe to run twice: the backup keeps the values from the first run only.
-- Undo for one row: UPDATE organisation_courses oc JOIN organisation_courses_bak_20261203_omba b ON b.id = oc.id SET oc.duration=b.duration, oc.fees=b.fees, oc.total_fees=b.total_fees, oc.fee_after_scholarship=b.fee_after_scholarship, oc.fees_structure=b.fees_structure, oc.eligibility=b.eligibility WHERE oc.id = <id>;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS organisation_courses_bak_20261203_omba AS SELECT oc.* FROM organisation_courses oc WHERE 1 = 0;
INSERT INTO organisation_courses_bak_20261203_omba
SELECT oc.* FROM organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id
WHERE (o.slug, c.slug) IN (
  ('andhra-university', 'master-of-business-administration'),
  ('graphic-era', 'master-of-business-administration'),
  ('central-university-of-tamil-nadu', 'master-of-business-administration'),
  ('bharathidasan-university', 'master-of-business-administration'),
  ('gla-university', 'mba-online'),
  ('assam-down-town-university', 'master-of-business-administration'),
  ('kurukshetra-university', 'master-of-business-administration'),
  ('vignan-university', 'master-of-business-administration'),
  ('sikkim-manipal-university', 'mba-online'),
  ('vistas-university', 'master-of-business-administration'),
  ('sgt-university', 'master-of-business-administration'),
  ('uttaranchal-university', 'mba-online'),
  ('vivekananda-global-university', 'mba-online'),
  ('ajeenkya-dy-patil-university', 'master-of-business-administration'),
  ('alliance-university', 'master-of-business-administration'),
  ('jayee-institute-of-information-technology', 'master-of-business-administration'),
  ('amrita-vishwa-vidyapeetham', 'mba-online'),
  ('vellore-institute-of-technology', 'master-of-business-administration'),
  ('manipal-university-jaipur', 'master-of-business-administration'),
  ('dy-patil-university-pune', 'mba-online'),
  ('parul-university', 'mba-online'),
  ('university-of-petroleum-and-energy-studies', 'master-of-business-administration'),
  ('shoolini-university', 'master-of-business-administration'),
  ('lovely-professional-university', 'mba-online'),
  ('bennett-university', 'master-of-business-administration'),
  ('amity-university', 'master-of-business-administration'),
  ('chandigarh-university', 'mba-online'),
  ('op-jindal-university', 'mba-online'),
  ('mohan-babu-university', 'mba-online'),
  ('dy-patil-university-navi-mumbai', 'master-of-business-administration'),
  ('kalasalingam-academy-of-research-and-education', 'master-of-business-administration'),
  ('sharda-university', 'master-of-business-administration'),
  ('jagannath-university', 'master-of-business-administration'),
  ('aligarh-muslim-university', 'master-of-business-administration'),
  ('mizoram-university', 'master-of-business-administration'),
  ('jamia-millia-islamia', 'master-of-business-administration'),
  ('kl-deemed-to-be-university', 'master-of-business-administration'),
  ('galgotiya-university', 'mba-online'),
  ('anna-university', 'master-of-business-administration'),
  ('university-of-lucknow', 'master-of-business-administration'),
  ('birla-institute-of-technology-mesra', 'mba-online'),
  ('srm-institute-of-science-and-technology', 'master-of-business-administration'),
  ('nmims-deemed-to-be-university', 'mba-online'),
  ('chitkara-university', 'master-of-business-administration'),
  ('icfai-foundation-for-higher-education', 'master-of-business-administration'),
  ('sastra-deemed-university', 'master-of-business-administration'),
  ('manipal-academy-of-higher-education', 'master-of-business-administration'),
  ('symbiosis-international', 'master-of-business-administration'),
  ('maharishi-markandeshwar-university', 'master-of-business-administration'),
  ('somaiya-vidyavihar-university', 'mba-online'),
  ('jamia-hamdard', 'master-of-business-administration')
) AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%')
  AND oc.id NOT IN (SELECT id FROM (SELECT id FROM organisation_courses_bak_20261203_omba) x);

-- #1 andhra-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 62200, oc.fees = '₹14,300 per semester (tuition)', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹62,200 in total: programme fee ₹57,200 (₹14,300 per semester) + exam fee ₹4,000 (₹1,000 per semester) + one-time registration ₹1,000.</p><p>Source: the university’s official page (onlineausde.andhrauniversity.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A 3-year bachelor\'s degree (after 10+2) with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'andhra-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #2 graphic-era
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 100000, oc.fees = '₹50,000 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹50,000 per year (tuition ₹45,000 + exam ₹2,500 + online course material ₹2,500), the same in both years: ₹1,00,000 in total. Minimum 2 years, maximum 5 years.</p><p>Source: the university’s official page (geuonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>10+2+3 or equivalent in any stream from a recognised university or council.</p>', oc.updated_at = NOW()
WHERE o.slug = 'graphic-era' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #3 central-university-of-tamil-nadu
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 81454, oc.fees = 'Total ₹81,454', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹81,454 in total: tuition ₹70,200 (₹17,550 per semester) + admission ₹4,754 + study material ₹6,000 + alumni ₹500.</p><p>By semester: ₹24,804 / ₹19,550 / ₹19,550 / ₹17,550. The exam fee is announced at registration.</p><p>Source: the university’s official page (cutnonline.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree from a recognised university with at least 50% marks (45% for OBC-NCL/EWS, 40% for SC/ST/PwD).</p>', oc.updated_at = NOW()
WHERE o.slug = 'central-university-of-tamil-nadu' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #4 bharathidasan-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 91000, oc.fees = 'Total ₹91,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹91,000 in total: ₹23,500 in semester 1 and ₹22,500 in each of semesters 2 to 4.</p><p>Extra: admission processing ₹500, exam ₹1,000 per subject, mark statement ₹300 per semester, project ₹2,000 and certificate fees.</p><p>Source: the university’s official page (bduedu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Any UG degree (10+2+3, including B.E./B.Tech.) of Bharathidasan University or an equivalent degree, with at least 50% marks in Part III. Direct admission, no entrance test.</p>', oc.updated_at = NOW()
WHERE o.slug = 'bharathidasan-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #5 gla-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 97000, oc.fees = '₹24,250 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Tuition ₹24,250 per semester (₹48,500 a year, ₹97,000 in total). Exam fee ₹1,500 per semester; one-time registration and alumni fees extra (GLA\'s MBA page quotes ₹1,05,000 all inclusive).</p><p>₹4,000 off for paying the full fee at once.</p><p>Source: the university’s official page (glaonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline from a recognised university.</p>', oc.updated_at = NOW()
WHERE o.slug = 'gla-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #6 assam-down-town-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 100000, oc.fees = '₹25,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹25,000 per semester, ₹1,00,000 in total (all inclusive). One-time payment at admission: ₹60,000 (40% off).</p><p>Application fee ₹1,000 per semester.</p><p>Source: the university’s official page (adtuonline.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'assam-down-town-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #7 kurukshetra-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 102000, oc.fees = '₹25,500 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹25,500 per semester; ₹1,02,000 in total (registration ₹1,000 included in semester 1). Re-appear exam ₹500 per subject. No-cost EMI available.</p><p>Source: the university’s official page (kukonline.ac.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>10+2 and a bachelor\'s degree from a recognised university.</p>', oc.updated_at = NOW()
WHERE o.slug = 'kurukshetra-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #8 vignan-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 110000, oc.fees = '₹27,500 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹27,500 per semester, ₹55,000 per year or ₹1,10,000 in total.</p><p>Extra: university registration ₹1,000 and exam fee ₹4,000 per year.</p><p>Source: the university’s official page (vignanonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree of at least 3 years in any stream from a UGC-recognised university with at least 50% marks (5% relaxation for SC/ST). Final-semester students can apply.</p>', oc.updated_at = NOW()
WHERE o.slug = 'vignan-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #9 sikkim-manipal-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 120000, oc.fees = '₹30,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹30,000 per semester, ₹60,000 per year, ₹1,20,000 in total, plus a ₹500 application fee.</p><p>Current early-bird offer: 10% off (₹1,08,000 in total). EMI from ₹4,500 a month.</p><p>Source: the university’s official page (onlinemanipal.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree (10+2+3, 10+2+4 or 10+3+3) in any discipline with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'sikkim-manipal-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #10 vistas-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 123000, oc.fees = 'Total ₹1,23,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>The programme page gives ₹1,23,000 in total.</p><p>Its fee table lists tuition ₹26,000 per semester (₹1,04,000) plus exam fees of ₹4,400 / ₹4,400 / ₹5,500 / ₹3,100, which adds up to ₹1,21,400. Confirm the current figure with the university.</p><p>Source: the university’s official page (vistasonlineedu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline from a recognised university.</p>', oc.updated_at = NOW()
WHERE o.slug = 'vistas-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #11 sgt-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 140000, oc.fees = '₹35,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹35,000 per semester (₹1,40,000 for 4 semesters). Re-exam ₹500 per subject. Fee waivers depend on eligibility.</p><p>Source: the university’s official page (sgtonline.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline.</p>', oc.updated_at = NOW()
WHERE o.slug = 'sgt-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #12 uttaranchal-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 148000, oc.fees = '₹72,000 per year', oc.fee_after_scholarship = 103600,
  oc.fees_structure = '<p>₹1,48,000 in total: ₹37,000 per semester or ₹72,000 per year; one-time payment ₹1,44,000. Fees include the exam fee of ₹2,500 per semester.</p><p>Limited-time 30% early-bird scholarship: ₹1,03,600 in total (₹25,900 per semester). EMI from ₹3,733.</p><p>Source: the university’s official page (onlineuu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree of at least 3 years with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'uttaranchal-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #13 vivekananda-global-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 150000, oc.fees = '₹37,500 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹37,500 per semester, ₹1,50,000 in total. Paying a year at once: ₹67,500 a year (10% off); paying in full: ₹1,27,500 (15% off).</p><p>Extra: registration ₹1,000 (once) and exam ₹1,500 per semester.</p><p>Source: the university’s official page (onlinevgu.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline from a recognised university. No entrance test.</p>', oc.updated_at = NOW()
WHERE o.slug = 'vivekananda-global-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #14 ajeenkya-dy-patil-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 170000, oc.fees = '₹42,500 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹42,500 per semester, ₹1,70,000 in total, plus a one-time application fee of ₹1,500.</p><p>Source: the university’s official page (adypuonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'ajeenkya-dy-patil-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #15 alliance-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 174000, oc.fees = '₹43,500 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹43,500 per semester (inclusive of all taxes), ₹1,74,000 in total, plus a one-time registration fee of ₹1,000. No-cost EMI ₹8,700 a month.</p><p>Source: the university’s official page (allianceonline.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree with at least 50% marks (45% for SC/ST/OBC). Final-year students can apply and submit the degree certificate on joining.</p>', oc.updated_at = NOW()
WHERE o.slug = 'alliance-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #16 jayee-institute-of-information-technology
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 175000, oc.fees = 'Total ₹1,75,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹1,75,000 in total, covering tuition, exam fees and admission processing. Zero-cost EMI available.</p><p>Source: the university’s official page (jiitonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree of at least 3 years from a recognised institution with at least 40% marks and all subjects cleared. No entrance test.</p>', oc.updated_at = NOW()
WHERE o.slug = 'jayee-institute-of-information-technology' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #17 amrita-vishwa-vidyapeetham
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 176000, oc.fees = '₹44,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹44,000 per semester, ₹1,76,000 in total. Paying a year at once: ₹83,600 (5% off). Some specialisations cost more (up to ₹2,60,000).</p><p>Extra: registration ₹700 and exam ₹2,750 per semester. Zero-cost EMI from ₹7,792 a month.</p><p>Source: the university’s official page (onlineamrita.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree of at least 3 years with at least 50% marks, after 10+2. Final-year students can apply.</p>', oc.updated_at = NOW()
WHERE o.slug = 'amrita-vishwa-vidyapeetham' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #18 vellore-institute-of-technology
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 180000, oc.fees = 'Total ₹1,80,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>VIT\'s page lists a programme fee of ₹1,80,000; its payment section shows ₹1,60,000 when paid in full (or 2 × ₹80,000 / 4 × ₹40,000). Confirm the current fee with VIT.</p><p>Application fee ₹1,200; ₹10,000 paid at registration is adjusted against the fee. 10% scholarship for defence personnel and VIT alumni.</p><p>Source: the university’s official page (vitonline.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree of at least 3 years with at least 50% marks (45% for SC/ST). No work experience needed.</p>', oc.updated_at = NOW()
WHERE o.slug = 'vellore-institute-of-technology' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #19 manipal-university-jaipur
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 184000, oc.fees = '₹46,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹46,000 per semester, ₹92,000 per year, ₹1,84,000 in total, plus a ₹500 application fee.</p><p>Current early-bird offer: 15% off (₹1,56,400 in total; not with a loan). EMI from ₹6,517 a month.</p><p>Source: the university’s official page (onlinemanipal.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree (10+2+3) with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'manipal-university-jaipur' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #20 dy-patil-university-pune
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 189400, oc.fees = 'Total ₹1,89,400', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹1,89,400 in total: ₹50,000 (semester 1), ₹50,000 (semester 2), ₹45,000 (semester 3), ₹44,400 (semester 4).</p><p>With edX certification: ₹2,19,400.</p><p>Source: the university’s official page (dypatilonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline with at least 50% marks (45% for reserved categories). No entrance test or work experience needed.</p>', oc.updated_at = NOW()
WHERE o.slug = 'dy-patil-university-pune' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #21 parul-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 125000, oc.fees = 'Total ₹1,25,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>The MBA page gives a lump-sum fee of ₹1,25,000, with EMI options.</p><p>The university\'s home page lists ₹47,500 per semester (₹1,90,000 if paid by semester).</p><p>Source: the university’s official page (paruluniversity.online), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Any bachelor\'s degree with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'parul-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #22 university-of-petroleum-and-energy-studies
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 194999, oc.fees = 'Total ₹1,94,999', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹1,94,999 for most specialisations; Logistics &amp; Supply Chain Management ₹2,14,999; Oil &amp; Gas Management ₹2,39,999.</p><p>EMI from ₹8,864 a month. Merit scholarships available.</p><p>Source: the university’s official page (upesonline.ac.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline with at least 50% marks (45% with at least 2 years\' work experience). Online/ODL graduates of UGC-DEB-recognised universities and CA/CS/ICWA holders are eligible.</p>', oc.updated_at = NOW()
WHERE o.slug = 'university-of-petroleum-and-energy-studies' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #23 shoolini-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 200000, oc.fees = 'Total ₹2,00,000', oc.fee_after_scholarship = 130000,
  oc.fees_structure = '<p>Regular fee ₹2,00,000.</p><p>Scholarship offers: ₹1,30,000 in total (₹32,500 per semester) without Pay After Placement, or ₹1,58,000 with Pay After Placement (₹33,575 per semester before placement + ₹23,700 after).</p><p>Extra 10% merit scholarship above 90% in UG; 10% off for paying in full. Application fee ₹500.</p><p>Source: the university’s official page (shoolini.online), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree of at least 3 years with at least 50% marks (45% for reserved categories).</p>', oc.updated_at = NOW()
WHERE o.slug = 'shoolini-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #24 lovely-professional-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 200000, oc.fees = '₹50,000 per semester', oc.fee_after_scholarship = 161600,
  oc.fees_structure = '<p>₹50,000 per semester (₹2,00,000 in total); fee after scholarship ₹40,400 per semester (₹1,61,600).</p><p>Includes the exam fee of ₹2,000 per semester; registration ₹1,000 extra.</p><p>Source: the university’s official page (lpuonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline (or equivalent), or completed CA, CS or CMA.</p>', oc.updated_at = NOW()
WHERE o.slug = 'lovely-professional-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #25 bennett-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 210000, oc.fees = '₹52,500 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹52,500 per semester for 4 semesters (₹2,10,000). No-cost EMI available.</p><p>Source: the university’s official page (bennettonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A graduate degree with at least 50% marks.</p>', oc.updated_at = NOW()
WHERE o.slug = 'bennett-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #26 amity-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 225000, oc.fees = '₹56,300 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹2,25,000 in total (₹56,300 per semester).</p><p>Self-pay options: one-time ₹2,07,000; annual ₹1,06,880 a year; 24-month no-cost EMI ₹8,906 a month.</p><p>Current offers: 30% scholarship on the first-semester fee (Jan 2027 session); merit scholarships up to 45% on the semester fee.</p><p>Source: the university’s official page (amityonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Graduation in any discipline with at least 40% marks; applicants below 40% take an admission test.</p>', oc.updated_at = NOW()
WHERE o.slug = 'amity-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #27 chandigarh-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 233500, oc.fees = 'Total ₹2,33,500', oc.fee_after_scholarship = 175125,
  oc.fees_structure = '<p>₹2,33,500 in total with 1 value-added certificate; ₹1,75,125 after the 25% early-bird scholarship (₹87,563 a year, ₹43,781 a semester).</p><p>With 3 value-added certificates: ₹2,38,000, or ₹1,90,400 after a 20% early-bird scholarship. Seat booking ₹10,000.</p><p>Source: the university’s official page (onlinecu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline from a recognised university; professional qualifications such as CA/ICWA are also accepted.</p>', oc.updated_at = NOW()
WHERE o.slug = 'chandigarh-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #28 op-jindal-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '12 Months', oc.total_fees = 200000, oc.fees = 'Total ₹2,00,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>O.P. Jindal Global University has three online MBAs, each 12 months and ₹2,00,000:</p><p>MBA in Business Analytics on JGU Online (₹25,000 on accepting the offer + ₹75,000 before the batch starts + ₹1,00,000 later).</p><p>MBA in 7 Specializations (Finance, HRM, Marketing, Strategy &amp; Leadership, Supply Chain &amp; Operations, AI for Business, Digital Finance) and MBA in Business &amp; Law, both with upGrad: ₹2,00,000 including taxes, EMI from ₹16,251 a month. (JGU\'s course list still shows 2 years for Business &amp; Law.)</p><p>Source: the university’s official page (jguonline.edu.in, upgrad.com (JGU\'s partner) and jgu.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline with at least 50% marks. MBA in Business Analytics: also relevant work experience. upGrad MBAs: below 50%, an online JMAT test.</p>', oc.updated_at = NOW()
WHERE o.slug = 'op-jindal-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #29 mohan-babu-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 100000, oc.fees = '₹25,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹25,000 per semester, ₹1,00,000 in total (CDOE brochure).</p><p>Source: the university’s official page (mbu.asia), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = NULL, oc.updated_at = NOW()
WHERE o.slug = 'mohan-babu-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #30 dy-patil-university-navi-mumbai
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 175000, oc.fees = '₹43,750 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹1,75,000 in total: 2 × ₹87,500 a year or 4 × ₹43,750 a semester, plus a one-time admission processing fee of ₹1,500. Degree certificate ₹4,000 extra.</p><p>Source: the university’s official page (dypatiluniversityonline.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A 3-year bachelor\'s degree with at least 40% marks overall, and at least 40% in 10th and 12th.</p>', oc.updated_at = NOW()
WHERE o.slug = 'dy-patil-university-navi-mumbai' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #31 kalasalingam-academy-of-research-and-education
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 120000, oc.fees = '₹60,000 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Tuition ₹60,000 per year (₹1,20,000 for 2 years), plus a one-time admission fee of ₹10,000 and an application fee of ₹600. Exam, certificate and alumni fees extra.</p><p>Source: the university’s official page (kalasalingam.ac.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Any bachelor\'s degree (10+2+3) from a recognised university.</p>', oc.updated_at = NOW()
WHERE o.slug = 'kalasalingam-academy-of-research-and-education' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #32 sharda-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 150000, oc.fees = '₹37,500 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹37,500 per semester, ₹75,000 per year, ₹1,50,000 in total. No-cost EMI.</p><p>Registration ₹500 and exam fee ₹3,500 per year extra.</p><p>Source: the university’s official page (shardaonline.ai), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree with at least 50% marks. No entrance test.</p>', oc.updated_at = NOW()
WHERE o.slug = 'sharda-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #33 jagannath-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 160000, oc.fees = 'Total ₹1,60,000', oc.fee_after_scholarship = 120000,
  oc.fees_structure = '<p>₹1,60,000 in total; ₹1,20,000 with the current early-bird discount of ₹40,000.</p><p>One-time registration ₹1,000 and form fee ₹500 extra.</p><p>Source: the university’s official page (sdlju.org), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Graduation in any discipline with at least 50% marks.</p>', oc.updated_at = NOW()
WHERE o.slug = 'jagannath-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #34 aligarh-muslim-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 51300, oc.fees = '₹25,500 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Course fee ₹25,500 per year (charged in semesters 1 and 3) plus ₹300 registration: ₹51,300 in total.</p><p>The programme is the MBA (Marketing) in online mode, session 2026-27.</p><p>Source: the university’s official page (cdoeamu.ac.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline with at least 50% marks, and the CDOE AMU entrance test.</p>', oc.updated_at = NOW()
WHERE o.slug = 'aligarh-muslim-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #35 mizoram-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 54050, oc.fees = 'Total ₹54,050', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Marketing, Financial Management, Entrepreneurship, HRM: ₹54,050 in total (₹27,130 in year 1, ₹26,920 in year 2, including exam fees).</p><p>Big Data Analytics, Logistics &amp; Supply Chain Management: ₹56,690 in total.</p><p>Source: the university’s official page (mzu.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = NULL, oc.updated_at = NOW()
WHERE o.slug = 'mizoram-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #36 jamia-millia-islamia
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 70000, oc.fees = '₹35,000 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹35,000 per year (₹70,000 for 2 years) plus a one-time registration fee of ₹1,500. Application fee ₹500.</p><p>Source: the university’s official page (admission.jmi.ac.in (CDOE prospectus 2026-27)), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline with at least 50% marks (5% relaxation for SC/ST/OBC-NCL/PwD). Selection on 70% UG marks and 30% online interview.</p>', oc.updated_at = NOW()
WHERE o.slug = 'jamia-millia-islamia' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #37 kl-deemed-to-be-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 73500, oc.fees = 'Total ₹73,500', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹73,500 in total: tuition ₹64,000 (4 semesters) + application ₹500 + admission ₹1,000 + exam ₹2,000 (₹500 per semester) + LMS ₹6,000 (₹1,500 per semester).</p><p>Source: the university’s official page (kluonline.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline from a recognised university.</p>', oc.updated_at = NOW()
WHERE o.slug = 'kl-deemed-to-be-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #38 galgotiya-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 80200, oc.fees = '₹39,000 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹80,200 in total: tuition ₹39,000 per year + registration ₹1,200 + alumni ₹1,000 (one-time). The site also shows a limited-period 15% offer.</p><p>Source: the university’s official page (galgotiasonline.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Graduation. The main university page asks for a 3-year bachelor\'s degree with at least 55% marks.</p>', oc.updated_at = NOW()
WHERE o.slug = 'galgotiya-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #39 anna-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 100000, oc.fees = '₹25,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹25,000 per semester (₹1,00,000 for 4 semesters), plus a one-time admission fee of ₹1,000 and an application fee of ₹767 including GST. Finish within 4 years.</p><p>Source: the university’s official page (onlinecde.annauniv.edu), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Any 3- or 4-year bachelor\'s degree after 10+2, and a pass in Anna University\'s Online Education Entrance Test (OEET).</p>', oc.updated_at = NOW()
WHERE o.slug = 'anna-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #40 university-of-lucknow
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 100000, oc.fees = '₹25,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹25,000 per semester (₹1,00,000 for 4 semesters) plus exam fees as applicable. End-semester exams are held on campus.</p><p>Source: the university’s official page (luonlineeducation.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Graduation (10+2+3 or equivalent) from a UGC-recognised university with at least 50% marks (45% for SC/ST). Open to Indian citizens living in India.</p>', oc.updated_at = NOW()
WHERE o.slug = 'university-of-lucknow' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #41 birla-institute-of-technology-mesra
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 209000, oc.fees = 'Total ₹2,09,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>About ₹2,09,000 in total (BIT\'s estimate): ₹44,500 in each of semesters 1 and 2, ₹45,000 in semesters 3 and 4 (tuition ₹34,000 + development ₹2,500 + exam), plus a one-time admission fee of ₹20,000 and caution money of ₹10,000.</p><p>Due at admission: ₹74,500.</p><p>Source: the university’s official page (bitmesra.ac.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree with at least 50% marks or equivalent CGPA (45% for SC/ST). Selection by shortlisting and an online interview; at least 1 year of work experience is preferred.</p>', oc.updated_at = NOW()
WHERE o.slug = 'birla-institute-of-technology-mesra' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #42 srm-institute-of-science-and-technology
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 189000, oc.fees = '₹94,500 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>One-time payment ₹1,89,000; annual ₹94,500 a year; semester-wise ₹52,500 a semester (₹2,10,000 in total).</p><p>24-month no-cost EMI ₹7,875 a month (+3% processing). Exam and certificate fees extra.</p><p>Source: the university’s official page (srmonline.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree (10+2+3/4/5, 10+3+3/2, or CA/CS/ICWA) with at least 50% marks. Selection by an online test and/or interview; exempt with 2 years\' work experience or a CAT/MAT/GMAT/GRE score.</p>', oc.updated_at = NOW()
WHERE o.slug = 'srm-institute-of-science-and-technology' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #43 nmims-deemed-to-be-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 196000, oc.fees = '₹1,05,000 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Lump sum ₹1,96,000; annual ₹1,05,000 a year; semester-wise ₹55,000.</p><p>Admission processing ₹1,200; exam ₹800 per subject per attempt. 20% off for defence and paramilitary personnel and dependents.</p><p>Source: the university’s official page (online.nmims.edu), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree (10+2+3) in any discipline with at least 50% marks (45% for SC/ST/OBC/PwD). No work experience needed.</p>', oc.updated_at = NOW()
WHERE o.slug = 'nmims-deemed-to-be-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #44 chitkara-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 200000, oc.fees = '₹50,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹50,000 per semester (₹2,00,000) for the Marketing and Finance majors; Data Science &amp; AI major ₹2,50,000 (₹62,500 per semester).</p><p>Exam fees included; application fee extra. EMI from ₹6,999 a month.</p><p>Source: the university’s official page (chitkara.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Graduation or equivalent from a recognised university. No entrance test or work experience needed.</p>', oc.updated_at = NOW()
WHERE o.slug = 'chitkara-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #45 icfai-foundation-for-higher-education
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 200000, oc.fees = '₹90,000 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹2,00,000 in total: admission ₹20,000 + tuition ₹1,80,000 (₹90,000 per year, ₹45,000 per semester). Exam fee extra.</p><p>Source: the university’s official page (online.ifheindia.org), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>Any graduate degree with at least 50% marks, taught in English (otherwise TOEFL, NELT or IELTS). Selection by a micro presentation and a personal interview.</p>', oc.updated_at = NOW()
WHERE o.slug = 'icfai-foundation-for-higher-education' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #46 sastra-deemed-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 240000, oc.fees = 'Total ₹2,40,000', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Standard fee ₹2,40,000 (₹60,000 per semester).</p><p>The page also shows a limited-time discounted fee of ₹1,20,000 (₹30,000 per semester) for its January batch. Re-exam and other administrative charges extra.</p><p>Source: the university’s official page (online.sastra.edu), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A graduate degree (10+2+3, 10+3+3, 10+3+4 or 10+2+4) from a recognised university.</p>', oc.updated_at = NOW()
WHERE o.slug = 'sastra-deemed-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #47 manipal-academy-of-higher-education
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 292000, oc.fees = '₹73,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹73,000 per semester, ₹2,92,000 in total; 5% off for paying in full upfront (₹2,77,400). Application fee ₹1,500.</p><p>Scholarships (merit, defence, alumni, women, corporate) apply to the first semester.</p><p>Source: the university’s official page (mahe.onlinemanipal.com), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree (10+2+3) with at least 50% marks. Work experience is required; fresh graduates apply with a Statement of Purpose video.</p>', oc.updated_at = NOW()
WHERE o.slug = 'manipal-academy-of-higher-education' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #48 symbiosis-international
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 370000, oc.fees = '₹1,85,000 per year', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Academic fee ₹1,85,000 per year (₹3,70,000 for 2 years); instalments and EMI available.</p><p>Source: the university’s official page (ssodl.edu.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A graduate of a recognised university or Institution of National Importance with at least 50% marks (45% for SC/ST).</p>', oc.updated_at = NOW()
WHERE o.slug = 'symbiosis-international' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #49 maharishi-markandeshwar-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = 140000, oc.fees = '₹35,000 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>₹35,000 per semester (₹1,40,000 in total) plus a one-time registration fee of ₹500.</p><p>Source: the university’s official page (online.mmumullana.org), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline from a recognised university.</p>', oc.updated_at = NOW()
WHERE o.slug = 'maharishi-markandeshwar-university' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #50 somaiya-vidyavihar-university
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '15 Months', oc.total_fees = NULL, oc.fees = NULL, oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Somaiya\'s online MBA is the MBA for Working Executives (MBA-WE) of K J Somaiya Institute of Management: 15 months over 3 semesters.</p><p>The fee is not shown on the official page; ask us for it.</p><p>Source: the university’s official page (kjsim.somaiya.edu), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>For working executives and entrepreneurs (the official page gives no further criteria).</p>', oc.updated_at = NOW()
WHERE o.slug = 'somaiya-vidyavihar-university' AND c.slug = 'mba-online' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- #51 jamia-hamdard
UPDATE organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id SET
  oc.duration = '2 Years', oc.total_fees = NULL, oc.fees = '₹25,750 per semester', oc.fee_after_scholarship = NULL,
  oc.fees_structure = '<p>Fee per semester: ₹25,750 including the one-time ₹500 registration (2026 programme list). The 2026-27 prospectus shows ₹19,500. Confirm with the university.</p><p>Source: the university’s official page (jamiahamdard.ac.in), checked 3 Dec 2026. Fees can change; confirm with the university before paying.</p>',
  oc.eligibility = '<p>A bachelor\'s degree in any discipline.</p>', oc.updated_at = NOW()
WHERE o.slug = 'jamia-hamdard' AND c.slug = 'master-of-business-administration' AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%');

-- O.P. Jindal Global University: short name JGU (was JPU)
UPDATE organisations SET short_name = 'JGU', updated_at = NOW() WHERE slug = 'op-jindal-university' AND short_name = 'JPU';

-- check: 51 programmes, each with its new duration and fee
SELECT o.slug AS university, c.slug AS course, oc.duration, oc.total_fees, oc.fees, oc.fee_after_scholarship, COUNT(*) AS rows_matched
FROM organisation_courses oc JOIN organisations o ON o.id = oc.organisation_id JOIN courses c ON c.id = oc.course_id
WHERE (o.slug, c.slug) IN (
  ('andhra-university', 'master-of-business-administration'),
  ('graphic-era', 'master-of-business-administration'),
  ('central-university-of-tamil-nadu', 'master-of-business-administration'),
  ('bharathidasan-university', 'master-of-business-administration'),
  ('gla-university', 'mba-online'),
  ('assam-down-town-university', 'master-of-business-administration'),
  ('kurukshetra-university', 'master-of-business-administration'),
  ('vignan-university', 'master-of-business-administration'),
  ('sikkim-manipal-university', 'mba-online'),
  ('vistas-university', 'master-of-business-administration'),
  ('sgt-university', 'master-of-business-administration'),
  ('uttaranchal-university', 'mba-online'),
  ('vivekananda-global-university', 'mba-online'),
  ('ajeenkya-dy-patil-university', 'master-of-business-administration'),
  ('alliance-university', 'master-of-business-administration'),
  ('jayee-institute-of-information-technology', 'master-of-business-administration'),
  ('amrita-vishwa-vidyapeetham', 'mba-online'),
  ('vellore-institute-of-technology', 'master-of-business-administration'),
  ('manipal-university-jaipur', 'master-of-business-administration'),
  ('dy-patil-university-pune', 'mba-online'),
  ('parul-university', 'mba-online'),
  ('university-of-petroleum-and-energy-studies', 'master-of-business-administration'),
  ('shoolini-university', 'master-of-business-administration'),
  ('lovely-professional-university', 'mba-online'),
  ('bennett-university', 'master-of-business-administration'),
  ('amity-university', 'master-of-business-administration'),
  ('chandigarh-university', 'mba-online'),
  ('op-jindal-university', 'mba-online'),
  ('mohan-babu-university', 'mba-online'),
  ('dy-patil-university-navi-mumbai', 'master-of-business-administration'),
  ('kalasalingam-academy-of-research-and-education', 'master-of-business-administration'),
  ('sharda-university', 'master-of-business-administration'),
  ('jagannath-university', 'master-of-business-administration'),
  ('aligarh-muslim-university', 'master-of-business-administration'),
  ('mizoram-university', 'master-of-business-administration'),
  ('jamia-millia-islamia', 'master-of-business-administration'),
  ('kl-deemed-to-be-university', 'master-of-business-administration'),
  ('galgotiya-university', 'mba-online'),
  ('anna-university', 'master-of-business-administration'),
  ('university-of-lucknow', 'master-of-business-administration'),
  ('birla-institute-of-technology-mesra', 'mba-online'),
  ('srm-institute-of-science-and-technology', 'master-of-business-administration'),
  ('nmims-deemed-to-be-university', 'mba-online'),
  ('chitkara-university', 'master-of-business-administration'),
  ('icfai-foundation-for-higher-education', 'master-of-business-administration'),
  ('sastra-deemed-university', 'master-of-business-administration'),
  ('manipal-academy-of-higher-education', 'master-of-business-administration'),
  ('symbiosis-international', 'master-of-business-administration'),
  ('maharishi-markandeshwar-university', 'master-of-business-administration'),
  ('somaiya-vidyavihar-university', 'mba-online'),
  ('jamia-hamdard', 'master-of-business-administration')
) AND (CONCAT_WS(' ', oc.mode, oc.delivery_mode) LIKE '%online%' OR c.name LIKE '%online%')
GROUP BY o.slug, c.slug, oc.duration, oc.total_fees, oc.fees, oc.fee_after_scholarship ORDER BY o.slug;
