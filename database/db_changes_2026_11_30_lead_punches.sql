-- 30 Nov 2026: "Punch lead" on the call form (laptop and phone app). The caller asks the punch person (default Manpreet)
-- to punch the lead at a university; the request, with the ready-made message, waits in the CRM (bell, Calling App >
-- Punch requests, phone app). Import BEFORE uploading the CRM files. Safe to run more than once.

CREATE TABLE IF NOT EXISTS `lead_punches` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `customer_id` BIGINT UNSIGNED NOT NULL,
    `calling_history_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `requested_by` BIGINT UNSIGNED NOT NULL,
    `punch_to` BIGINT UNSIGNED NULL DEFAULT NULL,
    `university` VARCHAR(255) NOT NULL DEFAULT '',
    `message` TEXT NOT NULL,
    `status` VARCHAR(10) NOT NULL DEFAULT 'open',
    `done_by` BIGINT UNSIGNED NULL DEFAULT NULL,
    `done_at` TIMESTAMP NULL DEFAULT NULL,
    `done_note` VARCHAR(300) NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `lead_punches_status_index` (`status`, `punch_to`),
    KEY `lead_punches_customer_id_index` (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- who punches leads (CRM > Calling App > Settings): Manpreet, when the setting is not there yet
INSERT IGNORE INTO `lead_hub_settings` (`key`, `value`, `updated_at`)
SELECT 'calling_app_punch_to', a.`id`, NOW() FROM `admin` a WHERE a.`name` LIKE 'Manpreet%' ORDER BY a.`id` LIMIT 1;

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_11_30_120000_create_lead_punches_table' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_11_30_120000_create_lead_punches_table');
