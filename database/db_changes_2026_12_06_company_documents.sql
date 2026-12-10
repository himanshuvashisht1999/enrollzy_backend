-- 6 Dec 2026 (owner): "make a separate module of documentation where we can keep soft copies of all the documents including all
-- the minutes of meeting etc". CRM > Company Documents: every company document (incorporation, registers, declarations, ROC/MCA,
-- GST, income tax, bank, contracts, licences, insurance ...) and every meeting (board, AGM/EGM) with its notice, agenda, minutes,
-- attendance and resolutions. Files on the CRM's private disk; each view / download / change is logged.
-- Permissions (module "Company Documents"): company-documents-browse / -add / -edit / -delete. Admin + super admin have them all;
-- other staff only when a role is given them in CRM > Roles.
-- Import BEFORE uploading the CRM files of 6 Dec (company documents). Safe to run again.

CREATE TABLE IF NOT EXISTS `company_document_categories` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `slug` varchar(140) NOT NULL,
  `icon` varchar(40) DEFAULT NULL,
  `hint` varchar(255) DEFAULT NULL,
  `is_meeting` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` int(11) NOT NULL DEFAULT 100,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_document_categories_slug_unique` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `company_documents` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `category_id` bigint(20) unsigned NOT NULL,
  `title` varchar(255) NOT NULL,
  `doc_date` date DEFAULT NULL,
  `reference_no` varchar(120) DEFAULT NULL,
  `issued_by` varchar(190) DEFAULT NULL,
  `valid_until` date DEFAULT NULL,
  `remind_days` int(11) NOT NULL DEFAULT 30,
  `tags` varchar(255) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `meeting_type` varchar(20) DEFAULT NULL,
  `meeting_no` varchar(60) DEFAULT NULL,
  `meeting_venue` varchar(190) DEFAULT NULL,
  `attendees` text DEFAULT NULL,
  `agenda` text DEFAULT NULL,
  `decisions` text DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `updated_by` bigint(20) unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_documents_category_index` (`category_id`),
  KEY `company_documents_date_index` (`doc_date`),
  KEY `company_documents_valid_until_index` (`valid_until`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `company_document_files` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `document_id` bigint(20) unsigned NOT NULL,
  `kind` varchar(30) NOT NULL DEFAULT 'document',
  `path` varchar(255) NOT NULL,
  `original_name` varchar(190) NOT NULL,
  `mime` varchar(120) DEFAULT NULL,
  `size` bigint(20) unsigned NOT NULL DEFAULT 0,
  `uploaded_by` bigint(20) unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_document_files_document_index` (`document_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `company_document_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `document_id` bigint(20) unsigned NOT NULL,
  `file_id` bigint(20) unsigned DEFAULT NULL,
  `admin_id` bigint(20) unsigned DEFAULT NULL,
  `action` varchar(30) NOT NULL,
  `detail` varchar(255) DEFAULT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_document_logs_document_index` (`document_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- starting categories (more can be added on the page); skipped when the slug is already there
INSERT INTO `company_document_categories` (`name`, `slug`, `icon`, `hint`, `is_meeting`, `sort_order`, `created_at`, `updated_at`)
SELECT c.name, c.slug, c.icon, c.hint, c.is_meeting, c.sort_order, NOW(), NOW() FROM (
  SELECT 'Incorporation & Constitution' AS name, 'incorporation' AS slug, 'fa-landmark' AS icon, 'Certificate of incorporation, MOA, AOA, company PAN / TAN, CIN' AS hint, 0 AS is_meeting, 10 AS sort_order
  UNION ALL SELECT 'Board Meetings', 'board-meetings', 'fa-users', 'Notice, agenda, minutes, attendance of each board meeting', 1, 20
  UNION ALL SELECT 'General Meetings (AGM / EGM)', 'general-meetings', 'fa-people-group', 'Notice, minutes, attendance of shareholder meetings', 1, 30
  UNION ALL SELECT 'Resolutions', 'resolutions', 'fa-gavel', 'Board and shareholder resolutions, circular resolutions', 0, 40
  UNION ALL SELECT 'Declarations & Disclosures', 'declarations', 'fa-file-signature', 'Director declarations (loans not borrowed, MBP-1, DIR-8), consents', 0, 50
  UNION ALL SELECT 'Statutory Registers', 'registers', 'fa-book', 'Registers of members, directors, loans, charges, share transfers', 0, 60
  UNION ALL SELECT 'ROC / MCA Filings', 'roc-filings', 'fa-building-columns', 'AOC-4, MGT-7, DPT-3, DIR-3 KYC, PAS-3, INC-20A and their challans', 0, 70
  UNION ALL SELECT 'GST', 'gst', 'fa-receipt', 'GST registration certificate, returns, notices', 0, 80
  UNION ALL SELECT 'Income Tax & TDS', 'income-tax', 'fa-file-invoice', 'ITR, TDS returns and certificates, notices', 0, 90
  UNION ALL SELECT 'Bank & Finance', 'bank-finance', 'fa-university', 'Account opening papers, loan papers, bank letters, statements', 0, 100
  UNION ALL SELECT 'Contracts & Agreements', 'contracts', 'fa-handshake', 'Vendor, service, rent and other contracts (university MOUs stay in Agreements & MOUs)', 0, 110
  UNION ALL SELECT 'Office & Property', 'office-property', 'fa-building', 'Rent agreement, NOC, electricity and utility papers', 0, 120
  UNION ALL SELECT 'Licences & Registrations', 'licences', 'fa-certificate', 'Udyam / MSME, Shops & Establishment, Startup India, trademark', 0, 130
  UNION ALL SELECT 'HR & Policies', 'hr-policies', 'fa-id-badge', 'Company policies, offer letter formats, staff agreements', 0, 140
  UNION ALL SELECT 'Insurance', 'insurance', 'fa-shield-halved', 'Policies and renewals', 0, 150
  UNION ALL SELECT 'Other', 'other', 'fa-folder', 'Anything that fits nowhere else', 0, 900
) AS c
WHERE NOT EXISTS (SELECT 1 FROM `company_document_categories` x WHERE x.slug = c.slug);

INSERT INTO `permissions` (`name`, `module_title`, `guard_name`, `created_at`, `updated_at`)
SELECT p.name, 'Company Documents', 'admin', NOW(), NOW() FROM (
  SELECT 'company-documents-browse' AS name UNION ALL SELECT 'company-documents-add'
  UNION ALL SELECT 'company-documents-edit' UNION ALL SELECT 'company-documents-delete'
) AS p
WHERE NOT EXISTS (SELECT 1 FROM `permissions` x WHERE x.name = p.name AND x.guard_name = 'admin');

INSERT INTO `migrations` (`migration`, `batch`)
SELECT m.`migration`, m.`batch` FROM (
    SELECT '2026_12_06_100000_company_documents' AS `migration`, COALESCE(MAX(`batch`), 0) + 1 AS `batch` FROM `migrations`
) AS m
WHERE NOT EXISTS (SELECT 1 FROM `migrations` WHERE `migration` = '2026_12_06_100000_company_documents');

DELETE FROM `cache` WHERE `key` LIKE '%spatie.permission.cache%';

-- check: tables_ok 4, categories_ok 16 (or more), permissions_ok 4
SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('company_document_categories', 'company_documents', 'company_document_files', 'company_document_logs')) AS tables_ok,
       (SELECT COUNT(*) FROM `company_document_categories`) AS categories_ok,
       (SELECT COUNT(*) FROM `permissions` WHERE `name` LIKE 'company-documents-%') AS permissions_ok;
