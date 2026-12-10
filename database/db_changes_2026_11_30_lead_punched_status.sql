-- 30 Nov 2026 (owner): new call status "Lead Punched". When the punch person (Manpreet) marks a Punch lead request
-- as punched, the CRM saves this status on the student automatically (App\Support\Calling\LeadPunch::markDone),
-- so the lead moves to Completed for its caller, the same as any saved call.
-- Import BEFORE uploading the CRM files. Safe to run more than once.

INSERT INTO `calling_status` (`name`, `date_require`, `comment_require`, `is_more_details`, `organization_id`, `calling_action_id`,
    `is_connected`, `current_academic_details`, `status`, `created_at`, `updated_at`)
SELECT 'Lead Punched', 'no', 'no', 'no', NULL, NULL, 1, 'no', 1, NOW(), NOW() FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `calling_status` WHERE `name` = 'Lead Punched' AND `deleted_at` IS NULL);

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_11_30_140000_add_lead_punched_status' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_11_30_140000_add_lead_punched_status');
