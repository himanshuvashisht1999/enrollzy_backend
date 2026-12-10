-- New Contact Us page (10 Nov 2026): fields for CRM > Contact Us that the new design needs (WhatsApp number, office
-- cities and tags, a second map link, the Grievance Officer). Safe to import more than once: a column is added only
-- when missing, and a value is filled only when it is empty. The Grievance Officer comes from the Grievance Redressal
-- Policy page. Everything stays editable in CRM > Contact Us.
SET NAMES utf8mb4;

SET @t := 'contact_us_details';
SET @c := 'whatsapp_number';          SET @d := 'VARCHAR(30) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'head_office_city';         SET @d := 'VARCHAR(100) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'head_office_note';         SET @d := 'VARCHAR(100) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'regional_office_city';     SET @d := 'VARCHAR(100) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'regional_office_note';     SET @d := 'VARCHAR(100) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'regional_office_map_url';  SET @d := 'VARCHAR(500) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'grievance_officer_name';   SET @d := 'VARCHAR(150) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'grievance_officer_email';  SET @d := 'VARCHAR(150) NULL';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' ', @d), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- starting values, only where empty (from the design and the Grievance Redressal Policy page)
INSERT INTO contact_us_details (id, created_at, updated_at) SELECT 1, NOW(), NOW() FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM contact_us_details WHERE id = 1);
UPDATE contact_us_details SET head_office_city = 'Chandigarh' WHERE id = 1 AND (head_office_city IS NULL OR head_office_city = '');
UPDATE contact_us_details SET head_office_note = 'Since August 2026' WHERE id = 1 AND (head_office_note IS NULL OR head_office_note = '');
UPDATE contact_us_details SET regional_office_city = 'Dehradun' WHERE id = 1 AND (regional_office_city IS NULL OR regional_office_city = '');
UPDATE contact_us_details SET regional_office_note = 'Where we started' WHERE id = 1 AND (regional_office_note IS NULL OR regional_office_note = '');
UPDATE contact_us_details SET grievance_officer_name = 'Janvi Chauhan' WHERE id = 1 AND (grievance_officer_name IS NULL OR grievance_officer_name = '');
UPDATE contact_us_details SET grievance_officer_email = 'info@enrollzy.com' WHERE id = 1 AND (grievance_officer_email IS NULL OR grievance_officer_email = '');

SELECT phone_general, whatsapp_number, email_queries, email_support, office_timings, head_office_city, regional_office_city, grievance_officer_name, grievance_officer_email FROM contact_us_details WHERE id = 1;
