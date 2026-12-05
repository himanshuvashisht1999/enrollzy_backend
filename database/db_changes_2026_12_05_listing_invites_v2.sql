-- Listing emails + AI helper + website chatbot (5 Dec 2026, owner's request).
--   listing_invites            one row per "we have listed you on Enrollzy, please check and claim" email sent from the CRM
--                              (organisation level when campus_id is NULL, else that campus): who sent it, to whom, the exact
--                              text, sent / failed, and whether AI wrote part of it
--   listing_invite_optouts     addresses that asked for no more of these emails (unsubscribe link in every email)
--   listing_invite_templates   the email text per organisation type (University / College / Institute / School) and level
--                              (organisation / campus) when staff changed it; without a row the built-in text is used
--   chatbot_logs               questions asked to the website chatbot and its answers (no names or numbers stored here)
-- Safe to import twice. Import BEFORE uploading the CRM files. Click the database enrollzy in the left panel first, then Import.
-- v2 (5 Dec 2026): the check at the end no longer reads information_schema (the live database user may not read it).
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS listing_invites (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  organisation_id BIGINT UNSIGNED NOT NULL,
  campus_id CHAR(36) NULL,
  email VARCHAR(190) NOT NULL,
  subject VARCHAR(255) NOT NULL,
  body TEXT NOT NULL,
  ai_used TINYINT(1) NOT NULL DEFAULT 0,
  status VARCHAR(12) NOT NULL DEFAULT 'sent',
  error VARCHAR(500) NULL,
  sent_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  KEY listing_invites_listing_index (organisation_id, campus_id, created_at),
  KEY listing_invites_email_index (email),
  KEY listing_invites_created_index (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS listing_invite_optouts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(190) NOT NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  UNIQUE KEY listing_invite_optouts_email_unique (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS listing_invite_templates (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  organisation_type_id BIGINT UNSIGNED NOT NULL,
  level VARCHAR(12) NOT NULL,
  subject VARCHAR(255) NOT NULL,
  body TEXT NOT NULL,
  updated_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  UNIQUE KEY listing_invite_templates_type_level_unique (organisation_type_id, level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS chatbot_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  question VARCHAR(1000) NOT NULL,
  answer TEXT NULL,
  engine VARCHAR(30) NULL,
  handoff TINYINT(1) NOT NULL DEFAULT 0,
  page VARCHAR(400) NULL,
  ms INT UNSIGNED NULL,
  created_at TIMESTAMP NULL,
  updated_at TIMESTAMP NULL,
  KEY chatbot_logs_created_index (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `migrations` (`migration`, `batch`)
SELECT '2026_12_05_130000_listing_invites', x.b FROM (SELECT COALESCE(MAX(`batch`), 0) + 1 AS b FROM `migrations`) x
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_05_130000_listing_invites');

-- check: shows 4 numbers (rows in each new table, 0 at first); an error here means a table is missing
SELECT (SELECT COUNT(*) FROM listing_invites) AS listing_invites, (SELECT COUNT(*) FROM listing_invite_optouts) AS optouts,
  (SELECT COUNT(*) FROM listing_invite_templates) AS templates, (SELECT COUNT(*) FROM chatbot_logs) AS chatbot_logs;
