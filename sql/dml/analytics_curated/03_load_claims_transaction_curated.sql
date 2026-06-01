-- ===========================================================
-- CURATED LOAD - CLAIMS TRANSACTION
-- Grain:
-- One row per claim_line_id
-- ===========================================================

INSERT INTO analytics.claims_transaction_curated
(
    claim_line_id,
    claim_header_id,

    patient_id,
    provider_id,
    supervising_provider_id,

    primary_patient_insurance_id,

    appointment_id,

    charge_id,

    transaction_type,

    line_total_amount,
    unit_price,

    total_payments,
    total_adjustments,
    transferred_amount,
    outstanding_balance,

    payment_method,

    service_start_date,
    service_end_date,

    place_of_service_code,

    procedure_code,

    procedure_modifier_1,
    procedure_modifier_2,

    diagnosis_ref1,
    diagnosis_ref2,
    diagnosis_ref3,
    diagnosis_ref4,

    service_units,

    department_id,

    claim_notes,
    line_item_note,

    transfer_destination_id,
    transfer_type,

    fee_schedule_id,

    source_system,
    curated_load_timestamp
)

SELECT

    ct.claim_line_id,
    ct.claim_header_id,

    ct.patient_id,
    ct.provider_id,
    ct.supervising_provider_id,

    ct.primary_patient_insurance_id,

    ct.appointment_id,

    TRIM(ct.charge_id),

    UPPER(TRIM(ct.transaction_type)),

    COALESCE(ct.line_total_amount,0),
    COALESCE(ct.unit_price,0),

    COALESCE(ct.total_payments,0),
    COALESCE(ct.total_adjustments,0),
    COALESCE(ct.transferred_amount,0),
    COALESCE(ct.outstanding_balance,0),

    UPPER(TRIM(ct.payment_method)),

    ct.service_start_date,
    ct.service_end_date,

    ct.place_of_service_code,

    UPPER(TRIM(ct.procedure_code)),

    UPPER(TRIM(ct.procedure_modifier_1)),
    UPPER(TRIM(ct.procedure_modifier_2)),

    TRIM(ct.diagnosis_ref1),
    TRIM(ct.diagnosis_ref2),
    TRIM(ct.diagnosis_ref3),
    TRIM(ct.diagnosis_ref4),

    COALESCE(ct.service_units,0),

    TRIM(ct.department_id),

    TRIM(ct.claim_notes),
    TRIM(ct.line_item_note),

    TRIM(ct.transfer_destination_id),
    UPPER(TRIM(ct.transfer_type)),

    TRIM(ct.fee_schedule_id),

    'SYNTHEA' AS source_system,

    CURRENT_TIMESTAMP AS curated_load_timestamp

FROM staging.claims_transaction_clean ct

LEFT JOIN staging.claims_clean ch
ON ct.claim_header_id = ch.claim_header_id

LEFT JOIN staging.patients_clean p
ON ct.patient_id = p.patient_id

LEFT JOIN staging.providers_clean prov
ON ct.provider_id = prov.provider_id

LEFT JOIN staging.providers_clean sup_prov
ON ct.supervising_provider_id = sup_prov.provider_id

WHERE

ct.claim_line_id IS NOT NULL

AND ct.claim_header_id IS NOT NULL

AND ch.claim_header_id IS NOT NULL

AND p.patient_id IS NOT NULL

AND prov.provider_id IS NOT NULL

AND
(
    ct.supervising_provider_id IS NULL
    OR sup_prov.provider_id IS NOT NULL
)

AND ct.service_start_date IS NOT NULL

AND ct.service_start_date <= CURRENT_DATE

AND
(
    ct.service_end_date IS NULL
    OR ct.service_end_date >= ct.service_start_date
)

AND COALESCE(ct.line_total_amount,0) >= 0

AND COALESCE(ct.unit_price,0) >= 0

AND COALESCE(ct.total_payments,0) >= 0

AND COALESCE(ct.total_adjustments,0) >= 0

AND COALESCE(ct.outstanding_balance,0) >= 0

AND COALESCE(ct.service_units,0) >= 0;


-- ===========================================================
-- CLAIMS TRANSACTION DQ RULES
-- ===========================================================



-- ===========================================================
-- BR-201
-- NULL CLAIM LINE ID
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
'CLAIMS_TRANSACTION',
'BR-201 NULL CLAIM LINE ID',
'claim_line_id',
'NULL',
'NULL',
'CLAIM LINE ID CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

WHERE ct.claim_line_id IS NULL;



-- ===========================================================
-- BR-202
-- INVALID CLAIM HEADER REFERENCE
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
'CLAIMS_TRANSACTION',
'BR-202 INVALID CLAIM HEADER REFERENCE',
'claim_header_id',
ct.claim_line_id::text,
ct.claim_header_id::text,
'CLAIM HEADER ID DOES NOT EXIST',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

LEFT JOIN staging.claims_clean ch
ON ct.claim_header_id = ch.claim_header_id

WHERE ch.claim_header_id IS NULL;



