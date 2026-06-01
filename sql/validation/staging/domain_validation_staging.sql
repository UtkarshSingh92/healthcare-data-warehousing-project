-- ===========================================================
-- DOMAIN VALIDATION
-- ===========================================================



-- ===========================================================
-- INVALID GENDER VALUES IN PATIENTS 
-- ===========================================================
SELECT DISTINCT gender
FROM staging.patients_clean
WHERE gender NOT IN ('M', 'F')
   OR gender IS NULL;

-- ==================================================================================================
-- INVALID STATE VALUES

-- Observation - State values in patients_clean table requires standardization in curated layer
-- ==================================================================================================

select distinct state, 'organisation' as source_table
from staging.organizations_clean 
where length(state ) != 2
union all 
select distinct state , 'patients' as source_table
from staging.patients_clean 
where length(state ) != 2 
union all
select distinct headquarters_state , 'payer' as source_table
from staging.payers_clean
where length (headquarters_state) != 2
union all
select distinct state , 'provider' as source_table
from staging.providers_clean 
where length(state ) != 2;


-- ===========================================================
-- Invalid encounter date 
-- ===========================================================

select count(*) , 'future_startdate' from staging.encounters_clean 
where encounter_start > current_date 
union all
select count(*) , 'start_greater_than_stop' from staging.encounters_clean 
where encounter_start > encounter_stop ;


-- ===========================================================
-- INVALID ORGANIZATION NAME VALUES
-- ===========================================================

SELECT distinct organization_name 
FROM staging.organizations_clean
WHERE organization_name IS NULL
   OR TRIM(organization_name) = ''
   OR LENGTH(TRIM(organization_name)) < 3;

-- ===========================================================
-- INVALID PROVIDER SPECIALTY VALUES
-- ===========================================================

SELECT DISTINCT provider_speciality 
FROM staging.providers_clean
WHERE provider_speciality IS NULL
   OR TRIM(provider_speciality) = ''
   OR LENGTH(TRIM(provider_speciality)) < 3;

-- ===========================================================
-- CLAIM STATUS NOT POPULATED COUNT
-- ===========================================================

SELECT 
    COUNT(*) AS total_count
FROM staging.claims_clean
WHERE status1 IS NULL
   OR TRIM(status1) = '';

SELECT 
    COUNT(*) AS total_count
FROM staging.claims_clean
WHERE status2 IS NULL
   OR TRIM(status2) = '';

SELECT 
    COUNT(*) AS total_count
FROM staging.claims_clean
WHERE statusp IS NULL
   OR TRIM(statusp) = '';

-- ===========================================================
-- HEALTHCARE CLAIM TYPE VALIDATION
-- ===========================================================

SELECT DISTINCT healthcare_claim_type_id1
FROM staging.claims_clean
ORDER BY healthcare_claim_type_id1;

SELECT DISTINCT healthcare_claim_type_id2
FROM staging.claims_clean
ORDER BY healthcare_claim_type_id2;

-- ===========================================================
-- NEGATIVE FINANCIAL VALUE CHECK
-- ===========================================================

SELECT *
FROM staging.claims_clean
WHERE outstanding1 < 0
   OR outstanding2 < 0
   OR outstandingp < 0;
-- ===========================================================
-- CLAIM TRANSACTION TYPE DISTRIBUTION
-- ===========================================================

SELECT DISTINCT transaction_type
FROM staging.claims_transaction_clean
ORDER BY transaction_type;

-- ===========================================================
-- INVALID SERVICE UNITS
-- ===========================================================

SELECT *
FROM staging.claims_transaction_clean
WHERE service_units <= 0;

-- ===========================================================
-- INVALID FINANCIAL TRANSACTION VALUES
-- ===========================================================

SELECT *
FROM staging.claims_transaction_clean
WHERE line_total_amount < 0
   OR unit_price < 0;