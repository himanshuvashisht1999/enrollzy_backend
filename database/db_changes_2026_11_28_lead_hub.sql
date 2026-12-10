-- ============================================================================================================
-- 28 Nov 2026: Central Lead Hub (plan: LEAD_HUB_PLAN_2026_11_28.md). Safe to run again: every step checks first.
--   lead_pools          where a student came from (existing / website / sign-up / Meta / Google / survey / WhatsApp / other)
--   lead_pool_staff     which staff may see and get leads of which pool, and who gets new ones automatically
--   lead_hub_settings   overdue minutes, institution sharing switch, company id for website students
--   users.lead_pool_id  the pool of a student (empty = existing students, so the calling team sees no change)
--   leads.*             every enquiry is linked to its student (customer_id) with page, campaign and form
--   phone numbers       one format everywhere: the 10-digit mobile (98xxxxxxxx)
--   permissions         lead-hub-browse / lead-hub-export / lead-access-browse / lead-access-edit
-- ============================================================================================================

CREATE TABLE IF NOT EXISTS `lead_pools` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `slug` varchar(40) NOT NULL,
  `name` varchar(120) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `assign_mode` varchar(20) NOT NULL DEFAULT 'manual',   -- manual | round_robin
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort` int NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `lead_pools_slug_unique` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `lead_pools` (`id`, `slug`, `name`, `description`, `sort`, `created_at`, `updated_at`) VALUES
 (1, 'existing',   'Existing students',             'Imported or added in the CRM (everything before the Lead Hub)', 1, NOW(), NOW()),
 (2, 'website',    'Website enquiries',             'Enquiry, contact, career-roadmap and booking forms on enrollzy.com', 2, NOW(), NOW()),
 (3, 'signup',     'Website sign-ups',              'Created an account on enrollzy.com without sending an enquiry', 3, NOW(), NOW()),
 (4, 'meta_ads',   'Meta ads (Facebook / Instagram)', 'Lead forms of Meta ad campaigns', 4, NOW(), NOW()),
 (5, 'google_ads', 'Google ads',                    'Lead forms of Google ad campaigns', 5, NOW(), NOW()),
 (6, 'survey',     'Survey forms',                  'Surveys and Google Forms', 6, NOW(), NOW()),
 (7, 'whatsapp',   'WhatsApp campaigns',            'Replies to WhatsApp campaigns and the WhatsApp number', 7, NOW(), NOW()),
 (8, 'other',      'Other / partners',              'Fairs, partners, referrals, manual lists', 8, NOW(), NOW());

CREATE TABLE IF NOT EXISTS `lead_pool_staff` (
  `lead_pool_id` int unsigned NOT NULL,
  `admin_id` bigint unsigned NOT NULL,
  `auto_assign` tinyint(1) NOT NULL DEFAULT 0,      -- gets new leads of this pool in turn (when the pool is round_robin)
  `last_assigned_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`lead_pool_id`, `admin_id`),
  KEY `lead_pool_staff_admin_index` (`admin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lead_hub_settings` (
  `key` varchar(60) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `lead_hub_settings` (`key`, `value`, `updated_at`) VALUES
 ('overdue_minutes', '30', NOW()),          -- a lead not called within this many minutes is overdue
 ('share_with_institutions', '0', NOW()),   -- 0 = owners see no enquiries (owner decision 28 Nov 2026); 1 = owners with "leads access" see those from their page
 ('organization_id', '1', NOW());           -- company tag given to students created from the website (same as the imported ones)

-- students: their pool (NULL = existing)
ALTER TABLE `users` ADD COLUMN IF NOT EXISTS `lead_pool_id` int unsigned DEFAULT NULL;
ALTER TABLE `users` ADD INDEX IF NOT EXISTS `users_lead_pool_index` (`lead_pool_id`);

-- enquiries: linked to the student, with form, page and campaign
ALTER TABLE `leads`
  ADD COLUMN IF NOT EXISTS `organisation_id` bigint unsigned DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `campus_id` varchar(36) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `shared_with_institution` tinyint(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `customer_id` bigint unsigned DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `phone10` varchar(10) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `source` varchar(40) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `lead_pool_id` int unsigned DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `is_new_student` tinyint(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `page_url` varchar(500) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `landing_url` varchar(500) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `referrer` varchar(500) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `utm_source` varchar(100) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `utm_medium` varchar(100) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `utm_campaign` varchar(150) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `gclid` varchar(255) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `programme` varchar(150) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `city` varchar(80) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `state` varchar(60) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `whatsapp_ok` tinyint(1) DEFAULT NULL;
ALTER TABLE `leads` ADD INDEX IF NOT EXISTS `leads_phone10_index` (`phone10`);
ALTER TABLE `leads` ADD INDEX IF NOT EXISTS `leads_customer_index` (`customer_id`);
ALTER TABLE `leads` ADD INDEX IF NOT EXISTS `leads_pool_created_index` (`lead_pool_id`, `created_at`);
ALTER TABLE `leads` ADD INDEX IF NOT EXISTS `leads_source_created_index` (`source`, `created_at`);
ALTER TABLE `leads` ADD INDEX IF NOT EXISTS `leads_organisation_index` (`organisation_id`, `created_at`);

-- ------------------------------------------------------------------------------------------------------------
-- one phone format: the 10-digit mobile. A number is rewritten only when no other student already has it.
-- ------------------------------------------------------------------------------------------------------------
UPDATE `leads` SET `phone10` = RIGHT(REGEXP_REPLACE(`phone`, '[^0-9]', ''), 10)
WHERE `phone10` IS NULL AND REGEXP_REPLACE(`phone`, '[^0-9]', '') REGEXP '^(91|0)?[6-9][0-9]{9}$';
UPDATE `leads` SET `phone` = `phone10` WHERE `phone10` IS NOT NULL AND `phone` <> `phone10`;

UPDATE `users` u
JOIN (SELECT id, RIGHT(REGEXP_REPLACE(mobile, '[^0-9]', ''), 10) AS t FROM `users`
      WHERE mobile IS NOT NULL AND mobile NOT REGEXP '^[6-9][0-9]{9}$'
        AND REGEXP_REPLACE(mobile, '[^0-9]', '') REGEXP '^(91|0)?[6-9][0-9]{9}$') x ON x.id = u.id
LEFT JOIN `users` o ON o.id <> u.id AND (o.mobile = x.t OR o.phone = x.t)
SET u.mobile = x.t WHERE o.id IS NULL;
UPDATE `users` u
JOIN (SELECT id, RIGHT(REGEXP_REPLACE(phone, '[^0-9]', ''), 10) AS t FROM `users`
      WHERE phone IS NOT NULL AND phone NOT REGEXP '^[6-9][0-9]{9}$'
        AND REGEXP_REPLACE(phone, '[^0-9]', '') REGEXP '^(91|0)?[6-9][0-9]{9}$') x ON x.id = u.id
LEFT JOIN `users` o ON o.id <> u.id AND (o.mobile = x.t OR o.phone = x.t)
SET u.phone = x.t WHERE o.id IS NULL;
-- website accounts kept the number in `mobile` only; the CRM searches `phone` too
UPDATE `users` SET `phone` = `mobile` WHERE `role` = 'user' AND (`phone` IS NULL OR `phone` = '') AND `mobile` REGEXP '^[6-9][0-9]{9}$';

-- ------------------------------------------------------------------------------------------------------------
-- website sign-ups: own pool and a label (they have a password; imported students never do)
-- ------------------------------------------------------------------------------------------------------------
UPDATE `users` SET `lead_pool_id` = 3, `source` = COALESCE(NULLIF(`source`, ''), 'website: signup'),
       `organization_id` = COALESCE(`organization_id`, 1)
WHERE `role` = 'user' AND `lead_pool_id` IS NULL AND `organization_id` IS NULL AND `password` IS NOT NULL;

-- ------------------------------------------------------------------------------------------------------------
-- earlier enquiries: form name, link to the student; a new number becomes a student in the Website pool
-- (those are seen only by staff given that pool, so callers' lists do not change)
-- ------------------------------------------------------------------------------------------------------------
UPDATE `leads` SET `source` = CASE
    WHEN `subject` LIKE 'Career roadmap%' THEN 'career_roadmap'
    WHEN `subject` LIKE 'Contact Us |%' OR `subject` LIKE 'About Us |%' OR `subject` LIKE 'Contact Form%' THEN 'contact_us'
    WHEN `organisation_id` IS NOT NULL OR `subject` LIKE 'College enquiry%' THEN 'institution_enquiry'
    WHEN `subject` LIKE 'Scholarship%' THEN 'scholarship'
    WHEN `type` = 'Expert' THEN 'expert_enquiry'
    ELSE 'enquiry' END
WHERE `source` IS NULL;

UPDATE `leads` l JOIN `users` u ON u.id = (SELECT MIN(x.id) FROM `users` x WHERE x.deleted_at IS NULL AND (x.mobile = l.phone10 OR x.phone = l.phone10))
SET l.customer_id = u.id WHERE l.customer_id IS NULL AND l.phone10 IS NOT NULL;

INSERT INTO `users` (`name`, `email`, `mobile`, `phone`, `role`, `status`, `organization_id`, `lead_pool_id`, `source`, `created_at`, `updated_at`)
SELECT MAX(l.name), NULL, l.phone10, l.phone10, 'user', 'active', 1, 2, CONCAT('website: ', MIN(l.source)), MIN(l.created_at), NOW()
FROM `leads` l
WHERE l.customer_id IS NULL AND l.phone10 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `users` x WHERE x.mobile = l.phone10 OR x.phone = l.phone10)
GROUP BY l.phone10;

UPDATE `leads` l JOIN `users` u ON u.id = (SELECT MIN(x.id) FROM `users` x WHERE x.deleted_at IS NULL AND (x.mobile = l.phone10 OR x.phone = l.phone10))
SET l.customer_id = u.id WHERE l.customer_id IS NULL AND l.phone10 IS NOT NULL;
UPDATE `leads` l JOIN `users` u ON u.id = l.customer_id SET l.lead_pool_id = COALESCE(u.lead_pool_id, 1) WHERE l.lead_pool_id IS NULL;

-- expert-session bookings: one enquiry row each, so the student's timeline and the hub show them
INSERT INTO `leads` (`name`, `email`, `phone`, `phone10`, `subject`, `type`, `message`, `status`, `source`, `customer_id`, `lead_pool_id`, `leadable_type`, `leadable_id`, `created_at`, `updated_at`)
SELECT COALESCE(NULLIF(u.name, ''), 'Student'), COALESCE(b.email, u.email, ''), u.mobile, IF(u.mobile REGEXP '^[6-9][0-9]{9}$', u.mobile, NULL),
       'Expert session booking', 'Student', CONCAT('Booking ', COALESCE(b.booking_id, b.id), ' (', COALESCE(b.status, ''), ')', IF(b.topic IS NULL OR b.topic = '', '', CONCAT(': ', b.topic))),
       'New', 'book_session', u.id, COALESCE(u.lead_pool_id, 1),
       'booking', b.id, b.created_at, NOW()
FROM `bookings` b JOIN `users` u ON u.id = b.user_id
WHERE b.deleted_at IS NULL AND NOT EXISTS (SELECT 1 FROM `leads` x WHERE x.leadable_type = 'booking' AND x.leadable_id = b.id);

-- ------------------------------------------------------------------------------------------------------------
-- permissions (admin and superadmin pass every check anyway; team leads of calling may open the hub)
-- ------------------------------------------------------------------------------------------------------------
INSERT INTO `permissions` (`name`, `module_title`, `guard_name`, `created_at`, `updated_at`)
SELECT n, 'Lead Hub', 'admin', NOW(), NOW() FROM (
  SELECT 'lead-hub-browse' n UNION ALL SELECT 'lead-hub-export' UNION ALL SELECT 'lead-access-browse' UNION ALL SELECT 'lead-access-edit') p
WHERE NOT EXISTS (SELECT 1 FROM `permissions` x WHERE x.name = p.n AND x.guard_name = 'admin');
INSERT IGNORE INTO `role_has_permissions` (`permission_id`, `role_id`)
SELECT p.id, r.id FROM `permissions` p JOIN `roles` r ON r.guard_name = 'admin' AND r.name IN ('superadmin', 'admin')
WHERE p.guard_name = 'admin' AND p.name IN ('lead-hub-browse', 'lead-hub-export', 'lead-access-browse', 'lead-access-edit');
INSERT IGNORE INTO `role_has_permissions` (`permission_id`, `role_id`)
SELECT p.id, r.id FROM `permissions` p JOIN `roles` r ON r.guard_name = 'admin' AND r.name = 'Manager - Calling'
WHERE p.guard_name = 'admin' AND p.name = 'lead-hub-browse';
-- the permission list is cached by the CRM: drop the cached copy (only when the cache lives in the database)
SET @has_cache := (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = 'cache');
SET @sql := IF(@has_cache > 0, 'DELETE FROM `cache` WHERE `key` LIKE ''%spatie.permission.cache%''', 'SELECT 1');
PREPARE st FROM @sql; EXECUTE st; DEALLOCATE PREPARE st;

-- check
SELECT (SELECT COUNT(*) FROM lead_pools) pools,
       (SELECT COUNT(*) FROM users WHERE lead_pool_id = 3) signups_labelled,
       (SELECT COUNT(*) FROM users WHERE lead_pool_id = 2) website_students,
       (SELECT COUNT(*) FROM leads WHERE customer_id IS NOT NULL) leads_linked,
       (SELECT COUNT(*) FROM leads WHERE customer_id IS NULL) leads_without_valid_mobile;
