-- Official websites for the 15 IITs added by AI import on 8 Nov 2026 (the AI import does not save a university's website).
-- Safe to run more than once: fills only an empty website, and only where the id and name both match.
UPDATE organisations o
JOIN (
          SELECT 716 id, 'Indian Institute of Technology Hyderabad' nm, 'https://www.iith.ac.in' site
UNION ALL SELECT 717, 'Indian Institute of Technology Bhubaneswar', 'https://www.iitbbs.ac.in'
UNION ALL SELECT 718, 'Indian Institute of Technology Indore', 'https://www.iiti.ac.in'
UNION ALL SELECT 719, 'Indian Institute of Technology Ropar', 'https://www.iitrpr.ac.in'
UNION ALL SELECT 720, 'Indian Institute of Technology Patna', 'https://www.iitp.ac.in'
UNION ALL SELECT 721, 'Indian Institute of Technology Guwahati', 'https://www.iitg.ac.in'
UNION ALL SELECT 722, 'Indian Institute of Technology Jammu', 'https://www.iitjammu.ac.in'
UNION ALL SELECT 723, 'Indian Institute of Technology Dharwad', 'https://www.iitdh.ac.in'
UNION ALL SELECT 724, 'Indian Institute of Technology Goa', 'https://www.iitgoa.ac.in'
UNION ALL SELECT 725, 'Indian Institute of Technology Mandi', 'https://www.iitmandi.ac.in'
UNION ALL SELECT 726, 'Indian Institute of Technology Gandhinagar', 'https://iitgn.ac.in'
UNION ALL SELECT 727, 'Indian Institute of Technology (BHU) Varanasi', 'https://www.iitbhu.ac.in'
UNION ALL SELECT 728, 'Indian Institute of Technology Bhilai', 'https://www.iitbhilai.ac.in'
UNION ALL SELECT 729, 'Indian Institute of Technology Palakkad', 'https://iitpkd.ac.in'
UNION ALL SELECT 730, 'Indian Institute of Technology Tirupati', 'https://www.iittp.ac.in'
) w ON w.id = o.id AND w.nm = o.name
SET o.official_website = w.site, o.updated_at = NOW()
WHERE COALESCE(o.official_website, '') = '';

-- check: all 15 should show a website
SELECT id, name, official_website FROM organisations WHERE id BETWEEN 716 AND 730 ORDER BY id;
