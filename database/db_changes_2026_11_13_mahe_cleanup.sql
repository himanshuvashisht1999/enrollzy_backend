-- MAHE programme clean-up (12 Nov 2026): the first programme batch was a scrambled template (programmes in unrelated departments,
-- e.g. Diploma in Marine Engineering and Class 11 under KMC). Checked against MAHE's own sitemap. Rows are switched OFF (status 0), never
-- deleted, together with their copies on constituent-college pages. Safe to import twice. Import any time: needs no upload.
SET NAMES utf8mb4;
START TRANSACTION;

-- 1. not an official programme of the department it was filed under (121)
-- 5574 M.SC (Medical Anatomy)
-- 5575 M.Sc in biochemistry
-- 5576 M.Sc Microbiology
-- 5577 M.Sc in Medical technology
-- 5578 MSc Clinical Psychology
-- 5579 M.Sc. Nursing
-- 5580 M.Sc. in Development Studies
-- 5581 MSc Nutrition and Dietetics
-- 5583 M.Sc. Marine Science
-- 5584 Master of Science (Anaesthesia & Operation Theater Technology)
-- 5585 BA ( Hons ) Social Work
-- 5590 MDS in Oral Medicine and Radiology
-- 5600 Master of Chirurgiae in Urology
-- 5601 Class 11 ( Non Med )
-- 5602 Diploma in Business administration
-- 5603 Advanced Diploma in Nautical Science (ADNS)
-- 5604 Diploma in Computer Applications
-- 5605 M.Ed. Education
-- 5606 Diploma in Library and Information Science
-- 5607 Diploma in Hotel Management
-- 5608 Diploma in Marine Engineering
-- 5609 Advanced Diploma in Marine Engineering (ADME)
-- 5610 MBA in AI
-- 5611 Observership in Surgical Oncology
-- 5612 B.Sc in Medical technology
-- 5613 Bachelor of Medical Laboratory Science (B.MLS)
-- 5623 M.Sc Microbiology
-- 5624 Post Graduate Program
-- 5625 Integrated BBA-MBA
-- 5626 Diploma in Marine Engineering
-- 5627 Diploma in Business administration
-- 5628 Diploma in Hotel Management
-- 5630 Master of Science (Anaesthesia & Operation Theater Technology)
-- 5631 Post Graduate Program
-- 5634 Bachelor of Science in Information Technology
-- 5635 Bachelor in Prosthetics and Orthotics
-- 5642 Bachelor of Science (Hons. with Research) Cognitive Science
-- 5647 Bachelor of Operation Theatre Technology
-- 5648 Bachelor of Respiratory Technology
-- 5660 M.Sc in Bioinformatics
-- 5662 M.Sc (Neurosciences & Neurotechnology)
-- 5666 Certificate Course in Allied Health Sciences
-- 5669 B.Tech IT
-- 5676 M.Sc (Neurosciences & Neurotechnology)
-- 5677 M.Sc in IT
-- 5678 Bachelor of Computer Applications (Honors with Research)
-- 5679 Certificate Course on Evidence Synthesis: Systematic Review & Meta-Analysis
-- 5681 Master of Science (Anaesthesia & Operation Theater Technology)
-- 5683 B.Sc in Medical technology
-- 5684 B.Sc (Hons. With Research)
-- 5685 Bachelor of Science (Hons. with Research) Cognitive Science
-- 5686 M.Sc Environmental Science
-- 5687 M.Sc. in Computer Science
-- 5690 M.Sc in Medical technology
-- 5691 Master of Science (Anaesthesia & Operation Theater Technology)
-- 5695 M.Sc (Neurosciences & Neurotechnology)
-- 5696 Post Graduate Program
-- 5697 BCA (Hons) Bioinformatics
-- 5699 MSc Clinical Psychology
-- 5701 Certificate Course in Clinical and Diagnostic Virology
-- 5702 BBA LLB
-- 5703 B.Com. LL.B. (Hons.)
-- 5704 B.Sc in Medical technology
-- 5706 Bachelor of Hotel Management & Catering Technology (BHMCT) - Lateral Entry
-- 5709 D.Pharm
-- 5715 MBA(online)
-- 5716 Bachelor of Computer Applications (Honors with Research)
-- 5721 M.Des (Communication Design)
-- 5722 Master of design
-- 5723 M.A. in Electoral Analysis and Management
-- 5725 B.Sc. (Hons.) Chemistry
-- 5728 B.Tech – CE (Integrated Design For Industrial Facilities )
-- 5734 Master of Technology in Health, Safety and Environment Engineering
-- 5737 M.Tech Computer Integrated Manufacturing
-- 5739 M Tech Food Technology
-- 5741 Master of Technology in Sustainability Engineering
-- 5744 M.Sc (Neurosciences & Neurotechnology)
-- 5745 M.Sc Economics
-- 5746 MSc Physics
-- 5749 Certificate Course in Laser Applications in Biology and Medicine
-- 5750 B.Sc Hons in Computer Science
-- 5751 B.Sc. Nautical Science
-- 5752 Bachelor of Science in Information Technology
-- 5753 Bachelor of Science (Hons. with Research) Cognitive Science
-- 5754 B.Sc. Life Science
-- 5756 B.Des Interior Design
-- 5757 Bachelor of Design - Fashion Design (Hons.)
-- 5759 M.Des (Communication Design)
-- 5760 Master of design
-- 5761 M.A. in Electoral Analysis and Management
-- 5765 Bachelor of Science (Hons. with Research) Cognitive Science
-- 5766 B.Sc. (Hons.) IT
-- 5768 M.Sc in IT
-- 5769 M.A. in India Studies
-- 5770 Post Graduate Program
-- 5771 B.Tech IT
-- 5775 Marketing
-- 5777 Master of Arts in. Yoga
-- 5778 Post Graduate Program
-- 5780 MBA
-- 5781 Master of Business Administration (Healthcare Management)
-- 5782 MBA Digital Business
-- 5783 Master of hotel management
-- 5784 Executive MBA
-- 5786 M.Phil. (Library & Information Science)
-- 5787 Post Graduate Program
-- 5789 B.A. (Hons.) Business Studies
-- 5791 M.A. in American Studies
-- 5793 Master of Arts in. Yoga
-- 5795 M.Sc in IT
-- 5798 B.Com. (Computer Applications)
-- 5800 M.Com Accounting & Finance
-- 5801 M.Sc (Health Information Management)
-- 5802 M.Com Financial Technology
-- 5803 Master of Science (Anaesthesia & Operation Theater Technology)
-- 5804 Marketing
-- 5806 MBA (Sports)
-- 5807 Post Graduate Program
-- 5810 Master of Science (Anaesthesia & Operation Theater Technology)
-- 5812 Post Graduate Program
-- 5814 Open Learning Course in Prevention & Control of Zoonotic Diseases
UPDATE organisation_courses c SET c.status = 0 WHERE c.organisation_id IN (SELECT id FROM organisations WHERE organisation_type_id = 2 AND affiliating_organisation_id = 146) AND c.status = 1 AND CHAR_LENGTH(c.slug) > 6
  AND LEFT(c.slug, CHAR_LENGTH(c.slug) - 6) IN ('msc-medical-anatomy-vuyc', 'msc-in-biochemistry-mjvs', 'msc-microbiology-60ig', 'msc-in-medical-technology-qn0l', 'msc-clinical-psychology-6zdw', 'msc-nursing-mogz', 'msc-in-development-studies-wa2v', 'msc-nutrition-and-dietetics-vocj', 'msc-marine-science-5fup', 'master-of-science-anaesthesia-operation-theater-technology-btga', 'ba-hons-social-work-aotm', 'mds-in-oral-medicine-and-radiology-7y0s', 'master-of-chirurgiae-in-urology-qjps', 'class-11-non-med-26to', 'diploma-in-business-administration-dbjx', 'advanced-diploma-in-nautical-science-adns-sklv', 'diploma-in-computer-applications-2drh', 'med-education-j1af', 'diploma-in-library-and-information-science-k94v', 'diploma-in-hotel-management-gaft', 'diploma-in-marine-engineering-pxzb', 'advanced-diploma-in-marine-engineering-adme-u0no', 'mba-in-ai-pazo', 'observership-in-surgical-oncology-7ugk', 'bsc-in-medical-technology-19zc', 'bachelor-of-medical-laboratory-science-bmls-gacd', 'msc-microbiology-umc7', 'post-graduate-program-8uwb', 'integrated-bba-mba-oini', 'diploma-in-marine-engineering-cggf', 'diploma-in-business-administration-0xkq', 'diploma-in-hotel-management-ba2q', 'master-of-science-anaesthesia-operation-theater-technology-4mt9', 'post-graduate-program-yldc', 'bachelor-of-science-in-information-technology-9bo7', 'bachelor-in-prosthetics-and-orthotics-imnr', 'bachelor-of-science-hons-with-research-cognitive-science-9goo', 'bachelor-of-operation-theatre-technology-kw5b', 'bachelor-of-respiratory-technology-ozoj', 'msc-in-bioinformatics-equy', 'msc-neurosciences-neurotechnology-nyjt', 'certificate-course-in-allied-health-sciences-qvlh', 'btech-it-xnoj', 'msc-neurosciences-neurotechnology-e2rc', 'msc-in-it-1ijr', 'bachelor-of-computer-applications-honors-with-research-bioi', 'certificate-course-on-evidence-synthesis-systematic-review-meta-analysis-djjg', 'master-of-science-anaesthesia-operation-theater-technology-gltw', 'bsc-in-medical-technology-62b9', 'bsc-hons-with-research-0sve', 'bachelor-of-science-hons-with-research-cognitive-science-ejgy', 'msc-environmental-science-fav9', 'msc-in-computer-science-4u4u', 'msc-in-medical-technology-5fyg', 'master-of-science-anaesthesia-operation-theater-technology-wmwg', 'msc-neurosciences-neurotechnology-zdqi', 'post-graduate-program-few6', 'bca-hons-bioinformatics-abtw', 'msc-clinical-psychology-orsm', 'certificate-course-in-clinical-and-diagnostic-virology-pi7f', 'bba-llb-6nhx', 'bcom-llb-hons-e2gm', 'bsc-in-medical-technology-j76v', 'bachelor-of-hotel-management-catering-technology-bhmct-lateral-entry-lcfg', 'dpharm-k6b8', 'mbaonline-8svm', 'bachelor-of-computer-applications-honors-with-research-vu8i', 'mdes-communication-design-rugh', 'master-of-design-auxl', 'ma-in-electoral-analysis-and-management-wxbd', 'bsc-hons-chemistry-fivi', 'btech-ce-integrated-design-for-industrial-facilities-orja', 'master-of-technology-in-health-safety-and-environment-engineering-jmpu', 'mtech-computer-integrated-manufacturing-ljqt', 'm-tech-food-technology-tesr', 'master-of-technology-in-sustainability-engineering-ojo7', 'msc-neurosciences-neurotechnology-l8fo', 'msc-economics-k2zz', 'msc-physics-9emc', 'certificate-course-in-laser-applications-in-biology-and-medicine-3qdr', 'bsc-hons-in-computer-science-oxxb', 'bsc-nautical-science-q4bu', 'bachelor-of-science-in-information-technology-jndx', 'bachelor-of-science-hons-with-research-cognitive-science-smbf', 'bsc-life-science-7i2c', 'bdes-interior-design-1mxg', 'bachelor-of-design-fashion-design-hons-th86', 'mdes-communication-design-uatn', 'master-of-design-hxkf', 'ma-in-electoral-analysis-and-management-bpt1', 'bachelor-of-science-hons-with-research-cognitive-science-uflo', 'bsc-hons-it-aisq', 'msc-in-it-uv5v', 'ma-in-india-studies-zcg3', 'post-graduate-program-okfx', 'btech-it-mbqr', 'marketing-zwh4', 'master-of-arts-in-yoga-sbms', 'post-graduate-program-sj3p', 'mba-jhds', 'master-of-business-administration-healthcare-management-goa9', 'mba-digital-business-3gzq', 'master-of-hotel-management-ubjx', 'executive-mba-qmab', 'mphil-library-information-science-dhxp', 'post-graduate-program-pzrg', 'ba-hons-business-studies-p4im', 'ma-in-american-studies-odjk', 'master-of-arts-in-yoga-81gq', 'msc-in-it-mau5', 'bcom-computer-applications-ui3e', 'mcom-accounting-finance-5hbk', 'msc-health-information-management-dpi5', 'mcom-financial-technology-b3bw', 'master-of-science-anaesthesia-operation-theater-technology-fcou', 'marketing-7ibn', 'mba-sports-etwn', 'post-graduate-program-l4fi', 'master-of-science-anaesthesia-operation-theater-technology-knkm', 'post-graduate-program-o74y', 'open-learning-course-in-prevention-control-of-zoonotic-diseases-ebtl') AND SUBSTRING(c.slug, -6, 1) = '-';
