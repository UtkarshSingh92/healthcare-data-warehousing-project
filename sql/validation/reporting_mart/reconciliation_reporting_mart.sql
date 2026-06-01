
--Dim Patient 


SELECT
    (SELECT COUNT(*) FROM analytics.curated_patients) source_count,
    (SELECT COUNT(*) FROM reporting_mart.dim_patient) target_count;

--Dim Payer

SELECT
    (SELECT COUNT(*) FROM analytics.curated_payers) source_count,
    (SELECT COUNT(*) FROM reporting_mart.dim_payer) target_count;

--Dim Providers

SELECT
    (SELECT COUNT(*) FROM analytics.curated_providers) source_count,
    (SELECT COUNT(*) FROM reporting_mart.dim_provider) target_count;

--Fact Encounters

SELECT
    (SELECT COUNT(*) FROM analytics.encounters_curated) source_count,
    (SELECT COUNT(*) FROM reporting_mart.fact_encounters) target_count;

--Fact Claim Transaction

SELECT
    (SELECT COUNT(*) FROM analytics.claims_transaction_curated) source_count,
    (SELECT COUNT(*) FROM reporting_mart.fact_claim_transactions) target_count;