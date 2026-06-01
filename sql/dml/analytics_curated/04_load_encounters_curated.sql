-- ===========================================================
-- CURATED LOAD - ENCOUNTERS
--
-- Purpose:
-- Promote trusted encounter records from STAGING
-- into CURATED business layer.
--
-- Business Rules Applied:
-- - Reject future encounter dates
-- - Reject invalid encounter timelines
-- - Reject unresolved patient relationships
-- - Reject unresolved provider relationships
-- - Generate derived business fields
-- ===========================================================


-- ===========================================================
-- LOAD VALID RECORDS INTO CURATED
-- ===========================================================

INSERT INTO analytics.encounters_curated
(
    encounter_id,
    patient_id,
    provider_id,
    payer_id,
    organization_id,
    encounter_start,
    encounter_stop,
    encounter_date,
    encounter_duration_minutes,
    encounter_class,
    source_system,
    curated_load_timestamp
)

SELECT
    e.encounter_id,
    
    e.patient_id,
    
    e.provider_id,
    
    e.payer_id,
    
    e.organization_id,
    
    e.encounter_start,
    
    e.encounter_stop,
    
    e.encounter_start::date AS encounter_date,
    
    EXTRACT(
        EPOCH FROM (
            e.encounter_stop - e.encounter_start
        )
    ) / 60 AS encounter_duration_minutes,
    
    LOWER(TRIM(e.encounter_class)) AS encounter_class,
    
    'synthea' AS source_system,
    
    CURRENT_TIMESTAMP AS curated_load_timestamp

FROM staging.encounters_clean e

LEFT JOIN staging.patients_clean p
    ON e.patient_id = p.patient_id

LEFT JOIN staging.providers_clean pr
    ON e.provider_id = pr.provider_id

WHERE
    e.encounter_start <= CURRENT_DATE
    
    AND e.encounter_stop >= e.encounter_start
    
    AND p.patient_id IS NOT NULL
    
    AND pr.provider_id IS NOT NULL;
    
    
-- ===========================================================
-- LOAD INVALID RECORDS INTO DQ
-- ===========================================================
    
-- BR-04 Reject future encounter dates
    insert into analytics.dq_error_records (
     
    source_table, 
    failed_rule, 
    failed_column, 
    business_key, 
    invalid_value, 
    rejection_reason, 
    rejected_timestamp
    )
    select 
    
    'ENCOUNTERS',
    'BR-04',
    'encounter_start',
    e.encounter_id::text,
    e.encounter_start::text,
    'ENCOUNTER START DATE IN FUTURE',
    CURRENT_TIMESTAMP
    from staging.encounters_clean e
    where e.encounter_start > CURRENT_TIMESTAMP;
    
    
-- ===========================================================
-- DQ RULE: BR-011
-- Reject invalid encounter timelines
-- ===========================================================

INSERT INTO analytics.dq_error_records
(
    source_table,
    failed_rule,
    failed_column,
    business_key,
    invalid_value,
    rejection_reason,
    rejected_timestamp
)

SELECT
    'ENCOUNTERS',

    'BR-011',

    'encounter_stop',

    e.encounter_id::text,

    e.encounter_stop::text,

    'Encounter stop date occurs before encounter start date',

    CURRENT_TIMESTAMP

FROM staging.encounters_clean e

WHERE e.encounter_stop < e.encounter_start;



-- ===========================================================
-- DQ RULE: BR-012
-- Reject records with missing patient_id
-- ===========================================================

INSERT INTO analytics.dq_error_records
(
    source_table,
    failed_rule,
    failed_column,
    business_key,
    invalid_value,
    rejection_reason,
    rejected_timestamp
)

SELECT
    'ENCOUNTERS',

    'BR-012',

    'patient_id',

    e.encounter_id::text,

    e.patient_id::text,

    'Missing patient_id',

    CURRENT_TIMESTAMP

FROM staging.encounters_clean e

WHERE e.patient_id IS NULL;



-- ===========================================================
-- DQ RULE: BR-010
-- Reject encounters with invalid patient relationships
-- ===========================================================

INSERT INTO analytics.dq_error_records
(
    source_table,
    failed_rule,
    failed_column,
    business_key,
    invalid_value,
    rejection_reason,
    rejected_timestamp
)

SELECT
    'ENCOUNTERS',

    'BR-010',

    'patient_id',

    e.encounter_id::text,

    e.patient_id::text,

    'Encounter references non-existent patient',

    CURRENT_TIMESTAMP

FROM staging.encounters_clean e

LEFT JOIN staging.patients_clean p
    ON e.patient_id = p.patient_id

WHERE p.patient_id IS NULL;



-- ===========================================================
-- DQ RULE: BR-013
-- Reject encounters with invalid provider relationships
-- ===========================================================

INSERT INTO analytics.dq_error_records
(
    source_table,
    failed_rule,
    failed_column,
    business_key,
    invalid_value,
    rejection_reason,
    rejected_timestamp
)

SELECT
    'ENCOUNTERS',

    'BR-013',

    'provider_id',

    e.encounter_id::text,

    e.provider_id::text,

    'Encounter references non-existent provider',

    CURRENT_TIMESTAMP

FROM staging.encounters_clean e

LEFT JOIN staging.providers_clean pr
    ON e.provider_id = pr.provider_id

WHERE pr.provider_id IS NULL;


-- ===========================================================
-- CURATED ENCOUNTER LOAD - DQ LOAD RECONCILIATION
-- ===========================================================

select 
(select count(*) from staging.encounters_clean) as STAGING_TOTAL,

(select count(*) from analytics.encounters_curated) as CURATED_TOTAL,

(select count(*) from analytics.dq_error_records where source_table = 'ENCOUNTERS') as DQ_TOTAL,

(   (select count(*) from analytics.encounters_curated)
  + (select count(*) from analytics.dq_error_records where dq_error_records.source_table ='ENCOUNTERS')
) as CURATED_PLUS_DQ;




   
 