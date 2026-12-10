-- 5 Dec 2026 (owner): "we can connect multiple with one account". A staff member can connect several Gmail addresses to one
-- CRM account (e.g. own address + admissions@). Was: one Gmail per CRM account (UNIQUE admin_id).
-- Now: one row per CRM account + address (UNIQUE admin_id + email). No data changes; connected mailboxes stay as they are.
-- Import BEFORE uploading the CRM files of 5 Dec (mail, part 2). Safe to run again (each step checks first).

SET @db = DATABASE();

-- 1. new key: the same address once per person (added first, so admin_id stays indexed)
SET @s = (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE `staff_mailboxes` ADD UNIQUE KEY `staff_mailboxes_admin_email_unique` (`admin_id`, `email`)',
    'DO 0')
  FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'staff_mailboxes' AND INDEX_NAME = 'staff_mailboxes_admin_email_unique');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- 2. drop the old one-mailbox-per-person key
SET @s = (SELECT IF(COUNT(*) > 0,
    'ALTER TABLE `staff_mailboxes` DROP INDEX `staff_mailboxes_admin_unique`',
    'DO 0')
  FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'staff_mailboxes' AND INDEX_NAME = 'staff_mailboxes_admin_unique');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- check: new_key_ok 1, old_key_gone 1
SELECT (SELECT COUNT(DISTINCT INDEX_NAME) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'staff_mailboxes' AND INDEX_NAME = 'staff_mailboxes_admin_email_unique') AS new_key_ok,
       (SELECT COUNT(*) = 0 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'staff_mailboxes' AND INDEX_NAME = 'staff_mailboxes_admin_unique') AS old_key_gone;
