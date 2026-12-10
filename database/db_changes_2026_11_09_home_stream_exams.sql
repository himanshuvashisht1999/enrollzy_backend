-- Home page "Pick a stream" tabs: their entrance exams (9 Nov 2026). The tabs held old exam numbers ("5") and names of
-- exams that are not in the Exam module (ICAR AIEEA, KVPY, NEST...), so Medical and Agriculture showed no exam. Each
-- tab now lists Exam-module exams ("exm:ID"), found by their web address, so the ids are right on any database.
-- Only published exams are used. Safe to import more than once. Editable in CRM > Homepage stream tabs.
SET NAMES utf8mb4;

-- the exams of one tab, in the order given (published exams only)
-- medical: NEET UG, NEET PG, NEET SS, NEET MDS, AIAPGET
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'national-eligibility-cum-entrance-test-undergraduate', 'national-eligibility-cum-entrance-test-postgraduate',
        'national-eligibility-cum-entrance-test-super-speciality', 'national-eligibility-cum-entrance-test-mds',
        'all-india-ayush-post-graduate-entrance-test') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'national-eligibility-cum-entrance-test-undergraduate', 'national-eligibility-cum-entrance-test-postgraduate',
        'national-eligibility-cum-entrance-test-super-speciality', 'national-eligibility-cum-entrance-test-mds',
        'all-india-ayush-post-graduate-entrance-test')), updated_at = NOW()
WHERE `key` = 'medical';

-- science: JEE Main, JEE Advanced, CUET UG, JAM, CUET PG
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'joint-entrance-examination-main', 'joint-entrance-examination-mains', 'joint-entrance-examination-advanced',
        'common-university-entrance-test', 'joint-admission-test-for-masters', 'common-university-entrance-test-postgraduate') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'joint-entrance-examination-main', 'joint-entrance-examination-mains', 'joint-entrance-examination-advanced',
        'common-university-entrance-test', 'joint-admission-test-for-masters', 'common-university-entrance-test-postgraduate')), updated_at = NOW()
WHERE `key` = 'science';

-- hotel management: NCHM JEE, CUET UG
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'nchm-joint-entrance-examination', 'common-university-entrance-test') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'nchm-joint-entrance-examination', 'common-university-entrance-test')), updated_at = NOW()
WHERE `key` = 'hotel';

-- information technology: JEE Main, JEE Advanced, GATE, NIMCET, VITEEE
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'joint-entrance-examination-main', 'joint-entrance-examination-mains', 'joint-entrance-examination-advanced',
        'graduate-aptitude-test-in-engineering', 'nit-mca-common-entrance-test', 'viteee') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'joint-entrance-examination-main', 'joint-entrance-examination-mains', 'joint-entrance-examination-advanced',
        'graduate-aptitude-test-in-engineering', 'nit-mca-common-entrance-test', 'viteee')), updated_at = NOW()
WHERE `key` = 'it';

-- arts & humanities: CUET UG, CUET PG
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'common-university-entrance-test', 'common-university-entrance-test-postgraduate') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'common-university-entrance-test', 'common-university-entrance-test-postgraduate')), updated_at = NOW()
WHERE `key` = 'arts';

-- agriculture: CUET UG (ICAR's B.Sc Agriculture seats are filled through CUET UG), CUET PG
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'common-university-entrance-test', 'common-university-entrance-test-postgraduate') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'common-university-entrance-test', 'common-university-entrance-test-postgraduate')), updated_at = NOW()
WHERE `key` = 'agri';

-- law: CLAT, CUET UG
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'common-law-admission-test', 'common-university-entrance-test') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'common-law-admission-test', 'common-university-entrance-test')), updated_at = NOW()
WHERE `key` = 'law';

-- pharmacy: GPAT, CUET UG
UPDATE homepage_stream_tabs SET default_exams = (
    SELECT CONCAT('[', GROUP_CONCAT(CONCAT('"exm:', e.id, '"') ORDER BY FIELD(e.slug,
        'graduate-pharmacy-aptitude-test', 'common-university-entrance-test') SEPARATOR ','), ']')
    FROM exm_exams e WHERE e.deleted_at IS NULL AND e.status = 1 AND e.visibility = 'public' AND e.slug IN (
        'graduate-pharmacy-aptitude-test', 'common-university-entrance-test')), updated_at = NOW()
WHERE `key` = 'pharmacy';

-- check
SELECT `key`, name, default_exams FROM homepage_stream_tabs ORDER BY sort_order;
