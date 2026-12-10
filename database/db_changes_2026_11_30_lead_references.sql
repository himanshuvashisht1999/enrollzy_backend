-- 30 Nov 2026 (owner): student references + referral commission.
--  * lead_references: a reference a student gives on a call (name + number required; D.o.b, email, place, graduation
--    course + college, course interested in optional). The referred person becomes a normal lead (or the existing
--    student when the number is already in the CRM). When the referred student takes admission, the student who
--    referred gets a commission; it goes to Accounts as a draft supplier bill (vendor_bill_id), paid from there.
--  * referral_commission_caps: the maximum commission per university, and per course (programme) of that university.
--  * vendor type "Student referral" for the students who are paid.
-- Import BEFORE uploading the CRM files. Safe to run more than once.

CREATE TABLE IF NOT EXISTS `lead_references` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `referrer_id` bigint unsigned NOT NULL,                 -- users.id of the student who gave the reference
  `customer_id` bigint unsigned DEFAULT NULL,             -- users.id of the referred student (new lead or existing)
  `was_existing` tinyint(1) NOT NULL DEFAULT 0,           -- the number was already in the CRM
  `name` varchar(255) NOT NULL,
  `phone10` varchar(10) NOT NULL,
  `dob` date DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `place` varchar(255) DEFAULT NULL,
  `grad_course` varchar(255) DEFAULT NULL,
  `grad_college` varchar(255) DEFAULT NULL,
  `course_interest` varchar(255) DEFAULT NULL,
  `note` varchar(500) DEFAULT NULL,
  `added_by` bigint unsigned DEFAULT NULL,                -- admin.id of the caller
  `status` varchar(20) NOT NULL DEFAULT 'open',           -- open | admitted | not_eligible
  `admitted_org_id` bigint unsigned DEFAULT NULL,         -- organisations.id
  `admitted_course_id` bigint unsigned DEFAULT NULL,      -- organisation_courses.id
  `admitted_at` timestamp NULL DEFAULT NULL,
  `commission_cap` decimal(12,2) DEFAULT NULL,            -- the cap when the amount was set
  `commission_amount` decimal(12,2) DEFAULT NULL,
  `commission_status` varchar(20) NOT NULL DEFAULT 'none', -- none | pending | billed | cancelled (paid = the bill is paid)
  `party_id` bigint unsigned DEFAULT NULL,                -- parties.id (the referrer as a vendor)
  `vendor_bill_id` bigint unsigned DEFAULT NULL,          -- vendor_bills.id (draft bill in Accounts)
  `decided_by` bigint unsigned DEFAULT NULL,
  `decided_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `lead_references_referrer_index` (`referrer_id`),
  KEY `lead_references_customer_index` (`customer_id`),
  KEY `lead_references_added_by_index` (`added_by`),
  KEY `lead_references_phone_index` (`phone10`),
  KEY `lead_references_status_index` (`status`, `commission_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `referral_commission_caps` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `organisation_id` bigint unsigned NOT NULL,
  `course_id` bigint unsigned NOT NULL DEFAULT 0,         -- organisation_courses.id, 0 = any course of this university
  `max_amount` decimal(12,2) NOT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `referral_caps_org_course_unique` (`organisation_id`, `course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `vendor_types` (`name`, `description`, `status`, `sort_order`, `created_at`, `updated_at`)
SELECT 'Student referral', 'Students paid a commission for a reference who took admission', 1, 50, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `vendor_types` WHERE `name` = 'Student referral');

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_11_30_160000_create_lead_references' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_11_30_160000_create_lead_references');
