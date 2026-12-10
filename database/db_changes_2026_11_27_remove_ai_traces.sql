-- 27 Nov 2026: remove hidden markup left in content by AI tools and copying (ChatGPT, Gemini, Google Search, another
-- university site's WordPress theme). Found in 37 content columns (programme texts, university / campus About, scholarships,
-- old exam / counselling notes, 3 blogs). Removes: Gemini source buttons; Gemini citation markers; empty HTML comments left by the AI page; hidden data-... markers; AI / other-site class names (text-center kept); chat-page attributes; ChatGPT link tag; invisible zero-width characters.
-- The visible text is NOT changed. Every row changed is first copied to backup_ai_clean_2026_11_27 (table, column, id, old value)
-- so it can be restored. Columns missing on this server are skipped. Database only, no upload. Safe to import more than once.
SET NAMES utf8mb4;
CREATE TABLE IF NOT EXISTS backup_ai_clean_2026_11_27 (id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY, tbl VARCHAR(64) NOT NULL, col VARCHAR(64) NOT NULL,
  row_id VARCHAR(64) NOT NULL, old_value LONGTEXT NULL, saved_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP, KEY (tbl, col, row_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- blogs.content
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'blogs' AND COLUMN_NAME = 'content');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''blogs'', ''content'', id, `content` FROM `blogs` WHERE `content` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `content` = BINARY CONVERT(`content` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `blogs` SET `content` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`content`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `content` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `content` = BINARY CONVERT(`content` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- campuses.about_institute
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'campuses' AND COLUMN_NAME = 'about_institute');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''campuses'', ''about_institute'', id, `about_institute` FROM `campuses` WHERE `about_institute` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_institute` = BINARY CONVERT(`about_institute` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `campuses` SET `about_institute` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`about_institute`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `about_institute` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_institute` = BINARY CONVERT(`about_institute` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- campuses.google_map_url
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'campuses' AND COLUMN_NAME = 'google_map_url');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''campuses'', ''google_map_url'', id, `google_map_url` FROM `campuses` WHERE `google_map_url` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `google_map_url` = BINARY CONVERT(`google_map_url` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `campuses` SET `google_map_url` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`google_map_url`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `google_map_url` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `google_map_url` = BINARY CONVERT(`google_map_url` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- career_roadmap_sub_modules.long_description
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'career_roadmap_sub_modules' AND COLUMN_NAME = 'long_description');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''career_roadmap_sub_modules'', ''long_description'', id, `long_description` FROM `career_roadmap_sub_modules` WHERE `long_description` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `long_description` = BINARY CONVERT(`long_description` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `career_roadmap_sub_modules` SET `long_description` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`long_description`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `long_description` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `long_description` = BINARY CONVERT(`long_description` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.choice_filling_process
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'choice_filling_process');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''choice_filling_process'', id, `choice_filling_process` FROM `counsellings` WHERE `choice_filling_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `choice_filling_process` = BINARY CONVERT(`choice_filling_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `choice_filling_process` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`choice_filling_process`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `choice_filling_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `choice_filling_process` = BINARY CONVERT(`choice_filling_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.document_format_requirements
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'document_format_requirements');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''document_format_requirements'', id, `document_format_requirements` FROM `counsellings` WHERE `document_format_requirements` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `document_format_requirements` = BINARY CONVERT(`document_format_requirements` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `document_format_requirements` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`document_format_requirements`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `document_format_requirements` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `document_format_requirements` = BINARY CONVERT(`document_format_requirements` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.document_verification_process
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'document_verification_process');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''document_verification_process'', id, `document_verification_process` FROM `counsellings` WHERE `document_verification_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `document_verification_process` = BINARY CONVERT(`document_verification_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `document_verification_process` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`document_verification_process`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `document_verification_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `document_verification_process` = BINARY CONVERT(`document_verification_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.eligibility_notes
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'eligibility_notes');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''eligibility_notes'', id, `eligibility_notes` FROM `counsellings` WHERE `eligibility_notes` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `eligibility_notes` = BINARY CONVERT(`eligibility_notes` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `eligibility_notes` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`eligibility_notes`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `eligibility_notes` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `eligibility_notes` = BINARY CONVERT(`eligibility_notes` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.exit_and_refund_rules
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'exit_and_refund_rules');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''exit_and_refund_rules'', id, `exit_and_refund_rules` FROM `counsellings` WHERE `exit_and_refund_rules` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `exit_and_refund_rules` = BINARY CONVERT(`exit_and_refund_rules` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `exit_and_refund_rules` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`exit_and_refund_rules`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `exit_and_refund_rules` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `exit_and_refund_rules` = BINARY CONVERT(`exit_and_refund_rules` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.grievance_redressal_process
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'grievance_redressal_process');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''grievance_redressal_process'', id, `grievance_redressal_process` FROM `counsellings` WHERE `grievance_redressal_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `grievance_redressal_process` = BINARY CONVERT(`grievance_redressal_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `grievance_redressal_process` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`grievance_redressal_process`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `grievance_redressal_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `grievance_redressal_process` = BINARY CONVERT(`grievance_redressal_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.reporting_process
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'reporting_process');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''reporting_process'', id, `reporting_process` FROM `counsellings` WHERE `reporting_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `reporting_process` = BINARY CONVERT(`reporting_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `reporting_process` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`reporting_process`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `reporting_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `reporting_process` = BINARY CONVERT(`reporting_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.seat_allotment_process
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'seat_allotment_process');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''seat_allotment_process'', id, `seat_allotment_process` FROM `counsellings` WHERE `seat_allotment_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `seat_allotment_process` = BINARY CONVERT(`seat_allotment_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `seat_allotment_process` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`seat_allotment_process`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `seat_allotment_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `seat_allotment_process` = BINARY CONVERT(`seat_allotment_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.seat_conversion_rules
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'seat_conversion_rules');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''seat_conversion_rules'', id, `seat_conversion_rules` FROM `counsellings` WHERE `seat_conversion_rules` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `seat_conversion_rules` = BINARY CONVERT(`seat_conversion_rules` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `seat_conversion_rules` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`seat_conversion_rules`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `seat_conversion_rules` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `seat_conversion_rules` = BINARY CONVERT(`seat_conversion_rules` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- counsellings.upgradation_rules
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'counsellings' AND COLUMN_NAME = 'upgradation_rules');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''counsellings'', ''upgradation_rules'', id, `upgradation_rules` FROM `counsellings` WHERE `upgradation_rules` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `upgradation_rules` = BINARY CONVERT(`upgradation_rules` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `counsellings` SET `upgradation_rules` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`upgradation_rules`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `upgradation_rules` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `upgradation_rules` = BINARY CONVERT(`upgradation_rules` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- exams.about_exam
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'exams' AND COLUMN_NAME = 'about_exam');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''exams'', ''about_exam'', id, `about_exam` FROM `exams` WHERE `about_exam` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_exam` = BINARY CONVERT(`about_exam` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `exams` SET `about_exam` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`about_exam`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `about_exam` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_exam` = BINARY CONVERT(`about_exam` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- exams.admit_card_download_procedure
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'exams' AND COLUMN_NAME = 'admit_card_download_procedure');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''exams'', ''admit_card_download_procedure'', id, `admit_card_download_procedure` FROM `exams` WHERE `admit_card_download_procedure` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `admit_card_download_procedure` = BINARY CONVERT(`admit_card_download_procedure` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `exams` SET `admit_card_download_procedure` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`admit_card_download_procedure`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `admit_card_download_procedure` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `admit_card_download_procedure` = BINARY CONVERT(`admit_card_download_procedure` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- exams.eligibility_notes
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'exams' AND COLUMN_NAME = 'eligibility_notes');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''exams'', ''eligibility_notes'', id, `eligibility_notes` FROM `exams` WHERE `eligibility_notes` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `eligibility_notes` = BINARY CONVERT(`eligibility_notes` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `exams` SET `eligibility_notes` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`eligibility_notes`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `eligibility_notes` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `eligibility_notes` = BINARY CONVERT(`eligibility_notes` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- exams.result_check_procedure
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'exams' AND COLUMN_NAME = 'result_check_procedure');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''exams'', ''result_check_procedure'', id, `result_check_procedure` FROM `exams` WHERE `result_check_procedure` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `result_check_procedure` = BINARY CONVERT(`result_check_procedure` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `exams` SET `result_check_procedure` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`result_check_procedure`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `result_check_procedure` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `result_check_procedure` = BINARY CONVERT(`result_check_procedure` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- exams.syllabus_source
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'exams' AND COLUMN_NAME = 'syllabus_source');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''exams'', ''syllabus_source'', id, `syllabus_source` FROM `exams` WHERE `syllabus_source` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `syllabus_source` = BINARY CONVERT(`syllabus_source` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `exams` SET `syllabus_source` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`syllabus_source`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `syllabus_source` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `syllabus_source` = BINARY CONVERT(`syllabus_source` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- leave_policies.policy
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'leave_policies' AND COLUMN_NAME = 'policy');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''leave_policies'', ''policy'', id, `policy` FROM `leave_policies` WHERE `policy` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `policy` = BINARY CONVERT(`policy` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `leave_policies` SET `policy` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`policy`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `policy` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `policy` = BINARY CONVERT(`policy` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.admission_process
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'admission_process');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''admission_process'', id, `admission_process` FROM `organisation_courses` WHERE `admission_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `admission_process` = BINARY CONVERT(`admission_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `admission_process` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`admission_process`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `admission_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `admission_process` = BINARY CONVERT(`admission_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.career_prospects
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'career_prospects');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''career_prospects'', id, `career_prospects` FROM `organisation_courses` WHERE `career_prospects` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `career_prospects` = BINARY CONVERT(`career_prospects` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `career_prospects` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`career_prospects`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `career_prospects` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `career_prospects` = BINARY CONVERT(`career_prospects` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.curriculum
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'curriculum');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''curriculum'', id, `curriculum` FROM `organisation_courses` WHERE `curriculum` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `curriculum` = BINARY CONVERT(`curriculum` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `curriculum` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`curriculum`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `curriculum` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `curriculum` = BINARY CONVERT(`curriculum` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.eligibility
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'eligibility');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''eligibility'', id, `eligibility` FROM `organisation_courses` WHERE `eligibility` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `eligibility` = BINARY CONVERT(`eligibility` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `eligibility` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`eligibility`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `eligibility` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `eligibility` = BINARY CONVERT(`eligibility` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.fees_structure
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'fees_structure');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''fees_structure'', id, `fees_structure` FROM `organisation_courses` WHERE `fees_structure` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `fees_structure` = BINARY CONVERT(`fees_structure` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `fees_structure` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`fees_structure`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `fees_structure` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `fees_structure` = BINARY CONVERT(`fees_structure` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.industrial_collaboration
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'industrial_collaboration');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''industrial_collaboration'', id, `industrial_collaboration` FROM `organisation_courses` WHERE `industrial_collaboration` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `industrial_collaboration` = BINARY CONVERT(`industrial_collaboration` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `industrial_collaboration` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`industrial_collaboration`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `industrial_collaboration` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `industrial_collaboration` = BINARY CONVERT(`industrial_collaboration` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.internship_ranking
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'internship_ranking');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''internship_ranking'', id, `internship_ranking` FROM `organisation_courses` WHERE `internship_ranking` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `internship_ranking` = BINARY CONVERT(`internship_ranking` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `internship_ranking` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`internship_ranking`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `internship_ranking` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `internship_ranking` = BINARY CONVERT(`internship_ranking` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisation_courses.placement_details
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisation_courses' AND COLUMN_NAME = 'placement_details');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisation_courses'', ''placement_details'', id, `placement_details` FROM `organisation_courses` WHERE `placement_details` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `placement_details` = BINARY CONVERT(`placement_details` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisation_courses` SET `placement_details` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`placement_details`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `placement_details` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `placement_details` = BINARY CONVERT(`placement_details` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisations.about_organisation
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisations' AND COLUMN_NAME = 'about_organisation');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisations'', ''about_organisation'', id, `about_organisation` FROM `organisations` WHERE `about_organisation` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_organisation` = BINARY CONVERT(`about_organisation` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisations` SET `about_organisation` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`about_organisation`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `about_organisation` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_organisation` = BINARY CONVERT(`about_organisation` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisations.about_university
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisations' AND COLUMN_NAME = 'about_university');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisations'', ''about_university'', id, `about_university` FROM `organisations` WHERE `about_university` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_university` = BINARY CONVERT(`about_university` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisations` SET `about_university` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`about_university`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `about_university` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_university` = BINARY CONVERT(`about_university` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- organisations.vision_mission
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'organisations' AND COLUMN_NAME = 'vision_mission');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''organisations'', ''vision_mission'', id, `vision_mission` FROM `organisations` WHERE `vision_mission` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `vision_mission` = BINARY CONVERT(`vision_mission` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `organisations` SET `vision_mission` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`vision_mission`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `vision_mission` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `vision_mission` = BINARY CONVERT(`vision_mission` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- scholarships.about_scholarship
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'scholarships' AND COLUMN_NAME = 'about_scholarship');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''scholarships'', ''about_scholarship'', id, `about_scholarship` FROM `scholarships` WHERE `about_scholarship` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_scholarship` = BINARY CONVERT(`about_scholarship` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `scholarships` SET `about_scholarship` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`about_scholarship`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `about_scholarship` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `about_scholarship` = BINARY CONVERT(`about_scholarship` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- scholarships.additional_information
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'scholarships' AND COLUMN_NAME = 'additional_information');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''scholarships'', ''additional_information'', id, `additional_information` FROM `scholarships` WHERE `additional_information` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `additional_information` = BINARY CONVERT(`additional_information` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `scholarships` SET `additional_information` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`additional_information`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `additional_information` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `additional_information` = BINARY CONVERT(`additional_information` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- scholarships.important_notes
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'scholarships' AND COLUMN_NAME = 'important_notes');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''scholarships'', ''important_notes'', id, `important_notes` FROM `scholarships` WHERE `important_notes` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `important_notes` = BINARY CONVERT(`important_notes` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `scholarships` SET `important_notes` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`important_notes`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `important_notes` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `important_notes` = BINARY CONVERT(`important_notes` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- scholarships.overview
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'scholarships' AND COLUMN_NAME = 'overview');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''scholarships'', ''overview'', id, `overview` FROM `scholarships` WHERE `overview` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `overview` = BINARY CONVERT(`overview` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `scholarships` SET `overview` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`overview`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `overview` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `overview` = BINARY CONVERT(`overview` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- scholarships.selection_process
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'scholarships' AND COLUMN_NAME = 'selection_process');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''scholarships'', ''selection_process'', id, `selection_process` FROM `scholarships` WHERE `selection_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `selection_process` = BINARY CONVERT(`selection_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `scholarships` SET `selection_process` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`selection_process`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `selection_process` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `selection_process` = BINARY CONVERT(`selection_process` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- scholarships.terms_conditions
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'scholarships' AND COLUMN_NAME = 'terms_conditions');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''scholarships'', ''terms_conditions'', id, `terms_conditions` FROM `scholarships` WHERE `terms_conditions` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `terms_conditions` = BINARY CONVERT(`terms_conditions` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `scholarships` SET `terms_conditions` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`terms_conditions`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `terms_conditions` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `terms_conditions` = BINARY CONVERT(`terms_conditions` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- scholarships.why_apply
SET @ok := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'scholarships' AND COLUMN_NAME = 'why_apply');
SET @s := IF(@ok > 0, 'INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT ''scholarships'', ''why_apply'', id, `why_apply` FROM `scholarships` WHERE `why_apply` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `why_apply` = BINARY CONVERT(`why_apply` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;
SET @s := IF(@ok > 0, 'UPDATE `scholarships` SET `why_apply` = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(REPLACE(REGEXP_REPLACE(REGEXP_REPLACE(`why_apply`, ''(?s)<div class="source-inline-chip-container[^"]*">.*?</div>'', ''''), ''<sup class="superscript"[^>]*>(<!---->)*</sup>'', ''''), ''<!---->'', ''''), ''[[:space:]]+data-[a-zA-Z0-9_-]+="[^"]*"'', ''''), ''[[:space:]]+class="(?!text-center")[^"]*"'', ''''), ''[[:space:]]+(tabindex="[^"]*"|dir="auto"|id="(p-rc_|radix|headlessui|gdlr)[^"]*")'', ''''), ''&utm_source=chatgpt.com'', ''''), ''?utm_source=chatgpt.com'', ''''), ''​'', ''''), ''‌'', ''''), ''‍'', ''''), ''﻿'', ''''), ''⁠'', '''') WHERE `why_apply` REGEXP ''data-[a-zA-Z0-9_-]+="|ng-star-inserted|<!---->|class="(?!text-center")[^"]*"|tabindex=|dir="auto"|id="(p-rc_|gdlr)|utm_source=chatgpt|​|‌|‍|﻿|⁠'' AND BINARY `why_apply` = BINARY CONVERT(`why_apply` USING utf8)', 'DO 0');
PREPARE st FROM @s; EXECUTE st; DEALLOCATE PREPARE st;

-- ---------------------------------------------------------------- rows with emojis (16), cleaned one by one
-- exams.syllabus_source id 13 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'exams', 'syllabus_source', id, `syllabus_source` FROM `exams` WHERE id = '13' AND MD5(`syllabus_source`) = '46d732358cea8ad0d9a4811520757e28';
UPDATE `exams` SET `syllabus_source` = '<p>The <strong>NEET UG 2026 syllabus</strong> is officially published and made available by the competent authorities responsible for medical entrance education in India.</p>
<p>Candidates can access the detailed syllabus from the official websites of:</p>
<ul>
<li><strong>National Testing Agency (NTA)</strong></li>
<li><strong>National Medical Commission (NMC)</strong></li>
</ul>
<p>The syllabus is released to ensure transparency and uniformity in the examination structure and is based on the prescribed academic framework for medical entrance preparation.</p>
<p>👉 Official NMC Website: <a href="https://www.nmc.org.in" target="_new" rel="noopener">https://www.nmc.org.in</a></p>
<p>Candidates are advised to regularly visit the official portals of <strong>NTA and NMC</strong> for the latest updates, revised syllabus notifications, and any changes related to NEET UG 2026.</p>' WHERE id = '13' AND MD5(`syllabus_source`) = '46d732358cea8ad0d9a4811520757e28';
-- exams.syllabus_source id 15 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'exams', 'syllabus_source', id, `syllabus_source` FROM `exams` WHERE id = '15' AND MD5(`syllabus_source`) = '9ec014ff2f9e26a5522859d33064b3a1';
UPDATE `exams` SET `syllabus_source` = '<p>The official source for all information related to the Common Admission Test (CAT) is the official website of the <span><span>Indian Institutes of Management</span></span>:</p>
<p>👉 <a href="https://iimcat.ac.in" target="_new" rel="noopener">https://iimcat.ac.in</a></p>' WHERE id = '15' AND MD5(`syllabus_source`) = '9ec014ff2f9e26a5522859d33064b3a1';
-- organisation_courses.admission_process id 283 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'admission_process', id, `admission_process` FROM `organisation_courses` WHERE id = '283' AND MD5(`admission_process`) = 'bcc2a1f8a9321e9fb53ce2a68e263a77';
UPDATE `organisation_courses` SET `admission_process` = '<p>Understanding the admission process is not just about following steps&mdash;it&rsquo;s about <strong>making the right decisions at each stage to secure your seat early, avoid errors, and maximize financial and academic advantages</strong>. Many students lose time or face rejection due to incomplete applications or poor planning.</p>
<p>Below is a <strong>complete, detailed breakdown of the admission journey</strong>, along with expert insights to help you navigate it effectively.</p>
<hr>
<h1>Step 1: Submit Application (Foundation Stage)</h1>
<h3>What You Need to Do</h3>
<ul>
<li>Fill out the <strong>online application form</strong></li>
<li>Provide accurate details including:
<ul>
<li>Personal information</li>
<li>Educational qualifications</li>
<li>Program selection</li>
</ul>
</li>
</ul>
<p>This is your <strong>first interaction with the university system</strong>, and accuracy here is critical.</p>
<hr>
<h3>What Most Students Overlook</h3>
<ul>
<li>Entering incorrect marks or incomplete details</li>
<li>Uploading unclear or incorrect documents</li>
<li>Choosing the program without understanding specialization</li>
</ul>
<hr>
<h3>Strategic Insight</h3>
<p>This step is more than just form filling&mdash;it is where you:</p>
<ul>
<li>Establish your <strong>academic profile</strong></li>
<li>Ensure eligibility compliance</li>
<li>Avoid future verification issues</li>
</ul>
<p>👉 Even small errors can delay your admission or lead to rejection during verification.</p>
<hr>
<h1>Step 2: Enroll in Your Program (Decision Stage)</h1>
<h3>What Happens Here</h3>
<ul>
<li>You select your <strong>preferred MBA program/specialization</strong></li>
<li>Review and verify all submitted details</li>
<li>Proceed to confirm your <strong>intent to enroll</strong></li>
</ul>
<hr>
<h3>Why This Step is Critical</h3>
<p>This is where many students make a <strong>long-term mistake</strong>:</p>
<ul>
<li>Selecting a specialization based on trends instead of career goals</li>
</ul>
<hr>
<h3>Smart Decision Strategy</h3>
<p>Before confirming enrollment, ask yourself:</p>
<ul>
<li>Does this program align with my <strong>career goals (marketing, analytics, management)?</strong></li>
<li>Am I comfortable with <strong>AI and data-driven learning?</strong></li>
<li>Does it offer <strong>skills that are in demand in the job market?</strong></li>
</ul>
<p>👉 Once confirmed, changing the program later may be difficult.</p>
<hr>
<h1>Step 3: Complete Payment (Financial Commitment Stage)</h1>
<h3>Available Payment Options</h3>
<ul>
<li><strong>One-Time Payment</strong>
<ul>
<li>Pay full program fee upfront</li>
<li>Eligible for <strong>15% discount</strong> (major cost-saving opportunity)</li>
</ul>
</li>
<li><strong>Education Loan / EMI</strong>
<ul>
<li>Pay in <strong>monthly installments</strong></li>
<li>0% interest makes it financially manageable</li>
</ul>
</li>
</ul>
<hr>
<h3>What This Step Really Means</h3>
<p>This is the stage where:</p>
<ul>
<li>Your admission moves from <strong>intent to commitment</strong></li>
<li>Your <strong>financial planning directly impacts your stress level during MBA</strong></li>
</ul>
<hr>
<h3>Expert Financial Strategy</h3>
<h4>If You Can Afford Full Payment</h4>
<ul>
<li>Choose one-time payment</li>
<li>Save significantly through discount</li>
</ul>
<h4>If Budget is Limited</h4>
<ul>
<li>Choose EMI</li>
<li>Maintain liquidity for:
<ul>
<li>Certifications</li>
<li>Tools</li>
<li>Skill development</li>
</ul>
</li>
</ul>
<hr>
<h3>Hidden Mistake to Avoid</h3>
<p>Many students:</p>
<ul>
<li>Spend entire savings on fees</li>
<li>Have no budget left for <strong>practical learning tools or certifications</strong></li>
</ul>
<p>👉 This reduces overall ROI of the MBA.</p>
<hr>
<h1>Step 4: Secure Your Seat (Final Confirmation Stage)</h1>
<h3>What Happens After Payment</h3>
<ul>
<li>Your payment is verified OR loan is approved</li>
<li>Your <strong>admission is officially confirmed</strong></li>
<li>Your <strong>seat in the program is secured</strong></li>
</ul>
<hr>
<h3>What You Get After Confirmation</h3>
<ul>
<li>Official admission confirmation</li>
<li>Access to academic systems (LMS, course materials, etc.)</li>
<li>Enrollment into the upcoming academic cycle</li>
</ul>
<hr>
<h3>Why Early Seat Confirmation Matters</h3>
<ul>
<li>Limited seats in popular programs</li>
<li>Early access to learning platforms</li>
<li>More time to prepare before classes begin</li>
</ul>
<hr>
<h1>End-to-End Admission Flow (Quick Overview)</h1>
<div>
<div>
<table>
<thead>
<tr>
<th>Step</th>
<th>Stage</th>
<th>Key Action</th>
<th>Outcome</th>
</tr>
</thead>
<tbody>
<tr>
<td>Step 1</td>
<td>Application</td>
<td>Submit form</td>
<td>Profile created</td>
</tr>
<tr>
<td>Step 2</td>
<td>Enrollment</td>
<td>Select program</td>
<td>Intent confirmed</td>
</tr>
<tr>
<td>Step 3</td>
<td>Payment</td>
<td>Pay fees / EMI</td>
<td>Admission initiated</td>
</tr>
<tr>
<td>Step 4</td>
<td>Confirmation</td>
<td>Payment verified</td>
<td>Seat secured</td>
</tr>
</tbody>
</table>
</div>
</div>' WHERE id = '283' AND MD5(`admission_process`) = 'bcc2a1f8a9321e9fb53ce2a68e263a77';
-- organisation_courses.admission_process id 297 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'admission_process', id, `admission_process` FROM `organisation_courses` WHERE id = '297' AND MD5(`admission_process`) = 'efdeffebae41b52912cc18357e545684';
UPDATE `organisation_courses` SET `admission_process` = '<p>The admission process for the <strong>M.Com (ACCA Integrated)</strong> program is designed to be <strong>simple, fast, and fully online</strong>, ensuring that students can complete enrollment without unnecessary delays. However, while the process looks straightforward, understanding each step in detail is critical to avoid mistakes that may lead to <strong>application rejection or delays in confirmation</strong>.</p>
<p>The process consists of <strong>four major stages</strong>, each playing a crucial role in securing your admission.</p>
<hr>
<h1>Step 1: Submit Application (Foundation Stage)</h1>
<h2>What You Need to Do</h2>
<p>At this stage, you are required to fill out the <strong>online application form</strong> with accurate and complete details.</p>
<h3>Information Required:</h3>
<ul>
<li>Personal details (name, contact information, address)</li>
<li>Academic qualifications (10th, 12th, graduation details)</li>
<li>Program selection (M.Com with ACCA)</li>
<li>Identification details</li>
</ul>
<hr>
<h2>Why This Step is Important</h2>
<p>This is the <strong>first screening stage</strong>, where the university evaluates:</p>
<ul>
<li>Your eligibility</li>
<li>Academic background</li>
<li>Accuracy of information</li>
</ul>
<hr>
<h2>Critical Insights</h2>
<ul>
<li>Even small errors (like incorrect marks or spelling mistakes) can delay your application</li>
<li>Ensure documents match the information entered</li>
</ul>
<p>⚠️ <strong>Common Mistake:</strong><br>Students rush this step and submit incorrect academic details, leading to verification issues later.</p>
<hr>
<h1>Step 2: Enroll in Your Program (Selection &amp; Verification Stage)</h1>
<h2>What Happens Here</h2>
<p>After submitting the application:</p>
<ul>
<li>You select your <strong>final program choice</strong></li>
<li>Review all entered details</li>
<li>Confirm your intent to enroll</li>
</ul>
<hr>
<h2>What You Should Verify Carefully</h2>
<ul>
<li>Correct program (M.Com ACCA Integrated)</li>
<li>Personal and academic details</li>
<li>Eligibility compliance</li>
</ul>
<hr>
<h2>Why This Step Matters</h2>
<p>This is your <strong>last chance to correct errors</strong> before moving to payment.</p>
<hr>
<h2>Strategic Advice</h2>
<ul>
<li>Double-check your eligibility criteria</li>
<li>Ensure you meet minimum marks requirement</li>
<li>Confirm you are ready for ACCA integration</li>
</ul>
<p>⚠️ <strong>Hidden Risk:</strong><br>Selecting the wrong program or ignoring eligibility can lead to rejection even after payment.</p>
<hr>
<h1>Step 3: Complete Payment (Financial Commitment Stage)</h1>
<h2>Available Payment Options</h2>
<h3>1. One-Time Payment</h3>
<ul>
<li>Pay full program fee upfront</li>
<li><strong>Benefit: 15% discount</strong></li>
</ul>
<hr>
<h3>2. Education Loan / EMI</h3>
<ul>
<li>Pay in monthly installments</li>
<li><strong>0% interest EMI available</strong></li>
</ul>
<hr>
<h2>What Happens After Payment</h2>
<ul>
<li>Payment is recorded</li>
<li>Application moves to <strong>final processing stage</strong></li>
</ul>
<hr>
<h2>Financial Strategy Insight</h2>
<h3>When to Choose One-Time Payment:</h3>
<ul>
<li>If you can afford upfront payment</li>
<li>To maximize savings through discount</li>
</ul>
<h3>When to Choose EMI:</h3>
<ul>
<li>If you want financial flexibility</li>
<li>To manage cash flow efficiently</li>
</ul>
<hr>
<p>⚠️ <strong>Common Mistake:</strong></p>
<ul>
<li>Choosing EMI without calculating total affordability</li>
<li>Ignoring additional costs like ACCA fees</li>
</ul>
<hr>
<h1>Step 4: Secure Your Seat (Final Confirmation Stage)</h1>
<h2>What Happens After Payment</h2>
<p>Once your payment is:</p>
<ul>
<li>Completed OR</li>
<li>Financing is approved</li>
</ul>
<p>👉 Your <strong>admission is officially confirmed</strong></p>
<hr>
<h2>What You Receive</h2>
<ul>
<li>Admission confirmation</li>
<li>Enrollment details</li>
<li>Access to learning systems (LMS)</li>
<li>Program onboarding instructions</li>
</ul>
<hr>
<h2>Why This Step is Critical</h2>
<p>This is the stage where:</p>
<ul>
<li>Your seat is locked</li>
<li>You officially become a student</li>
</ul>
<hr>
<p>⚠️ <strong>Important Note:</strong></p>
<p>Delay in payment or incomplete financing approval may result in:</p>
<ul>
<li>Loss of seat</li>
<li>Admission delay</li>
</ul>
<hr>
<h1>Documents Required for Admission</h1>
<p>To avoid delays, keep the following ready:</p>
<ul>
<li>10th mark sheet</li>
<li>12th mark sheet</li>
<li>Graduation mark sheets / degree</li>
<li>ID proof (Aadhaar/PAN/Passport)</li>
<li>Passport-size photograph</li>
</ul>
<hr>
<h1>Admission Timeline (Typical Flow)</h1>
<div>
<div>
<table>
<thead>
<tr>
<th>Stage</th>
<th>Time Taken</th>
</tr>
</thead>
<tbody>
<tr>
<td>Application Submission</td>
<td>1 Day</td>
</tr>
<tr>
<td>Verification</td>
<td>1&ndash;3 Days</td>
</tr>
<tr>
<td>Payment &amp; Confirmation</td>
<td>Instant to 2 Days</td>
</tr>
<tr>
<td>Final Admission Confirmation</td>
<td>Within 3&ndash;5 Days</td>
</tr>
</tbody>
</table>
</div>
</div>' WHERE id = '297' AND MD5(`admission_process`) = 'efdeffebae41b52912cc18357e545684';
-- organisation_courses.admission_process id 298 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'admission_process', id, `admission_process` FROM `organisation_courses` WHERE id = '298' AND MD5(`admission_process`) = '480a6551361bf19a09e92d8e58ae5458';
UPDATE `organisation_courses` SET `admission_process` = '<p>Understanding the admission process is critical because many students lose seats&mdash;not due to eligibility&mdash;but due to <strong>process mistakes, delays, or incorrect decisions</strong>. Below is a <strong>fully explained, step-by-step guide</strong> to help you secure admission smoothly.</p>
<hr>
<h1>Step 1: Submit Application (Start Your Admission Journey)</h1>
<h2>What You Need to Do</h2>
<ul>
<li>Fill out the <strong>online application form</strong></li>
<li>Enter accurate details such as:
<ul>
<li>Personal information (name, contact details)</li>
<li>Academic details (Class 10, Class 12 marks or appearing status)</li>
<li>Preferred program (BBA specialization, if applicable)</li>
</ul>
</li>
</ul>
<h2>Why This Step Matters</h2>
<p>This is the <strong>first filtering stage</strong>. Universities evaluate:</p>
<ul>
<li>Eligibility</li>
<li>Basic academic background</li>
<li>Application completeness</li>
</ul>
<h3>Expert Insight 💡</h3>
<p>Even small mistakes (wrong marks, spelling errors, incorrect documents) can:</p>
<ul>
<li>Delay your admission</li>
<li>Lead to rejection during verification</li>
</ul>
<hr>
<h1>Step 2: Enroll in Your Program (Critical Decision Stage)</h1>
<h2>What Happens in This Step</h2>
<ul>
<li>You select your <strong>final BBA program</strong></li>
<li>Review and verify all submitted details</li>
<li>Confirm your intent to enroll</li>
</ul>
<h2>What You Must Check Carefully</h2>
<ul>
<li>Program specialization (Finance, Marketing, AI, etc.)</li>
<li>Fee structure and payment options</li>
<li>Duration and curriculum</li>
<li>Placement support</li>
</ul>
<h3>Hidden Risk ⚠️</h3>
<p>Many students rush this step and:</p>
<ul>
<li>Choose the wrong specialization</li>
<li>Ignore long-term career goals</li>
</ul>
<p>👉 This decision directly impacts your <strong>career direction for the next 5&ndash;10 years</strong>.</p>
<hr>
<h1>Step 3: Complete Payment (Most Decisive Step)</h1>
<h2>Available Payment Options</h2>
<h3>One-Time Payment</h3>
<ul>
<li>Pay full program fee upfront</li>
<li><strong>Benefit: Up to 15% discount</strong></li>
</ul>
<h3>EMI / Education Loan</h3>
<ul>
<li>Pay in monthly installments</li>
<li><strong>0% interest financing available (in many cases)</strong></li>
</ul>
<h3>Why This Step is Crucial</h3>
<p>Your admission is <strong>not confirmed until payment is completed or financing is approved</strong>.</p>
<hr>
<h2>Strategic Payment Advice</h2>
<h3>Choose One-Time Payment if:</h3>
<ul>
<li>You want maximum savings</li>
<li>You have financial backup</li>
</ul>
<h3>Choose EMI if:</h3>
<ul>
<li>You want low financial pressure</li>
<li>You prefer manageable monthly payments</li>
</ul>
<h3>Important Insight 💡</h3>
<p>Students who delay payment often:</p>
<ul>
<li>Lose early admission benefits</li>
<li>Miss seat availability</li>
</ul>
<hr>
<h1>Step 4: Secure Your Seat (Final Confirmation Stage)</h1>
<h2>What Happens After Payment</h2>
<ul>
<li>Your admission is officially confirmed</li>
<li>Your <strong>seat in the program is secured</strong></li>
<li>You receive:
<ul>
<li>Admission confirmation</li>
<li>Enrollment details</li>
<li>LMS (Learning Management System) access (in most cases)</li>
</ul>
</li>
</ul>
<h2>Why This Step Matters</h2>
<p>Seats in popular BBA programs are <strong>limited</strong>, especially in:</p>
<ul>
<li>High-demand specializations (Finance, AI, Business Analytics)</li>
</ul>
<h3>Critical Insight ⚠️</h3>
<p>Until payment is done:<br>👉 Your seat is <strong>NOT reserved</strong>, even if you completed the application</p>
<hr>
<h1>Timeline of the Admission Process</h1>
<div>
<div>
<table>
<thead>
<tr>
<th>Stage</th>
<th>Time Taken</th>
</tr>
</thead>
<tbody>
<tr>
<td>Application Submission</td>
<td>10&ndash;20 minutes</td>
</tr>
<tr>
<td>Enrollment Confirmation</td>
<td>Same day</td>
</tr>
<tr>
<td>Payment Processing</td>
<td>Instant / Few hours</td>
</tr>
<tr>
<td>Admission Confirmation</td>
<td>Within 24&ndash;48 hours</td>
</tr>
</tbody>
</table>
</div>
</div>' WHERE id = '298' AND MD5(`admission_process`) = '480a6551361bf19a09e92d8e58ae5458';
-- organisation_courses.curriculum id 297 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'curriculum', id, `curriculum` FROM `organisation_courses` WHERE id = '297' AND MD5(`curriculum`) = 'c8fff2b397dfba2f07dd90a369c34dae';
UPDATE `organisation_courses` SET `curriculum` = '<p>The M.Com (Master of Commerce) program is a <strong>comprehensive postgraduate degree</strong> designed to build deep expertise in:</p>
<ul>
<li>Accounting and financial reporting</li>
<li>Taxation and audit</li>
<li>Financial management and corporate strategy</li>
<li>Business leadership and decision-making</li>
<li>Emerging areas like FinTech and analytics</li>
</ul>
<p>This curriculum is structured across <strong>four semesters</strong>, progressively moving from <strong>fundamental commerce concepts to advanced strategic and analytical expertise</strong>.</p>
<p>Unlike undergraduate programs, M.Com focuses heavily on:</p>
<ul>
<li>Real-world financial applications</li>
<li>Analytical thinking</li>
<li>Strategic business decision-making</li>
</ul>
<hr>
<h1>Semester 1: Foundation in Accounting, Law &amp; Business Fundamentals</h1>
<h2>Courses Offered</h2>
<ul>
<li>Financial Accounting</li>
<li>Business and Technology</li>
<li>Corporate and Business Law</li>
<li>Entrepreneurship &amp; Innovation</li>
<li>AI Skills for Future</li>
<li>Management Accounting</li>
</ul>
<hr>
<h2>Detailed Learning Explanation</h2>
<p>Semester 1 builds a <strong>strong conceptual base</strong> required for advanced commerce studies.</p>
<h3>1. Financial Accounting</h3>
<p>Students learn how to:</p>
<ul>
<li>Prepare financial statements (P&amp;L, Balance Sheet)</li>
<li>Understand accounting standards</li>
<li>Record and analyze business transactions</li>
</ul>
<p>👉 This subject is the backbone of all finance-related careers.</p>
<hr>
<h3>2. Business and Technology</h3>
<p>Focuses on:</p>
<ul>
<li>Role of technology in business</li>
<li>Digital transformation</li>
<li>Automation in accounting and finance</li>
</ul>
<hr>
<h3>3. Corporate and Business Law</h3>
<p>Covers:</p>
<ul>
<li>Legal frameworks governing companies</li>
<li>Contracts and corporate regulations</li>
<li>Compliance and governance</li>
</ul>
<hr>
<h3>4. Entrepreneurship &amp; Innovation</h3>
<p>Students explore:</p>
<ul>
<li>Startup ecosystems</li>
<li>Business model creation</li>
<li>Innovation strategies</li>
</ul>
<hr>
<h3>5. AI Skills for Future</h3>
<p>Introduces:</p>
<ul>
<li>Basics of Artificial Intelligence</li>
<li>Role of AI in finance and business</li>
<li>Automation tools and future technologies</li>
</ul>
<hr>
<h3>6. Management Accounting</h3>
<p>Focuses on:</p>
<ul>
<li>Cost analysis</li>
<li>Budgeting</li>
<li>Internal decision-making</li>
</ul>
<hr>
<h2>Key Outcome of Semester 1</h2>
<p>Students develop:</p>
<ul>
<li>Strong accounting fundamentals</li>
<li>Business understanding</li>
<li>Basic legal and technological awareness</li>
</ul>
<hr>
<h1>Semester 2: Taxation, Audit &amp; Financial Reporting</h1>
<h2>Courses Offered</h2>
<ul>
<li>Taxation</li>
<li>Audit and Assurance</li>
<li>Quantitative Research Techniques</li>
<li>Performance Management</li>
<li>Financial Reporting</li>
<li>Virtual Accounting Lab</li>
</ul>
<hr>
<h2>Detailed Learning Explanation</h2>
<p>This semester shifts focus toward <strong>compliance, reporting, and analysis</strong>.</p>
<hr>
<h3>1. Taxation</h3>
<p>Covers:</p>
<ul>
<li>Income tax concepts</li>
<li>GST fundamentals</li>
<li>Tax planning and compliance</li>
</ul>
<hr>
<h3>2. Audit and Assurance</h3>
<p>Students learn:</p>
<ul>
<li>Audit procedures</li>
<li>Internal controls</li>
<li>Risk assessment</li>
</ul>
<hr>
<h3>3. Quantitative Research Techniques</h3>
<p>Focuses on:</p>
<ul>
<li>Statistical analysis</li>
<li>Data interpretation</li>
<li>Research methodologies</li>
</ul>
<hr>
<h3>4. Performance Management</h3>
<p>Covers:</p>
<ul>
<li>Cost control techniques</li>
<li>Budgeting and variance analysis</li>
<li>Business performance evaluation</li>
</ul>
<hr>
<h3>5. Financial Reporting</h3>
<p>Students understand:</p>
<ul>
<li>Advanced financial statements</li>
<li>Accounting standards (IFRS/Ind AS)</li>
<li>Corporate reporting</li>
</ul>
<hr>
<h3>6. Virtual Accounting Lab</h3>
<p>Provides:</p>
<ul>
<li>Practical exposure to accounting tools</li>
<li>Real-world simulations</li>
<li>Hands-on financial analysis</li>
</ul>
<hr>
<h2>Key Outcome of Semester 2</h2>
<p>Students gain:</p>
<ul>
<li>Strong taxation and audit knowledge</li>
<li>Analytical and research skills</li>
<li>Practical accounting exposure</li>
</ul>
<hr>
<h1>Semester 3: Finance, Strategy &amp; Emerging Technologies</h1>
<h2>Courses Offered</h2>
<ul>
<li>Introduction to FinTech and Analytics</li>
<li>Financial Management</li>
<li>Strategic Business Leadership</li>
<li>Strategic Business Reporting</li>
<li>Open Elective Course</li>
<li>Virtual Finance Lab</li>
</ul>
<hr>
<h2>Detailed Learning Explanation</h2>
<p>Semester 3 focuses on <strong>strategic finance and modern financial systems</strong>.</p>
<hr>
<h3>1. Introduction to FinTech and Analytics</h3>
<p>Covers:</p>
<ul>
<li>Digital financial systems</li>
<li>Blockchain and digital payments</li>
<li>Data-driven finance</li>
</ul>
<hr>
<h3>2. Financial Management</h3>
<p>Students learn:</p>
<ul>
<li>Capital budgeting</li>
<li>Investment decisions</li>
<li>Risk and return analysis</li>
</ul>
<hr>
<h3>3. Strategic Business Leadership</h3>
<p>Focuses on:</p>
<ul>
<li>Leadership skills</li>
<li>Organizational strategy</li>
<li>Decision-making</li>
</ul>
<hr>
<h3>4. Strategic Business Reporting</h3>
<p>Covers:</p>
<ul>
<li>Integrated reporting</li>
<li>Financial analysis for decision-making</li>
<li>Corporate communication</li>
</ul>
<hr>
<h3>5. Open Elective</h3>
<p>Allows students to:</p>
<ul>
<li>Choose specialization subjects</li>
<li>Align with career goals</li>
</ul>
<hr>
<h3>6. Virtual Finance Lab</h3>
<p>Provides:</p>
<ul>
<li>Practical financial simulations</li>
<li>Real-world case studies</li>
<li>Hands-on finance tools</li>
</ul>
<hr>
<h2>Key Outcome of Semester 3</h2>
<p>Students develop:</p>
<ul>
<li>Strategic thinking</li>
<li>Financial decision-making skills</li>
<li>Understanding of modern financial technologies</li>
</ul>
<hr>
<h1>Semester 4: Advanced Finance, Audit &amp; Specialization</h1>
<h2>Courses Offered</h2>
<ul>
<li>Advanced Financial Management</li>
<li>Advanced Performance Management</li>
<li>Advanced Taxation</li>
<li>Advanced Audit and Assurance</li>
<li>Research Project</li>
</ul>
<hr>
<h2>Detailed Learning Explanation</h2>
<p>This semester is focused on <strong>mastery and specialization</strong>.</p>
<hr>
<h3>1. Advanced Financial Management</h3>
<p>Covers:</p>
<ul>
<li>Corporate finance strategies</li>
<li>Mergers &amp; acquisitions</li>
<li>Advanced investment decisions</li>
</ul>
<hr>
<h3>2. Advanced Performance Management</h3>
<p>Focuses on:</p>
<ul>
<li>Strategic cost management</li>
<li>Performance measurement systems</li>
<li>Business optimization</li>
</ul>
<hr>
<h3>3. Advanced Taxation</h3>
<p>Students learn:</p>
<ul>
<li>Complex tax structures</li>
<li>Corporate taxation</li>
<li>Advanced GST concepts</li>
</ul>
<hr>
<h3>4. Advanced Audit and Assurance</h3>
<p>Covers:</p>
<ul>
<li>Advanced auditing techniques</li>
<li>Fraud detection</li>
<li>Risk-based auditing</li>
</ul>
<hr>
<h3>5. Research Project</h3>
<p>Students:</p>
<ul>
<li>Conduct independent research</li>
<li>Apply theoretical knowledge</li>
<li>Develop analytical and problem-solving skills</li>
</ul>
<hr>
<h2>Key Outcome of Semester 4</h2>
<p>Students achieve:</p>
<ul>
<li>Advanced expertise in finance and accounting</li>
<li>Research and analytical capabilities</li>
<li>Industry readiness</li>
</ul>' WHERE id = '297' AND MD5(`curriculum`) = 'c8fff2b397dfba2f07dd90a369c34dae';
-- organisation_courses.curriculum id 298 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'curriculum', id, `curriculum` FROM `organisation_courses` WHERE id = '298' AND MD5(`curriculum`) = '551b660b7a5015b5f37fc95501f6ae29';
UPDATE `organisation_courses` SET `curriculum` = '<p>The traditional BBA degree is no longer enough in today&rsquo;s competitive job market. Recruiters now expect <strong>data-driven decision-making, AI awareness, and financial intelligence</strong> in graduates. This curriculum is strategically designed to bridge that gap by combining:</p>
<ul>
<li>Core business fundamentals</li>
<li>Advanced finance concepts</li>
<li>Real-world analytical skills</li>
<li>Generative AI and digital business exposure</li>
</ul>
<p>Unlike outdated programs, this structure ensures <strong>industry readiness from Year 1 itself</strong>, not just theoretical learning.</p>
<hr>
<h1>Semester 1: Foundation + Future Skills Integration</h1>
<h2>Courses Offered</h2>
<ul>
<li>English</li>
<li>HRM and Organizational Behavior</li>
<li>Financial Accounting</li>
<li>Modern Business Environment</li>
<li>Essentials of Generative AI</li>
<li>Financial Literacy and Planning</li>
</ul>
<h2>What You Actually Learn (Deep Insight)</h2>
<p>The first semester builds your <strong>business mindset + communication + financial basics</strong>. However, the real differentiator is the early introduction of <strong>Generative AI</strong>, which most colleges delay.</p>
<p>You begin understanding:</p>
<ul>
<li>How organizations function internally</li>
<li>How financial transactions are recorded and interpreted</li>
<li>How AI tools like ChatGPT are used in business environments</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Professional writing (critical for corporate communication)</li>
<li>Financial reporting basics (foundation for finance roles)</li>
<li>Budgeting and planning (real-life application skill)</li>
<li>ESG awareness (important for modern companies)</li>
<li>Prompt engineering (high-demand AI skill)</li>
<li>Investment basics</li>
</ul>
<h2>Certifications Advantage</h2>
<p>You gain exposure to:</p>
<ul>
<li>Business communication</li>
<li>Emotional intelligence</li>
<li>Conflict management</li>
<li>Excel BI tools</li>
</ul>
<h3>Expert Insight ⚠️</h3>
<p>Most students ignore Semester 1 thinking it&rsquo;s basic &mdash; this is a major mistake. These foundational skills directly impact:</p>
<ul>
<li>Internship selection</li>
<li>Resume strength</li>
<li>Communication confidence</li>
</ul>
<hr>
<h1>Semester 2: Business Systems + Data Analytics Entry</h1>
<h2>Courses Offered</h2>
<ul>
<li>Business Regulatory Framework</li>
<li>Financial Markets and Instruments</li>
<li>Business Management</li>
<li>Business Economics</li>
<li>Communicative English</li>
<li>Quantitative Techniques for Business</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This semester introduces <strong>how businesses operate externally</strong> &mdash; markets, laws, and economic forces.</p>
<p>More importantly, you begin:</p>
<ul>
<li>Data analysis</li>
<li>Forecasting</li>
<li>Market understanding</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Business law and compliance understanding</li>
<li>Data analysis &amp; regression models</li>
<li>Demand forecasting (used in finance &amp; marketing)</li>
<li>Risk analysis</li>
<li>Strategic decision-making</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Power BI</li>
<li>Algorithmic trading basics</li>
<li>Scrum fundamentals</li>
<li>Economic analytics</li>
</ul>
<h3>Hidden Advantage 💡</h3>
<p>Students who actively learn tools like <strong>Power BI and data analytics here</strong> gain a massive edge in internships over others who only study theory.</p>
<hr>
<h1>Semester 3: Core Finance + Marketing + Research Skills</h1>
<h2>Courses Offered</h2>
<ul>
<li>Managerial Finance</li>
<li>Marketing Management</li>
<li>Business Ethics and Negotiation Skills</li>
<li>Indian Knowledge System</li>
<li>Research Methodology</li>
<li>Environmental Science</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This is where the program becomes <strong>serious and career-oriented</strong>.</p>
<p>You start learning:</p>
<ul>
<li>Capital budgeting</li>
<li>Financial decision-making</li>
<li>Consumer behavior</li>
<li>Market strategies</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Financial modeling</li>
<li>Ratio analysis</li>
<li>Pricing strategy</li>
<li>Market segmentation</li>
<li>Hypothesis testing</li>
<li>Negotiation &amp; conflict resolution</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Excel statistics with AI tools</li>
<li>Data-driven decision making</li>
<li>Environmental risk understanding</li>
<li>Leadership development</li>
</ul>
<h3>Critical Mistake to Avoid ⚠️</h3>
<p>Students often treat marketing and finance separately. In reality:</p>
<ul>
<li>Finance + consumer behavior = investment success</li>
<li>Finance + pricing strategy = profitability</li>
</ul>
<hr>
<h1>Semester 4: Advanced Finance + Digital Business Exposure</h1>
<h2>Courses Offered</h2>
<ul>
<li>Entrepreneurship</li>
<li>Operations Management</li>
<li>Investment Analysis and Portfolio Management</li>
<li>Financial Analytics</li>
<li>Digital Business Management</li>
<li>International Business</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This semester is heavily focused on <strong>real-world finance applications</strong> and global exposure.</p>
<p>You learn:</p>
<ul>
<li>Portfolio creation and management</li>
<li>Financial data interpretation</li>
<li>Digital business strategies</li>
<li>Global trade systems</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Portfolio management</li>
<li>Risk-return optimization</li>
<li>Financial analytics</li>
<li>Digital business strategy</li>
<li>Operational efficiency</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Financial modeling</li>
<li>Banking &amp; compliance</li>
<li>Startup fundamentals</li>
<li>Excel for finance</li>
</ul>
<h3>Strategic Insight 💡</h3>
<p>This semester directly impacts careers in:</p>
<ul>
<li>Investment banking</li>
<li>Financial analysis</li>
<li>Startup ecosystem</li>
</ul>
<hr>
<h1>Semester 5: Specialization + AI Integration</h1>
<h2>Courses Offered</h2>
<ul>
<li>Indian Constitution</li>
<li>Cost and Management Accounting</li>
<li>Advanced Financial Management</li>
<li>Behavioral Finance</li>
<li>Digital Marketing and E-Commerce</li>
<li>Artificial Intelligence</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This is where your profile becomes <strong>specialized and industry-ready</strong>.</p>
<p>You explore:</p>
<ul>
<li>Cost control and profitability</li>
<li>Human financial behavior (behavioral finance)</li>
<li>AI in business decision-making</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Cost sheet preparation</li>
<li>Budgetary control</li>
<li>Financial decision techniques</li>
<li>Behavioral bias analysis</li>
<li>AI-driven analytics</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Financial risk management</li>
<li>Corporate analysis</li>
<li>Banking careers</li>
<li>Advanced statistics tools</li>
</ul>
<h3>Hidden Risk ⚠️</h3>
<p>Students often underestimate <strong>Behavioral Finance</strong>, but it is one of the most powerful subjects for:</p>
<ul>
<li>Stock market careers</li>
<li>Investment strategy</li>
<li>Wealth management</li>
</ul>
<hr>
<h1>Semester 6: Strategy + FinTech + Industry Readiness</h1>
<h2>Courses Offered</h2>
<ul>
<li>Strategic Management</li>
<li>Business Tax</li>
<li>International Financial Management</li>
<li>Financial Technologies (FinTech)</li>
<li>Business Analytics</li>
<li>Research Project</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This final semester focuses on <strong>real industry application + decision-making</strong>.</p>
<p>You master:</p>
<ul>
<li>Corporate strategy</li>
<li>Tax planning</li>
<li>Global finance</li>
<li>FinTech innovations</li>
<li>Business analytics</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Tax compliance</li>
<li>Currency risk management</li>
<li>FinTech understanding</li>
<li>Advanced analytics</li>
<li>Strategic thinking</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>FinTech specialization</li>
<li>AI in finance</li>
<li>Banking standards (IFRS, AML, KYC)</li>
<li>Corporate finance strategy</li>
</ul>
<h3>Career Impact 💡</h3>
<p>This semester defines your final placement opportunities, especially in:</p>
<ul>
<li>FinTech companies</li>
<li>Consulting firms</li>
<li>Financial analytics roles</li>
</ul>' WHERE id = '298' AND MD5(`curriculum`) = '551b660b7a5015b5f37fc95501f6ae29';
-- organisation_courses.curriculum id 299 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'curriculum', id, `curriculum` FROM `organisation_courses` WHERE id = '299' AND MD5(`curriculum`) = 'a67f0a2ad07d1b26cd6e698bbb0306dd';
UPDATE `organisation_courses` SET `curriculum` = '<p>The marketing industry has completely transformed. Traditional advertising alone is no longer enough &mdash; companies now demand professionals who understand:</p>
<ul>
<li><strong>Digital marketing ecosystems</strong></li>
<li><strong>Consumer psychology and data analytics</strong></li>
<li><strong>AI-driven content and campaign optimization</strong></li>
</ul>
<p>This BBA program is designed to build <strong>end-to-end marketing expertise</strong>, starting from fundamentals and progressing to <strong>advanced digital, branding, and AI-based strategies</strong>.</p>
<p>👉 By the end of this course, you are not just a graduate&mdash;you become a <strong>job-ready marketing professional with practical skills</strong>.</p>
<hr>
<h1>Semester 1: Business Foundation + Communication + AI Introduction</h1>
<h2>Courses Offered</h2>
<ul>
<li>English</li>
<li>HRM and Organizational Behavior</li>
<li>Financial Accounting</li>
<li>Modern Business Environment</li>
<li>Essentials of Generative AI</li>
<li>Financial Literacy and Planning</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This semester builds your <strong>core business understanding and communication skills</strong>, which are essential for marketing success.</p>
<p>You start learning:</p>
<ul>
<li>How organizations function</li>
<li>How financial decisions affect marketing budgets</li>
<li>Basics of <strong>Generative AI (content, automation, productivity tools)</strong></li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Professional writing (ads, emails, content)</li>
<li>Business environment analysis</li>
<li>Budgeting (important for campaign planning)</li>
<li>ESG awareness (important for brand positioning)</li>
<li>Prompt engineering (AI marketing skill)</li>
<li>Investment basics (understanding ROI mindset)</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Business communication</li>
<li>Emotional intelligence</li>
<li>Conflict management</li>
<li>Excel BI tools</li>
</ul>
<h3>Expert Insight ⚠️</h3>
<p>Marketing is heavily communication-driven. Students who ignore writing and communication skills struggle later in:</p>
<ul>
<li>Content marketing</li>
<li>Advertising</li>
<li>Brand management</li>
</ul>
<hr>
<h1>Semester 2: Business Ecosystem + Data &amp; Analytics Entry</h1>
<h2>Courses Offered</h2>
<ul>
<li>Business Regulatory Framework</li>
<li>Financial Markets and Instruments</li>
<li>Business Management</li>
<li>Business Economics</li>
<li>Communicative English</li>
<li>Quantitative Techniques for Business</li>
</ul>
<h2>What You Actually Learn</h2>
<p>You begin understanding:</p>
<ul>
<li>Market structures</li>
<li>Economic behavior</li>
<li>Data-driven decision-making</li>
</ul>
<p>This is your <strong>entry point into marketing analytics</strong>.</p>
<h2>Skills You Develop</h2>
<ul>
<li>Data analysis</li>
<li>Demand forecasting</li>
<li>Market research</li>
<li>Risk analysis</li>
<li>Strategic planning</li>
<li>Decision-making models</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Power BI (high-demand tool)</li>
<li>Algorithmic thinking</li>
<li>Scrum (project management)</li>
<li>Economic analytics</li>
</ul>
<h3>Hidden Advantage 💡</h3>
<p>Students who master <strong>data analysis early</strong> outperform others in:</p>
<ul>
<li>Digital marketing roles</li>
<li>Performance marketing</li>
<li>Growth hacking</li>
</ul>
<hr>
<h1>Semester 3: Core Marketing + Finance + Consumer Psychology</h1>
<h2>Courses Offered</h2>
<ul>
<li>Managerial Finance</li>
<li>Marketing Management</li>
<li>Business Ethics and Negotiation Skills</li>
<li>Indian Knowledge System</li>
<li>Research Methodology</li>
<li>Environmental Science</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This is where <strong>real marketing begins</strong>.</p>
<p>You learn:</p>
<ul>
<li>Consumer behavior</li>
<li>Market segmentation</li>
<li>Pricing strategies</li>
<li>Financial impact of marketing decisions</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Financial modeling (budget allocation)</li>
<li>Consumer psychology</li>
<li>Pricing strategy</li>
<li>Market segmentation</li>
<li>Hypothesis testing</li>
<li>Negotiation and conflict resolution</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Data-driven decision making</li>
<li>Excel statistics</li>
<li>Process improvement</li>
<li>Environmental risk awareness</li>
</ul>
<h3>Critical Insight ⚠️</h3>
<p>Students often ignore finance in marketing. This is a mistake.</p>
<p>👉 Marketing without financial understanding leads to:</p>
<ul>
<li>Poor ROI campaigns</li>
<li>Ineffective budget usage</li>
</ul>
<hr>
<h1>Semester 4: Advanced Marketing + Digital &amp; Global Exposure</h1>
<h2>Courses Offered</h2>
<ul>
<li>Entrepreneurship</li>
<li>Operations Management</li>
<li>Consumer Behavior</li>
<li>Services Marketing</li>
<li>Digital Business Management</li>
<li>International Business</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This semester focuses on:</p>
<ul>
<li>Digital platforms</li>
<li>Service-based marketing</li>
<li>Global business strategies</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Business model creation</li>
<li>Customer experience management</li>
<li>E-commerce strategies</li>
<li>International marketing</li>
<li>Process optimization</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Conversion rate optimization</li>
<li>Neuromarketing</li>
<li>Graphic design tools</li>
<li>Startup fundamentals</li>
</ul>
<h3>Strategic Insight 💡</h3>
<p>This semester prepares you for:</p>
<ul>
<li>Startup roles</li>
<li>Digital marketing agencies</li>
<li>International brand strategies</li>
</ul>
<hr>
<h1>Semester 5: Specialization in Digital Marketing + Branding + AI</h1>
<h2>Courses Offered</h2>
<ul>
<li>Indian Constitution</li>
<li>Content Marketing and Storytelling</li>
<li>Advertising and Sales Promotion</li>
<li>Brand Strategy and Management</li>
<li>Digital Marketing and E-Commerce</li>
<li>Artificial Intelligence</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This is the <strong>core specialization phase</strong>.</p>
<p>You gain expertise in:</p>
<ul>
<li>Content creation and storytelling</li>
<li>Branding strategies</li>
<li>Digital campaigns</li>
<li>AI-driven marketing tools</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Digital marketing execution</li>
<li>Brand positioning</li>
<li>Campaign planning</li>
<li>Integrated marketing communication</li>
<li>AI in marketing</li>
<li>Sales promotion strategies</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Web design (WordPress)</li>
<li>Graphic design tools</li>
<li>Creative software skills</li>
</ul>
<h3>Hidden Risk ⚠️</h3>
<p>Students focus only on theory but ignore <strong>hands-on tools</strong> like:</p>
<ul>
<li>Website building</li>
<li>Ad campaign tools</li>
</ul>
<p>👉 This reduces employability significantly.</p>
<hr>
<h1>Semester 6: Strategy + Analytics + Industry Readiness</h1>
<h2>Courses Offered</h2>
<ul>
<li>Strategic Management</li>
<li>Business Tax</li>
<li>Retail Marketing</li>
<li>International Marketing</li>
<li>Business Analytics</li>
<li>Research Project</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This final semester prepares you for <strong>real-world marketing roles</strong>.</p>
<p>You learn:</p>
<ul>
<li>Strategic decision-making</li>
<li>Retail and global marketing</li>
<li>Business analytics</li>
<li>Research-based problem solving</li>
</ul>
<h2>Skills You Develop</h2>
<ul>
<li>Competitive analysis</li>
<li>Business analytics</li>
<li>Retail strategy</li>
<li>Performance measurement</li>
<li>Applied research</li>
<li>Problem solving</li>
</ul>
<h2>Certifications Advantage</h2>
<ul>
<li>Social media marketing trends</li>
<li>UX research</li>
<li>Integrated marketing strategies</li>
</ul>' WHERE id = '299' AND MD5(`curriculum`) = 'a67f0a2ad07d1b26cd6e698bbb0306dd';
-- organisation_courses.curriculum id 300 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'curriculum', id, `curriculum` FROM `organisation_courses` WHERE id = '300' AND MD5(`curriculum`) = '2c717d7f8580557b72e14d553deb300d';
UPDATE `organisation_courses` SET `curriculum` = '<p>Human Resource Management is no longer limited to hiring and payroll. Modern HR roles demand:</p>
<ul>
<li><strong>People analytics and data-driven HR decisions</strong></li>
<li><strong>AI-based recruitment and workforce automation</strong></li>
<li><strong>Strategic workforce planning and global HR exposure</strong></li>
</ul>
<p>This program is designed to build a <strong>next-generation HR professional</strong> who understands both <strong>human behavior and technology</strong>.</p>
<p>👉 By the end of this course, you are prepared for <strong>corporate HR roles, HR analytics, and strategic management positions</strong>.</p>
<hr>
<h1>Semester 1: Foundation in Business + Communication + AI Basics</h1>
<h2>Courses Offered</h2>
<ul>
<li>English</li>
<li>HRM and Organizational Behavior</li>
<li>Financial Accounting</li>
<li>Modern Business Environment</li>
<li>Generative AI for Online Learners</li>
<li>Financial Literacy and Planning</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This semester builds your <strong>foundation in HR concepts and communication skills</strong>, which are critical for working with people.</p>
<p>You learn:</p>
<ul>
<li>Organizational behavior and employee psychology</li>
<li>Business environment fundamentals</li>
<li>Basics of AI tools used in HR (resume screening, automation)</li>
</ul>
<hr>
<h2>Skills You Develop</h2>
<ul>
<li>Professional writing (emails, HR communication)</li>
<li>Human capital management basics</li>
<li>Financial reporting understanding</li>
<li>Budgeting (important for HR cost planning)</li>
<li>ESG awareness (important for HR policies)</li>
<li>Prompt engineering (AI skill)</li>
<li>Investment and financial awareness</li>
</ul>
<hr>
<h2>Certifications Advantage</h2>
<ul>
<li>Business communication</li>
<li>Emotional intelligence</li>
<li>Conflict management</li>
<li>Excel BI tools</li>
</ul>
<h3>Expert Insight ⚠️</h3>
<p>HR is a <strong>people-centric role</strong>, so communication and emotional intelligence learned here directly impact:</p>
<ul>
<li>Interview performance</li>
<li>Workplace interactions</li>
</ul>
<hr>
<h1>Semester 2: Business Environment + Data &amp; Decision-Making</h1>
<h2>Courses Offered</h2>
<ul>
<li>Business Regulatory Framework</li>
<li>Financial Markets and Instruments</li>
<li>Business Management</li>
<li>Business Economics</li>
<li>Communicative English</li>
<li>Quantitative Techniques for Business</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This semester introduces:</p>
<ul>
<li>Legal and regulatory frameworks</li>
<li>Business operations</li>
<li>Data-based decision-making</li>
</ul>
<hr>
<h2>Skills You Develop</h2>
<ul>
<li>Business law and compliance</li>
<li>Data analysis and forecasting</li>
<li>Risk analysis</li>
<li>Strategic planning</li>
<li>Decision-making models</li>
</ul>
<hr>
<h2>Certifications Advantage</h2>
<ul>
<li>Power BI (critical for HR analytics)</li>
<li>Algorithmic and data analysis tools</li>
<li>Scrum (project management)</li>
</ul>
<h3>Hidden Advantage 💡</h3>
<p>HR professionals with <strong>data analysis skills</strong> are highly in demand for:</p>
<ul>
<li>HR analytics roles</li>
<li>Workforce planning</li>
<li>Talent strategy</li>
</ul>
<hr>
<h1>Semester 3: Core Business + HR + Research Skills</h1>
<h2>Courses Offered</h2>
<ul>
<li>Managerial Finance</li>
<li>Marketing Management</li>
<li>Business Ethics and Negotiation Skills</li>
<li>Indian Knowledge System</li>
<li>Research Methodology</li>
<li>Environmental Science</li>
</ul>
<h2>What You Actually Learn</h2>
<p>You begin developing <strong>analytical and strategic thinking skills</strong>.</p>
<p>You learn:</p>
<ul>
<li>Financial decision-making</li>
<li>Consumer and employee behavior</li>
<li>Research and analysis methods</li>
</ul>
<hr>
<h2>Skills You Develop</h2>
<ul>
<li>Financial modeling basics</li>
<li>Market and employee behavior analysis</li>
<li>Negotiation and conflict resolution</li>
<li>Ethical decision-making</li>
<li>Cultural intelligence</li>
</ul>
<hr>
<h2>Certifications Advantage</h2>
<ul>
<li>HR digital transformation</li>
<li>Data-driven decision making</li>
<li>Excel statistics</li>
<li>Leadership and ethics</li>
</ul>
<h3>Critical Insight ⚠️</h3>
<p>HR decisions must be backed by <strong>data and research</strong>, not just intuition. This semester builds that capability.</p>
<hr>
<h1>Semester 4: Core HR Specialization + Workforce Management</h1>
<h2>Courses Offered</h2>
<ul>
<li>Entrepreneurship</li>
<li>Operations Management</li>
<li>Workforce Planning</li>
<li>Training and Development</li>
<li>Digital Business Management</li>
<li>International Business</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This is the <strong>core HR specialization phase</strong>.</p>
<p>You learn:</p>
<ul>
<li>Workforce planning and forecasting</li>
<li>Employee training and development</li>
<li>Global HR practices</li>
<li>Business operations</li>
</ul>
<hr>
<h2>Skills You Develop</h2>
<ul>
<li>Workforce forecasting models</li>
<li>Training needs analysis</li>
<li>Learning &amp; development program design</li>
<li>HR metrics and analytics</li>
<li>Process optimization</li>
<li>Global HR exposure</li>
</ul>
<hr>
<h2>Certifications Advantage</h2>
<ul>
<li>Recruitment tools (LinkedIn Recruiter)</li>
<li>Hiring strategies</li>
<li>Employer branding</li>
<li>Startup and HR operations</li>
</ul>
<h3>Strategic Insight 💡</h3>
<p>This semester prepares you for:</p>
<ul>
<li>HR executive roles</li>
<li>Talent acquisition</li>
<li>Learning &amp; development careers</li>
</ul>
<hr>
<h1>Semester 5: Advanced HR + Strategy + AI Integration</h1>
<h2>Courses Offered</h2>
<ul>
<li>Indian Constitution</li>
<li>Cost and Management Accounting</li>
<li>Strategic HR</li>
<li>International HR</li>
<li>Digital Marketing and E-Commerce</li>
<li>Artificial Intelligence</li>
</ul>
<h2>What You Actually Learn</h2>
<p>You move into <strong>strategic HR roles and global exposure</strong>.</p>
<p>You learn:</p>
<ul>
<li>Strategic workforce planning</li>
<li>International HR management</li>
<li>AI in HR decision-making</li>
<li>Cost and budgeting in HR</li>
</ul>
<hr>
<h2>Skills You Develop</h2>
<ul>
<li>Strategic HR planning</li>
<li>HR policy design</li>
<li>Global staffing</li>
<li>AI-based decision support</li>
<li>Compliance and legal awareness</li>
</ul>
<hr>
<h2>Certifications Advantage</h2>
<ul>
<li>Leadership ethics</li>
<li>Corporate governance</li>
<li>Workforce planning frameworks</li>
<li>AI in business strategy</li>
</ul>
<h3>Hidden Risk ⚠️</h3>
<p>Ignoring <strong>AI in HR</strong> is a major mistake.</p>
<p>👉 Modern HR uses AI for:</p>
<ul>
<li>Resume screening</li>
<li>Employee performance tracking</li>
<li>Predictive hiring</li>
</ul>
<hr>
<h1>Semester 6: HR Analytics + Compensation + Industry Readiness</h1>
<h2>Courses Offered</h2>
<ul>
<li>Strategic Management</li>
<li>Business Tax</li>
<li>HR Analytics</li>
<li>Compensation and Compliance Management</li>
<li>Business Analytics</li>
<li>Research Project</li>
</ul>
<h2>What You Actually Learn</h2>
<p>This final semester prepares you for <strong>advanced HR and corporate roles</strong>.</p>
<p>You learn:</p>
<ul>
<li>HR analytics and predictive modeling</li>
<li>Payroll and compensation systems</li>
<li>Corporate strategy</li>
<li>Tax planning</li>
</ul>
<hr>
<h2>Skills You Develop</h2>
<ul>
<li>HR data analysis</li>
<li>Predictive analytics</li>
<li>Compensation structure design</li>
<li>Payroll processing</li>
<li>Corporate strategy</li>
<li>Research skills</li>
</ul>
<hr>
<h2>Certifications Advantage</h2>
<ul>
<li>People analytics</li>
<li>Payroll systems</li>
<li>HR software tools</li>
<li>Professional HR certification prep</li>
</ul>
<h3>Career Impact 💡</h3>
<p>This semester directly prepares you for:</p>
<ul>
<li>HR analyst roles</li>
<li>Compensation and benefits specialist</li>
<li>HR business partner roles</li>
</ul>
<hr>
<h1>Tools You Will Master (High-Demand HR Tools)</h1>
<ul>
<li>Excel &amp; Advanced Analytics</li>
<li>Power BI</li>
<li>HR analytics tools</li>
<li>AI tools for HR automation</li>
<li>Recruitment platforms (LinkedIn Recruiter)</li>
</ul>' WHERE id = '300' AND MD5(`curriculum`) = '2c717d7f8580557b72e14d553deb300d';
-- organisation_courses.eligibility id 188 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'eligibility', id, `eligibility` FROM `organisation_courses` WHERE id = '188' AND MD5(`eligibility`) = 'e22c692feb86aef807164f9e7c47202a';
UPDATE `organisation_courses` SET `eligibility` = '<h3>Admission Eligibility for MBA (Online Mode)</h3>
<p>Admission to the Online Master of Business Administration (MBA) program is designed for graduates who already possess a strong academic foundation and are looking to advance into leadership, managerial, or entrepreneurial roles. The eligibility framework ensures that students entering the program can effectively handle advanced business concepts, analytical decision-making, and professional-level coursework.</p>
<p>To be eligible, a candidate must have successfully completed a <strong>Bachelor&rsquo;s degree of minimum three years duration</strong> from a recognized university or institution. The degree can be in any discipline, including commerce, science, arts, management, or professional streams, as long as it is duly recognized by a statutory authority.</p>
<h3>Minimum Academic Performance Requirement</h3>
<p>Academic performance plays a key role in determining eligibility for the MBA program. Candidates must meet the following minimum marks criteria in their qualifying graduation:</p>
<ul>
<li><strong>General Category:</strong> Minimum <strong>50% marks</strong> in graduation</li>
<li><strong>Reserved Category:</strong> Minimum <strong>45% marks</strong> in graduation</li>
</ul>
<p>This relaxation for reserved categories is provided to ensure inclusive access to higher education while maintaining academic standards required for postgraduate business studies.</p>
<h3>Eligibility for Working Professionals</h3>
<p>The program also supports working professionals who aim to upgrade their managerial skills while continuing their careers. Candidates who possess a minimum of <strong>2 years of relevant work experience</strong> are encouraged to apply and may receive additional consideration during the admission process.</p>
<p>Such applicants are advised to directly contact the admissions department for guidance regarding eligibility validation, documentation, and program suitability.</p>
<p>📩 <strong>Admission Support Contact:</strong> <a rel="noopener">admissions@onlineuu.in</a></p>
<h3>Important Academic Understanding (What Students Must Know)</h3>
<p>Many applicants underestimate how critical the graduation percentage requirement is in MBA admissions. Even though the eligibility criteria may seem straightforward, institutions often evaluate applications holistically. This means that academic scores, work experience, and career intent together shape the final admission outcome.</p>
<p>Students should also understand that:</p>
<ul>
<li>A qualifying bachelor&rsquo;s degree must be from a recognized university; unapproved or unaccredited programs may lead to rejection.</li>
<li>Percentage calculation should be accurate and officially verified; rounding errors or incomplete mark sheets can delay admission.</li>
<li>Work experience must be properly documented with valid proof such as appointment letters or experience certificates.</li>
</ul>
<h3>Common Mistakes Applicants Should Avoid</h3>
<p>To ensure smooth admission processing, candidates should avoid the following mistakes:</p>
<ul>
<li>Submitting incomplete graduation documents or provisional certificates without final proof</li>
<li>Misreporting percentage scores or failing to meet minimum eligibility thresholds</li>
<li>Assuming work experience alone guarantees admission without meeting academic criteria</li>
<li>Delaying communication with the admission department for clarification on eligibility doubts</li>
</ul>
<p>Such errors often lead to application rejection or unnecessary delays in the admission process.</p>
<h3>Why This Eligibility Structure Matters</h3>
<p>The eligibility criteria are not just formal requirements&mdash;they ensure that students entering the MBA program are academically prepared and professionally aligned. A structured intake system helps maintain the quality of learning, peer interaction, and overall academic environment, especially in an online education format where self-discipline and conceptual clarity are essential.</p>' WHERE id = '188' AND MD5(`eligibility`) = 'e22c692feb86aef807164f9e7c47202a';
-- organisation_courses.eligibility id 296 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'eligibility', id, `eligibility` FROM `organisation_courses` WHERE id = '296' AND MD5(`eligibility`) = '9b95083158da3d1418b85f6be91df9c1';
UPDATE `organisation_courses` SET `eligibility` = '<h1>1. Program-Level Eligibility Breakdown</h1>
<h2>A. Eligibility for Undergraduate Commerce Programs (Reference)</h2>
<p>For entry-level programs like B.Com:</p>
<ul>
<li>Must have passed <strong>10+2 (Class 12) from a recognized board</strong></li>
<li>Students <strong>appearing for Class 12 are also eligible to apply</strong></li>
<li><strong>NIOS (National Institute of Open Schooling) students are eligible</strong>, provided their qualification is recognized</li>
</ul>
<hr>
<h3>Why This Matters</h3>
<p>This clarification helps students understand the <strong>difference between UG and PG eligibility</strong>, avoiding application mistakes.</p>
<hr>
<h2>B. Eligibility for M.Com (Postgraduate Program)</h2>
<h3>Core Requirement</h3>
<ul>
<li>Must have a <strong>Bachelor&rsquo;s degree from a recognized university</strong></li>
</ul>
<hr>
<h3>Preferred Academic Background</h3>
<p>Although multiple streams are accepted, preference is usually given to:</p>
<ul>
<li>B.Com (Bachelor of Commerce)</li>
<li>BBA (Bachelor of Business Administration)</li>
<li>BA (Economics)</li>
<li>BSc (Mathematics/Statistics)</li>
</ul>
<hr>
<h3>Minimum Marks Requirement</h3>
<div>
<div>
<table>
<thead>
<tr>
<th>Category</th>
<th>Minimum Aggregate Marks</th>
</tr>
</thead>
<tbody>
<tr>
<td>General Category</td>
<td>50%</td>
</tr>
<tr>
<td>Reserved Categories</td>
<td>45%</td>
</tr>
</tbody>
</table>
</div>
</div>
<hr>
<h3>Why Minimum Marks Are Important</h3>
<p>Minimum marks ensure that students:</p>
<ul>
<li>Have a strong academic foundation</li>
<li>Can handle advanced subjects like financial modeling and taxation</li>
<li>Are prepared for analytical coursework</li>
</ul>
<hr>
<h1>2. Eligibility for Final Year Students</h1>
<p>Students who are currently in the <strong>final year of their bachelor&rsquo;s degree</strong> are also eligible.</p>
<h3>Conditions:</h3>
<ul>
<li>Admission is granted on a <strong>provisional basis</strong></li>
<li>Final admission is confirmed after submission of final results</li>
</ul>
<hr>
<h3>Advantage</h3>
<ul>
<li>Early admission opportunity</li>
<li>No need to wait for results</li>
<li>Better planning for postgraduate studies</li>
</ul>
<hr>
<h1>3. Stream Flexibility: Who Can Apply?</h1>
<p>M.Com offers flexibility, but your background impacts your learning curve.</p>
<h3>Eligible Candidates:</h3>
<ul>
<li>Commerce graduates (most preferred)</li>
<li>Management students (BBA)</li>
<li>Economics students</li>
<li>Other graduates (subject to university guidelines)</li>
</ul>
<hr>
<h3>Important Insight</h3>
<p>Students from non-commerce backgrounds may face challenges in:</p>
<ul>
<li>Accounting fundamentals</li>
<li>Financial reporting</li>
<li>Taxation concepts</li>
</ul>
<p>👉 Such students should prepare in advance to avoid academic difficulty.</p>
<hr>
<h1>4. NIOS Eligibility</h1>
<p>Students who completed education through <strong>NIOS (National Institute of Open Schooling)</strong> are eligible.</p>
<h3>Conditions:</h3>
<ul>
<li>Qualification must be recognized</li>
<li>Proper documentation must be provided</li>
</ul>' WHERE id = '296' AND MD5(`eligibility`) = '9b95083158da3d1418b85f6be91df9c1';
-- organisation_courses.eligibility id 297 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'eligibility', id, `eligibility` FROM `organisation_courses` WHERE id = '297' AND MD5(`eligibility`) = 'cc6d14b85bdb88225f7525f3b2b58797';
UPDATE `organisation_courses` SET `eligibility` = '<h1>1. Program-Level Eligibility Clarification</h1>
<h2>A. For Undergraduate Commerce Programs (Reference Understanding)</h2>
<ul>
<li>Must have passed <strong>10+2 (Class 12) from a recognized board</strong></li>
<li>Students <strong>appearing for Class 12 are also eligible to apply</strong></li>
<li><strong>NIOS board candidates are eligible</strong>, provided the qualification is recognized</li>
</ul>
<p>👉 This applies only to <strong>UG programs like B.Com</strong>, not M.Com.</p>
<hr>
<h2>B. Eligibility for M.Com (ACCA Integrated)</h2>
<h3>Core Requirement</h3>
<ul>
<li>Must have a <strong>Bachelor&rsquo;s degree from a recognized university</strong></li>
</ul>
<hr>
<h3>Preferred Academic Background</h3>
<p>While multiple streams are accepted, preference is generally given to:</p>
<ul>
<li>B.Com (Bachelor of Commerce)</li>
<li>BBA (Bachelor of Business Administration)</li>
<li>BA (Economics)</li>
<li>BSc (Mathematics/Statistics)</li>
</ul>
<hr>
<h3>Minimum Marks Requirement</h3>
<div>
<div>
<table>
<thead>
<tr>
<th>Category</th>
<th>Minimum Marks</th>
</tr>
</thead>
<tbody>
<tr>
<td>General Category</td>
<td>50% aggregate</td>
</tr>
<tr>
<td>Reserved Categories</td>
<td>45% aggregate</td>
</tr>
</tbody>
</table>
</div>
</div>
<hr>
<h3>Why Graduation is Mandatory</h3>
<p>M.Com (ACCA integrated) involves:</p>
<ul>
<li>Advanced accounting concepts</li>
<li>Financial reporting (aligned with global standards)</li>
<li>Audit and taxation</li>
<li>Corporate finance and analytics</li>
</ul>
<p>👉 Without a bachelor&rsquo;s foundation, students may struggle with these advanced subjects.</p>
<hr>
<h1>2. Eligibility for Final Year Students</h1>
<p>Students who are <strong>appearing for their final year of graduation</strong> are also eligible.</p>
<h3>Conditions:</h3>
<ul>
<li>Admission is granted on a <strong>provisional basis</strong></li>
<li>Final confirmation requires submission of final results</li>
</ul>
<hr>
<h3>Advantage</h3>
<ul>
<li>Early admission opportunity</li>
<li>No academic gap after graduation</li>
<li>Better planning for ACCA pathway</li>
</ul>
<hr>
<h1>3. Stream Flexibility: Who Can Apply?</h1>
<p>M.Com (ACCA) is flexible but academically demanding.</p>
<h3>Eligible Candidates:</h3>
<ul>
<li>Commerce graduates (most preferred)</li>
<li>Management students (BBA)</li>
<li>Economics students</li>
<li>Other graduates (subject to university rules)</li>
</ul>
<hr>
<h3>Important Insight</h3>
<p>Students from non-commerce backgrounds may need to:</p>
<ul>
<li>Strengthen accounting fundamentals</li>
<li>Learn financial reporting basics</li>
<li>Prepare for ACCA-level concepts</li>
</ul>
<p>⚠️ <strong>Common Mistake:</strong><br>Assuming ACCA integration is easy without accounting background.</p>
<hr>
<h1>4. NIOS Eligibility</h1>
<p>Students from <strong>NIOS (National Institute of Open Schooling)</strong> are eligible.</p>
<h3>Conditions:</h3>
<ul>
<li>Qualification must be recognized</li>
<li>Required documents must be submitted during admission</li>
</ul>
<hr>
<h1>5. ACCA-Specific Eligibility Consideration</h1>
<p>Although basic eligibility is graduation, ACCA integration requires:</p>
<ul>
<li>Strong numerical and analytical ability</li>
<li>Interest in global finance and accounting</li>
<li>Commitment to clearing professional-level exams</li>
</ul>' WHERE id = '297' AND MD5(`eligibility`) = 'cc6d14b85bdb88225f7525f3b2b58797';
-- organisation_courses.eligibility id 298 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'eligibility', id, `eligibility` FROM `organisation_courses` WHERE id = '298' AND MD5(`eligibility`) = 'a63345063a6a7a3e869a9833dcffa9a2';
UPDATE `organisation_courses` SET `eligibility` = '<h1>What is the Basic Eligibility for BBA Admission?</h1>
<p>To apply for a BBA program, students must meet the following <strong>core academic requirement</strong>:</p>
<ul>
<li>Must have <strong>passed or be appearing for Class 12 (10+2)</strong> from a recognized board</li>
<li>Some programs may also accept <strong>graduates (Bachelor&rsquo;s degree holders)</strong> for lateral or specialized entry</li>
</ul>
<p>This makes BBA one of the most <strong>accessible and flexible undergraduate management programs</strong> in India.</p>
<hr>
<h1>Detailed BBA Eligibility Criteria (Explained Clearly)</h1>
<h2>Academic Qualification Requirement</h2>
<p>Students must fulfill at least one of the following:</p>
<ul>
<li>Successfully completed <strong>10+2 (Class 12)</strong> from a recognized board</li>
<li>Students <strong>appearing for Class 12</strong> are also eligible to apply</li>
<li>In some cases, candidates with a <strong>Bachelor&rsquo;s degree</strong> can apply for advanced or second-degree BBA programs</li>
</ul>
<h3>Accepted Boards</h3>
<ul>
<li>CBSE</li>
<li>ICSE</li>
<li>State Boards</li>
<li><strong>NIOS (National Institute of Open Schooling)</strong> &ndash; Fully eligible</li>
</ul>
<p>👉 This ensures that students from both traditional and open schooling backgrounds have equal opportunities.</p>
<hr>
<h2>Minimum Marks Requirement</h2>
<p>While the exact requirement may vary across universities, the general guideline is:</p>
<ul>
<li>Minimum <strong>45%&ndash;60% aggregate marks</strong> in Class 12</li>
</ul>
<h3>Important Insight 💡</h3>
<ul>
<li>Tier-1 universities may demand <strong>higher cut-offs (60%+)</strong></li>
<li>Online or flexible programs may have <strong>relaxed criteria</strong></li>
</ul>
<hr>
<h2>Stream Eligibility (Who Can Apply?)</h2>
<p>One of the biggest advantages of BBA is that it is <strong>stream-independent</strong>.</p>
<p>Students from all streams can apply:</p>
<ul>
<li>Commerce students (most common)</li>
<li>Science students</li>
<li>Arts/Humanities students</li>
</ul>
<h3>Strategic Advantage</h3>
<p>Non-commerce students often gain <strong>strong business exposure</strong>, making BBA a powerful career switch option.</p>
<hr>
<h2>Age Limit Criteria</h2>
<ul>
<li>Most universities <strong>do not have a strict age limit</strong></li>
<li>Some institutions may prefer candidates between <strong>17&ndash;25 years</strong>, but this is not mandatory</li>
</ul>
<hr>
<h2>Entrance Exam Requirement (If Applicable)</h2>
<p>Depending on the university, admission may be:</p>
<h3>Merit-Based</h3>
<ul>
<li>Based on Class 12 marks</li>
</ul>
<h3>Entrance-Based</h3>
<ul>
<li>University-level entrance tests</li>
<li>National-level exams (in top colleges)</li>
</ul>
<h3>Key Insight ⚠️</h3>
<p>Many students assume entrance exams are mandatory &mdash; this is not always true, especially for:</p>
<ul>
<li>Online BBA programs</li>
<li>Private universities</li>
</ul>
<hr>
<h1>Eligibility for Different Types of BBA Programs</h1>
<h2>Regular BBA (After 12th)</h2>
<ul>
<li>10+2 pass or appearing for Class 12</li>
<li>Minimum marks as per university</li>
</ul>
<h2>Online / Distance BBA</h2>
<ul>
<li>10+2 pass (flexible criteria)</li>
<li>No entrance exam in most cases</li>
</ul>
<h2>Lateral Entry / Advanced BBA</h2>
<ul>
<li>Requires a <strong>Bachelor&rsquo;s degree or diploma</strong> (varies by program)</li>
</ul>
<hr>
<h1>Hidden Eligibility Factors Students Often Miss</h1>
<h2>Document Verification</h2>
<p>Even if you meet eligibility, admission can be rejected if:</p>
<ul>
<li>Documents are incorrect</li>
<li>Marksheets are not verified</li>
<li>Details mismatch</li>
</ul>
<h2>English Proficiency</h2>
<p>Some universities expect:</p>
<ul>
<li>Basic English communication skills</li>
<li>Especially for presentations and assignments</li>
</ul>
<h2>Subject Requirements</h2>
<ul>
<li>No compulsory subjects required (unlike B.Com or B.Tech)</li>
<li>However, basic math or business understanding is helpful</li>
</ul>' WHERE id = '298' AND MD5(`eligibility`) = 'a63345063a6a7a3e869a9833dcffa9a2';
-- organisation_courses.eligibility id 299 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'eligibility', id, `eligibility` FROM `organisation_courses` WHERE id = '299' AND MD5(`eligibility`) = '7c47c8847cb983004522aa5e89945030';
UPDATE `organisation_courses` SET `eligibility` = '<p>To apply for a BBA program, students must meet a <strong>simple but important academic requirement</strong>:</p>
<ul>
<li>Must have <strong>passed or be appearing for Class 12 (10+2)</strong> from a recognized board</li>
<li>In some cases, candidates with a <strong>Bachelor&rsquo;s degree</strong> may also apply (depending on program type or advanced entry options)</li>
</ul>
<p>👉 This flexibility makes BBA one of the <strong>most accessible and student-friendly business degrees</strong>.</p>
<hr>
<h1>Detailed Eligibility Criteria Explained</h1>
<h2>Academic Qualification (Core Requirement)</h2>
<p>Students must satisfy one of the following:</p>
<ul>
<li>Completed <strong>10+2 (Class 12)</strong> from a recognized board</li>
<li>Students <strong>appearing for Class 12</strong> are also eligible to apply</li>
<li>Candidates with a <strong>Bachelor&rsquo;s degree</strong> can apply for certain advanced or additional BBA pathways</li>
</ul>
<hr>
<h2>Accepted Boards (Including Open Schooling)</h2>
<p>Eligible boards include:</p>
<ul>
<li>CBSE</li>
<li>ICSE</li>
<li>State Boards</li>
<li><strong>NIOS (National Institute of Open Schooling)</strong></li>
</ul>
<p>👉 This ensures that students from <strong>both regular and open education systems</strong> can apply without restriction.</p>
<hr>
<h2>Minimum Marks Requirement</h2>
<p>Although it varies across institutions, general eligibility includes:</p>
<ul>
<li>Minimum <strong>45%&ndash;60% aggregate marks in Class 12</strong></li>
</ul>
<h3>Important Insight 💡</h3>
<ul>
<li>Top-tier universities may require <strong>60% or above</strong></li>
<li>Online or flexible programs may accept <strong>lower percentages</strong></li>
</ul>
<p>👉 Always check specific university cut-offs before applying.</p>
<hr>
<h2>Stream Eligibility (Who Can Apply?)</h2>
<p>BBA is a <strong>stream-independent course</strong>, which means:</p>
<ul>
<li>Commerce students&nbsp;</li>
<li>Science students&nbsp;</li>
<li>Arts/Humanities students&nbsp;</li>
</ul>
<h3>Strategic Insight&nbsp;</h3>
<p>Students from non-commerce backgrounds benefit by:</p>
<ul>
<li>Gaining business exposure early</li>
<li>Building diverse career opportunities</li>
</ul>
<hr>
<h2>Age Limit Criteria</h2>
<ul>
<li>Most universities <strong>do not impose a strict age limit</strong></li>
<li>Some may prefer candidates in the <strong>17&ndash;25 years range</strong>, but this is not mandatory</li>
</ul>
<hr>
<h2>Entrance Exam Requirement</h2>
<p>Admission to BBA programs can be:</p>
<h3>Merit-Based Admission</h3>
<ul>
<li>Based on Class 12 marks</li>
</ul>
<h3>Entrance-Based Admission</h3>
<ul>
<li>University-level entrance tests</li>
<li>National-level exams (in top institutions)</li>
</ul>
<h3>Key Insight ⚠️</h3>
<p>Many students assume entrance exams are compulsory &mdash; this is <strong>not always true</strong>, especially for:</p>
<ul>
<li>Online BBA programs</li>
<li>Private universities</li>
</ul>
<hr>
<h1>Eligibility Based on Program Type</h1>
<h2>Regular BBA (After 12th)</h2>
<ul>
<li>10+2 pass or appearing for Class 12</li>
<li>Minimum marks as required</li>
</ul>
<h2>Online / Distance BBA</h2>
<ul>
<li>10+2 pass</li>
<li>Flexible eligibility criteria</li>
<li>Usually no entrance exam</li>
</ul>
<h2>Advanced / Lateral Entry BBA</h2>
<ul>
<li>Requires a <strong>Bachelor&rsquo;s degree or diploma</strong> (varies by program)</li>
</ul>' WHERE id = '299' AND MD5(`eligibility`) = '7c47c8847cb983004522aa5e89945030';
-- organisation_courses.fees_structure id 298 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'fees_structure', id, `fees_structure` FROM `organisation_courses` WHERE id = '298' AND MD5(`fees_structure`) = '5ee4fd90ee15c9274b3b89e38183ce72';
UPDATE `organisation_courses` SET `fees_structure` = '<p>Understanding the <strong>full cost of a BBA program</strong> is critical before taking admission. Many students only look at tuition fees and ignore additional charges, which can impact the total investment significantly. Below is a <strong>transparent, student-friendly breakdown</strong> of the complete fee structure.</p>
<hr>
<h1>Total BBA Fees Overview</h1>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Component</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td><strong>Total Program Fee</strong></td>
<td>₹1,35,000</td>
</tr>
<tr>
<td><strong>Duration</strong></td>
<td>3 Years</td>
</tr>
<tr>
<td><strong>Mode</strong></td>
<td>Flexible (Semester / Yearly / One-Time)</td>
</tr>
</tbody>
</table>
</div>
</div>
<hr>
<h1>Payment Options (Flexible Fee Plans)</h1>
<p>Students can choose a payment mode based on financial convenience:</p>
<div>
<div>
<table>
<thead>
<tr>
<th>Payment Mode</th>
<th>Amount</th>
<th>Explanation</th>
</tr>
</thead>
<tbody>
<tr>
<td><strong>Yearly Payment</strong></td>
<td>₹45,000 per year</td>
<td>Pay once every academic year</td>
</tr>
<tr>
<td><strong>Semester-wise Payment</strong></td>
<td>₹22,500 per semester</td>
<td>Lower upfront cost, ideal for budgeting</td>
</tr>
<tr>
<td><strong>One-Time Payment</strong></td>
<td>₹1,35,000</td>
<td>Full payment at once (sometimes eligible for discounts in some universities)</td>
</tr>
</tbody>
</table>
</div>
</div>
<h3>EMI Option Available</h3>
<ul>
<li>Students can opt for EMI plans to reduce financial burden</li>
<li>Ideal for students who want to avoid large upfront payments</li>
</ul>
<hr>
<h1>Additional Fees (Very Important &ndash; Often Ignored)</h1>
<h2>For Students in India</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Type</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td><strong>Registration Fee (One-Time)</strong></td>
<td>₹2,500</td>
</tr>
<tr>
<td><strong>Examination Fee</strong></td>
<td>₹3,000 per year</td>
</tr>
</tbody>
</table>
</div>
</div>
<h3>Total Extra Cost (India Students)</h3>
<ul>
<li>Registration: ₹2,500</li>
<li>Examination (3 years): ₹9,000</li>
<li><strong>Total Additional Cost: ₹11,500</strong></li>
</ul>
<p>👉 <strong>Actual Total Investment: ₹1,46,500</strong></p>
<hr>
<h2>For SAARC Students</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Type</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td>Registration Fee</td>
<td>₹11,250</td>
</tr>
<tr>
<td>Examination Fee</td>
<td>₹3,750 per year</td>
</tr>
</tbody>
</table>
</div>
</div>
<hr>
<h2>For International Students</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Type</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td>Registration Fee</td>
<td>$150 (One-Time)</td>
</tr>
<tr>
<td>Examination Fee</td>
<td>$50 per year</td>
</tr>
</tbody>
</table>
</div>
</div>' WHERE id = '298' AND MD5(`fees_structure`) = '5ee4fd90ee15c9274b3b89e38183ce72';
-- organisation_courses.fees_structure id 299 (has emoji)
INSERT INTO backup_ai_clean_2026_11_27 (tbl, col, row_id, old_value) SELECT 'organisation_courses', 'fees_structure', id, `fees_structure` FROM `organisation_courses` WHERE id = '299' AND MD5(`fees_structure`) = '2b12e351b21137a401b79a53fb2605f6';
UPDATE `organisation_courses` SET `fees_structure` = '<p>Understanding the <strong>actual cost of a BBA program</strong> is essential before taking admission. Many students only consider tuition fees, but a smart decision requires evaluating <strong>complete financial investment, flexibility, and return on investment (ROI)</strong>.</p>
<h2>Core Fee Structure</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Component</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td><strong>Total Program Fee</strong></td>
<td>₹1,35,000</td>
</tr>
<tr>
<td><strong>Course Duration</strong></td>
<td>3 Years</td>
</tr>
<tr>
<td><strong>Payment Flexibility</strong></td>
<td>Semester / Yearly / One-Time</td>
</tr>
<tr>
<td><strong>EMI Option</strong></td>
<td>Available</td>
</tr>
</tbody>
</table>
</div>
</div>
<hr>
<h1>Flexible Payment Options (Choose Based on Your Budget)</h1>
<p>One of the biggest advantages of this BBA program is <strong>flexible payment planning</strong>, allowing students from different financial backgrounds to enroll comfortably.</p>
<h2>Payment Plans Breakdown</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Payment Mode</th>
<th>Amount</th>
<th>Best For</th>
</tr>
</thead>
<tbody>
<tr>
<td><strong>Semester-wise</strong></td>
<td>₹22,500 per semester</td>
<td>Students who prefer low upfront cost</td>
</tr>
<tr>
<td><strong>Yearly Payment</strong></td>
<td>₹45,000 per year</td>
<td>Balanced payment structure</td>
</tr>
<tr>
<td><strong>One-Time Payment</strong></td>
<td>₹1,35,000</td>
<td>Students who want to complete payment at once</td>
</tr>
</tbody>
</table>
</div>
</div>
<hr>
<h2>EMI Option (Zero Financial Pressure Strategy)</h2>
<ul>
<li>EMI plans allow you to pay in <strong>monthly installments</strong></li>
<li>In many cases, <strong>0% interest financing</strong> is available</li>
<li>Ideal for students who want to:
<ul>
<li>Manage cash flow</li>
<li>Invest in additional certifications or tools</li>
</ul>
</li>
</ul>
<h3>Expert Insight 💡</h3>
<p>Choosing EMI is not a disadvantage if used smartly. It allows you to:</p>
<ul>
<li>Preserve cash for skill-building</li>
<li>Invest in certifications that improve job outcomes</li>
</ul>
<hr>
<h1>Additional Fees (Critical Cost Component Most Students Ignore)</h1>
<h2>For Students in India</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Type</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td><strong>Registration Fee (One-Time)</strong></td>
<td>₹2,500</td>
</tr>
<tr>
<td><strong>Examination Fee</strong></td>
<td>₹3,000 per year</td>
</tr>
</tbody>
</table>
</div>
</div>
<h3>Total Additional Cost (India)</h3>
<ul>
<li>Registration Fee: ₹2,500</li>
<li>Examination Fee (3 years): ₹9,000</li>
</ul>
<p>👉 <strong>Total Extra Cost: ₹11,500</strong></p>
<p>👉 <strong>Actual Total Investment: ₹1,46,500</strong></p>
<hr>
<h2>For SAARC Students</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Type</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td>Registration Fee</td>
<td>₹11,250</td>
</tr>
<tr>
<td>Examination Fee</td>
<td>₹3,750 per year</td>
</tr>
</tbody>
</table>
</div>
</div>
<hr>
<h2>For International Students</h2>
<div>
<div>
<table>
<thead>
<tr>
<th>Fee Type</th>
<th>Amount</th>
</tr>
</thead>
<tbody>
<tr>
<td>Registration Fee</td>
<td>$150 (One-Time)</td>
</tr>
<tr>
<td>Examination Fee</td>
<td>$50 per year</td>
</tr>
</tbody>
</table>
</div>
</div>' WHERE id = '299' AND MD5(`fees_structure`) = '2b12e351b21137a401b79a53fb2605f6';