UPDATE organisation_courses SET status = 0 WHERE organisation_id = 146 AND status = 1 AND id IN (5574,5575,5576,5577,5578,5579,5580,5581,5583,5584,5585,5590,5600,5601,5602,5603,5604,5605,5606,5607,5608,5609,5610,5611,5612,5613,5623,5624,5625,5626,5627,5628,5630,5631,5634,5635,5642,5647,5648,5660,5662,5666,5669,5676,5677,5678,5679,5681,5683,5684,5685,5686,5687,5690,5691,5695,5696,5697,5699,5701,5702,5703,5704,5706,5709,5715,5716,5721,5722,5723,5725,5728,5734,5737,5739,5741,5744,5745,5746,5749,5750,5751,5752,5753,5754,5756,5757,5759,5760,5761,5765,5766,5768,5769,5770,5771,5775,5777,5778,5780,5781,5782,5783,5784,5786,5787,5789,5791,5793,5795,5798,5800,5801,5802,5803,5804,5806,5807,5810,5812,5814);

-- 2. PhD rows keep their place; the MD fee copied onto them is cleared (17)
UPDATE organisation_courses SET fees = NULL, fees_structure = NULL WHERE organisation_id = 146 AND id IN (5597,5629,5632,5665,5682,5688,5698,5700,5714,5724,5742,5747,5762,5772,5779,5796,5808) AND (course_id = 89 OR academic_unit_name = 'Doctor of Philosophy');
UPDATE organisation_courses c SET c.fees = NULL, c.fees_structure = NULL WHERE c.organisation_id IN (SELECT id FROM organisations WHERE organisation_type_id = 2 AND affiliating_organisation_id = 146) AND CHAR_LENGTH(c.slug) > 6
  AND LEFT(c.slug, CHAR_LENGTH(c.slug) - 6) IN ('doctor-of-philosophy-6p0z', 'doctor-of-philosophy-jrn1', 'doctor-of-philosophy-ul8g', 'doctor-of-philosophy-tzbp', 'doctor-of-philosophy-adwb', 'doctor-of-philosophy-gfdw', 'doctor-of-philosophy-knym', 'doctor-of-philosophy-j2qk', 'doctor-of-philosophy-l7oh', 'doctor-of-philosophy-ae1w', 'doctor-of-philosophy-vamp', 'doctor-of-philosophy-91id', 'doctor-of-philosophy-si27', 'doctor-of-philosophy-vup3', 'doctor-of-philosophy-mkoz', 'doctor-of-philosophy-rjut', 'doctor-of-philosophy-7yth') AND SUBSTRING(c.slug, -6, 1) = '-';

