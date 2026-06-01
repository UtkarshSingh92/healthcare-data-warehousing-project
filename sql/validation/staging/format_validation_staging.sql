-- ===========================================================
-- FORMAT VALIDATION - STAGING LAYER
--
-- Purpose:
-- Identify structural and formatting issues in raw staging
-- data such as whitespace, casing inconsistencies,
-- empty strings, and malformed identifiers.
--
-- Note:
-- This layer does NOT validate correctness or domain rules.
-- It only checks data representation and structural hygiene.
-- ===========================================================


-- ===========================================================
-- 1. WHITESPACE ISSUES IN KEY FIELDS
-- ===========================================================

SELECT
  TRIM(state) AS state_clean,
  TRIM(gender) AS gender_clean,
  COUNT(*) AS record_count
FROM staging.patients_clean
WHERE state <> TRIM(state)
   OR gender <> TRIM(gender)
GROUP BY TRIM(state), TRIM(gender);


-- ===========================================================
-- 2. CASE INCONSISTENCY CHECKS
-- ===========================================================

SELECT COUNT(*) AS inconsistent_case, 'encounter_class' AS field_name
FROM staging.encounters_clean
WHERE encounter_class IS NOT NULL
  AND encounter_class <> LOWER(encounter_class)

UNION ALL

SELECT COUNT(*) AS inconsistent_case, 'organization_name' AS field_name
FROM staging.organizations_clean
WHERE organization_name IS NOT NULL
  AND organization_name <> INITCAP(LOWER(organization_name))

UNION ALL

SELECT COUNT(*) AS inconsistent_case, 'gender' AS field_name
FROM staging.patients_clean
WHERE gender IS NOT NULL
  AND gender <> UPPER(gender);


-- ===========================================================
-- 3. EMPTY STRING VS NULL CHECKS
-- ===========================================================

SELECT *
FROM staging.patients_clean
WHERE patient_id = ''
   OR gender = ''
   OR state = '';

UNION ALL

SELECT *
FROM staging.encounters_clean
WHERE encounter_start = ''
   OR encounter_stop = '';


-- ===========================================================
-- 4. NUMERIC / IDENTIFIER FORMAT ISSUES
-- ===========================================================

SELECT *
FROM staging.patients_clean
WHERE patient_id LIKE '% %'
   OR patient_id LIKE '%[^0-9]%';


-- ===========================================================
-- 5. DATE FIELD STRUCTURE CHECK (BASIC FORMAT SIGNAL)
-- ===========================================================

SELECT *
FROM staging.encounters_clean
WHERE encounter_start IS NULL
   OR encounter_stop IS NULL;


-- ===========================================================
-- 6. ORGANIZATION NAME STRUCTURAL CLEANLINESS
-- ===========================================================

SELECT *
FROM staging.organizations_clean
WHERE organization_name <> TRIM(organization_name)
   OR organization_name = ''
   OR organization_name IS NULL;