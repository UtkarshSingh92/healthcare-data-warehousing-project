
------------------------------------------------
--DATA PROFILING -CURATED LAYER 
------------------------------------------------



-- Min, Max date profiling


select min(ec.encounter_start) from analytics.encounters_curated ec ;


SELECT MIN(service_date) AS min_date,
       MAX(service_date) AS max_date
FROM analytics.claims_curated;

SELECT MIN(service_date) AS min_date,
       MAX(service_date) AS max_date
FROM analytics.claims_curated;

-- Validating linkage between claims and payer data domain

SELECT
    COUNT(*) AS total_claims,
    COUNT(p.payer_id) AS matched_payers,
    COUNT(*) - COUNT(p.payer_id) AS unmatched_payers
FROM analytics.claims_curated c
LEFT JOIN analytics.curated_payers p
    ON c.primary_patient_insurance_id = p.payer_id;

SELECT DISTINCT
    c.primary_patient_insurance_id
FROM analytics.claims_curated c
LEFT JOIN analytics.curated_payers p
    ON c.primary_patient_insurance_id = p.payer_id
WHERE c.primary_patient_insurance_id IS NOT NULL
  AND p.payer_id IS NULL;

SELECT COUNT(*)
FROM analytics.claims_curated
WHERE primary_patient_insurance_id IS NULL;


--Validating linkage between claims and encounter via appointment id

SELECT
    COUNT(*) AS total_claims,
    COUNT(e.encounter_id) AS matched_encounters,
    COUNT(*) - COUNT(e.encounter_id) AS unmatched_encounters
FROM analytics.claims_curated c
LEFT JOIN analytics.encounters_curated e
    ON c.appointment_id = e.encounter_id;

