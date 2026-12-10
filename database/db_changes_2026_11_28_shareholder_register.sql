-- 28 Nov 2026: shareholder & director register on accounting parties (CRM > Accounting > Shareholders & Directors).
-- Dividends are split by shares held; director salary only goes to people marked as directors.
-- Safe to run more than once (MariaDB: ADD COLUMN IF NOT EXISTS).

ALTER TABLE `parties`
    ADD COLUMN IF NOT EXISTS `shares_held` DECIMAL(15,2) NULL DEFAULT NULL AFTER `is_employee`,
    ADD COLUMN IF NOT EXISTS `share_class` VARCHAR(20) NULL DEFAULT NULL AFTER `shares_held`,
    ADD COLUMN IF NOT EXISTS `is_director` TINYINT(1) NOT NULL DEFAULT 0 AFTER `share_class`,
    ADD COLUMN IF NOT EXISTS `din` VARCHAR(20) NULL DEFAULT NULL AFTER `is_director`;
