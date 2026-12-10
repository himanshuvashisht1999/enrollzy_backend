-- 1 Dec 2026 (owner): attendance in the Calling App + punch-in only at the office.
--  * attendance_offices: each office with its map pin + radius, office Wi-Fi router IDs (BSSID) and office internet IPs.
--  * attendance: how each punch was checked (office location / office Wi-Fi / office internet / allowed anywhere) + where.
--  * settings (lead_hub_settings): attendance_office_check (0 = off, the old behaviour), attendance_web_rule, attendance_anywhere.
-- Import BEFORE uploading the CRM files. Safe to run more than once. Nothing changes for staff until the check is switched on
-- in CRM > Calling App > Attendance rules.

CREATE TABLE IF NOT EXISTS `attendance_offices` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `radius_m` int unsigned NOT NULL DEFAULT 150,
  `wifi_bssids` text DEFAULT NULL,          -- office Wi-Fi router IDs, one per line (aa:bb:cc:dd:ee:ff)
  `wifi_names` text DEFAULT NULL,           -- the Wi-Fi names, for people (the check uses the router IDs)
  `office_ips` text DEFAULT NULL,           -- office internet (public) IPs, one per line
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `attendance`
  ADD COLUMN IF NOT EXISTS `check_in_source` varchar(10) DEFAULT NULL,       -- app | web
  ADD COLUMN IF NOT EXISTS `check_in_method` varchar(20) DEFAULT NULL,       -- location | wifi | office_ip | anywhere | not_checked
  ADD COLUMN IF NOT EXISTS `check_in_office_id` bigint unsigned DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_in_lat` decimal(10,7) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_in_lng` decimal(10,7) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_in_accuracy` int unsigned DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_in_distance` int unsigned DEFAULT NULL,    -- metres from the office pin
  ADD COLUMN IF NOT EXISTS `check_in_device_id` bigint unsigned DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_out_source` varchar(10) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_out_method` varchar(20) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_out_lat` decimal(10,7) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_out_lng` decimal(10,7) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `check_out_distance` int unsigned DEFAULT NULL;

INSERT IGNORE INTO `lead_hub_settings` (`key`, `value`, `updated_at`) VALUES
 ('attendance_office_check', '0', NOW()),        -- 1 = punch-in only at an office (or for staff allowed anywhere)
 ('attendance_web_rule', 'office_ip', NOW()),    -- laptop punch-in when the check is on: office_ip | off (app only)
 ('attendance_anywhere', '', NOW());             -- staff ids allowed to punch in from anywhere (field staff), comma separated

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_01_100000_attendance_office_check' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_01_100000_attendance_office_check');