-- ===========================================================
-- BR-203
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
'CLAIMS_TRANSACTION',
'BR-203 INVALID PATIENT REFERENCE',
'patient_id',
ct.claim_line_id::text,
ct.patient_id::text,
'PATIENT ID DOES NOT EXIST',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

LEFT JOIN staging.patients_clean p
ON ct.patient_id = p.patient_id

WHERE p.patient_id IS NULL;



-- ===========================================================
-- BR-204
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
'CLAIMS_TRANSACTION',
'BR-204 INVALID PROVIDER REFERENCE',
'provider_id',
ct.claim_line_id::text,
ct.provider_id::text,
'PROVIDER ID DOES NOT EXIST',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

LEFT JOIN staging.providers_clean p
ON ct.provider_id = p.provider_id

WHERE p.provider_id IS NULL;



-- ===========================================================
-- BR-205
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
'CLAIMS_TRANSACTION',
'BR-205 INVALID SUPERVISING PROVIDER',
'supervising_provider_id',
ct.claim_line_id::text,
ct.supervising_provider_id::text,
'SUPERVISING PROVIDER DOES NOT EXIST',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

LEFT JOIN staging.providers_clean p
ON ct.supervising_provider_id = p.provider_id

WHERE
ct.supervising_provider_id IS NOT NULL
AND p.provider_id IS NULL;



-- ===========================================================
-- BR-206
-- NULL SERVICE START DATE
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
'CLAIMS_TRANSACTION',
'BR-206 NULL SERVICE START DATE',
'service_start_date',
ct.claim_line_id::text,
'NULL',
'SERVICE START DATE CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

WHERE ct.service_start_date IS NULL;



-- ===========================================================
-- BR-207
-- FUTURE SERVICE START DATE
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
'CLAIMS_TRANSACTION',
'BR-207 FUTURE SERVICE START DATE',
'service_start_date',
ct.claim_line_id::text,
ct.service_start_date::text,
'SERVICE START DATE CANNOT BE FUTURE DATED',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

WHERE ct.service_start_date > CURRENT_DATE;



-- ===========================================================
-- BR-208
-- INVALID SERVICE DATE RANGE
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
'CLAIMS_TRANSACTION',
'BR-208 INVALID SERVICE DATE RANGE',
'service_end_date',
ct.claim_line_id::text,
ct.service_end_date::text,
'SERVICE END DATE CANNOT BE BEFORE SERVICE START DATE',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

WHERE
ct.service_end_date IS NOT NULL
AND ct.service_end_date < ct.service_start_date;



-- ===========================================================
-- BR-209
-- NEGATIVE FINANCIAL VALUES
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
'CLAIMS_TRANSACTION',
'BR-209 NEGATIVE FINANCIAL VALUES',
'financial_metrics',
ct.claim_line_id::text,

CONCAT
(
'LINE=',COALESCE(ct.line_total_amount,0),
' | UNIT=',COALESCE(ct.unit_price,0),
' | PAY=',COALESCE(ct.total_payments,0),
' | ADJ=',COALESCE(ct.total_adjustments,0),
' | OUT=',COALESCE(ct.outstanding_balance,0)
),

'FINANCIAL VALUES CANNOT BE NEGATIVE',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

WHERE
COALESCE(ct.line_total_amount,0) < 0
OR COALESCE(ct.unit_price,0) < 0
OR COALESCE(ct.total_payments,0) < 0
OR COALESCE(ct.total_adjustments,0) < 0
OR COALESCE(ct.outstanding_balance,0) < 0;



-- ===========================================================
-- BR-210
-- NEGATIVE SERVICE UNITS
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
'CLAIMS_TRANSACTION',
'BR-210 NEGATIVE SERVICE UNITS',
'service_units',
ct.claim_line_id::text,
ct.service_units::text,
'SERVICE UNITS CANNOT BE NEGATIVE',
CURRENT_TIMESTAMP

FROM staging.claims_transaction_clean ct

WHERE COALESCE(ct.service_units,0) < 0;


-- ===========================================================
-- CLAIMS TRANSACTION RECONCILIATION
-- ===========================================================

SELECT

(
    SELECT COUNT(*)
    FROM staging.claims_transaction_clean
) AS staging_total,

(
    SELECT COUNT(*)
    FROM analytics.claims_transaction_curated
) AS curated_total,

(
    SELECT COUNT(*)
    FROM analytics.dq_error_records
    WHERE source_table = 'CLAIMS_TRANSACTION'
) AS dq_total,

(
    (
        SELECT COUNT(*)
        FROM analytics.claims_transaction_curated
    )

    +

    (
        SELECT COUNT(*)
        FROM analytics.dq_error_records
        WHERE source_table = 'CLAIMS_TRANSACTION'
    )
) AS curated_plus_dq_total,

(
    (
        SELECT COUNT(*)
        FROM staging.claims_transaction_clean
    )

    -

    (
        (
            SELECT COUNT(*)
            FROM analytics.claims_transaction_curated
        )

        +

        (
            SELECT COUNT(*)
            FROM analytics.dq_error_records
            WHERE source_table = 'CLAIMS_TRANSACTION'
        )
    )
) AS variance;



