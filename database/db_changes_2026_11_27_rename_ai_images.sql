-- 27 Nov 2026: 7 CRM images whose file names said "ChatGPT Image ..." are renamed on the server (5 alumni photos, 2 staff
-- profile pictures; not shown on the public website). This points the records at the new names. The old addresses redirect (301)
-- to the new ones (routes/web.php). Import AFTER the files are renamed on the server. Database only. Safe to import more than once.
SET NAMES utf8mb4;
UPDATE alumnis SET image = 'images/alumni/1779962092_alumni-neha.png' WHERE image = 'images/alumni/1779962092_ChatGPT Image May 28, 2026, 03_24_19 PM.png';
UPDATE alumnis SET image = 'images/alumni/1779961537_alumni-devika.png' WHERE image = 'images/alumni/1779961537_ChatGPT Image May 28, 2026, 03_14_47 PM.png';
UPDATE alumnis SET image = 'images/alumni/1779961029_alumni-priyanka.png' WHERE image = 'images/alumni/1779961029_ChatGPT Image May 28, 2026, 03_06_37 PM.png';
UPDATE alumnis SET image = 'images/alumni/1779961801_alumni-sohan-singh.png' WHERE image = 'images/alumni/1779961801_ChatGPT Image May 28, 2026, 03_19_36 PM.png';
UPDATE alumnis SET image = 'images/alumni/1779961259_alumni-tohsif.png' WHERE image = 'images/alumni/1779961259_ChatGPT Image May 28, 2026, 03_09_46 PM.png';
UPDATE admin SET profile_image = 'staff_images/1786433785-vinay-jeet-singh.png' WHERE profile_image = 'staff_images/1786433785-chatgptimagemay27,2026,02_43_24pm.png';
UPDATE admin SET profile_image = 'staff_images/1779956331-manpreet-kaur.png' WHERE profile_image = 'staff_images/1779956331-chatgptimagemay27,2026,06_37_42pm.png';
