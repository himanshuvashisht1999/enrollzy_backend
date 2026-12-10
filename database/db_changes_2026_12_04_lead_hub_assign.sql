-- 4 Dec 2026 (owner): Lead Hub: assign leads from the hub, the latest call status with a link to the lead's history, and the
-- history open to admins, managers and the caller the lead is assigned to. Telecallers now open the Lead Hub too: they see
-- ONLY the leads assigned to them (the code limits it), so the telecaller roles get "lead-hub-browse".
-- Import BEFORE uploading the 6 CRM files of 4 Dec (Lead Hub assign). Safe to run again.

INSERT INTO role_has_permissions (permission_id, role_id)
SELECT p.id, r.id
FROM permissions p JOIN roles r ON r.guard_name = p.guard_name
WHERE p.name = 'lead-hub-browse' AND r.name IN ('Telle Caller', 'Telecalling')
  AND NOT EXISTS (SELECT 1 FROM role_has_permissions x WHERE x.permission_id = p.id AND x.role_id = r.id);

-- the CRM keeps permissions cached for up to 24 hours: clear that cache so the change shows at once
-- (if the CRM uses file cache instead of the database, open CRM > Roles, open any role and press Save once)
DELETE FROM cache WHERE `key` LIKE '%spatie.permission.cache%';

-- check: one line per telecaller role with lead-hub-browse
SELECT r.name AS role, p.name AS permission
FROM role_has_permissions rp JOIN roles r ON r.id = rp.role_id JOIN permissions p ON p.id = rp.permission_id
WHERE p.name = 'lead-hub-browse' ORDER BY r.name;
