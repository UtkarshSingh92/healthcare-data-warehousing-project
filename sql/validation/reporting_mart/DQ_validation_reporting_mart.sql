--DQ Checks
--Fact Encounters


SELECT *
FROM reporting_mart.fact_encounters
WHERE encounter_start > encounter_stop;

SELECT *
FROM reporting_mart.fact_encounters
WHERE patient_id IS NULL;

SELECT *
FROM reporting_mart.fact_encounters
WHERE provider_id IS NULL;

--Fact Claim Transactions

SELECT *
FROM reporting_mart.fact_claim_transactions
WHERE service_end_date < service_start_date;

SELECT *
FROM reporting_mart.fact_claim_transactions
WHERE line_total_amount < 0;

SELECT *
FROM reporting_mart.fact_claim_transactions
WHERE outstanding_balance < 0;


--Referential Integrity

--Patient

SELECT *
FROM reporting_mart.fact_claim_transactions f
LEFT JOIN reporting_mart.dim_patient d
ON f.patient_id = d.patient_id
WHERE d.patient_id IS NULL;

--Provider

SELECT *
FROM reporting_mart.fact_claim_transactions f
LEFT JOIN reporting_mart.dim_provider d
ON f.provider_id = d.provider_id
WHERE d.provider_id IS NULL;


--Encounter Linkage

SELECT *
FROM reporting_mart.fact_claim_transactions f
LEFT JOIN reporting_mart.fact_encounters e
ON f.encounter_id = e.encounter_id
WHERE f.encounter_id IS NOT NULL
AND e.encounter_id IS NULL;