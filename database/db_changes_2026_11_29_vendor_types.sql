-- 29 Nov 2026: Vendor Types master (CRM > Accounting > Vendor Types) and the type picked on each vendor.
-- Import BEFORE uploading the code files (the new pages read these). Safe to run more than once.

CREATE TABLE IF NOT EXISTS `vendor_types` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(100) NOT NULL,
    `description` VARCHAR(255) NULL DEFAULT NULL,
    `status` TINYINT(1) NOT NULL DEFAULT 1,
    `sort_order` INT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `vendor_types_name_unique` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `parties`
    ADD COLUMN IF NOT EXISTS `vendor_type_id` BIGINT UNSIGNED NULL DEFAULT NULL AFTER `party_type`,
    ADD INDEX IF NOT EXISTS `parties_vendor_type_id_index` (`vendor_type_id`);

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_11_29_100000_create_vendor_types_table' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_11_29_100000_create_vendor_types_table');
