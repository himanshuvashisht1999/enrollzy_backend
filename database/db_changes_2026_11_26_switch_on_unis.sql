-- 26 Nov 2026: switch on 49 NIRF-ranked universities that were hidden (status 0), now that their ranks, NAAC/UGC
-- recognition, websites, programme fees/eligibility/admission/durations and NIRF placements are filled from official sources.
-- Import LAST, after: nirf_hidden_unis, units_ugc, hidden_websites, hidden_about (done), hidden_placements, hidden_programmes, website_fixes.
-- Kept hidden (too little official data could be read, or needs a hand check): 83 SRM Sikkim (no rank/recognition), 86 DBS Global
-- (no working website), 172 Kerala, 184 Madras, 186 ICT Mumbai, 209 Mysore, 212 Gujarat, 222 Acharya Nagarjuna, 225 GITAM
-- (sites blocked or unreadable), 192 Datta Meghe (website now shows another name), 242 Bharatidasan duplicate.
-- Re-runnable. To undo: same UPDATE with status = 0.
SET NAMES utf8mb4;
UPDATE organisations SET status = 1 WHERE organisation_type_id = 1 AND status = 0 AND slug IN (
  'indian-institute-of-science-iisc',
  'jawaharlal-nehru-university',
  'university-of-delhi',
  'birla-institute-of-technology-and-science-bits-pilani',
  'jadavpur-university',
  'homi-bhabha-national-institute',
  'indian-agricultural-research-institute',
  'university-of-hyderabad',
  'jss-academy-of-higher-education-research',
  'sastra-deemed-university',
  'osmania-university',
  'gauhati-university',
  'university-of-kashmir',
  'university-of-calcutta',
  'delhi-technological-university',
  'mahatma-gandhi-university',
  'alagappa-university',
  'bharathiar-university',
  'king-georges-medical-university',
  'university-of-jammu',
  'sathyabama-institute-of-science-and-technology',
  'university-of-mumbai',
  'iiit-hyderabad',
  'savitribai-phule-pune-university',
  'shiv-nadar-university',
  'bharati-vidyapeeth',
  'sri-ramachandra-institute-of-higher-education-research',
  'chettinad-academy-of-research-education',
  'punjab-agricultural-university',
  'bangalore-university',
  'banasthali-vidyapith',
  'sri-balaji-vidyapeeth',
  'tata-institute-of-social-sciences',
  'tamil-nadu-agricultural-university',
  'skuast-kashmir',
  'bharath-institute-of-higher-education-research',
  'central-university-of-punjab',
  'tezpur-university',
  'nitte-deemed-to-be-university',
  'jawaharlal-nehru-technological-university-hyderabad',
  'mizoram-university',
  'madurai-kamaraj-university',
  'maharishi-markandeshwar-university',
  'central-university-of-rajasthan',
  'sant-longowal-institute-of-engineering-technology',
  'periyar-university',
  'university-of-agricultural-sciences-bangalore',
  'manav-rachna-international-institute-of-research-studies',
  'indraprastha-institute-of-information-technology-delhi'
);
