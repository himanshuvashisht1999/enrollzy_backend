-- Ask Enrollzy, the rest of the gaps (9 Nov 2026). Same as migration 2026_11_09_100000_community_qa_gaps.
-- Safe to run more than once. Import in phpMyAdmin on the live database BEFORE uploading the new files.

DELIMITER //
DROP PROCEDURE IF EXISTS kz_add_col //
CREATE PROCEDURE kz_add_col(IN tbl VARCHAR(64), IN col VARCHAR(64), IN def VARCHAR(255))
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = tbl AND COLUMN_NAME = col) THEN
    SET @s = CONCAT('ALTER TABLE `', tbl, '` ADD COLUMN `', col, '` ', def);
    PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
  END IF;
END //
DELIMITER ;

-- questions: best answer, staff-posted, when the author last read the answers, edited
CALL kz_add_col('community_questions', 'admin_id', 'BIGINT UNSIGNED NULL AFTER `user_id`');
CALL kz_add_col('community_questions', 'best_reply_id', 'BIGINT UNSIGNED NULL AFTER `is_verified`');
CALL kz_add_col('community_questions', 'author_seen_at', 'TIMESTAMP NULL AFTER `views`');
CALL kz_add_col('community_questions', 'edited_at', 'TIMESTAMP NULL AFTER `author_seen_at`');
-- replies: posted by staff from the CRM, edited
CALL kz_add_col('community_replies', 'admin_id', 'BIGINT UNSIGNED NULL AFTER `user_id`');
CALL kz_add_col('community_replies', 'edited_at', 'TIMESTAMP NULL AFTER `is_active`');
-- staff questions / answers have no website account
ALTER TABLE `community_questions` MODIFY `user_id` BIGINT UNSIGNED NULL;
ALTER TABLE `community_replies` MODIFY `user_id` BIGINT UNSIGNED NULL;
-- the rules shown beside the questions (edited in CRM > Community > Rules)
CALL kz_add_col('settings', 'community_rules', 'LONGTEXT NULL');
DROP PROCEDURE IF EXISTS kz_add_col;

-- what visitors report, reviewed in CRM > Community > Reports
CREATE TABLE IF NOT EXISTS `community_reports` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reportable_type` ENUM('question','reply') NOT NULL,
  `reportable_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NULL,
  `reason` VARCHAR(40) NOT NULL,
  `note` VARCHAR(500) NULL,
  `status` ENUM('open','dismissed','removed') NOT NULL DEFAULT 'open',
  `handled_by` BIGINT UNSIGNED NULL,
  `handled_at` TIMESTAMP NULL,
  `created_at` TIMESTAMP NULL,
  `updated_at` TIMESTAMP NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `community_reports_once` (`reportable_type`,`reportable_id`,`user_id`),
  KEY `community_reports_status_created_at_index` (`status`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- who joined which community
CREATE TABLE IF NOT EXISTS `community_members` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `category_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `created_at` TIMESTAMP NULL,
  `updated_at` TIMESTAMP NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `community_members_category_id_user_id_unique` (`category_id`,`user_id`),
  KEY `community_members_user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- the starting rules (only when none are saved yet)
UPDATE `settings` SET `community_rules` = '[{"title":"Ask one clear question","body":"Write the whole question in the question box, so others understand it without opening anything else."},{"title":"No requests for legal, medical or financial advice","body":"Ask Enrollzy is for questions about courses, colleges, exams, admissions and careers."},{"title":"Ask questions that invite real answers","body":"Questions with more than a yes or no answer get the most useful replies from students, alumni and experts."},{"title":"Keep personal details private","body":"Do not post phone numbers, email addresses or other private details, yours or anyone else''s."},{"title":"Be fair and respectful","body":"No insults, spam or advertising, and do not frame a question to push one point of view. Posts that break the rules are removed."}]'
WHERE `community_rules` IS NULL;

-- question pages in the sitemap (still editable in CRM > SEO > Page SEO)
UPDATE `seo_pages` SET `in_sitemap` = 1, `sitemap_priority` = 0.5, `sitemap_changefreq` = 'weekly', `sample_url` = '/ask-enrollzy/question/{id}/{slug}'
WHERE `page_key` = 'ask.enrollzy.detail' AND `in_sitemap` = 0;

INSERT INTO `migrations` (`migration`, `batch`)
SELECT '2026_11_09_100000_community_qa_gaps', nb.`batch`
FROM (SELECT COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`) nb
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_11_09_100000_community_qa_gaps');
