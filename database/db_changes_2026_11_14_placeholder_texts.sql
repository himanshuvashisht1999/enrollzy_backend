-- Placeholder texts that carry no information (14 Nov 2026): programme fee details saying the fee "was not confirmed during research"
-- / "refer to the latest admission brochure", and eligibility / admission texts saying they "could not be verified". Cleared so the
-- page shows nothing rather than a non-answer. Safe to import twice; needs no upload.
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE organisation_courses SET fees_structure = NULL, updated_at = NOW() WHERE fees_structure LIKE '%not confirmed during research%' OR fees_structure LIKE '%refer to the latest admission%' OR fees_structure LIKE '%could not be verified%';
UPDATE organisation_courses SET eligibility = NULL, updated_at = NOW() WHERE eligibility LIKE '%could not be verified%' OR eligibility LIKE '%not confirmed during research%';
UPDATE organisation_courses SET admission_process = NULL, updated_at = NOW() WHERE admission_process LIKE '%could not be verified%' OR admission_process LIKE '%not confirmed during research%';
COMMIT;
