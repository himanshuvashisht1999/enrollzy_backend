-- 29 Nov 2026: Enrollzy Calling App (Android): paired phones, "ring on my phone" requests and the call facts the app reports.
-- Import BEFORE uploading the calling-app code files. Safe to run more than once.

CREATE TABLE IF NOT EXISTS `calling_devices` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `admin_id` BIGINT UNSIGNED NOT NULL,
    `name` VARCHAR(100) NULL DEFAULT NULL,
    `token_hash` CHAR(64) NOT NULL,
    `sims` JSON NULL DEFAULT NULL,
    `app_version` VARCHAR(20) NULL DEFAULT NULL,
    `last_seen_at` TIMESTAMP NULL DEFAULT NULL,
    `revoked_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `calling_devices_token_hash_unique` (`token_hash`),
    KEY `calling_devices_admin_id_index` (`admin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `call_requests` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `admin_id` BIGINT UNSIGNED NOT NULL,
    `customer_id` BIGINT UNSIGNED NOT NULL,
    `device_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `status` VARCHAR(12) NOT NULL DEFAULT 'pending',
    `note` VARCHAR(160) NULL DEFAULT NULL,
    `picked_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `call_requests_admin_id_index` (`admin_id`),
    KEY `call_requests_customer_id_index` (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `phone_calls` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `admin_id` BIGINT UNSIGNED NOT NULL,
    `device_id` BIGINT UNSIGNED NOT NULL,
    `customer_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `call_request_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `phone` VARCHAR(15) NOT NULL,
    `direction` VARCHAR(10) NOT NULL,
    `sim_slot` TINYINT UNSIGNED NULL DEFAULT NULL,
    `sim_label` VARCHAR(40) NULL DEFAULT NULL,
    `started_at` DATETIME NOT NULL,
    `duration_sec` INT UNSIGNED NOT NULL DEFAULT 0,
    `device_call_key` VARCHAR(64) NOT NULL,
    `recording_path` VARCHAR(255) NULL DEFAULT NULL,
    `recording_size` INT UNSIGNED NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `phone_calls_device_id_device_call_key_unique` (`device_id`, `device_call_key`),
    KEY `phone_calls_admin_id_index` (`admin_id`),
    KEY `phone_calls_device_id_index` (`device_id`),
    KEY `phone_calls_customer_id_index` (`customer_id`),
    KEY `phone_calls_started_at_index` (`started_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- settings (CRM > Calling App > Settings); only added when missing, so saved values are kept.
-- The table comes from the 28 Nov Lead Hub SQL (already on live); created here only if it is missing.
CREATE TABLE IF NOT EXISTS `lead_hub_settings` (
  `key` varchar(60) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `lead_hub_settings` (`key`, `value`, `updated_at`) VALUES
    ('calling_app_sim_daily_limit', '100', NOW()),       -- calls a day from one SIM
    ('calling_app_lead_daily_attempts', '3', NOW()),     -- tries a day on the same student
    ('calling_app_upload_recordings', '1', NOW()),       -- upload the phone's own call recordings
    ('calling_app_delete_recordings', '1', NOW()),       -- then delete them from the phone (file names show the number)
    ('calling_app_secure_mode', '0', NOW()),             -- the app becomes the phone's dialer: numbers fully hidden, no recordings
    ('calling_app_hide_numbers', '0', NOW()),            -- callers (not admins) can't unlock numbers in the CRM
    ('calling_app_missed_sms', '0', NOW()),              -- SMS from the SIM to a student whose call was missed
    ('calling_app_missed_sms_text', 'Hi, we missed your call to Enrollzy. We will call you back shortly.', NOW());

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_11_29_120000_create_calling_app_tables' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_11_29_120000_create_calling_app_tables');
