-- Enrollzy: programmes linked to a course page of another degree (12 Nov 2026)
-- 21 programmes relinked to the right course page, 305 renamed to their course page's name, 189 text fields that
-- described the other programme emptied. Each changed row is copied to backup_programme_links_2026_11_12 first.
-- Safe to import twice: every UPDATE checks the row still has its old course (and name).

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS backup_programme_links_2026_11_12 AS SELECT id, organisation_id, slug, academic_unit_name, course_id, program_level_id, stream_offered_id, discipline_id, eligibility, curriculum, career_prospects, admission_process, fees_structure, placement_details, fees, total_fees, duration, entrance_exam_ids, student_strength, NOW() AS saved_at FROM organisation_courses WHERE 1 = 0;

START TRANSACTION;
SET @o66 = (SELECT id FROM organisations WHERE slug = 'chandigarh-university');
SET @o69 = (SELECT id FROM organisations WHERE slug = 'lovely-professional-university');
SET @o70 = (SELECT id FROM organisations WHERE slug = 'dy-patil-university-pune');
SET @o72 = (SELECT id FROM organisations WHERE slug = 'vignan-university');
SET @o74 = (SELECT id FROM organisations WHERE slug = 'amity-university');
SET @o75 = (SELECT id FROM organisations WHERE slug = 'amrita-vishwa-vidyapeetham');
SET @o77 = (SELECT id FROM organisations WHERE slug = 'andhra-university');
SET @o78 = (SELECT id FROM organisations WHERE slug = 'sharda-university');
SET @o79 = (SELECT id FROM organisations WHERE slug = 'vivekananda-global-university');
SET @o80 = (SELECT id FROM organisations WHERE slug = 'parul-university');
SET @o81 = (SELECT id FROM organisations WHERE slug = 'nmims-deemed-to-be-university');
SET @o82 = (SELECT id FROM organisations WHERE slug = 'galgotiya-university');
SET @o93 = (SELECT id FROM organisations WHERE slug = 'christt');
SET @o94 = (SELECT id FROM organisations WHERE slug = 'alliance-university');
SET @o239 = (SELECT id FROM organisations WHERE slug = 'ajeenkya-dy-patil-university');
SET @c53 = (SELECT id FROM courses WHERE slug = 'ba-in-journalism-and-mass-communication');
SET @c54 = (SELECT id FROM courses WHERE slug = 'ba-llb-hons');
SET @c55 = (SELECT id FROM courses WHERE slug = 'bachelor-of-hotel-management');
SET @c73 = (SELECT id FROM courses WHERE slug = 'mtech-in-structural-engineering');
SET @c76 = (SELECT id FROM courses WHERE slug = 'master-of-business-administration');
SET @c90 = (SELECT id FROM courses WHERE slug = 'b-tech-aerospace');
SET @c93 = (SELECT id FROM courses WHERE slug = 'b-tech-electronics-engineering-vlsi-design-and-technology');
SET @c96 = (SELECT id FROM courses WHERE slug = 'ba-sociology-hons');
SET @c103 = (SELECT id FROM courses WHERE slug = 'ma-in-sociology');
SET @c108 = (SELECT id FROM courses WHERE slug = 'bsc-in-microbiology');
SET @c116 = (SELECT id FROM courses WHERE slug = 'bba-llb-hons');
SET @c130 = (SELECT id FROM courses WHERE slug = 'bba-with-business-analytics');
SET @c134 = (SELECT id FROM courses WHERE slug = 'bba-in-finance');
SET @c171 = (SELECT id FROM courses WHERE slug = 'mtech-in-biomedical-engineering');
SET @c179 = (SELECT id FROM courses WHERE slug = 'bsc-in-geology');
SET @c183 = (SELECT id FROM courses WHERE slug = 'bsc-hons-biotechnology');
SET @c190 = (SELECT id FROM courses WHERE slug = 'bsc-hons-microbiology');
SET @c209 = (SELECT id FROM courses WHERE slug = 'bca-bachelor-of-computer-applications');
SET @c210 = (SELECT id FROM courses WHERE slug = 'bcom-hons');
SET @c212 = (SELECT id FROM courses WHERE slug = 'executive-mba');
SET @c235 = (SELECT id FROM courses WHERE slug = 'ma-history');
SET @c420 = (SELECT id FROM courses WHERE slug = 'bsc-hons-statistics-data-science');
SET @c421 = (SELECT id FROM courses WHERE slug = 'ba-hons-international-relations');
SET @c434 = (SELECT id FROM courses WHERE slug = 'bsc-health-information-management');
SET @c437 = (SELECT id FROM courses WHERE slug = 'bachelor-of-ayurvedic-medicine-surgery');
SET @c442 = (SELECT id FROM courses WHERE slug = 'bachelor-of-pharmacy-practice-p');
SET @c463 = (SELECT id FROM courses WHERE slug = 'btech-in-data-science');
SET @c467 = (SELECT id FROM courses WHERE slug = 'b-tech-electrical-and-electronics-engineering');
SET @c489 = (SELECT id FROM courses WHERE slug = 'mpt-obstetrics-and-gynaecology');
SET @c518 = (SELECT id FROM courses WHERE slug = 'economics');
SET @c537 = (SELECT id FROM courses WHERE slug = 'd-pharm');
SET @c582 = (SELECT id FROM courses WHERE slug = 'b-tech-biomedical-engineering');
SET @c588 = (SELECT id FROM courses WHERE slug = 'b-tech-food-technology');
SET @c603 = (SELECT id FROM courses WHERE slug = 'msc-physics-research');
SET @c616 = (SELECT id FROM courses WHERE slug = 'btech-in-mechatronics');
SET @c619 = (SELECT id FROM courses WHERE slug = 'msc-in-computer-science');
SET @c624 = (SELECT id FROM courses WHERE slug = 'b-des-interior-design');
SET @c641 = (SELECT id FROM courses WHERE slug = 'mtech-in-power-electronics');
SET @c649 = (SELECT id FROM courses WHERE slug = 'ms-obg');
SET @c653 = (SELECT id FROM courses WHERE slug = 'md-general-medicine');
SET @c670 = (SELECT id FROM courses WHERE slug = 'msc-artificial-intelligence');
SET @c699 = (SELECT id FROM courses WHERE slug = 'btech-mtech-computer-science-engineering-dual-degree');
SET @c729 = (SELECT id FROM courses WHERE slug = 'bcom-hons-with-certified-public-accountant');
SET @c735 = (SELECT id FROM courses WHERE slug = 'bsc-hons-animation-and-vfx-design');
SET @c758 = (SELECT id FROM courses WHERE slug = 'mtech-energy-and-environmental-management');
SET @c778 = (SELECT id FROM courses WHERE slug = 'mba-healthcare-management');
SET @c802 = (SELECT id FROM courses WHERE slug = 'mds-in-oral-medicine-and-radiology');
SET @c803 = (SELECT id FROM courses WHERE slug = 'mds-in-oral-pathology-and-microbiology');
SET @c804 = (SELECT id FROM courses WHERE slug = 'mds-in-orthodontics-and-dentofacial-orthopaedics');
SET @c824 = (SELECT id FROM courses WHERE slug = 'bcom-hons-international-finance');
SET @c861 = (SELECT id FROM courses WHERE slug = 'mtech-transportation-engineering');
SET @c865 = (SELECT id FROM courses WHERE slug = 'ba-hons-geography');
SET @c870 = (SELECT id FROM courses WHERE slug = 'ma-geography');
SET @c871 = (SELECT id FROM courses WHERE slug = 'bba-international-business');
SET @c914 = (SELECT id FROM courses WHERE slug = 'msc-chemistry-organic-inorganic-physical');
SET @c927 = (SELECT id FROM courses WHERE slug = 'mdes-interior-design');
SET @c933 = (SELECT id FROM courses WHERE slug = 'post-graduate-diploma-in-yogic-science-pgdysc');
SET @c951 = (SELECT id FROM courses WHERE slug = 'msc-nursing-psychiatric-nursing');
SET @c952 = (SELECT id FROM courses WHERE slug = 'msc-nursing-child-health-nursing');
SET @c955 = (SELECT id FROM courses WHERE slug = 'integrated-btech-mtech-aerospace-engineering');
SET @c991 = (SELECT id FROM courses WHERE slug = 'bachelor-of-social-work-bsw');
SET @c1030 = (SELECT id FROM courses WHERE slug = 'ma-education');
SET @c1034 = (SELECT id FROM courses WHERE slug = 'msc-agriculture-entomology');
SET @c1047 = (SELECT id FROM courses WHERE slug = 'mpharm-pharmaceutics');
SET @c1049 = (SELECT id FROM courses WHERE slug = 'bcom-hons-applied-finance-and-analytics');
SET @c1056 = (SELECT id FROM courses WHERE slug = 'btech-cse-computer-science-and-business-systems');
SET @c1064 = (SELECT id FROM courses WHERE slug = 'mpharm-industrial-pharmacy');
SET @c1065 = (SELECT id FROM courses WHERE slug = 'bsc-honshons-with-research-hotel-and-hospitality-management');
SET @c1072 = (SELECT id FROM courses WHERE slug = 'master-of-physiotherapy-musculoskeletal-science');
SET @c1109 = (SELECT id FROM courses WHERE slug = 'ma-defence-strategic-studies');
SET @c1142 = (SELECT id FROM courses WHERE slug = 'ma-anthropology');
SET @c1155 = (SELECT id FROM courses WHERE slug = 'ma-french');
SET @c1227 = (SELECT id FROM courses WHERE slug = 'mba-pharmaceutical-management');
SET @c1264 = (SELECT id FROM courses WHERE slug = 'bsc-food-science-and-technology');
SET @c1266 = (SELECT id FROM courses WHERE slug = 'msc-food-science-and-technology');
SET @c1274 = (SELECT id FROM courses WHERE slug = 'ba-hons-political-science');
SET @c1283 = (SELECT id FROM courses WHERE slug = 'bdes-product-design');
SET @c1288 = (SELECT id FROM courses WHERE slug = 'bcom-hons-international-accounting-finance-with-acca');
SET @c1335 = (SELECT id FROM courses WHERE slug = 'btech-mtech-electronics-communication-engineering-dual-degree');
SET @c1348 = (SELECT id FROM courses WHERE slug = 'march-urban-design');
SET @c1350 = (SELECT id FROM courses WHERE slug = 'btech-mtech-chemical-engineering-dual-degree');
SET @c1387 = (SELECT id FROM courses WHERE slug = 'mpharm-pharmaceutical-quality-assurance');
SET @c1477 = (SELECT id FROM courses WHERE slug = 'mtech-data-science');
SET @c1500 = (SELECT id FROM courses WHERE slug = 'ba-bed');
SET @c1501 = (SELECT id FROM courses WHERE slug = 'bsc-bed');
SET @c1504 = (SELECT id FROM courses WHERE slug = 'ba-journalism-and-media-studies');
SET @c1537 = (SELECT id FROM courses WHERE slug = 'm-sc-molecular-medicine');
SET @c1586 = (SELECT id FROM courses WHERE slug = 'btech-computer-science-and-engineering-artificial-intelligence');
SET @c1590 = (SELECT id FROM courses WHERE slug = 'md-anatomy');
SET @c1593 = (SELECT id FROM courses WHERE slug = 'btech-computer-science-and-engineering-artificial-intelligence-and-machine-learning');
SET @c1595 = (SELECT id FROM courses WHERE slug = 'btech-computer-science-and-engineering-cyber-security');
SET @c1596 = (SELECT id FROM courses WHERE slug = 'btech-computer-science-and-engineering-data-science');
SET @c1597 = (SELECT id FROM courses WHERE slug = 'btech-computer-science-and-engineering-internet-of-things');
SET @c1742 = (SELECT id FROM courses WHERE slug = 'ma-ancient-history-and-archaeology');
SET @c1753 = (SELECT id FROM courses WHERE slug = 'ma-dance');
SET @c1755 = (SELECT id FROM courses WHERE slug = 'ma-development-studies');
SET @c1777 = (SELECT id FROM courses WHERE slug = 'ma-international-relations');
SET @c1848 = (SELECT id FROM courses WHERE slug = 'med');
SET @c1927 = (SELECT id FROM courses WHERE slug = 'msc-organic-chemistry');
SET @c1965 = (SELECT id FROM courses WHERE slug = 'mtech-nanotechnology');
SET @c1982 = (SELECT id FROM courses WHERE slug = 'm-tech-computer-networks-and-information-security');
SET @c2056 = (SELECT id FROM courses WHERE slug = 'm-tech-cyber-security');
SET @c2057 = (SELECT id FROM courses WHERE slug = 'b-sc-hons-interior-design');
SET @c2080 = (SELECT id FROM courses WHERE slug = 'pg-diploma-in-yoga-therapy');
SET @c2090 = (SELECT id FROM courses WHERE slug = 'm-tech-artificial-intelligence-and-data-science');
SET @c2128 = (SELECT id FROM courses WHERE slug = 'btech-in-mathematics-and-computing');
SET @c2162 = (SELECT id FROM courses WHERE slug = 'mpharm-in-pharmacy-practice');
SET @c2163 = (SELECT id FROM courses WHERE slug = 'mpharm-pharmaceutical-biotechnology');
SET @c2164 = (SELECT id FROM courses WHERE slug = 'mpharm-pharmaceutical-regulatory-affairs');
SET @c2165 = (SELECT id FROM courses WHERE slug = 'ma-journalism-mass-communication');
SET @c2185 = (SELECT id FROM courses WHERE slug = 'mtech-in-computer-science-and-engineering-cyber-security');
SET @c2326 = (SELECT id FROM courses WHERE slug = 'ms-ayurveda-shalakya-tantra');
SET @c2330 = (SELECT id FROM courses WHERE slug = 'md-ayurveda-panchakarma');
SET @c2440 = (SELECT id FROM courses WHERE slug = 'bhms');
SET @c2554 = (SELECT id FROM courses WHERE slug = 'ma-international-studies');
SET @c2589 = (SELECT id FROM courses WHERE slug = 'msc-actuarial-science');
SET @c2623 = (SELECT id FROM courses WHERE slug = 'msc-inorganic-chemistry');
SET @c2716 = (SELECT id FROM courses WHERE slug = 'mba-financial-management');
SET @c2719 = (SELECT id FROM courses WHERE slug = 'mba-logistics-and-supply-chain-management');
SET @c2804 = (SELECT id FROM courses WHERE slug = 'm-tech-automotive-systems-engineering');
SET @c2848 = (SELECT id FROM courses WHERE slug = 'advanced-diploma-in-kuchipudi-classical-dance');
SET @c2852 = (SELECT id FROM courses WHERE slug = 'diploma-in-light-music');
SET @c2854 = (SELECT id FROM courses WHERE slug = 'diploma-in-devotional-songs');
SET @c2855 = (SELECT id FROM courses WHERE slug = 'diploma-in-yoga');
SET @c2860 = (SELECT id FROM courses WHERE slug = 'btech-mtech-instrument-technology-dual-degree');
SET @c2861 = (SELECT id FROM courses WHERE slug = 'btech-mtech-civil-engineering-dual-degree');
SET @c2862 = (SELECT id FROM courses WHERE slug = 'btech-mtech-electrical-and-electronics-engineering-dual-degree');
SET @c2863 = (SELECT id FROM courses WHERE slug = 'btech-mtech-mechanical-engineering-dual-degree');
SET @c2867 = (SELECT id FROM courses WHERE slug = 'mtech-electronics-and-instrumentation');
SET @c2878 = (SELECT id FROM courses WHERE slug = 'llm-business-law');
SET @c2885 = (SELECT id FROM courses WHERE slug = 'integrated-msc-geology');
SET @c2889 = (SELECT id FROM courses WHERE slug = 'msc-space-physics');
SET @c2890 = (SELECT id FROM courses WHERE slug = 'msc-statistics-with-computer-science');
SET @c2909 = (SELECT id FROM courses WHERE slug = 'b-sc-hons-food-science-and-technology');
SET @c2981 = (SELECT id FROM courses WHERE slug = 'm-tech-vlsi-and-embedded-systems');
SET @c3091 = (SELECT id FROM courses WHERE slug = 'm-a-english-language-teaching');
SET @c3098 = (SELECT id FROM courses WHERE slug = 'btech-electronics-and-telecommunication-engineering');
SET @c3122 = (SELECT id FROM courses WHERE slug = 'b-sc-hons-life-sciences');
SET @c3146 = (SELECT id FROM courses WHERE slug = 'btech-electrical-engineering-electric-vehicle');
SET @c3150 = (SELECT id FROM courses WHERE slug = 'mtech-power-system-engineering');
SET @c3167 = (SELECT id FROM courses WHERE slug = 'dm-gastroenterology');
SET @c3220 = (SELECT id FROM courses WHERE slug = 'mba-hospitality-management');
SET @c3438 = (SELECT id FROM courses WHERE slug = 'bca-honshons-with-research');
SET @c3457 = (SELECT id FROM courses WHERE slug = 'bcom-honours-with-acca-preparation');
SET @c3600 = (SELECT id FROM courses WHERE slug = 'mplan');
SET @c3680 = (SELECT id FROM courses WHERE slug = 'btech-electronics-and-communication-engineering');
SET @c3722 = (SELECT id FROM courses WHERE slug = 'bba-aviation-hospitality-travel-and-tourism-management');
SET @c3723 = (SELECT id FROM courses WHERE slug = 'bachelor-of-design-building-and-infrastructure');
SET @c3725 = (SELECT id FROM courses WHERE slug = 'bsc-it-full-stack-web-development');
SET @c3726 = (SELECT id FROM courses WHERE slug = 'bsc-it-cloud-computing');
SET @c3728 = (SELECT id FROM courses WHERE slug = 'bsc-it-big-data-analytics');
SET @c3736 = (SELECT id FROM courses WHERE slug = 'btech-robotics-and-artificial-intelligence');
SET @c3739 = (SELECT id FROM courses WHERE slug = 'mdes-sound-design');
SET @c3740 = (SELECT id FROM courses WHERE slug = 'mdes-design-and-artificial-intelligence');
SET @c3756 = (SELECT id FROM courses WHERE slug = 'mcom-banking-and-insurance');
SET @c3769 = (SELECT id FROM courses WHERE slug = 'msw-human-resource-management');
SET @c3779 = (SELECT id FROM courses WHERE slug = 'ma-counseling-psychology');
SET @c3783 = (SELECT id FROM courses WHERE slug = 'diploma-in-performing-arts-music');
SET @c3784 = (SELECT id FROM courses WHERE slug = 'diploma-in-performing-arts-dance');
SET @c3821 = (SELECT id FROM courses WHERE slug = 'btech-hons-in-civil-engineering-smart-cities');
SET @c3822 = (SELECT id FROM courses WHERE slug = 'btech-in-civil-engineering-geographical-information-systems-and-remote-sensing');
SET @c3823 = (SELECT id FROM courses WHERE slug = 'btech-in-civil-engineering-with-artificial-intelligence-and-machine-learning');
SET @c3825 = (SELECT id FROM courses WHERE slug = 'btech-in-electronics-and-communication-engineering-artificial-intelligence-and-machine-learning');
SET @c3830 = (SELECT id FROM courses WHERE slug = 'bsc-hons-with-research-medical-microbiology');
SET @c3836 = (SELECT id FROM courses WHERE slug = 'bsc-hons-forensic-science-with-specialization-in-forensic-physics-and-ballistics');
SET @c3843 = (SELECT id FROM courses WHERE slug = 'b-tech-chemical-biochemical-engineering');
SET @c3845 = (SELECT id FROM courses WHERE slug = 'btech-in-mechanical-engineering-with-artificial-intelligence-and-machine-learning');
SET @c3847 = (SELECT id FROM courses WHERE slug = 'bachelor-of-business-administration-bba-hospitality-and-service-management');
SET @c3849 = (SELECT id FROM courses WHERE slug = 'bba-banking-financial-services-and-insurance');
SET @c3851 = (SELECT id FROM courses WHERE slug = 'bba-financial-investment-analysis');
SET @c3856 = (SELECT id FROM courses WHERE slug = 'bachelor-of-vocation-in-beauty-wellness');
SET @c3857 = (SELECT id FROM courses WHERE slug = 'bachelor-of-vocation-in-full-stack-development');
SET @c3858 = (SELECT id FROM courses WHERE slug = 'bachelor-of-vocation-in-digital-marketing');
SET @c3859 = (SELECT id FROM courses WHERE slug = 'bachelor-of-vocation-multimedia-and-animation-and-motion-design');
SET @c3860 = (SELECT id FROM courses WHERE slug = 'bsc-industrial-automation-apprenticeship-embedded');
SET @c3880 = (SELECT id FROM courses WHERE slug = 'ba-hons-in-digital-media-and-communication');
SET @c3884 = (SELECT id FROM courses WHERE slug = 'bachelor-of-science-bsc-in-cognitive-computing');
SET @c3885 = (SELECT id FROM courses WHERE slug = 'bca-in-industry-oriented-specialization-multimedia-and-animation');
SET @c3897 = (SELECT id FROM courses WHERE slug = 'bba-in-retail-management-digital-marketing');
SET @c3900 = (SELECT id FROM courses WHERE slug = 'bba-in-media-management');
SET @c3902 = (SELECT id FROM courses WHERE slug = 'bsc-hons-in-chemistry-with-specialization-in-synthetic-chemistry');
SET @c3906 = (SELECT id FROM courses WHERE slug = 'ba-hons-french');
SET @c3907 = (SELECT id FROM courses WHERE slug = 'ba-hons-japanese');
SET @c3908 = (SELECT id FROM courses WHERE slug = 'bachelor-of-pharmacy-approved-by-pharmacy-council-of-india-and-accredited-by-nba');
SET @c3929 = (SELECT id FROM courses WHERE slug = 'msc-in-food-science-and-dietetics');
SET @c3931 = (SELECT id FROM courses WHERE slug = 'mdes-fashion-design');
SET @c3933 = (SELECT id FROM courses WHERE slug = 'm-design-in-interaction-design');
SET @c3949 = (SELECT id FROM courses WHERE slug = 'mtech-in-computer-science-and-engineering-artificial-intelligence-and-machine-learning');
SET @c3951 = (SELECT id FROM courses WHERE slug = 'post-graduate-diploma-in-cyber-security-with-artificial-intelligence');
SET @c3952 = (SELECT id FROM courses WHERE slug = 'mtech-quantum-technologies');
SET @c3953 = (SELECT id FROM courses WHERE slug = 'mba-in-retail-management-digital-marketing');
SET @c3954 = (SELECT id FROM courses WHERE slug = 'mba-in-media-management');
SET @c3960 = (SELECT id FROM courses WHERE slug = 'master-of-pharmacy-pharmacology-approved-by-pharmacy-council-of-india');
SET @c3973 = (SELECT id FROM courses WHERE slug = 'btech-in-computer-science-and-engineering-cyber-security-and-digital-forensic');
SET @c3974 = (SELECT id FROM courses WHERE slug = 'diploma-in-mechanical-engineering-electric-vehicle');
SET @c4150 = (SELECT id FROM courses WHERE slug = 'btech-cse-quantum-computing-and-information-science');
SET @c4154 = (SELECT id FROM courses WHERE slug = 'bba-business-studies');
SET @c4155 = (SELECT id FROM courses WHERE slug = 'bcom-hons-advantage-cma');
SET @c4159 = (SELECT id FROM courses WHERE slug = 'bca-hons-game-development');
SET @c4166 = (SELECT id FROM courses WHERE slug = 'btech-cse-blockchain-technologies');
SET @c4167 = (SELECT id FROM courses WHERE slug = 'btech-it-augmented-reality-and-virtual-reality');
SET @c4168 = (SELECT id FROM courses WHERE slug = 'btech-it-data-analytics');
SET @c4170 = (SELECT id FROM courses WHERE slug = 'btech-production-engineering');
SET @c4171 = (SELECT id FROM courses WHERE slug = 'diploma-in-performing-arts');
SET @c4172 = (SELECT id FROM courses WHERE slug = 'ma-english-creative-writing');
SET @c4180 = (SELECT id FROM courses WHERE slug = 'ba-psychology-english');
SET @c4183 = (SELECT id FROM courses WHERE slug = 'bachelor-of-arts-communication-and-media-psychology');
SET @c4188 = (SELECT id FROM courses WHERE slug = 'bachelor-of-arts-performing-arts-creative-mediahonours');
SET @c4194 = (SELECT id FROM courses WHERE slug = 'bachelor-of-business-administration-bba-finance-and-economics');
SET @c4195 = (SELECT id FROM courses WHERE slug = 'bachelor-of-business-administration-bba-finance-and-international-business');
SET @c4196 = (SELECT id FROM courses WHERE slug = 'bachelor-of-business-administration-bba-finance-and-marketing-analytics');
SET @c4205 = (SELECT id FROM courses WHERE slug = 'bachelor-of-commerce-international-accountancy-and-finance-previously-known-as-bba-finance-and-accountancy');
SET @c4206 = (SELECT id FROM courses WHERE slug = 'bachelor-of-commerce-international-business-accounting-integrated-with-cpa-australia');
SET @c4212 = (SELECT id FROM courses WHERE slug = 'bachelor-of-science-biotechnology-forensic-science-honours');
SET @c4213 = (SELECT id FROM courses WHERE slug = 'bachelor-of-science-biotechnology-zoology');
SET @c4218 = (SELECT id FROM courses WHERE slug = 'bachelor-of-science-economics-with-data-science');
SET @c4222 = (SELECT id FROM courses WHERE slug = 'bachelor-of-science-actuarial-science');
SET @c4234 = (SELECT id FROM courses WHERE slug = 'integrated-teacher-education-programme-itep-ba-bed');
SET @c4235 = (SELECT id FROM courses WHERE slug = 'integrated-teacher-education-programme-itep-bsc-bed');
SET @c4267 = (SELECT id FROM courses WHERE slug = 'master-of-science-in-quantum-technologies-research');
SET @c4275 = (SELECT id FROM courses WHERE slug = 'master-of-science-sustainable-development-interdisciplinary-masters-programme');
SET @c4277 = (SELECT id FROM courses WHERE slug = 'master-of-social-work-clinical-and-community-practice');
SET @c4278 = (SELECT id FROM courses WHERE slug = 'master-of-social-work-human-resource-development-and-management');
SET @c4413 = (SELECT id FROM courses WHERE slug = 'md-homoeopathy-materia-medica');
SET @c4607 = (SELECT id FROM courses WHERE slug = 'b-a-hons-german');
SET @c4664 = (SELECT id FROM courses WHERE slug = 'm-sc-operations-research');
SET @c4932 = (SELECT id FROM courses WHERE slug = 'phd-in-education');
SET @c4937 = (SELECT id FROM courses WHERE slug = 'phd-in-civil-engineering');
SET @c4946 = (SELECT id FROM courses WHERE slug = 'phd-in-mathematics');
SET @c4947 = (SELECT id FROM courses WHERE slug = 'phd-in-physics');
SET @c4949 = (SELECT id FROM courses WHERE slug = 'phd-in-chemistry');
SET @c4974 = (SELECT id FROM courses WHERE slug = 'phd-in-physiotherapy');
SET @c4983 = (SELECT id FROM courses WHERE slug = 'mtech-electric-vehicle-technology-for-working-professionals');
SET @c4985 = (SELECT id FROM courses WHERE slug = 'pg-diploma-in-plant-protection');
SET @c4990 = (SELECT id FROM courses WHERE slug = 'ba-visual-effects-animation-comics-honourshonours-with-research');
SET @c4995 = (SELECT id FROM courses WHERE slug = 'bsc-physics-engineering-physics-semiconductor-physics-honourshonours-with-research');
SET @c4996 = (SELECT id FROM courses WHERE slug = 'bsc-international');
SET @c4997 = (SELECT id FROM courses WHERE slug = 'msc-forensic-sciences');
SET @c4999 = (SELECT id FROM courses WHERE slug = 'msc-physics-with-specialization-in-astrophysics-quantum-materials-photonics-and-quantum-optics-material-sciences-nuclear-physics');
SET @c5001 = (SELECT id FROM courses WHERE slug = 'msc-chemistry-1yr');
SET @c5002 = (SELECT id FROM courses WHERE slug = 'msc-mathematics-1yr');
SET @c5004 = (SELECT id FROM courses WHERE slug = 'btech-urban-regional-planning');
SET @c5005 = (SELECT id FROM courses WHERE slug = 'mtech-real-estate-development');
SET @c5009 = (SELECT id FROM courses WHERE slug = 'msc-artificial-intelligence-data-analytics');
SET @c5015 = (SELECT id FROM courses WHERE slug = 'integrated-btech-mtech-biotechnology');
SET @c5020 = (SELECT id FROM courses WHERE slug = 'btech-biotechnology-3-continent');
SET @c5030 = (SELECT id FROM courses WHERE slug = 'bcom-hons-financial-analytics');
SET @c5033 = (SELECT id FROM courses WHERE slug = 'mcom-forensic-accounting-financial-investigation');
SET @c5039 = (SELECT id FROM courses WHERE slug = 'bsc-cyber-security-honourshonours-with-research');
SET @c5042 = (SELECT id FROM courses WHERE slug = 'ba-defence-strategic-studies-honourshonours-with-research');
SET @c5056 = (SELECT id FROM courses WHERE slug = 'integrated-ba-bed-special-and-inclusive-teacher-education-programme-isitep-ld-middle-stage');
SET @c5069 = (SELECT id FROM courses WHERE slug = 'btech-nanotechnology');
SET @c5073 = (SELECT id FROM courses WHERE slug = 'integrated-btech-mtech-space-science');
SET @c5079 = (SELECT id FROM courses WHERE slug = 'certificate-course-english-language-proficiency-and-spoken-hindi');
SET @c5080 = (SELECT id FROM courses WHERE slug = 'ma-english-1yr');
SET @c5081 = (SELECT id FROM courses WHERE slug = 'b-des-fashion-communication');
SET @c5083 = (SELECT id FROM courses WHERE slug = 'm-design-fashion-textiles');
SET @c5084 = (SELECT id FROM courses WHERE slug = 'ba-game-design-development');
SET @c5094 = (SELECT id FROM courses WHERE slug = 'bsc-forensic-sciences-honourshonours-with-research');
SET @c5095 = (SELECT id FROM courses WHERE slug = 'msc-forensic-sciences-1yr');
SET @c5097 = (SELECT id FROM courses WHERE slug = 'bsc-geo-informatics');
SET @c5100 = (SELECT id FROM courses WHERE slug = 'ba-geography-honourshonours-with-research');
SET @c5101 = (SELECT id FROM courses WHERE slug = 'ma-geography-1yr');
SET @c5108 = (SELECT id FROM courses WHERE slug = 'diploma-in-homoeopathic-oncology');
SET @c5116 = (SELECT id FROM courses WHERE slug = 'ba-hons-international-relations-3-continent');
SET @c5118 = (SELECT id FROM courses WHERE slug = 'ma-international-relations-1yr');
SET @c5120 = (SELECT id FROM courses WHERE slug = 'certificate-in-podcast-vodcast');
SET @c5121 = (SELECT id FROM courses WHERE slug = 'certificate-in-photography');
SET @c5136 = (SELECT id FROM courses WHERE slug = 'bba-financial-services-and-markets');
SET @c5141 = (SELECT id FROM courses WHERE slug = 'bba-business-development');
SET @c5157 = (SELECT id FROM courses WHERE slug = 'bba-real-estate-and-urban-infrastructure-honourshonours-with-research');
SET @c5161 = (SELECT id FROM courses WHERE slug = 'mba-construction-project-management');
SET @c5162 = (SELECT id FROM courses WHERE slug = 'mbareal-estate-and-urban-infrastructure');
SET @c5166 = (SELECT id FROM courses WHERE slug = 'mba-construction-economics-quantity-surveying');
SET @c5169 = (SELECT id FROM courses WHERE slug = 'post-graduate-diploma-microbial-fermentation-technology');
SET @c5170 = (SELECT id FROM courses WHERE slug = 'post-graduate-diploma-cosmetic-microbiology');
SET @c5172 = (SELECT id FROM courses WHERE slug = 'bsc-biomedical-science-honourshonours-with-research');
SET @c5173 = (SELECT id FROM courses WHERE slug = 'bsc-medical-lab-technology-honourshonours-with-research');
SET @c5174 = (SELECT id FROM courses WHERE slug = 'msc-molecular-cancer-biology');
SET @c5175 = (SELECT id FROM courses WHERE slug = 'msc-stem-cell-and-regenerative-biology');
SET @c5179 = (SELECT id FROM courses WHERE slug = 'bsc-nanoscience-honourshonours-with-research');
SET @c5182 = (SELECT id FROM courses WHERE slug = 'bsc-neurosciences-honourshonours-with-research');
SET @c5183 = (SELECT id FROM courses WHERE slug = 'msc-neurosciences');
SET @c5193 = (SELECT id FROM courses WHERE slug = 'ba-hons-applied-psychology');
SET @c5195 = (SELECT id FROM courses WHERE slug = 'ba-hons-applied-psychology-international');
SET @c5217 = (SELECT id FROM courses WHERE slug = 'bsc-medical-microbiology-and-immunology-honourshonours-with-research');
SET @c5220 = (SELECT id FROM courses WHERE slug = 'phd-in-aerospace-engineering');
SET @c5222 = (SELECT id FROM courses WHERE slug = 'phd-in-medical-physics');
SET @c5223 = (SELECT id FROM courses WHERE slug = 'phd-in-statistics');
SET @c5225 = (SELECT id FROM courses WHERE slug = 'phd-in-artificial-intelligence');
SET @c5229 = (SELECT id FROM courses WHERE slug = 'phd-in-cognitive-science');
SET @c5230 = (SELECT id FROM courses WHERE slug = 'phd-in-finance');
SET @c5231 = (SELECT id FROM courses WHERE slug = 'phd-in-commerce');
SET @c5232 = (SELECT id FROM courses WHERE slug = 'phd-in-information-technology');
SET @c5234 = (SELECT id FROM courses WHERE slug = 'phd-in-defence-strategic-studies');
SET @c5235 = (SELECT id FROM courses WHERE slug = 'phd-in-defence-technology');
SET @c5236 = (SELECT id FROM courses WHERE slug = 'phd-in-design');
SET @c5240 = (SELECT id FROM courses WHERE slug = 'phd-in-mechanical-and-automation-engineering');
SET @c5247 = (SELECT id FROM courses WHERE slug = 'phd-in-fashion');
SET @c5249 = (SELECT id FROM courses WHERE slug = 'phd-in-fine-arts');
SET @c5253 = (SELECT id FROM courses WHERE slug = 'phd-in-forestry');
SET @c5254 = (SELECT id FROM courses WHERE slug = 'phd-in-geo-informatics-and-remote-sensing');
SET @c5256 = (SELECT id FROM courses WHERE slug = 'phd-in-translational-immunology');
SET @c5258 = (SELECT id FROM courses WHERE slug = 'phd-in-molecular-homoeopathy');
SET @c5261 = (SELECT id FROM courses WHERE slug = 'phd-in-hospital-administration');
SET @c5262 = (SELECT id FROM courses WHERE slug = 'phd-in-hospitality');
SET @c5269 = (SELECT id FROM courses WHERE slug = 'phd-in-microbial-technology');
SET @c5278 = (SELECT id FROM courses WHERE slug = 'phd-in-agriculture');
SET @c5282 = (SELECT id FROM courses WHERE slug = 'phd-in-psychology');
SET @c5290 = (SELECT id FROM courses WHERE slug = 'phd-in-social-work');
SET @c5294 = (SELECT id FROM courses WHERE slug = 'phd-in-special-education');
SET @c5295 = (SELECT id FROM courses WHERE slug = 'phd-in-travel-and-tourism');
SET @c5340 = (SELECT id FROM courses WHERE slug = 'bsc-in-hotel-operations-tourism-studies');
SET @c5341 = (SELECT id FROM courses WHERE slug = 'bsc-in-hospitality-studies');
SET @c5343 = (SELECT id FROM courses WHERE slug = 'ba-languages-spanish-japanese-french-mandarin-german');
SET @c5357 = (SELECT id FROM courses WHERE slug = 'march-in-advanced-computation-in-architecture-and-design');
SET @c5373 = (SELECT id FROM courses WHERE slug = 'msc-in-immersive-media-and-game-design');
SET @c5421 = (SELECT id FROM courses WHERE slug = 'certificate-program-in-digital-filmmaking');
SET @c5422 = (SELECT id FROM courses WHERE slug = 'certificate-course-in-multicuisine-italian-mexican-spanish-thai');
SET @c5608 = (SELECT id FROM courses WHERE slug = 'm-ch-in-plastic-and-reconstructive-surgery');
SET @c5946 = (SELECT id FROM courses WHERE slug = 'pharmd-post-baccalaureate');

