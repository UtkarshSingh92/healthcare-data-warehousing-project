-- ===========================================================
-- Loading valid Claim headers in curated claims_header
-- ===========================================================


insert into analytics.claims_curated (
claim_header_id,
 patient_id,
 provider_id,
 primary_patient_insurance_id,
 secondary_patient_insurance_id,
 referring_provider_id,
 supervising_provider_id,
 appointment_id,
 department_id,
 patient_department_id,
 diagnosis1,
 diagnosis2,
 diagnosis3,
 diagnosis4,
 diagnosis5,
 diagnosis6,
 diagnosis7,
 diagnosis8,
 current_illness_date,
 service_date,
 claim_status_primary,
 claim_status_secondary,
 claim_status_patient,
 outstanding_primary,
 outstanding_secondary,
 outstanding_patient,
 last_billed_date_primary,
 last_billed_date_secondary,
 last_billed_date_patient,
 healthcare_claim_type_id_primary,
 healthcare_claim_type_id_secondary,
 source_system,
 curated_load_timestamp
)

select  
c.claim_header_id,
c.patient_id,
c.provider_id,
c.primary_patient_insurance_id,
c.secondary_patient_insurance_id,
c.referring_provider_id,
c.supervising_provider_id,
c.appointment_id,
trim(c.department_id),
trim(c.patient_department_id),
trim(c.diagnosis1),
trim(c.diagnosis2),
trim(c.diagnosis3),
trim(c.diagnosis4),
trim(c.diagnosis5),
trim(c.diagnosis6),
trim(c.diagnosis7),
trim(c.diagnosis8),
c.current_illness_date,
c.service_date,
UPPER(TRIM(c.status1)),
UPPER(TRIM(c.status2)),
UPPER(TRIM(c.statusp)),
coalesce(c.outstanding1,0),
coalesce(c.outstanding2,0),
coalesce(c.outstandingp,0),
c.last_billed_date1,
c.last_billed_date2,
c.last_billed_datep,
UPPER(c.healthcare_claim_type_id1),
UPPER(c.healthcare_claim_type_id2),
'synthea' AS source_system,
CURRENT_TIMESTAMP AS curated_load_timestamp

from staging.claims_clean c
left join staging.patients_clean pc 
on c.patient_id = pc.patient_id 

left join staging.providers_clean prov
on c.provider_id = prov.provider_id 

left join staging.providers_clean prov1
on c.referring_provider_id = prov1.provider_id 

left join staging.providers_clean prov2
on c.supervising_provider_id = prov2.provider_id 

where 

c.service_date is not null 
and
c.service_date <= CURRENT_DATE
and 
coalesce(c.outstanding1,0) >= 0
and 
coalesce(c.outstanding2,0) >= 0
and 
coalesce(c.outstandingp,0) >= 0
and
pc.patient_id is not null
and 
prov.provider_id is not null
and 
(
    c.referring_provider_id IS NULL
    OR prov1.provider_id IS NOT NULL
)
and 
(
    c.supervising_provider_id IS NULL
    OR prov2.provider_id IS NOT NULL
)
and c.claim_header_id is not null;


-- ===========================================================
-- CLAIMS HEADER DQ RULES
-- ===========================================================



-- ===========================================================
-- BR-111
-- INVALID PATIENT REFERENCE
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
'CLAIMS',
'BR-111 INVALID PATIENT REFERENCE',
'patient_id',
c.claim_header_id::text,
c.patient_id::text,
'PATIENT ID DOES NOT EXIST IN PATIENT DOMAIN',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

LEFT JOIN staging.patients_clean p
ON c.patient_id = p.patient_id

WHERE p.patient_id IS NULL;



-- ===========================================================
-- BR-112
-- INVALID PROVIDER REFERENCE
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
'CLAIMS',
'BR-112 INVALID PROVIDER REFERENCE',
'provider_id',
c.claim_header_id::text,
c.provider_id::text,
'PROVIDER ID DOES NOT EXIST IN PROVIDER DOMAIN',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

