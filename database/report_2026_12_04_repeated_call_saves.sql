-- 4 Dec 2026: READ-ONLY report (changes nothing). Calling records saved more than once within 2 minutes for the same student,
-- by the same caller, with the same status and remark: the double-save problem (e.g. Shivali, mobile ending 84, 14 Oct).
-- Run in phpMyAdmin > SQL; the first result lists Shivali's records, the second every repeated save in the CRM.

SELECT h.id, h.user_name, RIGHT(h.user_phone, 2) AS phone_end, s.name AS status, a.name AS saved_by, h.created_at, LEFT(h.comment, 80) AS remark
FROM calling_histories h LEFT JOIN calling_status s ON s.id = h.reason LEFT JOIN admin a ON a.id = h.updated_by
WHERE h.user_name LIKE '%shivali%' AND RIGHT(h.user_phone, 2) = '84'
ORDER BY h.created_at;

SELECT h.user_id, MAX(h.user_name) AS student, MAX(s.name) AS status, MAX(a.name) AS saved_by, DATE(MIN(h.created_at)) AS day,
       COUNT(*) AS copies, MIN(h.created_at) AS first_at, MAX(h.created_at) AS last_at, GROUP_CONCAT(h.id ORDER BY h.id) AS record_ids
FROM calling_histories h
JOIN calling_histories h2 ON h2.user_id = h.user_id AND h2.updated_by = h.updated_by AND h2.reason = h.reason
     AND COALESCE(h2.comment, '') = COALESCE(h.comment, '') AND h2.id <> h.id AND ABS(TIMESTAMPDIFF(SECOND, h2.created_at, h.created_at)) <= 120
LEFT JOIN calling_status s ON s.id = h.reason LEFT JOIN admin a ON a.id = h.updated_by
GROUP BY h.user_id, h.updated_by, h.reason, DATE(h.created_at), COALESCE(h.comment, '')
ORDER BY first_at DESC;
