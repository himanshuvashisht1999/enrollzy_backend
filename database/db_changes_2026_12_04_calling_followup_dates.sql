-- 4 Dec 2026 (owner: "Sonika updated Sarthak as Not Interested yesterday, but today he is still in the follow-ups").
-- Cause: the call forms only HID the next-call date box for a status without a date; a date picked for an earlier tap
-- (e.g. "Call back" -> then "Not Interested") was still saved, so the lead came back as a follow-up on that date.
-- The code fix (CallingController::store + the 3 call forms) stops new cases. This file clears the dates already saved
-- that way, on each lead's LATEST call record only (that record decides the follow-up list), and only where the status
-- does not ask for a date (CRM > Calling Status "date required" = no). Earlier records are left as they are.
-- Import BEFORE or AFTER uploading the 4 CRM files (either order works). Safe to run again. Backup on the first run.

CREATE TABLE IF NOT EXISTS calling_histories_bak_20261204_dates AS
SELECT id, user_id, user_name, reason, date_required, created_at FROM calling_histories WHERE 1 = 0;

INSERT INTO calling_histories_bak_20261204_dates (id, user_id, user_name, reason, date_required, created_at)
SELECT h.id, h.user_id, h.user_name, h.reason, h.date_required, h.created_at
FROM calling_histories h
JOIN (SELECT MAX(id) AS id FROM calling_histories GROUP BY user_id) latest ON latest.id = h.id
JOIN calling_status s ON s.id = h.reason
WHERE h.date_required IS NOT NULL
  AND COALESCE(s.date_require, 'no') <> 'yes'
  AND h.id NOT IN (SELECT id FROM (SELECT id FROM calling_histories_bak_20261204_dates) x);

UPDATE calling_histories h
JOIN calling_histories_bak_20261204_dates b ON b.id = h.id
SET h.date_required = NULL;

-- check: the leads cleared (name, status, the date that was removed); still_with_date must be 0 on every line
SELECT b.user_name, s.name AS status, b.date_required AS removed_next_call, b.created_at AS saved_at,
       (SELECT COUNT(*) FROM calling_histories h WHERE h.id = b.id AND h.date_required IS NOT NULL) AS still_with_date
FROM calling_histories_bak_20261204_dates b LEFT JOIN calling_status s ON s.id = b.reason
ORDER BY b.created_at DESC;