LEFT JOIN staging.providers_clean p
ON c.provider_id = p.provider_id

WHERE p.provider_id IS NULL;



-- ===========================================================
-- BR-113
-- FUTURE SERVICE DATE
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
'CLAIMS',
'BR-113 FUTURE SERVICE DATE',
'service_date',
c.claim_header_id::text,
c.service_date::text,
'SERVICE DATE CANNOT BE FUTURE DATED',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

WHERE c.service_date > CURRENT_DATE;



-- ===========================================================
-- BR-114
-- NULL CLAIM HEADER ID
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
'CLAIMS',
'BR-114 NULL CLAIM HEADER ID',
'claim_header_id',
COALESCE(c.claim_header_id::text,'NULL'),
COALESCE(c.claim_header_id::text,'NULL'),
'CLAIM HEADER ID CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

WHERE c.claim_header_id IS NULL;



-- ===========================================================
-- BR-115
-- NULL SERVICE DATE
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
'CLAIMS',
'BR-115 NULL SERVICE DATE',
'service_date',
c.claim_header_id::text,
'NULL',
'SERVICE DATE CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

WHERE c.service_date IS NULL;



-- ===========================================================
-- BR-116
-- NEGATIVE OUTSTANDING BALANCE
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
'CLAIMS',
'BR-116 NEGATIVE OUTSTANDING BALANCE',
'outstanding_balance',
c.claim_header_id::text,

CONCAT
(
'OUT1=',COALESCE(c.outstanding1,0),
' | OUT2=',COALESCE(c.outstanding2,0),
' | OUTP=',COALESCE(c.outstandingp,0)
),

'OUTSTANDING BALANCES CANNOT BE NEGATIVE',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

WHERE
COALESCE(c.outstanding1,0) < 0
OR COALESCE(c.outstanding2,0) < 0
OR COALESCE(c.outstandingp,0) < 0;



-- ===========================================================
-- BR-118
-- INVALID REFERRING PROVIDER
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
'CLAIMS',
'BR-118 INVALID REFERRING PROVIDER',
'referring_provider_id',
c.claim_header_id::text,
c.referring_provider_id::text,
'REFERRING PROVIDER DOES NOT EXIST',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

LEFT JOIN staging.providers_clean p
ON c.referring_provider_id = p.provider_id

WHERE
c.referring_provider_id IS NOT NULL
AND p.provider_id IS NULL;



-- ===========================================================
-- BR-119
-- INVALID SUPERVISING PROVIDER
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
'CLAIMS',
'BR-119 INVALID SUPERVISING PROVIDER',
'supervising_provider_id',
c.claim_header_id::text,
c.supervising_provider_id::text,
'SUPERVISING PROVIDER DOES NOT EXIST',
CURRENT_TIMESTAMP

FROM staging.claims_clean c

LEFT JOIN staging.providers_clean p
ON c.supervising_provider_id = p.provider_id

WHERE
c.supervising_provider_id IS NOT NULL
AND p.provider_id IS NULL;

-- ===========================================================
-- CLAIMS CURATED LOAD RECONCILIATION
-- ===========================================================

SELECT

(
    SELECT COUNT(*)
    FROM staging.claims_clean
) AS staging_total,

(
    SELECT COUNT(*)
    FROM analytics.claims_curated
) AS curated_total,

(
    SELECT COUNT(*)
    FROM analytics.dq_error_records
    WHERE source_table = 'CLAIMS'
) AS dq_total,

(
    (
        SELECT COUNT(*)
        FROM analytics.claims_curated
    )

    +

    (
        SELECT COUNT(*)
        FROM analytics.dq_error_records
        WHERE source_table = 'CLAIMS'
    )
) AS curated_plus_dq_total,

(
    (
        SELECT COUNT(*)
        FROM staging.claims_clean
    )

    -

    (
        (
            SELECT COUNT(*)
            FROM analytics.claims_curated
        )

        +

        (
            SELECT COUNT(*)
            FROM analytics.dq_error_records
            WHERE source_table = 'CLAIMS'
        )
    )
) AS variance;




