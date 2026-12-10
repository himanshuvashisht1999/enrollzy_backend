-- University logos round 4 (14 Nov 2026): MICA, NIT Andhra Pradesh, IIULER from their own websites (media/research/logos_r3/out_4.json,
-- media/logos_from_list.php). Upload the 3 files in media/upload_logos_r4/public/media/universities FIRST. Empty logo_url only. Safe to import twice.
SET NAMES utf8mb4;
UPDATE organisations SET logo_url = 'media/universities/logo_757_9cf333e2.png', updated_at = NOW() WHERE slug = 'india-international-university-of-legal-education-and-research' AND TRIM(COALESCE(logo_url, '')) = '';
UPDATE organisations SET logo_url = 'media/universities/logo_581_071e0a5b.png', updated_at = NOW() WHERE slug = 'mica' AND TRIM(COALESCE(logo_url, '')) = '';
UPDATE organisations SET logo_url = 'media/universities/logo_636_709733b7.png', updated_at = NOW() WHERE slug = 'national-institute-of-technology-andhra-pradesh' AND TRIM(COALESCE(logo_url, '')) = '';