-- 3. same course twice in one department: the later row's details fill the kept row, then the later row is switched off (2)
-- 5592 keeps, 11194 folds in: Master of Surgery in General Surgery
UPDATE organisation_courses e JOIN organisation_courses l ON l.id = 11194 AND l.organisation_id = 146
  SET e.eligibility = COALESCE(NULLIF(e.eligibility, ''), l.eligibility), e.admission_process = COALESCE(NULLIF(e.admission_process, ''), l.admission_process),
      e.duration = COALESCE(NULLIF(e.duration, ''), l.duration), e.entrance_exam_ids = COALESCE(NULLIF(e.entrance_exam_ids, ''), l.entrance_exam_ids),
      e.program_level_id = COALESCE(e.program_level_id, l.program_level_id)
  WHERE e.id = 5592 AND e.organisation_id = 146 AND e.status = 1 AND l.status = 1;
-- 5595 keeps, 11199 folds in: Master of Surgery in Ophthalmology
UPDATE organisation_courses e JOIN organisation_courses l ON l.id = 11199 AND l.organisation_id = 146
  SET e.eligibility = COALESCE(NULLIF(e.eligibility, ''), l.eligibility), e.admission_process = COALESCE(NULLIF(e.admission_process, ''), l.admission_process),
      e.duration = COALESCE(NULLIF(e.duration, ''), l.duration), e.entrance_exam_ids = COALESCE(NULLIF(e.entrance_exam_ids, ''), l.entrance_exam_ids),
      e.program_level_id = COALESCE(e.program_level_id, l.program_level_id)
  WHERE e.id = 5595 AND e.organisation_id = 146 AND e.status = 1 AND l.status = 1;
UPDATE organisation_courses c SET c.status = 0 WHERE c.organisation_id IN (SELECT id FROM organisations WHERE organisation_type_id = 2 AND affiliating_organisation_id = 146) AND c.status = 1 AND CHAR_LENGTH(c.slug) > 6
  AND LEFT(c.slug, CHAR_LENGTH(c.slug) - 6) IN ('programme-11194', 'programme-11199') AND SUBSTRING(c.slug, -6, 1) = '-';
UPDATE organisation_courses SET status = 0 WHERE organisation_id = 146 AND status = 1 AND id IN (11194,11199);

-- 4. names that do not say what the programme is
UPDATE organisation_courses SET academic_unit_name = 'M.Sc. Biostatistics' WHERE id = 5674 AND organisation_id = 146 AND academic_unit_name <> 'M.Sc. Biostatistics';
COMMIT;
SELECT COUNT(*) AS mahe_active_programmes FROM organisation_courses WHERE organisation_id = 146 AND status = 1;
