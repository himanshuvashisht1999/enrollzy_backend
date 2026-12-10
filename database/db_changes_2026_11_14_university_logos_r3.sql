-- University logos, round 3 (13 Nov 2026): 58 logos found on the universities' own websites and viewed one by one, cleaned to a 512 px
-- square (logos with white parts on a dark tile). Sets logo_url only where it is empty. Safe to import twice.
-- Import AFTER uploading the image files (folder upload_logos_r3/public/media/universities/ into the CRM's public/media/universities/).
SET NAMES utf8mb4;
-- BML Munjal University
UPDATE organisations SET logo_url = 'media/universities/logo_536_4b91c5b5.png' WHERE slug = 'bml-munjal-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- Central University of Jharkhand
UPDATE organisations SET logo_url = 'media/universities/logo_694_37728c14.png' WHERE slug = 'central-university-of-jharkhand' AND TRIM(COALESCE(logo_url, '')) = '';
-- Dr. A.P.J. Abdul Kalam Technical University
UPDATE organisations SET logo_url = 'media/universities/logo_710_9b69b033.png' WHERE slug = 'dr-apj-abdul-kalam-technical-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- Dr. Ram Manohar Lohiya National Law University
UPDATE organisations SET logo_url = 'media/universities/logo_740_967ec08b.png' WHERE slug = 'dr-ram-manohar-lohiya-national-law-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- Dr. Shyama Prasad Mukherjee International Institute of Information Technology Naya Raipur
UPDATE organisations SET logo_url = 'media/universities/logo_674_fbb2e5b9.png' WHERE slug = 'dr-shyama-prasad-mukherjee-international-institute-of-information-technology-naya-raipur' AND TRIM(COALESCE(logo_url, '')) = '';
-- Footwear Design & Development Institute
UPDATE organisations SET logo_url = 'media/universities/logo_768_840c0497.png' WHERE slug = 'footwear-design-development-institute' AND TRIM(COALESCE(logo_url, '')) = '';
-- Gati Shakti Vishwavidyalaya
UPDATE organisations SET logo_url = 'media/universities/logo_693_fe719326.png' WHERE slug = 'gati-shakti-vishwavidyalaya' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Foreign Trade
UPDATE organisations SET logo_url = 'media/universities/logo_541_cf4a64c0.png' WHERE slug = 'indian-institute-of-foreign-trade' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Handloom Technology Salem
UPDATE organisations SET logo_url = 'media/universities/logo_692_bc99a781.png' WHERE slug = 'indian-institute-of-handloom-technology-salem' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Handloom Technology Varanasi
UPDATE organisations SET logo_url = 'media/universities/logo_683_8369c513.png' WHERE slug = 'indian-institute-of-handloom-technology-varanasi' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Agartala
UPDATE organisations SET logo_url = 'media/universities/logo_660_b5c6dc8c.png' WHERE slug = 'indian-institute-of-information-technology-agartala' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Bhagalpur
UPDATE organisations SET logo_url = 'media/universities/logo_657_36ef56b0.png' WHERE slug = 'indian-institute-of-information-technology-bhagalpur' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Guwahati
UPDATE organisations SET logo_url = 'media/universities/logo_639_8671344e.png' WHERE slug = 'indian-institute-of-information-technology-guwahati' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Kalyani
UPDATE organisations SET logo_url = 'media/universities/logo_640_a709715a.png' WHERE slug = 'indian-institute-of-information-technology-kalyani' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Surat
UPDATE organisations SET logo_url = 'media/universities/logo_659_f4084af7.png' WHERE slug = 'indian-institute-of-information-technology-surat' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Information Technology Vadodara
UPDATE organisations SET logo_url = 'media/universities/logo_644_e79cc864.png' WHERE slug = 'indian-institute-of-information-technology-vadodara' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Management Raipur
UPDATE organisations SET logo_url = 'media/universities/logo_552_cec032c3.png' WHERE slug = 'indian-institute-of-management-raipur' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Management Ranchi
UPDATE organisations SET logo_url = 'media/universities/logo_553_18e84735.png' WHERE slug = 'indian-institute-of-management-ranchi' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Management Rohtak
UPDATE organisations SET logo_url = 'media/universities/logo_554_aee11c3b.png' WHERE slug = 'indian-institute-of-management-rohtak' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Management Sambalpur
UPDATE organisations SET logo_url = 'media/universities/logo_555_7c2e3918.png' WHERE slug = 'indian-institute-of-management-sambalpur' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Management Shillong
UPDATE organisations SET logo_url = 'media/universities/logo_556_b9a515a4.png' WHERE slug = 'indian-institute-of-management-shillong' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Management Visakhapatnam
UPDATE organisations SET logo_url = 'media/universities/logo_560_53e829e8.png' WHERE slug = 'indian-institute-of-management-visakhapatnam' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Technology Jodhpur
UPDATE organisations SET logo_url = 'media/universities/logo_564_cb685b50.png' WHERE slug = 'indian-institute-of-technology-jodhpur' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Technology Kanpur
UPDATE organisations SET logo_url = 'media/universities/logo_565_89f555c0.png' WHERE slug = 'indian-institute-of-technology-kanpur' AND TRIM(COALESCE(logo_url, '')) = '';
-- Indian Institute of Technology Roorkee
UPDATE organisations SET logo_url = 'media/universities/logo_568_d72c3e96.png' WHERE slug = 'indian-institute-of-technology-roorkee' AND TRIM(COALESCE(logo_url, '')) = '';
-- International Management Institute, Bhubaneswar
UPDATE organisations SET logo_url = 'media/universities/logo_569_c09a657b.png' WHERE slug = 'international-management-institute-bhubaneswar' AND TRIM(COALESCE(logo_url, '')) = '';
-- International Management Institute, New Delhi
UPDATE organisations SET logo_url = 'media/universities/logo_571_9b5757df.png' WHERE slug = 'international-management-institute-new-delhi' AND TRIM(COALESCE(logo_url, '')) = '';
-- Jagannath University
UPDATE organisations SET logo_url = 'media/universities/logo_238_19b881d6.png' WHERE slug = 'jagannath-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- Maharashtra National Law University, Chhatrapati Sambhajinagar
UPDATE organisations SET logo_url = 'media/universities/logo_751_9db34ab4.png' WHERE slug = 'maharashtra-national-law-university-chhatrapati-sambhajinagar' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Advanced Manufacturing Technology Ranchi
UPDATE organisations SET logo_url = 'media/universities/logo_669_39ae398f.png' WHERE slug = 'national-institute-of-advanced-manufacturing-technology-ranchi' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Agricultural Extension Management
UPDATE organisations SET logo_url = 'media/universities/logo_578_5f6cdc56.png' WHERE slug = 'national-institute-of-agricultural-extension-management' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Design, Ahmedabad
UPDATE organisations SET logo_url = 'media/universities/logo_769_68369da8.png' WHERE slug = 'national-institute-of-design-ahmedabad' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Design, Andhra Pradesh
UPDATE organisations SET logo_url = 'media/universities/logo_770_37ca51d0.png' WHERE slug = 'national-institute-of-design-andhra-pradesh' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Agartala
UPDATE organisations SET logo_url = 'media/universities/logo_703_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-agartala' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Aizawl
UPDATE organisations SET logo_url = 'media/universities/logo_704_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-aizawl' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Ajmer
UPDATE organisations SET logo_url = 'media/universities/logo_697_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-ajmer' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Aurangabad
UPDATE organisations SET logo_url = 'media/universities/logo_668_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-aurangabad' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Calicut
UPDATE organisations SET logo_url = 'media/universities/logo_706_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-calicut' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Gorakhpur
UPDATE organisations SET logo_url = 'media/universities/logo_698_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-gorakhpur' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Imphal
UPDATE organisations SET logo_url = 'media/universities/logo_705_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-imphal' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Kohima
UPDATE organisations SET logo_url = 'media/universities/logo_707_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-kohima' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Patna
UPDATE organisations SET logo_url = 'media/universities/logo_696_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-patna' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Ropar
UPDATE organisations SET logo_url = 'media/universities/logo_695_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-ropar' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Electronics and Information Technology Srinagar
UPDATE organisations SET logo_url = 'media/universities/logo_708_149ada42.png' WHERE slug = 'national-institute-of-electronics-and-information-technology-srinagar' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Food Technology Entrepreneurship and Management Kundli
UPDATE organisations SET logo_url = 'media/universities/logo_680_4e4e1dc6.png' WHERE slug = 'national-institute-of-food-technology-entrepreneurship-and-management-kundli' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Technical Teachers Training and Research Bhopal
UPDATE organisations SET logo_url = 'media/universities/logo_701_05fbea06.png' WHERE slug = 'national-institute-of-technical-teachers-training-and-research-bhopal' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Technology Durgapur
UPDATE organisations SET logo_url = 'media/universities/logo_615_ce465f40.png' WHERE slug = 'national-institute-of-technology-durgapur' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Technology Puducherry
UPDATE organisations SET logo_url = 'media/universities/logo_622_bf875428.png' WHERE slug = 'national-institute-of-technology-puducherry' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Technology Raipur
UPDATE organisations SET logo_url = 'media/universities/logo_623_ecc5cae4.png' WHERE slug = 'national-institute-of-technology-raipur' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Institute of Technology Srinagar
UPDATE organisations SET logo_url = 'media/universities/logo_632_3c51463b.png' WHERE slug = 'national-institute-of-technology-srinagar' AND TRIM(COALESCE(logo_url, '')) = '';
-- National Law University and Judicial Academy, Assam
UPDATE organisations SET logo_url = 'media/universities/logo_746_b9b3ff77.png' WHERE slug = 'national-law-university-and-judicial-academy-assam' AND TRIM(COALESCE(logo_url, '')) = '';
-- North-Eastern Hill University
UPDATE organisations SET logo_url = 'media/universities/logo_686_22b751ce.png' WHERE slug = 'north-eastern-hill-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- Rajiv Gandhi National University of Law
UPDATE organisations SET logo_url = 'media/universities/logo_741_ef328a49.png' WHERE slug = 'rajiv-gandhi-national-university-of-law' AND TRIM(COALESCE(logo_url, '')) = '';
-- School of Planning and Architecture Bhopal
UPDATE organisations SET logo_url = 'media/universities/logo_670_2dd5b800.png' WHERE slug = 'school-of-planning-and-architecture-bhopal' AND TRIM(COALESCE(logo_url, '')) = '';
-- School of Planning and Architecture Vijayawada
UPDATE organisations SET logo_url = 'media/universities/logo_672_f759c252.png' WHERE slug = 'school-of-planning-and-architecture-vijayawada' AND TRIM(COALESCE(logo_url, '')) = '';
-- Tamil Nadu National Law University
UPDATE organisations SET logo_url = 'media/universities/logo_748_b68cf782.png' WHERE slug = 'tamil-nadu-national-law-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- VIT Bhopal University
UPDATE organisations SET logo_url = 'media/universities/logo_793_40cbd542.png' WHERE slug = 'vit-bhopal-university' AND TRIM(COALESCE(logo_url, '')) = '';
-- XLRI – Xavier School of Management
UPDATE organisations SET logo_url = 'media/universities/logo_596_7357f426.png' WHERE slug = 'xlri-xavier-school-of-management' AND TRIM(COALESCE(logo_url, '')) = '';
SELECT COUNT(*) AS universities_without_logo FROM organisations WHERE organisation_type_id = 1 AND status = 1 AND TRIM(COALESCE(logo_url, '')) = '';
