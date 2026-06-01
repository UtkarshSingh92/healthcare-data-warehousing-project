-- ===========================================================
-- DATA PROFILING - STAGING LAYER
--
-- Purpose:
-- Understand data distribution, trends, and data quality
-- signals without enforcing validation rules.
-- ===========================================================

-- ===========================================================
-- 1. ENCOUNTER CLASS DISTRIBUTION (KEY BUSINESS DIMENSION)
-- Observation - Data drifting possible - implement standardization in curated layer
-- ===========================================================

SELECT encounter_class, COUNT(*) AS count
FROM staging.encounters_clean
GROUP BY encounter_class
ORDER BY count DESC;

-- ===========================================================
-- 2. ENCOUNTER DATE RANGE ANALYSIS
-- ===========================================================

SELECT
    MIN(encounter_start) AS min_encounter_date,
    MAX(encounter_start) AS max_encounter_date
FROM staging.encounters_clean;


-- ===========================================================
-- 3. FUTURE ENCOUNTER SIGNAL (ANOMALY INDICATOR, NOT VALIDATION)
-- ===========================================================

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN encounter_start > CURRENT_DATE THEN 1 ELSE 0 END) AS future_records,
    ROUND(
        100.0 * SUM(CASE WHEN encounter_start > CURRENT_DATE THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS future_percentage
FROM staging.encounters_clean;


-- ===========================================================
-- 4. PROVIDER SPECIALTY DISTRIBUTION
-- ===========================================================

SELECT provider_speciality , COUNT(*) AS count
FROM staging.providers_clean
GROUP BY provider_speciality
ORDER BY count DESC;


-- ===========================================================
-- 5. PAYER vs ORGANIZATION STRUCTURE OVERVIEW
-- ===========================================================

SELECT 'payers' AS entity, COUNT(*) FROM staging.payers_clean
UNION ALL
SELECT 'organizations', COUNT(*) FROM staging.organizations_clean;



-- ===================================================================================================
-- Encounter class value - Data Profiling
-- Observation:
-- Data drift may be present in encounter_class values.
-- Standardization should be applied in the curated transformation layer.
-- =================================================================================================

select distinct encounter_class from staging.encounters_clean;

-- ===========================================================
-- HEALTHCARE CLAIM TYPE DISTRIBUTION
-- ===========================================================

SELECT healthcare_claim_type_id1, COUNT(*) AS count
FROM staging.claims_clean
GROUP BY healthcare_claim_type_id1
ORDER BY count DESC;

-- ===========================================================
-- CLAIM SERVICE DATE RANGE
-- ===========================================================

SELECT
    MIN(service_date) AS min_service_date,
    MAX(service_date) AS max_service_date
FROM staging.claims_clean;

-- ===========================================================
-- CLAIM TRANSACTION TYPE DISTRIBUTION
-- ===========================================================

SELECT transaction_type, COUNT(*) AS count
FROM staging.claims_transaction_clean
GROUP BY transaction_type
ORDER BY count DESC;

-- ===========================================================
-- PROCEDURE CODE DISTRIBUTION
-- ===========================================================

SELECT procedure_code, COUNT(*) AS count
FROM staging.claims_transaction_clean
GROUP BY procedure_code
ORDER BY count DESC
LIMIT 20;

-- ===========================================================
-- CLAIM TRANSACTION FINANCIAL SUMMARY

-- Observation - Total Charges != Total Payment + Total Outstanding 
-- ===========================================================

SELECT
    SUM(line_total_amount) AS total_charges,
    SUM(total_payments) AS total_payments,
    SUM(total_adjustments) AS total_adjustments,
    SUM(outstanding_balance) AS total_outstanding
FROM staging.claims_transaction_clean;

