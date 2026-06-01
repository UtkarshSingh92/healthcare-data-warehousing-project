-- =========================================
-- MISSING PROVIDERS IN ENCOUNTERS
-- =========================================

select count(*) as encounters_without_provider
from staging.encounters_clean 
where staging.encounters_clean.provider_id is null;

select * from staging.encounters_clean  limit 10;
select * from raw_data.patient limit 10;

-- =========================================
-- ENCOUNTERS WITHOUT REASON CODE
-- =========================================

select count(*) as encounters_without_reason_code
from staging.encounters_clean 
where staging.encounters_clean.reason_code is null;

-- =========================================
-- INVALID ZIP CODE
-- =========================================

SELECT
    'patients_clean' AS table_name,
    COUNT(*) AS invalid_zip_count
FROM staging.patients_clean
WHERE zip_code IS NOT NULL
AND zip_code !~ '^\d{5}(-?\d{4})?$'

UNION ALL

SELECT
    'organizations_clean' AS table_name,
    COUNT(*) AS invalid_zip_count
FROM staging.organizations_clean
WHERE zip_code IS NOT NULL
AND zip_code !~ '^\d{5}(-?\d{4})?$'

UNION ALL

SELECT
    'providers_clean' AS table_name,
    COUNT(*) AS invalid_zip_count
FROM staging.providers_clean
WHERE zip_code IS NOT NULL
AND zip_code !~ '^\d{5}(-?\d{4})?$'

UNION ALL

SELECT
    'payers_clean' AS table_name,
    COUNT(*) AS invalid_zip_count
FROM staging.payers_clean
WHERE zip_code IS NOT NULL
AND zip_code !~ '^\d{5}(-?\d{4})?$';

-- =========================================
-- PROVIDER NULL VALIDATION
-- =========================================

-- Providers without organization association
SELECT COUNT(*) AS providers_without_organization
FROM staging.providers_clean
WHERE organization_id IS NULL;


