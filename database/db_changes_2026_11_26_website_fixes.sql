-- 26 Nov 2026: corrected official websites. The old addresses (mostly from UGC's list) are dead, time out or fail; each new one was opened and its title checked.
-- Changes a row only if it still has the old (or no) address, so manual edits in the CRM are kept. Safe to import twice.
SET NAMES utf8mb4;
UPDATE organisations SET official_website = 'https://srmus.ac.in/' WHERE slug = 'srm-university' AND (official_website IS NULL OR TRIM(official_website) = '');
UPDATE organisations SET official_website = 'https://jadavpuruniversity.in/' WHERE slug = 'jadavpur-university' AND (official_website = 'https://www.jadavpuruniversity.in/' OR official_website = 'https://www.jadavpuruniversity.in');
UPDATE organisations SET official_website = 'https://www.keralauniversity.ac.in/' WHERE slug = 'university-of-kerala' AND (official_website = 'http://www.keralauniversity.edu/' OR official_website = 'http://www.keralauniversity.edu');
UPDATE organisations SET official_website = 'https://www.kgmu.org/' WHERE slug = 'king-georges-medical-university' AND (official_website = 'http://www.kgmcindia.edu/' OR official_website = 'http://www.kgmcindia.edu');
UPDATE organisations SET official_website = 'https://mu.ac.in/' WHERE slug = 'university-of-mumbai' AND (official_website = 'http://www.mu.ac.in/' OR official_website = 'http://www.mu.ac.in');
UPDATE organisations SET official_website = 'https://snu.edu.in/home/' WHERE slug = 'shiv-nadar-university' AND (official_website IS NULL OR TRIM(official_website) = '');
UPDATE organisations SET official_website = 'https://bangaloreuniversity.karnataka.gov.in/' WHERE slug = 'bangalore-university' AND (official_website = 'https://eng.bangaloreuniversity.ac.in/' OR official_website = 'https://eng.bangaloreuniversity.ac.in');
UPDATE organisations SET official_website = 'https://sbvu.ac.in/' WHERE slug = 'sri-balaji-vidyapeeth' AND (official_website = 'http://www.sbvu.ac.in/' OR official_website = 'http://www.sbvu.ac.in');
UPDATE organisations SET official_website = 'https://www.tiss.ac.in/' WHERE slug = 'tata-institute-of-social-sciences' AND (official_website = 'https://www.tiss.edu/' OR official_website = 'https://www.tiss.edu');
UPDATE organisations SET official_website = 'https://www.cup.edu.in/' WHERE slug = 'central-university-of-punjab' AND (official_website = 'http://www.cup.ac.in/' OR official_website = 'http://www.cup.ac.in');
UPDATE organisations SET official_website = 'https://vmmc-sjh.mohfw.gov.in/' WHERE slug = 'vardhman-mahavir-medical-college-safdarjung-hospital' AND (official_website = 'http://www.vmmc-sjh.nic.in/' OR official_website = 'http://www.vmmc-sjh.nic.in');
