-- =========================================
-- PATIENT DUPLICATE VALIDATION
-- =========================================

SELECT
    patient_id,
    COUNT(*) AS duplicate_count
FROM staging.patients_clean
GROUP BY patient_id
HAVING COUNT(*) > 1;

-- =========================================
-- ENCOUNTER DUPLICATE VALIDATION
-- =========================================

SELECT
    encounter_id,
    COUNT(*) AS duplicate_count
FROM staging.encounters_clean
GROUP BY encounter_id
HAVING COUNT(*) > 1;

-- =========================================
-- ORGANIZATION DUPLICATE VALIDATION
-- =========================================

SELECT
    organization_id,
    COUNT(*) AS duplicate_count
FROM staging.organizations_clean
GROUP BY organization_id
HAVING COUNT(*) > 1;

-- =========================================
-- PROVIDER DUPLICATE VALIDATION
-- =========================================

SELECT
    provider_id,
    COUNT(*) AS duplicate_count
FROM staging.providers_clean
GROUP BY provider_id
HAVING COUNT(*) > 1;

-- =========================================
-- PAYER DUPLICATE VALIDATION
-- =========================================

SELECT
    payer_id,
    COUNT(*) AS duplicate_count
FROM staging.payers_clean
GROUP BY payer_id
HAVING COUNT(*) > 1;

-- ===========================================================
-- DUPLICATE CLAIM HEADER CHECK
-- ===========================================================

SELECT claim_header_id, COUNT(*)
FROM staging.claims_clean
GROUP BY claim_header_id
HAVING COUNT(*) > 1;

-- ===========================================================
-- DUPLICATE CLAIM LINE CHECK
-- ===========================================================

SELECT claim_line_id, COUNT(*)
FROM staging.claims_transaction_clean
GROUP BY claim_line_id
HAVING COUNT(*) > 1;