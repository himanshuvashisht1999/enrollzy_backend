-- New About Us page (10 Nov 2026): registration numbers for "Recognition and data sources", editable in
-- CRM > About Us > Registration Numbers. A number shows on the page only once it is filled.
-- Safe to import more than once: a column is added only when missing.
SET NAMES utf8mb4;

SET @t := 'about_us_pages';
SET @c := 'company_cin';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' VARCHAR(40) NULL'), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'dpiit_number';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' VARCHAR(40) NULL'), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'gstin';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' VARCHAR(40) NULL'), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @c := 'udyam_number';
SET @s := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t AND COLUMN_NAME = @c) = 0, CONCAT('ALTER TABLE ', @t, ' ADD COLUMN ', @c, ' VARCHAR(40) NULL'), 'SELECT 1'); PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

SELECT company_cin, dpiit_number, gstin, udyam_number FROM about_us_pages LIMIT 1;
