-- Claim your institution, owner tools (19 Nov 2026). Import AFTER db_changes_2026_11_19_listing_claims.sql and BEFORE uploading the files.
--   listing_claims.leads_access     staff switch (CRM claim page): the owner may see the enquiries for their listing
--   leads.organisation_id/campus_id the institution page an enquiry was sent from; shared_with_institution = the form told the
--                                   student their details go to the institution (only these are ever shown to an owner)
--   listing_review_replies          an owner's public reply to a review, shown once staff approve it
-- Safe to import twice.
SET NAMES utf8mb4;

ALTER TABLE listing_claims ADD COLUMN IF NOT EXISTS leads_access TINYINT(1) NOT NULL DEFAULT 0 AFTER domain_match;

ALTER TABLE leads
  ADD COLUMN IF NOT EXISTS organisation_id BIGINT UNSIGNED NULL,
  ADD COLUMN IF NOT EXISTS campus_id CHAR(36) NULL,
  ADD COLUMN IF NOT EXISTS shared_with_institution TINYINT(1) NOT NULL DEFAULT 0,
  ADD INDEX IF NOT EXISTS leads_organisation_index (organisation_id, created_at);

CREATE TABLE IF NOT EXISTS listing_review_replies (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  claim_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  organisation_id BIGINT UNSIGNED NOT NULL,
  campus_id CHAR(36) NULL,
  review_key VARCHAR(80) NOT NULL,
  review_excerpt VARCHAR(500) NULL,
  reply TEXT NOT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'pending',
  note VARCHAR(1000) NULL,
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at TIMESTAMP NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  KEY listing_review_replies_key_index (review_key, status),
  KEY listing_review_replies_status_index (status),
  KEY listing_review_replies_claim_index (claim_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO migrations (migration, batch) SELECT '2026_11_19_130000_add_listing_owner_tools', t.b
  FROM (SELECT COALESCE(MAX(batch), 0) + 1 b FROM migrations) t
  WHERE NOT EXISTS (SELECT 1 FROM migrations m WHERE m.migration = '2026_11_19_130000_add_listing_owner_tools');

SELECT (SELECT COUNT(*) FROM listing_review_replies) AS review_replies, (SELECT COUNT(*) FROM leads WHERE organisation_id IS NOT NULL) AS linked_enquiries;
