-- University logos, round 2 (12 Nov 2026): 14 logos taken from the universities' own websites, cleaned to a 512 px square,
-- each checked by eye. Sets logo_url only where it is empty. Safe to import twice.
-- Import AFTER uploading the image files (folder upload_logos_r2/public/media/universities/ into the CRM's public/media/universities/).
SET NAMES utf8mb4;
-- Indian Institute of Technology Bombay (https://www.iitb.ac.in/sites/default/files/IITBLogo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_561_1e98d433.png' WHERE slug = 'indian-institute-of-technology-bombay' AND TRIM(COALESCE(logo_url, '')) = '';
-- Loyola Institute of Business Administration (https://www.liba.edu/logo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_577_1e412db9.png' WHERE slug = 'loyola-institute-of-business-administration' AND TRIM(COALESCE(logo_url, '')) = '';
-- Dr B R Ambedkar National Institute of Technology, Jalandhar (https://www.nitj.ac.in/public/assets/images/logo_250.png)
UPDATE organisations SET logo_url = 'media/universities/logo_609_d3a3f798.png' WHERE slug = 'dr-b-r-ambedkar-national-institute-of-technology-jalandhar' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Sonepat (https://iiitsonepat.ac.in/assets/college_logo-DvepcBhd.jpg)
UPDATE organisations SET logo_url = 'media/universities/logo_641_042c13ac.png' WHERE slug = 'indian-institute-of-information-technology-sonepat' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Una (https://www.iiitu.ac.in/Indian_Institute_of_Information_Technology,_Una_logo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_642_ad8ddbcc.png' WHERE slug = 'indian-institute-of-information-technology-una' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Nagpur (https://iiitn.ac.in/assets/logo-VnXGAucH.png)
UPDATE organisations SET logo_url = 'media/universities/logo_655_ce91cc82.png' WHERE slug = 'indian-institute-of-information-technology-nagpur' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Pune (https://iiitp.ac.in/Logo/iiitp_logo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_656_9e3c431b.png' WHERE slug = 'indian-institute-of-information-technology-pune' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Bhopal (https://iiitbhopal.ac.in/../../assets/websiteRef/img/logo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_658_f86b9a76.png' WHERE slug = 'indian-institute-of-information-technology-bhopal' AND TRIM(COALESCE(logo_url, '')) = '';
-- Puducherry Technological University (https://ptuniv.edu.in/assets/images/ptu-logo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_678_b8f17111.png' WHERE slug = 'puducherry-technological-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Technology Ropar (https://www.iitrpr.ac.in/img/logos/logo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_719_9f28b262.png' WHERE slug = 'indian-institute-of-technology-ropar' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Technology Jammu (https://www.iitjammu.ac.in/images/logo_without_name.png)
UPDATE organisations SET logo_url = 'media/universities/logo_722_11dd0fab.png' WHERE slug = 'indian-institute-of-technology-jammu' AND TRIM(COALESCE(logo_url, '')) = '';
-- The National University of Advanced Legal Studies (https://storage.googleapis.com/ai-studio-bucket-566929620660-us-west1/services/new-nuals-kochi-portal/img/Nuals%20Logo.png)
UPDATE organisations SET logo_url = 'media/universities/logo_743_6925608d.png' WHERE slug = 'the-national-university-of-advanced-legal-studies' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Law University Tripura (https://nlutripura.ac.in/wp-content/uploads/nlut-performance/d8a242663913c3bb.webp)
UPDATE organisations SET logo_url = 'media/universities/logo_755_465e4275.png' WHERE slug = 'national-law-university-tripura' AND TRIM(COALESCE(logo_url, '')) = '';
-- VIT-AP University (https://vitap.ac.in/_next/image?url=%2Fassets%2Fimages%2Flogos%2Fvitapnewlogo.png&w=640&q=75)
UPDATE organisations SET logo_url = 'media/universities/logo_792_0b63fdd6.png' WHERE slug = 'vit-ap-university' AND TRIM(COALESCE(logo_url, '')) = '';
SELECT COUNT(*) AS universities_without_logo FROM organisations WHERE organisation_type_id = 1 AND status = 1 AND TRIM(COALESCE(logo_url, '')) = '';
