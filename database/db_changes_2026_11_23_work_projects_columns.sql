-- Work Management, Phase 3 (23 Nov 2026): projects were missing two columns the project form already sends.
-- Without project_type_id the Project Types list fails (it counts projects per type) and a project's type is never saved;
-- without priority the project page always shows "Medium".
-- Safe to run more than once (MariaDB 10.4: ADD COLUMN IF NOT EXISTS / CREATE INDEX IF NOT EXISTS).
-- Import order: any time. The Phase 3 code works with or without these columns (until they exist, the Project Types list
-- stays broken and a project's type and priority are not saved). Importing right after the upload is fine.

ALTER TABLE `projects`
    ADD COLUMN IF NOT EXISTS `project_type_id` BIGINT UNSIGNED NULL DEFAULT NULL AFTER `category_id`,
    ADD COLUMN IF NOT EXISTS `priority` VARCHAR(20) NOT NULL DEFAULT 'medium' AFTER `status`;

CREATE INDEX IF NOT EXISTS `projects_project_type_id_index` ON `projects` (`project_type_id`);