INSERT INTO backup_programme_links_2026_11_12 SELECT id, organisation_id, slug, academic_unit_name, course_id, program_level_id, stream_offered_id, discipline_id, eligibility, curriculum, career_prospects, admission_process, fees_structure, placement_details, fees, total_fees, duration, entrance_exam_ids, student_strength, NOW() FROM organisation_courses p WHERE ((organisation_id = @o74 AND slug = 'b-des-hons-nwpi')
  OR (organisation_id = @o79 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-s3qo')
  OR (organisation_id = @o80 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-kaod')
  OR (organisation_id = @o94 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-sxyk')
  OR (organisation_id = @o78 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-dwgf')
  OR (organisation_id = @o94 AND slug = 'bcom-hons-with-certified-public-accountant-ivkh')
  OR (organisation_id = @o80 AND slug = 'mtech-in-mechanical-engineering-blud')
  OR (organisation_id = @o74 AND slug = 'm-tech-electronics-and-communication-engineering-vlsi-design-and-technology-np44')
  OR (organisation_id = @o82 AND slug = 'ma-applied-psychology-h5oc')
  OR (organisation_id = @o94 AND slug = 'bsc-in-psychology-gift')
  OR (organisation_id = @o75 AND slug = 'dm-in-gastroenterology-pmz2')
  OR (organisation_id = @o80 AND slug = 'msc-chemistry-6iyv')
  OR (organisation_id = @o80 AND slug = 'bachelor-of-business-administration-health-care-management-jqcq')
  OR (organisation_id = @o94 AND slug = 'bachelor-of-business-administration-health-care-management-tfg2')
  OR (organisation_id = @o78 AND slug = 'bachelor-of-business-administration-bfsi-p3x2')
  OR (organisation_id = @o82 AND slug = 'diploma-in-business-administration-em20')
  OR (organisation_id = @o80 AND slug = 'mba-human-resource-analytics-o3xw')
  OR (organisation_id = @o70 AND slug = 'md-hom-materia-medica-kfdu')
  OR (organisation_id = @o80 AND slug = 'msc-mathematics-gmcm')
  OR (organisation_id = @o74 AND slug = 'msc-in-biotechnology-p71g')
  OR (organisation_id = @o74 AND slug = 'msc-immunology-and-microbiology-peff')
  OR (organisation_id = @o77 AND slug = 'mtech-artificial-intelligence-9l6d')
  OR (organisation_id = @o93 AND slug = 'bsc-hons-in-computer-science-0zxo')
  OR (organisation_id = @o93 AND slug = 'msc-artificial-intelligence-fobc')
  OR (organisation_id = @o93 AND slug = 'msc-in-computer-science-nwht')
  OR (organisation_id = @o70 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-wr4d')
  OR (organisation_id = @o82 AND slug = 'mba-in-financial-management-qwjk')
  OR (organisation_id = @o70 AND slug = 'md-anatomy-kazf')
  OR (organisation_id = @o82 AND slug = 'msc-statistics-u4en')
  OR (organisation_id = @o82 AND slug = 'bpt-bachelors-in-physiotherapy-swpt')
  OR (organisation_id = @o80 AND slug = 'md-community-medicine-pf5m')
  OR (organisation_id = @o75 AND slug = 'doctor-of-pharmacy-post-baccalaureate-bka1')
  OR (organisation_id = @o69 AND slug = 'doctor-of-pharmacy-post-baccalaureate-ingj')
  OR (organisation_id = @o82 AND slug = 'bsc-artificial-intelligence-5nk6')
  OR (organisation_id = @o94 AND slug = 'bca-ai-ml-f0qd')
  OR (organisation_id = @o93 AND slug = 'bsc-hons-mathematics-frn4')
  OR (organisation_id = @o75 AND slug = 'm-d-in-panchakarma-vdur')
  OR (organisation_id = @o82 AND slug = 'm-tech-biotechnology-puqk')
  OR (organisation_id = @o80 AND slug = 'mtech-in-computer-science-engineering-0hx8')
  OR (organisation_id = @o75 AND slug = 'mch-in-plastic-surgery-eqgb')
  OR (organisation_id = @o80 AND slug = 'mtech-in-electronics-communication-1d7x')
  OR (organisation_id = @o82 AND slug = 'diploma-in-marine-engineering-yvqe')
  OR (organisation_id = @o78 AND slug = 'mpt-obstetrics-gynaecology-hl8q')
  OR (organisation_id = @o70 AND slug = 'master-of-dental-surgery-in-oral-medicine-radiology-hgje')
  OR (organisation_id = @o75 AND slug = 'master-of-dental-surgery-in-oral-medicine-and-radiology-bpod')
  OR (organisation_id = @o77 AND slug = 'btech-cse-quantum-computing-cfco')
  OR (organisation_id = @o80 AND slug = 'bdes-interior-design-mcvx')
  OR (organisation_id = @o78 AND slug = 'msc-microbiology-fyk6')
  OR (organisation_id = @o78 AND slug = 'mpt-orthopedics-a2x8')
  OR (organisation_id = @o93 AND slug = 'msc-health-information-management-t1vf')
  OR (organisation_id = @o82 AND slug = 'diploma-in-marine-engineering-d2zm')
  OR (organisation_id = @o74 AND slug = 'btech-in-computer-science-engineering-ewba')
  OR (organisation_id = @o74 AND slug = 'bsc-hons-with-research-ycxp')
  OR (organisation_id = @o80 AND slug = 'diploma-in-business-administration-auxs')
  OR (organisation_id = @o74 AND slug = 'bsc-pcm-wc1d')
  OR (organisation_id = @o80 AND slug = 'mplan-master-of-planning-urban-planning-u68o')
  OR (organisation_id = @o78 AND slug = 'master-of-arts-in-yoga-wz0r')
  OR (organisation_id = @o80 AND slug = 'diploma-in-library-and-information-science-t5te')
  OR (organisation_id = @o80 AND slug = 'msc-in-medical-technology-9w1r')
  OR (organisation_id = @o239 AND slug = 'btech-aerospace-csmc')
  OR (organisation_id = @o74 AND slug = 'mtech-energy-and-environmental-management-8o42')
  OR (organisation_id = @o80 AND slug = 'bba-with-business-analytics-gakf')
  OR (organisation_id = @o74 AND slug = 'ba-hons-social-work-dfki')
  OR (organisation_id = @o74 AND slug = 'bcom-hons-with-integrated-us-cpa-in-corporate-finance-b0xz')
  OR (organisation_id = @o80 AND slug = 'b-tech-biomedical-engineering-rx6n')
  OR (organisation_id = @o74 AND slug = 'pharmd-96ff')
  OR (organisation_id = @o93 AND slug = 'bachelor-of-science-in-information-technology-jkpo')
  OR (organisation_id = @o72 AND slug = 'mtech-artificial-intelligence-za6i')
  OR (organisation_id = @o80 AND slug = 'pharmd-pb-idoh')
  OR (organisation_id = @o74 AND slug = 'doctor-of-philosophy-v04u')
  OR (organisation_id = @o66 AND slug = 'bachelor-of-hotel-management-honshons-with-research-uidk')
  OR (organisation_id = @o74 AND slug = 'bpt-bachelors-in-physiotherapy-fefx')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-technology-in-civil-engineering-construction-technology-bysc')
  OR (organisation_id = @o77 AND slug = 'msc-information-technology-honr')
  OR (organisation_id = @o82 AND slug = 'diploma-in-hotel-management-5pgg')
  OR (organisation_id = @o82 AND slug = 'bachelor-of-hotel-management-catering-technology-bhmct-lateral-entry-rvoc')
  OR (organisation_id = @o77 AND slug = 'msc-in-food-technology-nlpx')
  OR (organisation_id = @o82 AND slug = 'm-tech-food-technology-toe7')
  OR (organisation_id = @o82 AND slug = 'diploma-in-library-and-information-science-tc2w')
  OR (organisation_id = @o94 AND slug = 'bsc-film-studies-9ryr')
  OR (organisation_id = @o94 AND slug = 'master-of-design-bxfk')
  OR (organisation_id = @o82 AND slug = 'bachelor-of-business-administration-global-business-management-9eaq')
  OR (organisation_id = @o77 AND slug = 'master-of-technology-in-sustainability-engineering-leta')
  OR (organisation_id = @o70 AND slug = 'mba-in-ai-g2it')
  OR (organisation_id = @o77 AND slug = 'm-tech-biotechnology-j43e')
  OR (organisation_id = @o80 AND slug = 'pharmd-yqtx')
  OR (organisation_id = @o93 AND slug = 'btech-artificial-intelligence-nlhx')
  OR (organisation_id = @o81 AND slug = 'mba-data-science-r2ke')
  OR (organisation_id = @o72 AND slug = 'ba-liberal-education-m9iu')
  OR (organisation_id = @o72 AND slug = 'bachelor-of-science-hons-in-agriculture-ni12')
  OR (organisation_id = @o82 AND slug = 'bsc-film-studies-rdcg')
  OR (organisation_id = @o74 AND slug = 'diploma-in-business-administration-ixnc')
  OR (organisation_id = @o82 AND slug = 'bba-human-resource-management-xaxi')
  OR (organisation_id = @o82 AND slug = 'bsc-artificial-intelligence-i1p0')
  OR (organisation_id = @o74 AND slug = 'master-of-technology-in-health-safety-and-environment-engineering-ka8c')
  OR (organisation_id = @o82 AND slug = 'm-tech-cse-cyber-security-hsbw')
  OR (organisation_id = @o93 AND slug = 'mtech-artificial-intelligence-76f7')
  OR (organisation_id = @o72 AND slug = 'mtech-in-computer-science-engineering-m5lu')
  OR (organisation_id = @o72 AND slug = 'm-tech-biotech-bz44')
  OR (organisation_id = @o77 AND slug = 'ba-honshons-with-research-in-history-mxvb')
  OR (organisation_id = @o77 AND slug = 'advanced-diploma-in-nautical-science-adns-0qmy')
  OR (organisation_id = @o74 AND slug = 'msc-in-development-studies-ytm1')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-science-hons-with-research-cognitive-science-szxu')
  OR (organisation_id = @o74 AND slug = 'babedspecial-education-hearing-impairment-hi-preparatory-stage-oeps')
  OR (organisation_id = @o77 AND slug = 'bsc-hons-chemistry-utng')
  OR (organisation_id = @o74 AND slug = 'bsc-hons-with-research-ywdt')
  OR (organisation_id = @o77 AND slug = 'mca-oyhu')
  OR (organisation_id = @o82 AND slug = 'diploma-in-computer-applications-w9ix')
  OR (organisation_id = @o70 AND slug = 'btech-in-information-technology-cwlc')
  OR (organisation_id = @o74 AND slug = 'bpt-bachelors-in-physiotherapy-75oe')
  OR (organisation_id = @o94 AND slug = 'mca-computer-science-information-technology-rzqv')
  OR (organisation_id = @o80 AND slug = 'master-of-technology-in-health-safety-and-environment-engineering-msie')
  OR (organisation_id = @o80 AND slug = 'bachelor-of-hotel-management-catering-technology-bhmct-lateral-entry-qwti')
  OR (organisation_id = @o77 AND slug = 'msc-clinical-psychology-f7u8')
  OR (organisation_id = @o80 AND slug = 'dpharm-aqrs')
  OR (organisation_id = @o80 AND slug = 'med-education-zgw1')
  OR (organisation_id = @o82 AND slug = 'btech-cse-hons-in-cybersecurity-857h')
  OR (organisation_id = @o80 AND slug = 'md-anesthesia-yftv')
  OR (organisation_id = @o80 AND slug = 'md-community-medicine-tm1r')
  OR (organisation_id = @o93 AND slug = 'bsc-hons-mathematics-0jcb')
  OR (organisation_id = @o74 AND slug = 'bba-international-finance-and-accounting-with-acca-tnj7')
  OR (organisation_id = @o77 AND slug = 'bsc-food-technology-nj9x')
  OR (organisation_id = @o82 AND slug = 'diploma-in-business-administration-scai')
  OR (organisation_id = @o80 AND slug = 'bba-with-business-analytics-moqt')
  OR (organisation_id = @o93 AND slug = 'bachelor-of-technology-in-civil-engineering-green-technology-and-sustainable-zvcu')
  OR (organisation_id = @o77 AND slug = 'ma-in-political-science-gdiw')
  OR (organisation_id = @o77 AND slug = 'master-of-arts-in-yoga-ibc7')
  OR (organisation_id = @o77 AND slug = 'ma-arts-kxmr')
  OR (organisation_id = @o77 AND slug = 'ma-in-american-studies-is1f')
  OR (organisation_id = @o77 AND slug = 'mtech-in-ece-specialization-in-iot-5g-xotz')
  OR (organisation_id = @o77 AND slug = 'mtech-energy-and-environmental-management-xgsd')
  OR (organisation_id = @o77 AND slug = 'btech-electrical-engineering-q1sh')
  OR (organisation_id = @o77 AND slug = 'mtech-me-specialization-in-production-and-industrial-engineering-o0gu')
  OR (organisation_id = @o77 AND slug = 'b-tech-biotechnology-ai-jvys')
  OR (organisation_id = @o77 AND slug = 'bachelor-of-arts-in-journalism-and-mass-communication-hons-with-research-cwo5')
  OR (organisation_id = @o77 AND slug = 'bsc-hons-in-geology-xiuf')
  OR (organisation_id = @o77 AND slug = 'bsc-physics-dlyp')
  OR (organisation_id = @o77 AND slug = 'bachelor-of-science-hons-with-research-cognitive-science-sza6')
  OR (organisation_id = @o82 AND slug = 'b-tech-food-technology-leet-qffy')
  OR (organisation_id = @o94 AND slug = 'mca-generative-agentic-ai-qfef')
  OR (organisation_id = @o80 AND slug = 'certificate-program-in-photography-and-cinematography-0tzn')
  OR (organisation_id = @o81 AND slug = 'mba-in-artificial-intelligence-and-data-science-4lyj')
  OR (organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-e5yg')
  OR (organisation_id = @o82 AND slug = 'diploma-in-marine-engineering-bpxk')
  OR (organisation_id = @o82 AND slug = 'btech-cse-hons-in-cybersecurity-f6sn')
  OR (organisation_id = @o74 AND slug = 'ma-human-resource-management-5aq3')
  OR (organisation_id = @o74 AND slug = 'btech-in-computer-science-engineering-uigq')
  OR (organisation_id = @o94 AND slug = 'bachelor-of-business-administration-logistics-supply-chain-management-hb8e')
  OR (organisation_id = @o80 AND slug = 'mdes-communication-design-qce0')
  OR (organisation_id = @o80 AND slug = 'mtech-electrical-power-systems-1nx9')
  OR (organisation_id = @o94 AND slug = 'bca-game-development-lhc9')
  OR (organisation_id = @o80 AND slug = 'btech-it-2jey')
  OR (organisation_id = @o80 AND slug = 'diploma-in-marine-engineering-daku')
  OR (organisation_id = @o80 AND slug = 'bca-data-analytics-l0xj')
  OR (organisation_id = @o80 AND slug = 'bca-cybersecurity-tsmu')
  OR (organisation_id = @o80 AND slug = 'mca-generative-agentic-ai-qw4j')
  OR (organisation_id = @o94 AND slug = 'bsc-physics-cyqg')
  OR (organisation_id = @o80 AND slug = 'diploma-in-marine-engineering-gejj')
  OR (organisation_id = @o80 AND slug = 'b-design-qxh9')
  OR (organisation_id = @o80 AND slug = 'mba-in-artificial-intelligence-and-data-science-ute0')
  OR (organisation_id = @o80 AND slug = 'mba-digital-marketing-lph0')
  OR (organisation_id = @o80 AND slug = 'mba-digital-marketing-20jj')
  OR (organisation_id = @o80 AND slug = 'certificate-program-in-hindu-studies-trgf')
  OR (organisation_id = @o80 AND slug = 'btech-it-ae4c')
  OR (organisation_id = @o82 AND slug = 'mtech-in-structural-engineering-rsch')
  OR (organisation_id = @o82 AND slug = 'mtech-construction-engineering-and-management-9iw8')
  OR (organisation_id = @o82 AND slug = 'mtech-energy-and-environmental-management-zahf')
  OR (organisation_id = @o82 AND slug = 'mtech-in-power-electronics-qatc')
  OR (organisation_id = @o82 AND slug = 'diploma-in-library-and-information-science-nyqw')
  OR (organisation_id = @o82 AND slug = 'diploma-in-library-and-information-science-a2bp')
  OR (organisation_id = @o82 AND slug = 'bsc-biotechnology-ke6n')
  OR (organisation_id = @o82 AND slug = 'mtech-in-mechanical-engineering-oe7a')
  OR (organisation_id = @o82 AND slug = 'diploma-in-hotel-management-d8la')
  OR (organisation_id = @o82 AND slug = 'mba-kr1l')
  OR (organisation_id = @o74 AND slug = 'mba-banking-financial-services-6swb')
  OR (organisation_id = @o82 AND slug = 'bcom-ul67')
  OR (organisation_id = @o82 AND slug = 'med-education-ebcq')
  OR (organisation_id = @o82 AND slug = 'msc-in-development-studies-3x9a')
  OR (organisation_id = @o82 AND slug = 'bsc-in-healthcare-lial')
  OR (organisation_id = @o82 AND slug = 'diploma-in-business-administration-opwo')
  OR (organisation_id = @o82 AND slug = 'b-design-zivp')
  OR (organisation_id = @o82 AND slug = 'msc-in-strategic-communication-l5py')
  OR (organisation_id = @o82 AND slug = 'bca-industry-integrated-l8fi')
  OR (organisation_id = @o82 AND slug = 'diploma-in-computer-applications-rrcj')
  OR (organisation_id = @o82 AND slug = 'mba-in-ai-t6r7')
  OR (organisation_id = @o82 AND slug = 'ba-in-journalism-mass-communication-6c2v')
  OR (organisation_id = @o82 AND slug = 'diploma-in-business-administration-ivll')
  OR (organisation_id = @o74 AND slug = 'ma-tamil-qwot')
  OR (organisation_id = @o82 AND slug = 'ma-in-english-pj20')
  OR (organisation_id = @o82 AND slug = 'dpharm-sffw')
  OR (organisation_id = @o82 AND slug = 'diploma-in-computer-applications-l9lc')
  OR (organisation_id = @o82 AND slug = 'bdes-user-experience-and-interaction-design-vqef')
  OR (organisation_id = @o82 AND slug = 'b-design-ksmx')
  OR (organisation_id = @o82 AND slug = 'bba-operations-management-ffzh')
  OR (organisation_id = @o82 AND slug = 'btech-in-computer-science-engineering-tqt1')
  OR (organisation_id = @o82 AND slug = 'b-tech-cse-cloud-computing-xbfi')
  OR (organisation_id = @o82 AND slug = 'diploma-in-hotel-management-r0c0')
  OR (organisation_id = @o82 AND slug = 'bsc-film-studies-kx44')
  OR (organisation_id = @o74 AND slug = 'bsc-travel-tourism-management-dhl6')
  OR (organisation_id = @o82 AND slug = 'bachelor-of-pharmacy-r2zo')
  OR (organisation_id = @o82 AND slug = 'diploma-in-computer-applications-dk9b')
  OR (organisation_id = @o82 AND slug = 'bachelor-of-hotel-management-catering-technology-bhmct-lateral-entry-bsoi')
  OR (organisation_id = @o94 AND slug = 'bsc-hons-mathematics-utm9')
  OR (organisation_id = @o94 AND slug = 'ba-sociology-2y5w')
  OR (organisation_id = @o94 AND slug = 'bba-with-business-analytics-n5si')
  OR (organisation_id = @o94 AND slug = 'mca-full-stock-development-aigd')
  OR (organisation_id = @o94 AND slug = 'bca-data-science-o0uk')
  OR (organisation_id = @o94 AND slug = 'mtech-artificial-intelligence-iqos')
  OR (organisation_id = @o94 AND slug = 'm-tech-vlsi-embedded-system-design-al6c')
  OR (organisation_id = @o94 AND slug = 'mca-8f2a')
  OR (organisation_id = @o94 AND slug = 'bachelor-of-arts-in-journalism-and-mass-communication-hons-with-research-flof')
  OR (organisation_id = @o94 AND slug = 'bdes-interior-and-spatial-experience-design-v7cv')
  OR (organisation_id = @o93 AND slug = 'msc-health-information-management-c0nm')
  OR (organisation_id = @o93 AND slug = 'msc-neuro-physiology-technology-b8al')
  OR (organisation_id = @o93 AND slug = 'ma-arts-6u9m')
  OR (organisation_id = @o93 AND slug = 'mba-with-hospital-administration-ba54')
  OR (organisation_id = @o93 AND slug = 'mba-finance-smjm')
  OR (organisation_id = @o93 AND slug = 'master-of-business-administration-healthcare-management-t88b')
  OR (organisation_id = @o93 AND slug = 'executive-mba-bwnh')
  OR (organisation_id = @o93 AND slug = 'bachelor-of-science-hons-with-research-cognitive-science-0f0r')
  OR (organisation_id = @o93 AND slug = 'mcom-for-international-finance-kbae')
  OR (organisation_id = @o93 AND slug = 'msc-zoology-fvpj')
  OR (organisation_id = @o93 AND slug = 'msc-botany-32d3')
  OR (organisation_id = @o93 AND slug = 'ma-in-economics-ez8m')
  OR (organisation_id = @o93 AND slug = 'msc-environmental-science-trjo')
  OR (organisation_id = @o93 AND slug = 'ba-honshons-with-research-in-international-relations-ucvw')
  OR (organisation_id = @o93 AND slug = 'bachelor-of-science-hons-in-agriculture-shev')
  OR (organisation_id = @o93 AND slug = 'btech-it-3h7q')
  OR (organisation_id = @o93 AND slug = 'master-of-social-work-ndla')
  OR (organisation_id = @o93 AND slug = 'msc-in-development-studies-0wk0')
  OR (organisation_id = @o93 AND slug = 'executive-mba-so7d')
  OR (organisation_id = @o74 AND slug = 'ma-applied-psychology-cthz')
  OR (organisation_id = @o74 AND slug = 'b-sc-applied-psychology-idty')
  OR (organisation_id = @o74 AND slug = 'bsc-bed-secondary-stage-rdl3')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-technology-in-civil-engineering-construction-technology-au5y')
  OR (organisation_id = @o74 AND slug = 'msc-mathematics-edtn')
  OR (organisation_id = @o74 AND slug = 'bsc-physics-dest')
  OR (organisation_id = @o74 AND slug = 'bsc-hons-chemistry-ecq2')
  OR (organisation_id = @o74 AND slug = 'mpt-pediatrics-v9nh')
  OR (organisation_id = @o74 AND slug = 'bsc-physics-hdg2')
  OR (organisation_id = @o74 AND slug = 'msc-chemistry-l87b')
  OR (organisation_id = @o74 AND slug = 'bsc-animation-ar23')
  OR (organisation_id = @o74 AND slug = 'msc-physics-ix1o')
  OR (organisation_id = @o74 AND slug = 'mpharm-pharmaceutical-chemistry-wzsw')
  OR (organisation_id = @o74 AND slug = 'bsc-forensic-science-rb13')
  OR (organisation_id = @o74 AND slug = 'bsc-pcm-his7')
  OR (organisation_id = @o74 AND slug = 'mpharm-pharmaceutical-chemistry-bho7')
  OR (organisation_id = @o74 AND slug = 'bsc-hons-in-computer-science-mjpe')
  OR (organisation_id = @o74 AND slug = 'mplan-master-of-planning-urban-planning-lxbb')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-technology-mechanical-engineering-robotics-drkw')
  OR (organisation_id = @o74 AND slug = 'bsc-artificial-intelligence-kdma')
  OR (organisation_id = @o74 AND slug = 'btech-biotech-srde')
  OR (organisation_id = @o74 AND slug = 'm-tech-biotechnology-s1jv')
  OR (organisation_id = @o74 AND slug = 'mcom-financial-technology-slnd')
  OR (organisation_id = @o74 AND slug = 'bcom-hons-corporate-accounting-and-financial-analysis-with-cma-us-dqxi')
  OR (organisation_id = @o74 AND slug = 'm-tech-cse-cyber-security-qo8x')
  OR (organisation_id = @o74 AND slug = 'ma-in-american-studies-b74w')
  OR (organisation_id = @o74 AND slug = 'ma-in-educational-leadership-governance-r37k')
  OR (organisation_id = @o74 AND slug = 'm-tech-biotechnology-mybh')
  OR (organisation_id = @o74 AND slug = 'msc-environmental-science-t7b3')
  OR (organisation_id = @o74 AND slug = 'ba-hons-liberal-arts-xknz')
  OR (organisation_id = @o74 AND slug = 'ba-english-zac4')
  OR (organisation_id = @o74 AND slug = 'mdes-communication-design-qnxs')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-design-product-design-hons-2blt')
  OR (organisation_id = @o74 AND slug = 'ma-in-american-studies-gu6e')
  OR (organisation_id = @o74 AND slug = 'msc-forensic-science-buhx')
  OR (organisation_id = @o74 AND slug = 'mcom-financial-technology-dysp')
  OR (organisation_id = @o74 AND slug = 'msc-bio-technology-bio-informatics-sale')
  OR (organisation_id = @o74 AND slug = 'master-of-social-work-xekw')
  OR (organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-gydf')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-business-administration-health-care-management-mbey')
  OR (organisation_id = @o74 AND slug = 'ma-in-international-relations-security-and-strategy-z7ol')
  OR (organisation_id = @o74 AND slug = 'ba-honshons-with-research-in-international-relations-0q64')
  OR (organisation_id = @o74 AND slug = 'ba-acting-honourshonours-with-research-htni')
  OR (organisation_id = @o74 AND slug = 'ba-economics-hons-azat')
  OR (organisation_id = @o74 AND slug = 'mba-ai-for-human-resources-ahqa')
  OR (organisation_id = @o74 AND slug = 'msc-environmental-science-mrha')
  OR (organisation_id = @o74 AND slug = 'btech-cse-regional-language-quota-qepo')
  OR (organisation_id = @o74 AND slug = 'mplan-master-of-planning-urban-planning-ted7')
  OR (organisation_id = @o74 AND slug = 'mtech-renewable-energy-x71l')
  OR (organisation_id = @o74 AND slug = 'mtech-in-biomedical-1h3z')
  OR (organisation_id = @o74 AND slug = 'msc-geology-cr1x')
  OR (organisation_id = @o74 AND slug = 'bsc-in-environmental-science-mymp')
  OR (organisation_id = @o74 AND slug = 'msc-speech-language-pathology-sa3n')
  OR (organisation_id = @o74 AND slug = 'msc-in-medical-technology-yedf')
  OR (organisation_id = @o74 AND slug = 'diploma-in-hotel-management-5uq9')
  OR (organisation_id = @o74 AND slug = 'doctor-of-philosophy-iqu6')
  OR (organisation_id = @o74 AND slug = 'doctor-of-philosophy-ppbh')
  OR (organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-uq7b')
  OR (organisation_id = @o74 AND slug = 'bsc-hons-with-research-j9mr')
  OR (organisation_id = @o74 AND slug = 'bsc-hons-with-research-p3yb')
  OR (organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-4i2z')
  OR (organisation_id = @o74 AND slug = 'msc-immunology-and-microbiology-sc7f')
  OR (organisation_id = @o74 AND slug = 'master-of-technology-in-sustainability-engineering-lztd')
  OR (organisation_id = @o74 AND slug = 'bsc-in-medical-technology-ytfh')
  OR (organisation_id = @o74 AND slug = 'bsc-forensic-science-6tfd')
  OR (organisation_id = @o74 AND slug = 'bsc-artificial-intelligence-dqry')
  OR (organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-25my')
  OR (organisation_id = @o74 AND slug = 'bcom-hons-with-certified-public-accountant-pu2r')
  OR (organisation_id = @o74 AND slug = 'bcom-llb-hons-ypqq')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-science-in-information-technology-w8ho')
  OR (organisation_id = @o74 AND slug = 'm-tech-food-technology-q5bp')
  OR (organisation_id = @o74 AND slug = 'm-tech-food-technology-qbia')
  OR (organisation_id = @o74 AND slug = 'master-of-design-cgpk')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-technology-mechanical-engineering-robotics-lxrc')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-education-cncb')
  OR (organisation_id = @o74 AND slug = 'ba-hons-liberal-arts-evp8')
  OR (organisation_id = @o74 AND slug = 'msc-in-life-science-wpgz')
  OR (organisation_id = @o74 AND slug = 'ba-acting-honourshonours-with-research-groz')
  OR (organisation_id = @o74 AND slug = 'bsc-in-environmental-science-gbal')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-business-administration-health-care-management-ua24')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-business-administration-health-care-management-tctf')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-computer-applications-honors-with-research-g8cv')
  OR (organisation_id = @o74 AND slug = 'msc-in-medical-technology-v08d')
  OR (organisation_id = @o74 AND slug = 'msc-agriculture-gdvu')
  OR (organisation_id = @o74 AND slug = 'ma-in-psychology-zts5')
  OR (organisation_id = @o74 AND slug = 'ba-hons-social-work-wzy7')
  OR (organisation_id = @o74 AND slug = 'ba-liberal-education-czu8')
  OR (organisation_id = @o74 AND slug = 'bachelor-of-business-administration-entrepreneurship-fbm-bcii')
  OR (organisation_id = @o70 AND slug = 'certificate-course-in-multicuisine-zwwa')
  OR (organisation_id = @o70 AND slug = 'mds-in-paediatric-and-preventive-dentistry-g0qa')
  OR (organisation_id = @o70 AND slug = 'bachelor-of-computer-applications-honors-ihyp')
  OR (organisation_id = @o70 AND slug = 'certificate-program-in-hindu-studies-aslg')
  OR (organisation_id = @o70 AND slug = 'bsc-hons-nutrition-and-dietetics-5jzg')
  OR (organisation_id = @o70 AND slug = 'msc-medical-physics-briz')
  OR (organisation_id = @o70 AND slug = 'bachelor-of-science-hons-in-agriculture-obdr'))
  AND NOT EXISTS (SELECT 1 FROM backup_programme_links_2026_11_12 b WHERE b.id = p.id);

UPDATE organisation_courses SET academic_unit_name = 'BA in Journalism & Mass Communication', program_level_id = 1, stream_offered_id = 57, discipline_id = 61, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'b-des-hons-nwpi' AND course_id = @c53 AND academic_unit_name = 'B. Des (Hons.)';
UPDATE organisation_courses SET academic_unit_name = 'BA LLB (Hons.)', program_level_id = 1, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o79 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-s3qo' AND course_id = @c54 AND academic_unit_name = 'Bachelor of Arts (Hons. with Research) Applied Psychology';
UPDATE organisation_courses SET academic_unit_name = 'BA LLB (Hons.)', program_level_id = 1, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-kaod' AND course_id = @c54 AND academic_unit_name = 'Bachelor of Arts (Hons. with Research) Applied Psychology';
UPDATE organisation_courses SET academic_unit_name = 'BA LLB (Hons.)', program_level_id = 1, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-sxyk' AND course_id = @c54 AND academic_unit_name = 'Bachelor of Arts (Hons. with Research) Applied Psychology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'BA LLB (Hons.)', program_level_id = 1, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o78 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-dwgf' AND course_id = @c54 AND academic_unit_name = 'Bachelor of Arts (Hons. with Research) Applied Psychology';
UPDATE organisation_courses SET curriculum = NULL, course_id = @c729, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bcom-hons-with-certified-public-accountant-ivkh' AND course_id = @c76;
UPDATE organisation_courses SET academic_unit_name = 'B. Tech in Electronics Engineering (VLSI Design and Technology)', program_level_id = 1, stream_offered_id = 48, discipline_id = 74, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mtech-in-mechanical-engineering-blud' AND course_id = @c93 AND academic_unit_name = 'M.Tech in Mechanical engineering';
UPDATE organisation_courses SET academic_unit_name = 'B. Tech in Electronics Engineering (VLSI Design and Technology)', program_level_id = 1, stream_offered_id = 48, discipline_id = 74, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'm-tech-electronics-and-communication-engineering-vlsi-design-and-technology-np44' AND course_id = @c93 AND academic_unit_name = 'M. Tech Electronics and Communication Engineering (VLSI Design and Technology)';
UPDATE organisation_courses SET academic_unit_name = 'BA Sociology (Hons.)', program_level_id = 1, stream_offered_id = 52, discipline_id = 53, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'ma-applied-psychology-h5oc' AND course_id = @c96 AND academic_unit_name = 'M.A. Applied Psychology';
UPDATE organisation_courses SET academic_unit_name = 'BA Sociology (Hons.)', program_level_id = 1, stream_offered_id = 52, discipline_id = 53, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bsc-in-psychology-gift' AND course_id = @c96 AND academic_unit_name = 'B.Sc in psychology';
UPDATE organisation_courses SET course_id = @c3167, updated_at = NOW() WHERE organisation_id = @o75 AND slug = 'dm-in-gastroenterology-pmz2' AND course_id = @c103;
UPDATE organisation_courses SET academic_unit_name = 'B.Sc in Microbiology', program_level_id = 1, stream_offered_id = 20, discipline_id = 39, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'msc-chemistry-6iyv' AND course_id = @c108 AND academic_unit_name = 'M.Sc Chemistry';
UPDATE organisation_courses SET admission_process = NULL, placement_details = NULL, academic_unit_name = 'BBA LLB [ HONS.]', program_level_id = 1, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bachelor-of-business-administration-health-care-management-jqcq' AND course_id = @c116 AND academic_unit_name = 'Bachelor of Business Administration (Health Care Management)';
UPDATE organisation_courses SET academic_unit_name = 'BBA LLB [ HONS.]', program_level_id = 1, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bachelor-of-business-administration-health-care-management-tfg2' AND course_id = @c116 AND academic_unit_name = 'Bachelor of Business Administration (Health Care Management)';
UPDATE organisation_courses SET academic_unit_name = 'BBA LLB [ HONS.]', program_level_id = 1, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o78 AND slug = 'bachelor-of-business-administration-bfsi-p3x2' AND course_id = @c116 AND academic_unit_name = 'Bachelor of Business Administration (BFSI)';
UPDATE organisation_courses SET career_prospects = NULL, duration = NULL, academic_unit_name = 'BBA with Business Analytics', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-business-administration-em20' AND course_id = @c130 AND academic_unit_name = 'Diploma in Business administration';
UPDATE organisation_courses SET academic_unit_name = 'BBA in Finance', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mba-human-resource-analytics-o3xw' AND course_id = @c134 AND academic_unit_name = 'MBA Human Resource Analytics';
UPDATE organisation_courses SET course_id = @c4413, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'md-hom-materia-medica-kfdu' AND course_id = @c171;
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. in Geology', program_level_id = 1, stream_offered_id = 50, discipline_id = 45, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'msc-mathematics-gmcm' AND course_id = @c179 AND academic_unit_name = 'M.Sc Mathematics';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc Hons Biotechnology', program_level_id = 1, stream_offered_id = 51, discipline_id = 38, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-in-biotechnology-p71g' AND course_id = @c183 AND academic_unit_name = 'M.Sc in Biotechnology';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. (Hons.) Microbiology', program_level_id = 1, stream_offered_id = 20, discipline_id = 39, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-immunology-and-microbiology-peff' AND course_id = @c190 AND academic_unit_name = 'M.Sc. Immunology and Microbiology';
UPDATE organisation_courses SET duration = NULL, eligibility = NULL, academic_unit_name = 'BCA', program_level_id = 1, stream_offered_id = 34, discipline_id = 26, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'mtech-artificial-intelligence-9l6d' AND course_id = @c209 AND academic_unit_name = 'M.Tech (Artificial Intelligence)';
UPDATE organisation_courses SET academic_unit_name = 'BCA', program_level_id = 1, stream_offered_id = 34, discipline_id = 26, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'bsc-hons-in-computer-science-0zxo' AND course_id = @c209 AND academic_unit_name = 'B.Sc Hons in Computer Science';
UPDATE organisation_courses SET curriculum = NULL, eligibility = NULL, course_id = @c670, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-artificial-intelligence-fobc' AND course_id = @c209;
UPDATE organisation_courses SET curriculum = NULL, eligibility = NULL, course_id = @c619, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-in-computer-science-nwht' AND course_id = @c209;
UPDATE organisation_courses SET academic_unit_name = 'BCA', program_level_id = 1, stream_offered_id = 34, discipline_id = 26, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'bachelor-of-arts-hons-with-research-applied-psychology-wr4d' AND course_id = @c209 AND academic_unit_name = 'Bachelor of Arts (Hons. with Research) Applied Psychology';
UPDATE organisation_courses SET career_prospects = NULL, academic_unit_name = 'B.Com Hons', program_level_id = 1, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mba-in-financial-management-qwjk' AND course_id = @c210 AND academic_unit_name = 'MBA in Financial Management';
UPDATE organisation_courses SET course_id = @c1590, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'md-anatomy-kazf' AND course_id = @c235;
UPDATE organisation_courses SET academic_unit_name = 'B.Sc (Hons./Hons. with Research) Statistics & Data Science', program_level_id = 1, stream_offered_id = 20, discipline_id = 43, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'msc-statistics-u4en' AND course_id = @c420 AND academic_unit_name = 'M.Sc. Statistics';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc (Health Information Management)', program_level_id = 1, stream_offered_id = 55, discipline_id = 59, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bpt-bachelors-in-physiotherapy-swpt' AND course_id = @c434 AND academic_unit_name = 'BPT (Bachelors in Physiotherapy)';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Ayurvedic Medicine & Surgery', program_level_id = 1, stream_offered_id = 75, discipline_id = 111, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'md-community-medicine-pf5m' AND course_id = @c437 AND academic_unit_name = 'MD Community Medicine';
UPDATE organisation_courses SET course_id = @c5946, updated_at = NOW() WHERE organisation_id = @o75 AND slug = 'doctor-of-pharmacy-post-baccalaureate-bka1' AND course_id = @c442;
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Pharmacy (Practice)', program_level_id = 1, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o69 AND slug = 'doctor-of-pharmacy-post-baccalaureate-ingj' AND course_id = @c442 AND academic_unit_name = 'Doctor of Pharmacy (Post Baccalaureate)';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech in Data Science', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bsc-artificial-intelligence-5nk6' AND course_id = @c463 AND academic_unit_name = 'B.Sc. (Artificial Intelligence)';
UPDATE organisation_courses SET academic_unit_name = 'B. Tech – Electrical and Electronics Engineering', program_level_id = 1, stream_offered_id = 48, discipline_id = 20, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bca-ai-ml-f0qd' AND course_id = @c467 AND academic_unit_name = 'BCA AI & ML';
UPDATE organisation_courses SET academic_unit_name = 'B.A. Economics', program_level_id = 1, stream_offered_id = 52, discipline_id = 54, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'bsc-hons-mathematics-frn4' AND course_id = @c518 AND academic_unit_name = 'B.Sc. (Hons.) Mathematics';
UPDATE organisation_courses SET course_id = @c2330, updated_at = NOW() WHERE organisation_id = @o75 AND slug = 'm-d-in-panchakarma-vdur' AND course_id = @c537;
UPDATE organisation_courses SET academic_unit_name = 'B Tech Biomedical Engineering', program_level_id = 1, stream_offered_id = 48, discipline_id = 38, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'm-tech-biotechnology-puqk' AND course_id = @c582 AND academic_unit_name = 'M Tech Biotechnology';
UPDATE organisation_courses SET academic_unit_name = 'B Tech Food Technology', program_level_id = 1, stream_offered_id = 48, discipline_id = 48, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mtech-in-computer-science-engineering-0hx8' AND course_id = @c588 AND academic_unit_name = 'M.Tech in Computer science & engineering';
UPDATE organisation_courses SET course_id = @c5608, updated_at = NOW() WHERE organisation_id = @o75 AND slug = 'mch-in-plastic-surgery-eqgb' AND course_id = @c603;
UPDATE organisation_courses SET academic_unit_name = 'B.Tech in Mechatronics', program_level_id = 1, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mtech-in-electronics-communication-1d7x' AND course_id = @c616 AND academic_unit_name = 'M.Tech in Electronics & Communication';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech in Mechatronics', program_level_id = 1, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-marine-engineering-yvqe' AND course_id = @c616 AND academic_unit_name = 'Diploma in Marine Engineering';
UPDATE organisation_courses SET course_id = @c489, updated_at = NOW() WHERE organisation_id = @o78 AND slug = 'mpt-obstetrics-gynaecology-hl8q' AND course_id = @c649;
UPDATE organisation_courses SET course_id = @c802, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'master-of-dental-surgery-in-oral-medicine-radiology-hgje' AND course_id = @c653;
UPDATE organisation_courses SET curriculum = NULL, admission_process = NULL, fees_structure = NULL, course_id = @c802, updated_at = NOW() WHERE organisation_id = @o75 AND slug = 'master-of-dental-surgery-in-oral-medicine-and-radiology-bpod' AND course_id = @c653;
UPDATE organisation_courses SET academic_unit_name = 'B.Tech + M.Tech (Computer Science & Engineering) (Dual Degree)', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'btech-cse-quantum-computing-cfco' AND course_id = @c699 AND academic_unit_name = 'B.Tech CSE – Quantum Computing';
UPDATE organisation_courses SET course_id = @c624, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bdes-interior-design-mcvx' AND course_id = @c735;
UPDATE organisation_courses SET academic_unit_name = 'MDS in Oral Pathology and Microbiology', program_level_id = 2, stream_offered_id = 74, discipline_id = 109, updated_at = NOW() WHERE organisation_id = @o78 AND slug = 'msc-microbiology-fyk6' AND course_id = @c803 AND academic_unit_name = 'M.Sc Microbiology';
UPDATE organisation_courses SET academic_unit_name = 'MDS in Orthodontics & Dentofacial Orthopaedics', program_level_id = 2, stream_offered_id = 74, discipline_id = 109, updated_at = NOW() WHERE organisation_id = @o78 AND slug = 'mpt-orthopedics-a2x8' AND course_id = @c804 AND academic_unit_name = 'MPT Orthopedics';
UPDATE organisation_courses SET academic_unit_name = 'B.Com (Hons.) International Finance', program_level_id = 1, stream_offered_id = 49, discipline_id = 37, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-health-information-management-t1vf' AND course_id = @c824 AND academic_unit_name = 'M.Sc (Health Information Management)';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'M.Tech Transportation Engineering', program_level_id = 2, stream_offered_id = 48, discipline_id = 19, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-marine-engineering-d2zm' AND course_id = @c861 AND academic_unit_name = 'Diploma in Marine Engineering';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'BA (Hons.) Geography', program_level_id = 1, stream_offered_id = 52, discipline_id = 120, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'btech-in-computer-science-engineering-ewba' AND course_id = @c865 AND academic_unit_name = 'B.Tech in Computer science & engineering';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'MA Geography', program_level_id = 2, stream_offered_id = 52, discipline_id = 120, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-hons-with-research-ycxp' AND course_id = @c870 AND academic_unit_name = 'B.Sc (Hons. With Research)';
UPDATE organisation_courses SET academic_unit_name = 'BBA International Business', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'diploma-in-business-administration-auxs' AND course_id = @c871 AND academic_unit_name = 'Diploma in Business administration';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Sc. Chemistry (Organic / Inorganic / Physical)', program_level_id = 2, stream_offered_id = 20, discipline_id = 41, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-pcm-wc1d' AND course_id = @c914 AND academic_unit_name = 'B.Sc. - PCM';
UPDATE organisation_courses SET academic_unit_name = 'M.Des Interior Design', program_level_id = 2, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mplan-master-of-planning-urban-planning-u68o' AND course_id = @c927 AND academic_unit_name = 'M.Plan - Master of Planning (Urban Planning)';
UPDATE organisation_courses SET academic_unit_name = 'Post Graduate Diploma in Yogic Science (PGDYSc)', program_level_id = 3, stream_offered_id = 52, discipline_id = 136, updated_at = NOW() WHERE organisation_id = @o78 AND slug = 'master-of-arts-in-yoga-wz0r' AND course_id = @c933 AND academic_unit_name = 'Master of Arts in. Yoga';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. Nursing (Psychiatric Nursing)', program_level_id = 2, stream_offered_id = 73, discipline_id = 65, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'diploma-in-library-and-information-science-t5te' AND course_id = @c951 AND academic_unit_name = 'Diploma in Library and Information Science';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. Nursing (Child Health Nursing)', program_level_id = 2, stream_offered_id = 73, discipline_id = 65, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'msc-in-medical-technology-9w1r' AND course_id = @c952 AND academic_unit_name = 'M.Sc in Medical technology';
UPDATE organisation_courses SET course_id = @c90, updated_at = NOW() WHERE organisation_id = @o239 AND slug = 'btech-aerospace-csmc' AND course_id = @c955;
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Integrated B.Tech + M.Tech Aerospace Engineering', program_level_id = 1, stream_offered_id = 48, discipline_id = 23, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mtech-energy-and-environmental-management-8o42' AND course_id = @c955 AND academic_unit_name = 'M.Tech Energy and Environmental Management';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Social Work (BSW)', program_level_id = 1, stream_offered_id = 52, discipline_id = 117, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bba-with-business-analytics-gakf' AND course_id = @c991 AND academic_unit_name = 'BBA with Business Analytics';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Social Work (BSW)', program_level_id = 1, stream_offered_id = 52, discipline_id = 117, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-hons-social-work-dfki' AND course_id = @c991 AND academic_unit_name = 'BA ( Hons ) Social Work';
UPDATE organisation_courses SET academic_unit_name = 'M.A. Education', program_level_id = 2, stream_offered_id = 71, discipline_id = 114, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bcom-hons-with-integrated-us-cpa-in-corporate-finance-b0xz' AND course_id = @c1030 AND academic_unit_name = 'B.Com (Hons) with Integrated US CPA in Corporate Finance';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. (Agriculture) Entomology', program_level_id = 2, stream_offered_id = 69, discipline_id = 96, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'b-tech-biomedical-engineering-rx6n' AND course_id = @c1034 AND academic_unit_name = 'B Tech Biomedical Engineering';
UPDATE organisation_courses SET academic_unit_name = 'M.Pharm. Pharmaceutics', program_level_id = 2, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'pharmd-96ff' AND course_id = @c1047 AND academic_unit_name = 'Pharm.D';
UPDATE organisation_courses SET academic_unit_name = 'B.Com (Hons.) Applied Finance and Analytics', program_level_id = 1, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'bachelor-of-science-in-information-technology-jkpo' AND course_id = @c1049 AND academic_unit_name = 'Bachelor of Science in Information Technology';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Tech CSE (Computer Science and Business Systems)', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o72 AND slug = 'mtech-artificial-intelligence-za6i' AND course_id = @c1056 AND academic_unit_name = 'M.Tech (Artificial Intelligence)';
UPDATE organisation_courses SET academic_unit_name = 'M.Pharm. Industrial Pharmacy', program_level_id = 2, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'pharmd-pb-idoh' AND course_id = @c1064 AND academic_unit_name = 'Pharm.D (P.B)';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'M.Pharm. Industrial Pharmacy', program_level_id = 2, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'doctor-of-philosophy-v04u' AND course_id = @c1064 AND academic_unit_name = 'Doctor of Philosophy';
UPDATE organisation_courses SET course_id = @c55, updated_at = NOW() WHERE organisation_id = @o66 AND slug = 'bachelor-of-hotel-management-honshons-with-research-uidk' AND course_id = @c1065;
UPDATE organisation_courses SET academic_unit_name = 'Master of Physiotherapy (Musculoskeletal Science)', program_level_id = 2, stream_offered_id = 55, discipline_id = 76, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bpt-bachelors-in-physiotherapy-fefx' AND course_id = @c1072 AND academic_unit_name = 'BPT (Bachelors in Physiotherapy)';
UPDATE organisation_courses SET academic_unit_name = 'M.A. Defence & Strategic Studies', program_level_id = 2, stream_offered_id = 52, discipline_id = 123, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-technology-in-civil-engineering-construction-technology-bysc' AND course_id = @c1109 AND academic_unit_name = 'Bachelor of Technology in Civil Engineering (Construction Technology )';
UPDATE organisation_courses SET academic_unit_name = 'MA Anthropology', program_level_id = 2, stream_offered_id = 52, discipline_id = 121, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'msc-information-technology-honr' AND course_id = @c1142 AND academic_unit_name = 'M.Sc. Information Technology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'MA French', program_level_id = 2, stream_offered_id = 52, discipline_id = 125, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-hotel-management-5pgg' AND course_id = @c1155 AND academic_unit_name = 'Diploma in Hotel Management';
UPDATE organisation_courses SET academic_unit_name = 'MBA Pharmaceutical Management', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bachelor-of-hotel-management-catering-technology-bhmct-lateral-entry-rvoc' AND course_id = @c1227 AND academic_unit_name = 'Bachelor of Hotel Management & Catering Technology (BHMCT) - Lateral Entry';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Sc Food Science and Technology', program_level_id = 1, stream_offered_id = 51, discipline_id = 48, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'msc-in-food-technology-nlpx' AND course_id = @c1264 AND academic_unit_name = 'M.Sc in food technology';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc Food Science and Technology', program_level_id = 2, stream_offered_id = 51, discipline_id = 48, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'm-tech-food-technology-toe7' AND course_id = @c1266 AND academic_unit_name = 'M Tech Food Technology';
UPDATE organisation_courses SET academic_unit_name = 'B.A. (Hons.) Political Science', program_level_id = 1, stream_offered_id = 52, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-library-and-information-science-tc2w' AND course_id = @c1274 AND academic_unit_name = 'Diploma in Library and Information Science';
UPDATE organisation_courses SET academic_unit_name = 'B.A. (Hons.) Political Science', program_level_id = 1, stream_offered_id = 52, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bsc-film-studies-9ryr' AND course_id = @c1274 AND academic_unit_name = 'B.Sc. Film Studies';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Des Product Design', program_level_id = 1, stream_offered_id = 47, discipline_id = 73, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'master-of-design-bxfk' AND course_id = @c1283 AND academic_unit_name = 'Master of design';
UPDATE organisation_courses SET academic_unit_name = 'B.Com (Hons.) International Accounting & Finance with ACCA', program_level_id = 1, stream_offered_id = 49, discipline_id = 37, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bachelor-of-business-administration-global-business-management-9eaq' AND course_id = @c1288 AND academic_unit_name = 'Bachelor of Business Administration (Global Business Management)';
UPDATE organisation_courses SET fees = NULL, total_fees = NULL, duration = NULL, academic_unit_name = 'B.Tech + M.Tech (Electronics & Communication Engineering) (Dual Degree)', program_level_id = 1, stream_offered_id = 48, discipline_id = 21, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'master-of-technology-in-sustainability-engineering-leta' AND course_id = @c1335 AND academic_unit_name = 'Master of Technology in Sustainability Engineering';
UPDATE organisation_courses SET academic_unit_name = 'M.Arch Urban Design', program_level_id = 2, stream_offered_id = 58, discipline_id = 62, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'mba-in-ai-g2it' AND course_id = @c1348 AND academic_unit_name = 'MBA in AI';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech + M.Tech (Chemical Engineering) (Dual Degree)', program_level_id = 1, stream_offered_id = 48, discipline_id = 100, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'm-tech-biotechnology-j43e' AND course_id = @c1350 AND academic_unit_name = 'M Tech Biotechnology';
UPDATE organisation_courses SET academic_unit_name = 'M.Pharm Pharmaceutical Quality Assurance', program_level_id = 2, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'pharmd-yqtx' AND course_id = @c1387 AND academic_unit_name = 'Pharm.D';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech Data Science', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'btech-artificial-intelligence-nlhx' AND course_id = @c1477 AND academic_unit_name = 'B.Tech (Artificial Intelligence)';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.Tech Data Science', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o81 AND slug = 'mba-data-science-r2ke' AND course_id = @c1477 AND academic_unit_name = 'MBA Data science';
UPDATE organisation_courses SET academic_unit_name = 'B.A. B.Ed.', program_level_id = 1, stream_offered_id = 71, discipline_id = 114, updated_at = NOW() WHERE organisation_id = @o72 AND slug = 'ba-liberal-education-m9iu' AND course_id = @c1500 AND academic_unit_name = 'B.A. (Liberal Education)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. B.Ed.', program_level_id = 1, stream_offered_id = 71, discipline_id = 114, updated_at = NOW() WHERE organisation_id = @o72 AND slug = 'bachelor-of-science-hons-in-agriculture-ni12' AND course_id = @c1501 AND academic_unit_name = 'Bachelor of Science (Hons.) in Agriculture';
UPDATE organisation_courses SET placement_details = NULL, academic_unit_name = 'BA Journalism and Media Studies', program_level_id = 1, stream_offered_id = 57, discipline_id = 61, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bsc-film-studies-rdcg' AND course_id = @c1504 AND academic_unit_name = 'B.Sc. Film Studies';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. Molecular Medicine', program_level_id = 2, stream_offered_id = 70, discipline_id = 67, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'diploma-in-business-administration-ixnc' AND course_id = @c1537 AND academic_unit_name = 'Diploma in Business administration';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Computer Science and Engineering Artificial Intelligence', program_level_id = 1, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bba-human-resource-management-xaxi' AND course_id = @c1586 AND academic_unit_name = 'BBA Human resource management';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bsc-artificial-intelligence-i1p0' AND course_id = @c1593 AND academic_unit_name = 'B.Sc. (Artificial Intelligence)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech Computer Science and Engineering Artificial Intelligence and Machine Learning', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'master-of-technology-in-health-safety-and-environment-engineering-ka8c' AND course_id = @c1593 AND academic_unit_name = 'Master of Technology in Health, Safety and Environment Engineering';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Tech Computer Science and Engineering Cyber Security', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'm-tech-cse-cyber-security-hsbw' AND course_id = @c1595 AND academic_unit_name = 'M. Tech – CSE (Cyber Security)';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Computer Science and Engineering Data Science', program_level_id = 1, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'mtech-artificial-intelligence-76f7' AND course_id = @c1596 AND academic_unit_name = 'M.Tech (Artificial Intelligence)';
UPDATE organisation_courses SET duration = NULL, eligibility = NULL, academic_unit_name = 'B.Tech Computer Science and Engineering Data Science', program_level_id = 1, updated_at = NOW() WHERE organisation_id = @o72 AND slug = 'mtech-in-computer-science-engineering-m5lu' AND course_id = @c1596 AND academic_unit_name = 'M.Tech in Computer science & engineering';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Tech Computer Science and Engineering Internet of Things', program_level_id = 1, updated_at = NOW() WHERE organisation_id = @o72 AND slug = 'm-tech-biotech-bz44' AND course_id = @c1597 AND academic_unit_name = 'M. Tech (Biotech)';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.A. Ancient History and Archaeology', program_level_id = 2, stream_offered_id = 52, discipline_id = 118, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'ba-honshons-with-research-in-history-mxvb' AND course_id = @c1742 AND academic_unit_name = 'BA (Hons./Hons. with Research) in History';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.A. Dance', program_level_id = 2, stream_offered_id = 47, discipline_id = 128, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'advanced-diploma-in-nautical-science-adns-0qmy' AND course_id = @c1753 AND academic_unit_name = 'Advanced Diploma in Nautical Science (ADNS)';
UPDATE organisation_courses SET academic_unit_name = 'M.A. Development Studies', program_level_id = 2, stream_offered_id = 52, discipline_id = 97, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-in-development-studies-ytm1' AND course_id = @c1755 AND academic_unit_name = 'M.Sc. in Development Studies';
UPDATE organisation_courses SET academic_unit_name = 'M.A. International Relations', program_level_id = 2, stream_offered_id = 52, discipline_id = 52, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-science-hons-with-research-cognitive-science-szxu' AND course_id = @c1777 AND academic_unit_name = 'Bachelor of Science (Hons. with Research) Cognitive Science';
UPDATE organisation_courses SET academic_unit_name = 'M.Ed', program_level_id = 2, stream_offered_id = 71, discipline_id = 114, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'babedspecial-education-hearing-impairment-hi-preparatory-stage-oeps' AND course_id = @c1848 AND academic_unit_name = 'B.A.B.Ed.Special Education (Hearing Impairment-HI Preparatory Stage)';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.Sc. Organic Chemistry', program_level_id = 2, stream_offered_id = 20, discipline_id = 41, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'bsc-hons-chemistry-utng' AND course_id = @c1927 AND academic_unit_name = 'B.Sc. (Hons.) Chemistry';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Tech Nanotechnology', program_level_id = 2, stream_offered_id = 48, discipline_id = 68, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-hons-with-research-ywdt' AND course_id = @c1965 AND academic_unit_name = 'B.Sc (Hons. With Research)';
UPDATE organisation_courses SET duration = NULL, fees = NULL, total_fees = NULL, academic_unit_name = 'M.Tech Computer Networks and Information Security', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'mca-oyhu' AND course_id = @c1982 AND academic_unit_name = 'MCA';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech Cyber Security', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-computer-applications-w9ix' AND course_id = @c2056 AND academic_unit_name = 'Diploma in Computer Applications';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. (Hons) Interior Design', program_level_id = 1, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'btech-in-information-technology-cwlc' AND course_id = @c2057 AND academic_unit_name = 'B.Tech in Information Technology';
UPDATE organisation_courses SET academic_unit_name = 'PG Diploma in Yoga Therapy', program_level_id = 3, discipline_id = 136, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bpt-bachelors-in-physiotherapy-75oe' AND course_id = @c2080 AND academic_unit_name = 'BPT (Bachelors in Physiotherapy)';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech Artificial Intelligence and Data Science', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'mca-computer-science-information-technology-rzqv' AND course_id = @c2090 AND academic_unit_name = 'MCA Computer Science & Information technology';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech in Mathematics and Computing', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'master-of-technology-in-health-safety-and-environment-engineering-msie' AND course_id = @c2128 AND academic_unit_name = 'Master of Technology in Health, Safety and Environment Engineering';
UPDATE organisation_courses SET academic_unit_name = 'M.Pharm in Pharmacy Practice', program_level_id = 2, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bachelor-of-hotel-management-catering-technology-bhmct-lateral-entry-qwti' AND course_id = @c2162 AND academic_unit_name = 'Bachelor of Hotel Management & Catering Technology (BHMCT) - Lateral Entry';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Pharm Pharmaceutical Biotechnology', program_level_id = 2, stream_offered_id = 72, discipline_id = 38, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'msc-clinical-psychology-f7u8' AND course_id = @c2163 AND academic_unit_name = 'MSc Clinical Psychology';
UPDATE organisation_courses SET academic_unit_name = 'M.Pharm Pharmaceutical Regulatory Affairs', program_level_id = 2, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'dpharm-aqrs' AND course_id = @c2164 AND academic_unit_name = 'D.Pharm';
UPDATE organisation_courses SET academic_unit_name = 'M.A. Journalism and Mass Communication', program_level_id = 2, stream_offered_id = 57, discipline_id = 61, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'med-education-zgw1' AND course_id = @c2165 AND academic_unit_name = 'M.Ed. Education';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech in Computer Science and Engineering (Cyber Security)', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'btech-cse-hons-in-cybersecurity-857h' AND course_id = @c2185 AND academic_unit_name = 'B.Tech CSE (Hons.) in Cybersecurity';
UPDATE organisation_courses SET academic_unit_name = 'MS (Ayurveda) Shalakya Tantra', program_level_id = 2, stream_offered_id = 75, discipline_id = 111, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'md-anesthesia-yftv' AND course_id = @c2326 AND academic_unit_name = 'MD Anesthesia';
UPDATE organisation_courses SET academic_unit_name = 'BHMS', program_level_id = 1, stream_offered_id = 75, discipline_id = 112, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'md-community-medicine-tm1r' AND course_id = @c2440 AND academic_unit_name = 'MD Community Medicine';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.A. International Studies', program_level_id = 2, stream_offered_id = 52, discipline_id = 52, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'bsc-hons-mathematics-0jcb' AND course_id = @c2554 AND academic_unit_name = 'B.Sc. (Hons.) Mathematics';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. Actuarial Science', program_level_id = 2, stream_offered_id = 49, discipline_id = 130, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bba-international-finance-and-accounting-with-acca-tnj7' AND course_id = @c2589 AND academic_unit_name = 'BBA International Finance And Accounting With ACCA';
UPDATE organisation_courses SET fees = NULL, duration = NULL, eligibility = NULL, academic_unit_name = 'M.Sc. Inorganic Chemistry', program_level_id = 2, stream_offered_id = 20, discipline_id = 41, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'bsc-food-technology-nj9x' AND course_id = @c2623 AND academic_unit_name = 'B.Sc Food Technology';
UPDATE organisation_courses SET career_prospects = NULL, duration = NULL, academic_unit_name = 'MBA Financial Management', program_level_id = 2, stream_offered_id = 41, discipline_id = 35, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-business-administration-scai' AND course_id = @c2716 AND academic_unit_name = 'Diploma in Business administration';
UPDATE organisation_courses SET academic_unit_name = 'MBA Logistics and Supply Chain Management', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bba-with-business-analytics-moqt' AND course_id = @c2719 AND academic_unit_name = 'BBA with Business Analytics';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech Automotive Systems Engineering', program_level_id = 2, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'bachelor-of-technology-in-civil-engineering-green-technology-and-sustainable-zvcu' AND course_id = @c2804 AND academic_unit_name = 'Bachelor of Technology in Civil Engineering (Green Technology and Sustainable )';
UPDATE organisation_courses SET fees = NULL, total_fees = NULL, duration = NULL, academic_unit_name = 'Advanced Diploma in Kuchipudi Classical Dance', program_level_id = 3, stream_offered_id = 47, discipline_id = 128, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'ma-in-political-science-gdiw' AND course_id = @c2848 AND academic_unit_name = 'MA in Political science';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Diploma in Light Music', program_level_id = 3, stream_offered_id = 47, discipline_id = 128, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'master-of-arts-in-yoga-ibc7' AND course_id = @c2852 AND academic_unit_name = 'Master of Arts in. Yoga';
UPDATE organisation_courses SET academic_unit_name = 'Diploma in Devotional Songs', program_level_id = 3, stream_offered_id = 47, discipline_id = 66, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'ma-arts-kxmr' AND course_id = @c2854 AND academic_unit_name = 'MA Arts';
UPDATE organisation_courses SET academic_unit_name = 'Diploma in Yoga', program_level_id = 3, stream_offered_id = 20, discipline_id = 136, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'ma-in-american-studies-is1f' AND course_id = @c2855 AND academic_unit_name = 'M.A. in American Studies';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech + M.Tech (Instrument Technology) (Dual Degree)', program_level_id = 1, stream_offered_id = 48, discipline_id = 21, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'mtech-in-ece-specialization-in-iot-5g-xotz' AND course_id = @c2860 AND academic_unit_name = 'M.Tech in ECE (Specialization in IoT & 5G)';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech + M.Tech (Civil Engineering) (Dual Degree)', program_level_id = 1, stream_offered_id = 48, discipline_id = 19, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'mtech-energy-and-environmental-management-xgsd' AND course_id = @c2861 AND academic_unit_name = 'M.Tech Energy and Environmental Management';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech + M.Tech (Electrical and Electronics Engineering) (Dual Degree)', program_level_id = 1, stream_offered_id = 48, discipline_id = 20, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'btech-electrical-engineering-q1sh' AND course_id = @c2862 AND academic_unit_name = 'B.Tech Electrical Engineering';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech + M.Tech (Mechanical Engineering) (Dual Degree)', program_level_id = 1, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'mtech-me-specialization-in-production-and-industrial-engineering-o0gu' AND course_id = @c2863 AND academic_unit_name = 'M.Tech ME (Specialization in Production and Industrial Engineering)';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.Tech Electronics and Instrumentation', program_level_id = 2, stream_offered_id = 48, discipline_id = 21, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'b-tech-biotechnology-ai-jvys' AND course_id = @c2867 AND academic_unit_name = 'B Tech Biotechnology AI';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'LL.M. Business Law', program_level_id = 2, stream_offered_id = 56, discipline_id = 60, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'bachelor-of-arts-in-journalism-and-mass-communication-hons-with-research-cwo5' AND course_id = @c2878 AND academic_unit_name = 'Bachelor of Arts in Journalism and Mass Communication (Hons. with Research)';
UPDATE organisation_courses SET academic_unit_name = 'Integrated M.Sc. Geology', program_level_id = 2, stream_offered_id = 50, discipline_id = 45, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'bsc-hons-in-geology-xiuf' AND course_id = @c2885 AND academic_unit_name = 'B.Sc (Hons.) in Geology';
UPDATE organisation_courses SET duration = NULL, eligibility = NULL, academic_unit_name = 'M.Sc Space Physics', program_level_id = 2, stream_offered_id = 20, discipline_id = 42, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'bsc-physics-dlyp' AND course_id = @c2889 AND academic_unit_name = 'B.Sc Physics';
UPDATE organisation_courses SET duration = NULL, eligibility = NULL, academic_unit_name = 'M.Sc Statistics with Computer Science', program_level_id = 2, stream_offered_id = 20, discipline_id = 130, updated_at = NOW() WHERE organisation_id = @o77 AND slug = 'bachelor-of-science-hons-with-research-cognitive-science-sza6' AND course_id = @c2890 AND academic_unit_name = 'Bachelor of Science (Hons. with Research) Cognitive Science';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. (Hons.) Food Science & Technology', program_level_id = 1, stream_offered_id = 51, discipline_id = 48, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'b-tech-food-technology-leet-qffy' AND course_id = @c2909 AND academic_unit_name = 'B Tech Food Technology LEET';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech VLSI and Embedded Systems', program_level_id = 2, stream_offered_id = 48, discipline_id = 74, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'mca-generative-agentic-ai-qfef' AND course_id = @c2981 AND academic_unit_name = 'MCA Generative & Agentic AI';
UPDATE organisation_courses SET academic_unit_name = 'M.A. English Language Teaching', program_level_id = 2, stream_offered_id = 52, discipline_id = 51, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'certificate-program-in-photography-and-cinematography-0tzn' AND course_id = @c3091 AND academic_unit_name = 'Certificate Program in Photography and Cinematography';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Electronics and Telecommunication Engineering', program_level_id = 1, stream_offered_id = 48, discipline_id = 21, updated_at = NOW() WHERE organisation_id = @o81 AND slug = 'mba-in-artificial-intelligence-and-data-science-4lyj' AND course_id = @c3098 AND academic_unit_name = 'MBA in Artificial Intelligence and Data Science';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. (Hons.) Life Sciences', program_level_id = 1, stream_offered_id = 70, discipline_id = 67, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-e5yg' AND course_id = @c3122 AND academic_unit_name = 'M.Sc (Neurosciences & Neurotechnology)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech Electrical Engineering (Electric Vehicle)', program_level_id = 1, stream_offered_id = 48, discipline_id = 20, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-marine-engineering-bpxk' AND course_id = @c3146 AND academic_unit_name = 'Diploma in Marine Engineering';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech Power System Engineering', program_level_id = 2, stream_offered_id = 48, discipline_id = 20, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'btech-cse-hons-in-cybersecurity-f6sn' AND course_id = @c3150 AND academic_unit_name = 'B.Tech CSE (Hons.) in Cybersecurity';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'MBA Hospitality Management', program_level_id = 2, stream_offered_id = 41, discipline_id = 56, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-human-resource-management-5aq3' AND course_id = @c3220 AND academic_unit_name = 'M.A. (Human Resource Management)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'BCA (Hons./Hons. with Research)', program_level_id = 1, stream_offered_id = 34, discipline_id = 26, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'btech-in-computer-science-engineering-uigq' AND course_id = @c3438 AND academic_unit_name = 'B.Tech in Computer science & engineering';
UPDATE organisation_courses SET academic_unit_name = 'B.Com (Honours) with ACCA Preparation', program_level_id = 1, stream_offered_id = 41, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bachelor-of-business-administration-logistics-supply-chain-management-hb8e' AND course_id = @c3457 AND academic_unit_name = 'Bachelor of Business Administration (Logistics & Supply Chain Management)';
UPDATE organisation_courses SET academic_unit_name = 'M.Plan', program_level_id = 2, stream_offered_id = 58, discipline_id = 62, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mdes-communication-design-qce0' AND course_id = @c3600 AND academic_unit_name = 'M.Des (Communication Design)';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Electronics and Communication Engineering', program_level_id = 1, stream_offered_id = 48, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mtech-electrical-power-systems-1nx9' AND course_id = @c3680 AND academic_unit_name = 'M.Tech. Electrical Power Systems';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Electronics and Communication Engineering', program_level_id = 1, stream_offered_id = 48, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bca-game-development-lhc9' AND course_id = @c3680 AND academic_unit_name = 'BCA Game Development';
UPDATE organisation_courses SET academic_unit_name = 'BBA Aviation, Hospitality, Travel and Tourism Management', program_level_id = 1, stream_offered_id = 41, discipline_id = 31, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'btech-it-2jey' AND course_id = @c3722 AND academic_unit_name = 'B.Tech IT';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Design (Building and Infrastructure)', program_level_id = 1, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'diploma-in-marine-engineering-daku' AND course_id = @c3723 AND academic_unit_name = 'Diploma in Marine Engineering';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc IT (Full Stack Web Development)', program_level_id = 1, stream_offered_id = 34, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bca-data-analytics-l0xj' AND course_id = @c3725 AND academic_unit_name = 'BCA Data Analytics';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc IT (Cloud Computing)', program_level_id = 1, stream_offered_id = 34, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'bca-cybersecurity-tsmu' AND course_id = @c3726 AND academic_unit_name = 'BCA Cybersecurity';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc IT (Big Data Analytics)', program_level_id = 1, stream_offered_id = 34, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mca-generative-agentic-ai-qw4j' AND course_id = @c3728 AND academic_unit_name = 'MCA Generative & Agentic AI';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Robotics and Artificial Intelligence', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bsc-physics-cyqg' AND course_id = @c3736 AND academic_unit_name = 'B.Sc Physics';
UPDATE organisation_courses SET academic_unit_name = 'M.Des Sound Design', program_level_id = 2, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'diploma-in-marine-engineering-gejj' AND course_id = @c3739 AND academic_unit_name = 'Diploma in Marine Engineering';
UPDATE organisation_courses SET academic_unit_name = 'M.Des Design and Artificial Intelligence', program_level_id = 2, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'b-design-qxh9' AND course_id = @c3740 AND academic_unit_name = 'B Design';
UPDATE organisation_courses SET academic_unit_name = 'M.Com Banking and Insurance', program_level_id = 2, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mba-in-artificial-intelligence-and-data-science-ute0' AND course_id = @c3756 AND academic_unit_name = 'MBA in Artificial Intelligence and Data Science';
UPDATE organisation_courses SET admission_process = NULL, placement_details = NULL, duration = NULL, academic_unit_name = 'MSW Human Resource Management', program_level_id = 2, stream_offered_id = 52, discipline_id = 117, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mba-digital-marketing-lph0' AND course_id = @c3769 AND academic_unit_name = 'MBA Digital Marketing';
UPDATE organisation_courses SET admission_process = NULL, placement_details = NULL, duration = NULL, academic_unit_name = 'M.A. Counseling Psychology', program_level_id = 2, stream_offered_id = 60, discipline_id = 55, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'mba-digital-marketing-20jj' AND course_id = @c3779 AND academic_unit_name = 'MBA Digital Marketing';
UPDATE organisation_courses SET academic_unit_name = 'Diploma in Performing Arts (Music)', program_level_id = 3, stream_offered_id = 47, discipline_id = 128, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'certificate-program-in-hindu-studies-trgf' AND course_id = @c3783 AND academic_unit_name = 'Certificate Program In Hindu Studies';
UPDATE organisation_courses SET academic_unit_name = 'Diploma in Performing Arts (Dance)', program_level_id = 3, stream_offered_id = 47, discipline_id = 128, updated_at = NOW() WHERE organisation_id = @o80 AND slug = 'btech-it-ae4c' AND course_id = @c3784 AND academic_unit_name = 'B.Tech IT';
UPDATE organisation_courses SET curriculum = NULL, course_id = @c73, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mtech-in-structural-engineering-rsch' AND course_id = @c3821;
UPDATE organisation_courses SET academic_unit_name = 'B.Tech in Civil Engineering (Geographical Information Systems and Remote Sensing)', program_level_id = 1, stream_offered_id = 48, discipline_id = 19, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mtech-construction-engineering-and-management-9iw8' AND course_id = @c3822 AND academic_unit_name = 'M.Tech Construction Engineering and Management';
UPDATE organisation_courses SET curriculum = NULL, course_id = @c758, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mtech-energy-and-environmental-management-zahf' AND course_id = @c3823;
UPDATE organisation_courses SET curriculum = NULL, course_id = @c641, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mtech-in-power-electronics-qatc' AND course_id = @c3825;
UPDATE organisation_courses SET academic_unit_name = 'B.Sc (Hons. with Research) Medical Microbiology', program_level_id = 1, stream_offered_id = 55, discipline_id = 87, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-library-and-information-science-nyqw' AND course_id = @c3830 AND academic_unit_name = 'Diploma in Library and Information Science';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. (Hons) Forensic Science with specialization in Forensic Physics and Ballistics', program_level_id = 1, stream_offered_id = 20, discipline_id = 131, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-library-and-information-science-a2bp' AND course_id = @c3836 AND academic_unit_name = 'Diploma in Library and Information Science';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech Chemical & Biochemical Engineering', program_level_id = 1, stream_offered_id = 48, discipline_id = 100, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bsc-biotechnology-ke6n' AND course_id = @c3843 AND academic_unit_name = 'B.Sc biotechnology';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech in Mechanical Engineering with Artificial Intelligence and Machine Learning', program_level_id = 1, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mtech-in-mechanical-engineering-oe7a' AND course_id = @c3845 AND academic_unit_name = 'M.Tech in Mechanical engineering';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Bachelor of Business Administration (BBA) Hospitality and Service Management', program_level_id = 1, stream_offered_id = 53, discipline_id = 57, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-hotel-management-d8la' AND course_id = @c3847 AND academic_unit_name = 'Diploma in Hotel Management';
UPDATE organisation_courses SET academic_unit_name = 'BBA Banking, Financial Services and Insurance', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mba-kr1l' AND course_id = @c3849 AND academic_unit_name = 'MBA';
UPDATE organisation_courses SET academic_unit_name = 'BBA Banking, Financial Services and Insurance', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mba-banking-financial-services-6swb' AND course_id = @c3849 AND academic_unit_name = 'MBA Banking & Financial services';
UPDATE organisation_courses SET academic_unit_name = 'BBA Financial Investment Analysis', program_level_id = 1, stream_offered_id = 41, discipline_id = 35, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bcom-ul67' AND course_id = @c3851 AND academic_unit_name = 'B.Com';
UPDATE organisation_courses SET admission_process = NULL, academic_unit_name = 'Bachelor of Vocation in Beauty & Wellness', program_level_id = 1, stream_offered_id = 53, discipline_id = 57, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'med-education-ebcq' AND course_id = @c3856 AND academic_unit_name = 'M.Ed. Education';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Vocation in Full Stack Development', program_level_id = 1, stream_offered_id = 34, discipline_id = 26, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'msc-in-development-studies-3x9a' AND course_id = @c3857 AND academic_unit_name = 'M.Sc. in Development Studies';
UPDATE organisation_courses SET placement_details = NULL, academic_unit_name = 'Bachelor of Vocation in Digital Marketing', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bsc-in-healthcare-lial' AND course_id = @c3858 AND academic_unit_name = 'B.Sc in Healthcare';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Bachelor of Vocation (Multimedia and Animation and Motion Design)', program_level_id = 1, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-business-administration-opwo' AND course_id = @c3859 AND academic_unit_name = 'Diploma in Business administration';
UPDATE organisation_courses SET career_prospects = NULL, academic_unit_name = 'B.Sc. (Industrial Automation) (Apprenticeship Embedded)', program_level_id = 1, stream_offered_id = 48, discipline_id = 20, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'b-design-zivp' AND course_id = @c3860 AND academic_unit_name = 'B Design';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'BA (Hons.) in Digital Media and Communication', program_level_id = 1, stream_offered_id = 57, discipline_id = 61, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'msc-in-strategic-communication-l5py' AND course_id = @c3880 AND academic_unit_name = 'M.Sc. in Strategic Communication';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'Bachelor of Science (BSc) in Cognitive Computing', program_level_id = 1, stream_offered_id = 34, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bca-industry-integrated-l8fi' AND course_id = @c3884 AND academic_unit_name = 'BCA industry integrated';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'BCA in Industry Oriented Specialization (Multimedia and Animation)', program_level_id = 1, stream_offered_id = 34, discipline_id = 26, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-computer-applications-rrcj' AND course_id = @c3885 AND academic_unit_name = 'Diploma in Computer Applications';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'BBA in Retail Management & Digital Marketing', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'mba-in-ai-t6r7' AND course_id = @c3897 AND academic_unit_name = 'MBA in AI';
UPDATE organisation_courses SET career_prospects = NULL, admission_process = NULL, fees = NULL, duration = NULL, academic_unit_name = 'BBA in Media Management', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'ba-in-journalism-mass-communication-6c2v' AND course_id = @c3900 AND academic_unit_name = 'BA in Journalism & mass communication';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. (Hons) in Chemistry with Specialization in Synthetic Chemistry', program_level_id = 1, stream_offered_id = 20, discipline_id = 41, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-business-administration-ivll' AND course_id = @c3902 AND academic_unit_name = 'Diploma in Business administration';
UPDATE organisation_courses SET academic_unit_name = 'B.A. (Hons.) French', program_level_id = 1, stream_offered_id = 52, discipline_id = 125, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-tamil-qwot' AND course_id = @c3906 AND academic_unit_name = 'M.A. Tamil';
UPDATE organisation_courses SET career_prospects = NULL, admission_process = NULL, duration = NULL, academic_unit_name = 'B.A. (Hons.) Japanese', program_level_id = 1, stream_offered_id = 52, discipline_id = 125, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'ma-in-english-pj20' AND course_id = @c3907 AND academic_unit_name = 'MA in English';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Pharmacy (Approved by Pharmacy Council of India and Accredited by NBA)', program_level_id = 1, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'dpharm-sffw' AND course_id = @c3908 AND academic_unit_name = 'D.Pharm';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. in Food Science and Dietetics', program_level_id = 2, stream_offered_id = 51, discipline_id = 50, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-computer-applications-l9lc' AND course_id = @c3929 AND academic_unit_name = 'Diploma in Computer Applications';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.Des Fashion Design', program_level_id = 2, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bdes-user-experience-and-interaction-design-vqef' AND course_id = @c3931 AND academic_unit_name = 'B.Des. (User Experience and Interaction Design)';
UPDATE organisation_courses SET academic_unit_name = 'M. Design in Interaction Design', program_level_id = 2, stream_offered_id = 20, discipline_id = 92, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'b-design-ksmx' AND course_id = @c3933 AND academic_unit_name = 'B Design';
UPDATE organisation_courses SET academic_unit_name = 'M.Tech in Computer Science and Engineering (Artificial Intelligence and Machine Learning)', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bba-operations-management-ffzh' AND course_id = @c3949 AND academic_unit_name = 'BBA Operations Management';
UPDATE organisation_courses SET admission_process = NULL, duration = NULL, eligibility = NULL, academic_unit_name = 'Post Graduate Diploma in Cyber Security with Artificial Intelligence', program_level_id = 2, stream_offered_id = 34, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'btech-in-computer-science-engineering-tqt1' AND course_id = @c3951 AND academic_unit_name = 'B.Tech in Computer science & engineering';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.Tech Quantum Technologies', program_level_id = 2, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'b-tech-cse-cloud-computing-xbfi' AND course_id = @c3952 AND academic_unit_name = 'B Tech CSE Cloud Computing';
UPDATE organisation_courses SET duration = NULL, eligibility = NULL, academic_unit_name = 'MBA in Retail Management & Digital Marketing', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-hotel-management-r0c0' AND course_id = @c3953 AND academic_unit_name = 'Diploma in Hotel Management';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'MBA in Media Management', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bsc-film-studies-kx44' AND course_id = @c3954 AND academic_unit_name = 'B.Sc. Film Studies';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'MBA in Media Management', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-travel-tourism-management-dhl6' AND course_id = @c3954 AND academic_unit_name = 'B.Sc. Travel & Tourism Management';
UPDATE organisation_courses SET academic_unit_name = 'Master of Pharmacy (Pharmacology) (Approved by Pharmacy Council of India)', program_level_id = 2, stream_offered_id = 72, discipline_id = 108, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bachelor-of-pharmacy-r2zo' AND course_id = @c3960 AND academic_unit_name = 'Bachelor of Pharmacy';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech in Computer Science and Engineering (Cyber Security and Digital Forensics)', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'diploma-in-computer-applications-dk9b' AND course_id = @c3973 AND academic_unit_name = 'Diploma in Computer Applications';
UPDATE organisation_courses SET academic_unit_name = 'Diploma in Mechanical Engineering (Electric Vehicle)', program_level_id = 3, stream_offered_id = 48, discipline_id = 63, updated_at = NOW() WHERE organisation_id = @o82 AND slug = 'bachelor-of-hotel-management-catering-technology-bhmct-lateral-entry-bsoi' AND course_id = @c3974 AND academic_unit_name = 'Bachelor of Hotel Management & Catering Technology (BHMCT) - Lateral Entry';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech CSE (Quantum Computing and Information Science)', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bsc-hons-mathematics-utm9' AND course_id = @c4150 AND academic_unit_name = 'B.Sc. (Hons.) Mathematics';
UPDATE organisation_courses SET academic_unit_name = 'BBA Business Studies', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'ba-sociology-2y5w' AND course_id = @c4154 AND academic_unit_name = 'BA Sociology';
UPDATE organisation_courses SET academic_unit_name = 'B.Com (Hons.) Advantage CMA', program_level_id = 1, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bba-with-business-analytics-n5si' AND course_id = @c4155 AND academic_unit_name = 'BBA with Business Analytics';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'BCA (Hons.) Game Development', program_level_id = 1, stream_offered_id = 34, discipline_id = 26, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'mca-full-stock-development-aigd' AND course_id = @c4159 AND academic_unit_name = 'MCA Full Stock Development';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech CSE (Blockchain Technologies)', program_level_id = 1, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bca-data-science-o0uk' AND course_id = @c4166 AND academic_unit_name = 'BCA Data science';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Tech IT (Augmented Reality and Virtual Reality)', program_level_id = 1, stream_offered_id = 48, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'mtech-artificial-intelligence-iqos' AND course_id = @c4167 AND academic_unit_name = 'M.Tech (Artificial Intelligence)';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Tech IT (Data Analytics)', program_level_id = 1, stream_offered_id = 48, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'm-tech-vlsi-embedded-system-design-al6c' AND course_id = @c4168 AND academic_unit_name = 'M. Tech – VLSI & Embedded System Design';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech Production Engineering', program_level_id = 1, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'mca-8f2a' AND course_id = @c4170 AND academic_unit_name = 'MCA';
UPDATE organisation_courses SET academic_unit_name = 'Diploma in Performing Arts', program_level_id = 3, stream_offered_id = 52, discipline_id = 128, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bachelor-of-arts-in-journalism-and-mass-communication-hons-with-research-flof' AND course_id = @c4171 AND academic_unit_name = 'Bachelor of Arts in Journalism and Mass Communication (Hons. with Research)';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'M.A. English (Creative Writing)', program_level_id = 2, stream_offered_id = 52, discipline_id = 51, updated_at = NOW() WHERE organisation_id = @o94 AND slug = 'bdes-interior-and-spatial-experience-design-v7cv' AND course_id = @c4172 AND academic_unit_name = 'B.Des. (Interior and Spatial Experience Design)';
UPDATE organisation_courses SET academic_unit_name = 'BA (Psychology, English)', program_level_id = 1, stream_offered_id = 60, discipline_id = 55, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-health-information-management-c0nm' AND course_id = @c4180 AND academic_unit_name = 'M.Sc (Health Information Management)';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Arts (Communication and Media, Psychology)', program_level_id = 1, stream_offered_id = 57, discipline_id = 61, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-neuro-physiology-technology-b8al' AND course_id = @c4183 AND academic_unit_name = 'M.Sc (Neuro-Physiology Technology)';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Arts (Performing Arts, Creative Media/Honours)', program_level_id = 1, stream_offered_id = 52, discipline_id = 66, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'ma-arts-6u9m' AND course_id = @c4188 AND academic_unit_name = 'MA Arts';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Business Administration (BBA) (Finance and Economics)', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'mba-with-hospital-administration-ba54' AND course_id = @c4194 AND academic_unit_name = 'MBA with Hospital Administration';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Business Administration (BBA) (Finance and International Business)', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'mba-finance-smjm' AND course_id = @c4195 AND academic_unit_name = 'MBA Finance';
UPDATE organisation_courses SET curriculum = NULL, eligibility = NULL, course_id = @c778, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'master-of-business-administration-healthcare-management-t88b' AND course_id = @c4195;
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Business Administration (BBA) (Finance and Marketing Analytics)', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'executive-mba-bwnh' AND course_id = @c4196 AND academic_unit_name = 'Executive MBA';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Commerce (International Accountancy and Finance) - Previously known as BBA (Finance and Accountancy)', program_level_id = 1, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'bachelor-of-science-hons-with-research-cognitive-science-0f0r' AND course_id = @c4205 AND academic_unit_name = 'Bachelor of Science (Hons. with Research) Cognitive Science';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Commerce (International Business Accounting) (Integrated with CPA Australia)', program_level_id = 1, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'mcom-for-international-finance-kbae' AND course_id = @c4206 AND academic_unit_name = 'M.Com for International Finance';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Science (Biotechnology, Forensic Science/ Honours)', program_level_id = 1, stream_offered_id = 70, discipline_id = 38, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-zoology-fvpj' AND course_id = @c4212 AND academic_unit_name = 'M.Sc. Zoology';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Science (Biotechnology, Zoology)', program_level_id = 1, stream_offered_id = 70, discipline_id = 38, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-botany-32d3' AND course_id = @c4213 AND academic_unit_name = 'M.Sc. Botany';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Bachelor of Science (Economics with Data Science)', program_level_id = 1, stream_offered_id = 52, discipline_id = 54, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'ma-in-economics-ez8m' AND course_id = @c4218 AND academic_unit_name = 'MA in Economics';
UPDATE organisation_courses SET academic_unit_name = 'Bachelor of Science Actuarial Science', program_level_id = 1, stream_offered_id = 49, discipline_id = 130, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-environmental-science-trjo' AND course_id = @c4222 AND academic_unit_name = 'M.Sc Environmental Science';
UPDATE organisation_courses SET curriculum = NULL, course_id = @c421, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'ba-honshons-with-research-in-international-relations-ucvw' AND course_id = @c4234;
UPDATE organisation_courses SET academic_unit_name = 'Integrated Teacher Education Programme (ITEP) BSc BEd', program_level_id = 1, stream_offered_id = 71, discipline_id = 114, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'bachelor-of-science-hons-in-agriculture-shev' AND course_id = @c4235 AND academic_unit_name = 'Bachelor of Science (Hons.) in Agriculture';
UPDATE organisation_courses SET academic_unit_name = 'Master of Science in Quantum Technologies (Research)', program_level_id = 2, stream_offered_id = 20, discipline_id = 42, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'btech-it-3h7q' AND course_id = @c4267 AND academic_unit_name = 'B.Tech IT';
UPDATE organisation_courses SET academic_unit_name = 'Master of Science Sustainable Development (Interdisciplinary Masters Programme)', program_level_id = 2, stream_offered_id = 50, discipline_id = 44, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'master-of-social-work-ndla' AND course_id = @c4275 AND academic_unit_name = 'Master of Social Work';
UPDATE organisation_courses SET academic_unit_name = 'Master of Social Work Clinical and Community Practice', program_level_id = 2, stream_offered_id = 52, discipline_id = 117, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'msc-in-development-studies-0wk0' AND course_id = @c4277 AND academic_unit_name = 'M.Sc. in Development Studies';
UPDATE organisation_courses SET curriculum = NULL, course_id = @c212, updated_at = NOW() WHERE organisation_id = @o93 AND slug = 'executive-mba-so7d' AND course_id = @c4278;
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.A. (Hons.) German', program_level_id = 1, stream_offered_id = 52, discipline_id = 125, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-applied-psychology-cthz' AND course_id = @c4607 AND academic_unit_name = 'M.A. Applied Psychology';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc Operations Research', program_level_id = 2, stream_offered_id = 20, discipline_id = 43, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'b-sc-applied-psychology-idty' AND course_id = @c4664 AND academic_unit_name = 'B. Sc. Applied Psychology';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Education', program_level_id = 4, stream_offered_id = 52, discipline_id = 66, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-bed-secondary-stage-rdl3' AND course_id = @c4932 AND academic_unit_name = 'B.Sc. B.Ed. Secondary Stage';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Civil Engineering', program_level_id = 4, stream_offered_id = 48, discipline_id = 19, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-technology-in-civil-engineering-construction-technology-au5y' AND course_id = @c4937 AND academic_unit_name = 'Bachelor of Technology in Civil Engineering (Construction Technology )';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Mathematics', program_level_id = 4, stream_offered_id = 20, discipline_id = 43, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-mathematics-edtn' AND course_id = @c4946 AND academic_unit_name = 'M.Sc Mathematics';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Physics', program_level_id = 4, stream_offered_id = 20, discipline_id = 42, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-physics-dest' AND course_id = @c4947 AND academic_unit_name = 'B.Sc Physics';
UPDATE organisation_courses SET fees = NULL, academic_unit_name = 'Ph.D. in Chemistry', program_level_id = 4, stream_offered_id = 20, discipline_id = 41, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-hons-chemistry-ecq2' AND course_id = @c4949 AND academic_unit_name = 'B.Sc. (Hons.) Chemistry';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Physiotherapy', program_level_id = 4, stream_offered_id = 55, discipline_id = 76, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mpt-pediatrics-v9nh' AND course_id = @c4974 AND academic_unit_name = 'MPT ( Pediatrics )';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Tech. (Electric Vehicle Technology) for Working Professionals', program_level_id = 2, stream_offered_id = 48, discipline_id = 20, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-physics-hdg2' AND course_id = @c4983 AND academic_unit_name = 'B.Sc Physics';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'PG Diploma in Plant Protection', program_level_id = 2, stream_offered_id = 69, discipline_id = 96, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-chemistry-l87b' AND course_id = @c4985 AND academic_unit_name = 'M.Sc Chemistry';
UPDATE organisation_courses SET academic_unit_name = 'B.A. (Visual Effects, Animation & Comics) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-animation-ar23' AND course_id = @c4990 AND academic_unit_name = 'B.Sc. Animation';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. (Physics) (Engineering Physics / Semiconductor Physics) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 20, discipline_id = 42, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-physics-ix1o' AND course_id = @c4995 AND academic_unit_name = 'MSc Physics';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. (International)', program_level_id = 1, stream_offered_id = 20, discipline_id = 92, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mpharm-pharmaceutical-chemistry-wzsw' AND course_id = @c4996 AND academic_unit_name = 'M.Pharm. Pharmaceutical Chemistry';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Sc. (Forensic Sciences)', program_level_id = 2, stream_offered_id = 20, discipline_id = 131, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-forensic-science-rb13' AND course_id = @c4997 AND academic_unit_name = 'B.Sc Forensic Science';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Sc. Physics (with specialization in Astrophysics / Quantum Materials / Photonics and Quantum Optics / Material Sciences / Nuclear Physics)', program_level_id = 2, stream_offered_id = 20, discipline_id = 42, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-pcm-his7' AND course_id = @c4999 AND academic_unit_name = 'B.Sc. - PCM';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'M.Sc. (Chemistry) (1Yr)', program_level_id = 2, stream_offered_id = 20, discipline_id = 41, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mpharm-pharmaceutical-chemistry-bho7' AND course_id = @c5001 AND academic_unit_name = 'M.Pharm. Pharmaceutical Chemistry';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. (Mathematics) (1Yr)', program_level_id = 2, stream_offered_id = 20, discipline_id = 43, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-hons-in-computer-science-mjpe' AND course_id = @c5002 AND academic_unit_name = 'B.Sc Hons in Computer Science';
UPDATE organisation_courses SET academic_unit_name = 'B.Tech (Urban & Regional Planning)', program_level_id = 1, stream_offered_id = 58, discipline_id = 62, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mplan-master-of-planning-urban-planning-lxbb' AND course_id = @c5004 AND academic_unit_name = 'M.Plan - Master of Planning (Urban Planning)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Tech (Real Estate Development)', program_level_id = 2, stream_offered_id = 48, discipline_id = 19, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-technology-mechanical-engineering-robotics-drkw' AND course_id = @c5005 AND academic_unit_name = 'Bachelor of Technology Mechanical Engineering (Robotics)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Sc. (Artificial Intelligence & Data Analytics)', program_level_id = 2, stream_offered_id = 34, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-artificial-intelligence-kdma' AND course_id = @c5009 AND academic_unit_name = 'B.Sc. (Artificial Intelligence)';
UPDATE organisation_courses SET academic_unit_name = 'Integrated B.Tech-M.Tech (Biotechnology)', program_level_id = 1, stream_offered_id = 48, discipline_id = 38, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'btech-biotech-srde' AND course_id = @c5015 AND academic_unit_name = 'B.Tech (Biotech)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech. (Biotechnology) - 3 Continent', program_level_id = 1, stream_offered_id = 48, discipline_id = 38, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'm-tech-biotechnology-s1jv' AND course_id = @c5020 AND academic_unit_name = 'M Tech Biotechnology';
UPDATE organisation_courses SET academic_unit_name = 'B.Com. (Hons) - Financial Analytics', program_level_id = 1, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mcom-financial-technology-slnd' AND course_id = @c5030 AND academic_unit_name = 'M.Com Financial Technology';
UPDATE organisation_courses SET academic_unit_name = 'M.Com. (Forensic Accounting & Financial Investigation)', program_level_id = 2, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bcom-hons-corporate-accounting-and-financial-analysis-with-cma-us-dqxi' AND course_id = @c5033 AND academic_unit_name = 'B.Com. (Hons.) Corporate Accounting and Financial Analysis with CMA, US';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. (Cyber Security) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 34, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'm-tech-cse-cyber-security-qo8x' AND course_id = @c5039 AND academic_unit_name = 'M. Tech – CSE (Cyber Security)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.A. (Defence & Strategic Studies) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 52, discipline_id = 52, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-in-american-studies-b74w' AND course_id = @c5042 AND academic_unit_name = 'M.A. in American Studies';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Integrated B.A. B.Ed. Special and Inclusive Teacher Education Programme (ISITEP (LD))-Middle Stage', program_level_id = 1, stream_offered_id = 71, discipline_id = 114, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-in-educational-leadership-governance-r37k' AND course_id = @c5056 AND academic_unit_name = 'M.A. in Educational Leadership & Governance';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Tech (Nanotechnology)', program_level_id = 1, stream_offered_id = 48, discipline_id = 92, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'm-tech-biotechnology-mybh' AND course_id = @c5069 AND academic_unit_name = 'M Tech Biotechnology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Integrated B.Tech - M.Tech (Space Science)', program_level_id = 1, stream_offered_id = 48, discipline_id = 23, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-environmental-science-t7b3' AND course_id = @c5073 AND academic_unit_name = 'M.Sc Environmental Science';
UPDATE organisation_courses SET fees = NULL, total_fees = NULL, duration = NULL, academic_unit_name = 'Certificate Course (English Language Proficiency and Spoken Hindi)', program_level_id = 5, stream_offered_id = 52, discipline_id = 126, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-hons-liberal-arts-xknz' AND course_id = @c5079 AND academic_unit_name = 'BA (Hons) Liberal Arts';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.A. (English) (1Yr)', program_level_id = 2, stream_offered_id = 52, discipline_id = 51, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-english-zac4' AND course_id = @c5080 AND academic_unit_name = 'BA English';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'B.Des. (Fashion Communication)', program_level_id = 1, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mdes-communication-design-qnxs' AND course_id = @c5081 AND academic_unit_name = 'M.Des (Communication Design)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M. Design (Fashion & Textiles)', program_level_id = 2, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-design-product-design-hons-2blt' AND course_id = @c5083 AND academic_unit_name = 'Bachelor of Design - Product Design (Hons.)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.A. (Game Design & Development)', program_level_id = 1, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-in-american-studies-gu6e' AND course_id = @c5084 AND academic_unit_name = 'M.A. in American Studies';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. (Forensic Sciences) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 20, discipline_id = 92, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-forensic-science-buhx' AND course_id = @c5094 AND academic_unit_name = 'M.Sc. Forensic Science';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. (Forensic Sciences) (1Yr)', program_level_id = 2, stream_offered_id = 20, discipline_id = 131, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mcom-financial-technology-dysp' AND course_id = @c5095 AND academic_unit_name = 'M.Com Financial Technology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. (Geo-Informatics)', program_level_id = 1, stream_offered_id = 50, discipline_id = 46, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-bio-technology-bio-informatics-sale' AND course_id = @c5097 AND academic_unit_name = 'M.Sc (Bio-Technology & Bio-Informatics)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.A. (Geography) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 52, discipline_id = 66, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'master-of-social-work-xekw' AND course_id = @c5100 AND academic_unit_name = 'Master of Social Work';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.A. (Geography) (1Yr)', program_level_id = 2, stream_offered_id = 52, discipline_id = 120, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-gydf' AND course_id = @c5101 AND academic_unit_name = 'M.Sc (Neurosciences & Neurotechnology)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Diploma in Homoeopathic Oncology', program_level_id = 3, stream_offered_id = 75, discipline_id = 112, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-business-administration-health-care-management-mbey' AND course_id = @c5108 AND academic_unit_name = 'Bachelor of Business Administration (Health Care Management)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.A. (Hons) International Relations (3 Continent)', program_level_id = 1, stream_offered_id = 52, discipline_id = 52, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-in-international-relations-security-and-strategy-z7ol' AND course_id = @c5116 AND academic_unit_name = 'M.A. in International Relations, Security and Strategy';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.A. (International Relations) (1Yr)', program_level_id = 2, stream_offered_id = 52, discipline_id = 52, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-honshons-with-research-in-international-relations-0q64' AND course_id = @c5118 AND academic_unit_name = 'BA (Hons./Hons. with Research) in International Relations';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Certificate in Podcast & Vodcast', program_level_id = 5, stream_offered_id = 57, discipline_id = 61, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-acting-honourshonours-with-research-htni' AND course_id = @c5120 AND academic_unit_name = 'B.A. (Acting) (Honours/Honours with Research)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Certificate in Photography', program_level_id = 5, stream_offered_id = 47, discipline_id = 75, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-economics-hons-azat' AND course_id = @c5121 AND academic_unit_name = 'BA Economics (Hons.)';
UPDATE organisation_courses SET academic_unit_name = 'BBA (Financial Services and Markets)', program_level_id = 1, stream_offered_id = 41, discipline_id = 35, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mba-ai-for-human-resources-ahqa' AND course_id = @c5136 AND academic_unit_name = 'MBA AI for Human resources';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'BBA (Business Development)', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-environmental-science-mrha' AND course_id = @c5141 AND academic_unit_name = 'M.Sc Environmental Science';
UPDATE organisation_courses SET academic_unit_name = 'BBA (Real Estate and Urban Infrastructure) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'btech-cse-regional-language-quota-qepo' AND course_id = @c5157 AND academic_unit_name = 'B.Tech CSE (Regional Language Quota)';
UPDATE organisation_courses SET placement_details = NULL, academic_unit_name = 'MBA (Construction Project Management)', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mplan-master-of-planning-urban-planning-ted7' AND course_id = @c5161 AND academic_unit_name = 'M.Plan - Master of Planning (Urban Planning)';
UPDATE organisation_courses SET academic_unit_name = 'MBA (Real Estate and Urban Infrastructure)', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mtech-renewable-energy-x71l' AND course_id = @c5162 AND academic_unit_name = 'M.Tech Renewable Energy';
UPDATE organisation_courses SET academic_unit_name = 'MBA (Construction Economics & Quantity Surveying)', program_level_id = 2, stream_offered_id = 41, discipline_id = 28, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'mtech-in-biomedical-1h3z' AND course_id = @c5166 AND academic_unit_name = 'M.Tech in biomedical';
UPDATE organisation_courses SET academic_unit_name = 'Post Graduate Diploma (Microbial Fermentation Technology)', program_level_id = 2, stream_offered_id = 70, discipline_id = 39, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-geology-cr1x' AND course_id = @c5169 AND academic_unit_name = 'M.Sc. Geology';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'Post Graduate Diploma (Cosmetic Microbiology)', program_level_id = 2, stream_offered_id = 70, discipline_id = 39, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-in-environmental-science-mymp' AND course_id = @c5170 AND academic_unit_name = 'B.Sc in Environmental science';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. (Biomedical Science) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 70, discipline_id = 77, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-speech-language-pathology-sa3n' AND course_id = @c5172 AND academic_unit_name = 'M.Sc (Speech-Language Pathology)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.Sc. (Medical Lab Technology) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 55, discipline_id = 89, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-in-medical-technology-yedf' AND course_id = @c5173 AND academic_unit_name = 'M.Sc in Medical technology';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. (Molecular Cancer Biology)', program_level_id = 2, stream_offered_id = 70, discipline_id = 67, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'diploma-in-hotel-management-5uq9' AND course_id = @c5174 AND academic_unit_name = 'Diploma in Hotel Management';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'M.Sc. (Stem Cell and Regenerative Biology)', program_level_id = 2, stream_offered_id = 70, discipline_id = 67, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'doctor-of-philosophy-iqu6' AND course_id = @c5175 AND academic_unit_name = 'Doctor of Philosophy';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'B.Sc. (Nanoscience) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 20, discipline_id = 68, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'doctor-of-philosophy-ppbh' AND course_id = @c5179 AND academic_unit_name = 'Doctor of Philosophy';
UPDATE organisation_courses SET placement_details = NULL, duration = NULL, academic_unit_name = 'B.Sc. (Neurosciences) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 70, discipline_id = 67, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-uq7b' AND course_id = @c5182 AND academic_unit_name = 'M.Sc (Neurosciences & Neurotechnology)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'M.Sc. (Neurosciences)', program_level_id = 2, stream_offered_id = 70, discipline_id = 67, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-hons-with-research-j9mr' AND course_id = @c5183 AND academic_unit_name = 'B.Sc (Hons. With Research)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.A. (Hons) - Applied Psychology', program_level_id = 1, stream_offered_id = 60, discipline_id = 55, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-hons-with-research-p3yb' AND course_id = @c5193 AND academic_unit_name = 'B.Sc (Hons. With Research)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'B.A. (Hons) - Applied Psychology (International)', program_level_id = 1, stream_offered_id = 60, discipline_id = 55, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-4i2z' AND course_id = @c5195 AND academic_unit_name = 'M.Sc (Neurosciences & Neurotechnology)';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. (Medical Microbiology and Immunology) (Honours/Honours with Research)', program_level_id = 1, stream_offered_id = 55, discipline_id = 87, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-immunology-and-microbiology-sc7f' AND course_id = @c5217 AND academic_unit_name = 'M.Sc. Immunology and Microbiology';
UPDATE organisation_courses SET total_fees = NULL, duration = NULL, academic_unit_name = 'Ph.D. in Aerospace Engineering', program_level_id = 4, stream_offered_id = 48, discipline_id = 23, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'master-of-technology-in-sustainability-engineering-lztd' AND course_id = @c5220 AND academic_unit_name = 'Master of Technology in Sustainability Engineering';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Medical Physics', program_level_id = 4, stream_offered_id = 20, discipline_id = 42, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-in-medical-technology-ytfh' AND course_id = @c5222 AND academic_unit_name = 'B.Sc in Medical technology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Statistics', program_level_id = 4, stream_offered_id = 20, discipline_id = 130, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-forensic-science-6tfd' AND course_id = @c5223 AND academic_unit_name = 'B.Sc Forensic Science';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Artificial Intelligence', program_level_id = 4, stream_offered_id = 48, discipline_id = 17, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-artificial-intelligence-dqry' AND course_id = @c5225 AND academic_unit_name = 'B.Sc. (Artificial Intelligence)';
UPDATE organisation_courses SET total_fees = NULL, duration = NULL, academic_unit_name = 'Ph.D. in Cognitive Science', program_level_id = 4, stream_offered_id = 60, discipline_id = 55, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-neurosciences-neurotechnology-25my' AND course_id = @c5229 AND academic_unit_name = 'M.Sc (Neurosciences & Neurotechnology)';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Finance', program_level_id = 4, stream_offered_id = 49, discipline_id = 35, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bcom-hons-with-certified-public-accountant-pu2r' AND course_id = @c5230 AND academic_unit_name = 'B.Com (Hons.) with Certified Public Accountant';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Commerce', program_level_id = 4, stream_offered_id = 49, discipline_id = 34, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bcom-llb-hons-ypqq' AND course_id = @c5231 AND academic_unit_name = 'B.Com. LL.B. (Hons.)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Information Technology', program_level_id = 4, stream_offered_id = 34, discipline_id = 27, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-science-in-information-technology-w8ho' AND course_id = @c5232 AND academic_unit_name = 'Bachelor of Science in Information Technology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Defence & Strategic Studies', program_level_id = 4, stream_offered_id = 52, discipline_id = 123, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'm-tech-food-technology-q5bp' AND course_id = @c5234 AND academic_unit_name = 'M Tech Food Technology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Defence Technology', program_level_id = 4, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'm-tech-food-technology-qbia' AND course_id = @c5235 AND academic_unit_name = 'M Tech Food Technology';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'Ph.D. in Design', program_level_id = 4, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'master-of-design-cgpk' AND course_id = @c5236 AND academic_unit_name = 'Master of design';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Mechanical and Automation Engineering', program_level_id = 4, stream_offered_id = 48, discipline_id = 18, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-technology-mechanical-engineering-robotics-lxrc' AND course_id = @c5240 AND academic_unit_name = 'Bachelor of Technology Mechanical Engineering (Robotics)';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Fashion', program_level_id = 4, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-education-cncb' AND course_id = @c5247 AND academic_unit_name = 'Bachelor of Education';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Fine Arts', program_level_id = 4, stream_offered_id = 47, discipline_id = 127, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-hons-liberal-arts-evp8' AND course_id = @c5249 AND academic_unit_name = 'BA (Hons) Liberal Arts';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'Ph.D. in Forestry', program_level_id = 4, stream_offered_id = 69, discipline_id = 135, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-in-life-science-wpgz' AND course_id = @c5253 AND academic_unit_name = 'M.Sc in Life science';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Geo-Informatics and Remote Sensing', program_level_id = 4, stream_offered_id = 50, discipline_id = 46, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-acting-honourshonours-with-research-groz' AND course_id = @c5254 AND academic_unit_name = 'B.A. (Acting) (Honours/Honours with Research)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Translational Immunology', program_level_id = 4, stream_offered_id = 70, discipline_id = 67, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bsc-in-environmental-science-gbal' AND course_id = @c5256 AND academic_unit_name = 'B.Sc in Environmental science';
UPDATE organisation_courses SET fees = NULL, duration = NULL, academic_unit_name = 'Ph.D. in Molecular Homoeopathy', program_level_id = 4, stream_offered_id = 75, discipline_id = 112, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-business-administration-health-care-management-ua24' AND course_id = @c5258 AND academic_unit_name = 'Bachelor of Business Administration (Health Care Management)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Hospital Administration', program_level_id = 4, stream_offered_id = 41, discipline_id = 33, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-business-administration-health-care-management-tctf' AND course_id = @c5261 AND academic_unit_name = 'Bachelor of Business Administration (Health Care Management)';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Hospitality', program_level_id = 4, stream_offered_id = 53, discipline_id = 57, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-computer-applications-honors-with-research-g8cv' AND course_id = @c5262 AND academic_unit_name = 'Bachelor of Computer Applications (Honors with Research)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Microbial Technology', program_level_id = 4, stream_offered_id = 51, discipline_id = 39, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-in-medical-technology-v08d' AND course_id = @c5269 AND academic_unit_name = 'M.Sc in Medical technology';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Agriculture', program_level_id = 4, stream_offered_id = 69, discipline_id = 96, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'msc-agriculture-gdvu' AND course_id = @c5278 AND academic_unit_name = 'M.Sc. - Agriculture';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Psychology', program_level_id = 4, stream_offered_id = 60, discipline_id = 55, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ma-in-psychology-zts5' AND course_id = @c5282 AND academic_unit_name = 'MA in psychology';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Social Work', program_level_id = 4, stream_offered_id = 52, discipline_id = 117, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-hons-social-work-wzy7' AND course_id = @c5290 AND academic_unit_name = 'BA ( Hons ) Social Work';
UPDATE organisation_courses SET academic_unit_name = 'Ph.D. in Special Education', program_level_id = 4, stream_offered_id = 71, discipline_id = 115, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'ba-liberal-education-czu8' AND course_id = @c5294 AND academic_unit_name = 'B.A. (Liberal Education)';
UPDATE organisation_courses SET duration = NULL, academic_unit_name = 'Ph.D. in Travel and Tourism', program_level_id = 4, stream_offered_id = 53, discipline_id = 57, updated_at = NOW() WHERE organisation_id = @o74 AND slug = 'bachelor-of-business-administration-entrepreneurship-fbm-bcii' AND course_id = @c5295 AND academic_unit_name = 'Bachelor of Business Administration (Entrepreneurship & FBM)';
UPDATE organisation_courses SET academic_unit_name = 'B.Sc. in Hotel Operations & Tourism Studies', program_level_id = 1, stream_offered_id = 53, discipline_id = 56, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'certificate-course-in-multicuisine-zwwa' AND course_id = @c5340 AND academic_unit_name = 'Certificate Course in Multicuisine';
UPDATE organisation_courses SET eligibility = NULL, academic_unit_name = 'B.Sc. in Hospitality Studies', program_level_id = 1, stream_offered_id = 53, discipline_id = 57, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'mds-in-paediatric-and-preventive-dentistry-g0qa' AND course_id = @c5341 AND academic_unit_name = 'MDS in Paediatric and Preventive Dentistry';
UPDATE organisation_courses SET academic_unit_name = 'BA Languages (Spanish, Japanese, French, Mandarin, German)', program_level_id = 1, stream_offered_id = 52, discipline_id = 66, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'bachelor-of-computer-applications-honors-ihyp' AND course_id = @c5343 AND academic_unit_name = 'Bachelor of Computer Applications (Honors)';
UPDATE organisation_courses SET academic_unit_name = 'M.Arch in Advanced Computation in Architecture and Design', program_level_id = 2, stream_offered_id = 58, discipline_id = 62, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'certificate-program-in-hindu-studies-aslg' AND course_id = @c5357 AND academic_unit_name = 'Certificate Program In Hindu Studies';
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. in Immersive Media and Game Design', program_level_id = 2, stream_offered_id = 47, discipline_id = 58, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'bsc-hons-nutrition-and-dietetics-5jzg' AND course_id = @c5373 AND academic_unit_name = 'B.Sc Hons Nutrition and Dietetics';
UPDATE organisation_courses SET academic_unit_name = 'Certificate Program in Digital Filmmaking', program_level_id = 5, stream_offered_id = 57, discipline_id = 61, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'msc-medical-physics-briz' AND course_id = @c5421 AND academic_unit_name = 'M.Sc. Medical Physics';
UPDATE organisation_courses SET academic_unit_name = 'Certificate Course in Multicuisine (Italian, Mexican, Spanish, Thai)', program_level_id = 5, stream_offered_id = 53, discipline_id = 56, updated_at = NOW() WHERE organisation_id = @o70 AND slug = 'bachelor-of-science-hons-in-agriculture-obdr' AND course_id = @c5422 AND academic_unit_name = 'Bachelor of Science (Hons.) in Agriculture';

COMMIT;
