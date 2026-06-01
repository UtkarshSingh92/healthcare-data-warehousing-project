
-- ===========================================================
-- Orphan Encounters (ENCOUNTERS WITHOUT VALID PATIENT ID's)
-- ===========================================================
SELECT COUNT(*)
FROM staging.encounters_clean e
LEFT JOIN staging.patients_clean p
    ON e.patient_id = p.patient_id
WHERE p.patient_id IS NULL;


-- ===========================================================
-- Encounter without provider association
-- ===========================================================
select count(*) as encounters_without_valid_provider
from staging.encounters_clean f
left join staging.providers_clean pc 
on f.provider_id = pc.provider_id 
where pc.provider_id is null;


-- ===========================================================
-- Providers without organization association
-- ===========================================================
SELECT
    COUNT(*) AS invalid_organization_reference_count
FROM staging.providers_clean p
LEFT JOIN staging.organizations_clean o
    ON p.organization_id = o.organization_id
WHERE o.organization_id IS NULL;

-- ===========================================================
-- Encounters without valid payer association 
-- ===========================================================
select COUNT(*) AS invalid_payer_reference_count
FROM staging.encounters_clean e
LEFT JOIN staging.payers_clean p
    ON e.payer_id = p.payer_id
WHERE p.payer_id IS NULL;


-- ===========================================================
-- UNRESOLVED CLAIM LINE TO CLAIM HEADER LINKAGE
-- ===========================================================

SELECT COUNT(*)
FROM staging.claims_transaction_clean ct
LEFT JOIN staging.claims_clean ch
    ON ct.claim_header_id = ch.claim_header_id
WHERE ch.claim_header_id IS NULL;

-- ===========================================================
-- CLAIM HEADERS WITHOUT VALID PATIENTS
-- ===========================================================

SELECT COUNT(*)
FROM staging.claims_clean c
LEFT JOIN staging.patients_clean p
    ON c.patient_id = p.patient_id
WHERE p.patient_id IS NULL;

-- ===========================================================
-- CLAIMS WITH INVALID PROVIDER REFERENCES
-- ===========================================================

SELECT COUNT(*)
FROM staging.claims_clean c
LEFT JOIN staging.providers_clean p
    ON c.provider_id = p.provider_id
WHERE p.provider_id IS NULL;



