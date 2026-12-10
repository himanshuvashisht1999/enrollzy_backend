-- College pages fix (12 Nov 2026): description template said "is a Affiliated college". New variable {kind_a} ("an affiliated",
-- "a constituent"). Changes the template only if it is still the original one (not edited in the CRM). Safe to import twice.
SET NAMES utf8mb4;
UPDATE seo_pages SET
    description = '{name} in {city}, {state} is {kind_a} college of {university}. Courses, admission, address and contact details, with free counselling on {site}.',
    variables = 'name, university, university_short, city, state, kind, kind_a',
    updated_at = NOW()
WHERE page_key = 'college.detail'
  AND description = '{name} in {city}, {state} is a {kind} college of {university}. Courses, admission, address and contact details, with free counselling on {site}.';
