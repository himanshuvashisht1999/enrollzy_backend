-- 30 Nov 2026: "Send details" - personal details page per student (enrollzy.com/d/{code}) sent by SMS from the caller's
-- phone, with open / click tracking; call_requests can now also carry an SMS for the phone app (app 1.1+).
-- v2 (30 Nov 2026): WhatsApp number on the page = 8288006777 (owner). Use this file, not the first one; it works whether or not
-- the first file was imported. Import BEFORE uploading the CRM and website files. Safe to run more than once.

CREATE TABLE IF NOT EXISTS `lead_shares` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `code` VARCHAR(12) NOT NULL,
    `customer_id` BIGINT UNSIGNED NOT NULL,
    `admin_id` BIGINT UNSIGNED NOT NULL,
    `items` JSON NOT NULL,
    `note` VARCHAR(300) NULL DEFAULT NULL,
    `first_name` VARCHAR(60) NULL DEFAULT NULL,
    `sender_name` VARCHAR(60) NULL DEFAULT NULL,
    `call_request_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `opened_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `first_opened_at` TIMESTAMP NULL DEFAULT NULL,
    `last_opened_at` TIMESTAMP NULL DEFAULT NULL,
    `expires_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `lead_shares_code_unique` (`code`),
    KEY `lead_shares_customer_id_index` (`customer_id`),
    KEY `lead_shares_admin_id_index` (`admin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lead_share_events` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `share_id` BIGINT UNSIGNED NOT NULL,
    `type` VARCHAR(20) NOT NULL,
    `ref` VARCHAR(60) NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `lead_share_events_share_id_index` (`share_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `call_requests`
    ADD COLUMN IF NOT EXISTS `kind` VARCHAR(8) NOT NULL DEFAULT 'call' AFTER `device_id`,
    ADD COLUMN IF NOT EXISTS `payload` TEXT NULL DEFAULT NULL AFTER `kind`;

-- settings (CRM > Calling App > Settings); only added when missing
INSERT IGNORE INTO `lead_hub_settings` (`key`, `value`, `updated_at`) VALUES
    ('calling_app_share_whatsapp', '8288006777', NOW()),   -- WhatsApp number on the student's details page
    ('calling_app_share_days', '30', NOW()),               -- days a details link keeps working
    ('calling_app_sms_daily_limit', '80', NOW());          -- "Send details" SMS a day per phone

-- the first file set 7528833369: switch it, unless someone already chose another number
UPDATE `lead_hub_settings` SET `value` = '8288006777', `updated_at` = NOW() WHERE `key` = 'calling_app_share_whatsapp' AND `value` = '7528833369';

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_11_30_100000_create_lead_shares_tables' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_11_30_100000_create_lead_shares_tables');
