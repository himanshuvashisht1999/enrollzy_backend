-- Claim your institution (19 Nov 2026): owners of a university / college / coaching institute / school, or of one campus,
-- claim the page on enrollzy.com (official email checked with a code), staff approve the claim in the CRM, and the owner
-- then sees all the listing's details and sends change requests that staff approve or reject in the CRM.
--   listing_claims           one row per claim (organisation level when campus_id is NULL, else that campus)
--   listing_change_requests  an owner's requested changes for the organisation or one campus (+ its programmes)
-- Safe to import twice. Import BEFORE uploading the website and CRM files.
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS listing_claims (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  organisation_id BIGINT UNSIGNED NOT NULL,
  campus_id CHAR(36) NULL,
  claimant_name VARCHAR(150) NOT NULL,
  designation VARCHAR(150) NOT NULL,
  phone VARCHAR(20) NULL,
  official_email VARCHAR(190) NOT NULL,
  email_verified_at TIMESTAMP NULL,
  domain_match TINYINT(1) NOT NULL DEFAULT 0,
  message TEXT NULL,
  document VARCHAR(255) NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'pending',
  note VARCHAR(1000) NULL,
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at TIMESTAMP NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  KEY listing_claims_listing_index (organisation_id, campus_id, status),
  KEY listing_claims_user_index (user_id, status),
  KEY listing_claims_status_index (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS listing_change_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  claim_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  organisation_id BIGINT UNSIGNED NOT NULL,
  campus_id CHAR(36) NULL,
  changes LONGTEXT NULL,
  previous LONGTEXT NULL,
  other_changes TEXT NULL,
  attachments LONGTEXT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'pending',
  applied LONGTEXT NULL,
  note VARCHAR(1000) NULL,
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at TIMESTAMP NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  KEY listing_change_requests_claim_index (claim_id, status),
  KEY listing_change_requests_listing_index (organisation_id, campus_id, status),
  KEY listing_change_requests_status_index (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO migrations (migration, batch) SELECT '2026_11_19_120000_create_listing_claims_tables', t.b
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 b FROM migrations) t
  WHERE NOT EXISTS (SELECT 1 FROM migrations m WHERE m.migration = '2026_11_19_120000_create_listing_claims_tables');

SELECT (SELECT COUNT(*) FROM listing_claims) AS claims, (SELECT COUNT(*) FROM listing_change_requests) AS change_requests;
