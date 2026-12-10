-- 27 Nov 2026: Official Site Watcher (CRM > Exam Module > Site Watcher). Creates its 4 tables and the permission
-- "exm-watcher-manage" (given to superadmin). Safe to import more than once.
-- Import BEFORE uploading the CRM files of this change.
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `exm_watch_settings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `engine` varchar(20) NOT NULL DEFAULT 'claude',
  `claude_model` varchar(60) NOT NULL DEFAULT 'claude-sonnet-5-5',
  `max_ai_calls_per_day` int unsigned NOT NULL DEFAULT 30,
  `auto_apply_dates` tinyint(1) NOT NULL DEFAULT 1,
  `auto_publish_notices` tinyint(1) NOT NULL DEFAULT 1,
  `min_confidence` decimal(3,2) NOT NULL DEFAULT 0.85,
  `notify_email` varchar(255) DEFAULT NULL,
  `last_run_at` timestamp NULL DEFAULT NULL,
  `last_run_summary` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `exm_watch_settings` (`created_at`, `updated_at`) SELECT NOW(), NOW() FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `exm_watch_settings`);

CREATE TABLE IF NOT EXISTS `exm_watch_sources` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `entity_type` varchar(20) NOT NULL,
  `entity_id` bigint unsigned NOT NULL,
  `label` varchar(255) DEFAULT NULL,
  `url` varchar(600) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `auto_added` tinyint(1) NOT NULL DEFAULT 0,
  `season` varchar(40) DEFAULT NULL,
  `next_check_at` timestamp NULL DEFAULT NULL,
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `last_status` varchar(190) DEFAULT NULL,
  `content_hash` char(40) DEFAULT NULL,
  `last_changed_at` timestamp NULL DEFAULT NULL,
  `last_ai_at` timestamp NULL DEFAULT NULL,
  `last_text` mediumtext DEFAULT NULL,
  `last_links` longtext DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `exm_watch_sources_entity_type_entity_id_index` (`entity_type`, `entity_id`),
  KEY `exm_watch_sources_is_active_next_check_at_index` (`is_active`, `next_check_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `exm_watch_changes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `source_id` bigint unsigned DEFAULT NULL,
  `entity_type` varchar(20) NOT NULL,
  `entity_id` bigint unsigned NOT NULL,
  `kind` varchar(30) NOT NULL,
  `event_id` bigint unsigned DEFAULT NULL,
  `summary` text NOT NULL,
  `proposed` longtext DEFAULT NULL,
  `before` longtext DEFAULT NULL,
  `evidence_quote` text DEFAULT NULL,
  `evidence_url` varchar(600) DEFAULT NULL,
  `confidence` decimal(3,2) DEFAULT NULL,
  `quote_found` tinyint(1) NOT NULL DEFAULT 0,
  `status` varchar(20) NOT NULL DEFAULT 'pending',
  `status_note` varchar(255) DEFAULT NULL,
  `ai_engine` varchar(60) DEFAULT NULL,
  `decided_by` bigint unsigned DEFAULT NULL,
  `decided_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `exm_watch_changes_status_created_at_index` (`status`, `created_at`),
  KEY `exm_watch_changes_entity_type_entity_id_index` (`entity_type`, `entity_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `exm_watch_notices` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `source_id` bigint unsigned DEFAULT NULL,
  `entity_type` varchar(20) NOT NULL,
  `entity_id` bigint unsigned NOT NULL,
  `title` varchar(500) NOT NULL,
  `url` varchar(600) NOT NULL,
  `notice_date` date DEFAULT NULL,
  `kind` varchar(30) NOT NULL DEFAULT 'notice',
  `is_visible` tinyint(1) NOT NULL DEFAULT 1,
  `title_found` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `exm_watch_notices_unique` (`entity_type`, `entity_id`, `url`(250))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- mark the migration as run, so a later "php artisan migrate" does not try to create the tables again
SET @mb := (SELECT COALESCE(MAX(`batch`), 0) + 1 FROM `migrations`);
SET @has := (SELECT COUNT(*) FROM `migrations` WHERE `migration` = '2026_11_27_100000_create_exm_watch_tables');
INSERT INTO `migrations` (`migration`, `batch`) SELECT '2026_11_27_100000_create_exm_watch_tables', @mb FROM DUAL WHERE @has = 0;

-- permission (Exam Module group) for superadmin
INSERT INTO `permissions` (`name`, `module_title`, `guard_name`, `created_at`, `updated_at`)
SELECT 'exm-watcher-manage', 'Exam Module', 'admin', NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `permissions` WHERE `name` = 'exm-watcher-manage' AND `guard_name` = 'admin');
INSERT IGNORE INTO `role_has_permissions` (`permission_id`, `role_id`)
SELECT p.id, r.id FROM `permissions` p JOIN `roles` r ON r.name = 'superadmin' AND r.guard_name = 'admin'
WHERE p.name = 'exm-watcher-manage' AND p.guard_name = 'admin';
