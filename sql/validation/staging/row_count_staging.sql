-- =========================================
-- ROW COUNT VALIDATION : PATIENTS
-- =========================================

SELECT
    'patients' AS table_name,
    (SELECT COUNT(*) FROM raw_data.patient) AS raw_count,
    (SELECT COUNT(*) FROM staging.patients_clean) AS staging_count;

-- =========================================
-- ROW COUNT VALIDATION : ENCOUNTERS
-- =========================================

SELECT
    'encounters' AS table_name,
    (SELECT COUNT(*) FROM raw_data.encounters) AS raw_count,
    (SELECT COUNT(*) FROM staging.encounters_clean) AS staging_count;

-- =========================================
-- ROW COUNT VALIDATION : ORGANIZATIONS
-- =========================================

SELECT
    'organizations' AS table_name,
    (SELECT COUNT(*) FROM raw_data.organization) AS raw_count,
    (SELECT COUNT(*) FROM staging.organizations_clean) AS staging_count;

-- =========================================
-- ROW COUNT VALIDATION : PAYERS
-- =========================================

SELECT
    'payers' AS table_name,
    (SELECT COUNT(*) FROM raw_data.payer) AS raw_count,
    (SELECT COUNT(*) FROM staging.payers_clean) AS staging_count;

-- =========================================
-- ROW COUNT VALIDATION : PROVIDERS
-- =========================================

SELECT
    'providers' AS table_name,
    (SELECT COUNT(*) FROM raw_data.provider) AS raw_count,
    (SELECT COUNT(*) FROM staging.providers_clean) AS staging_count;