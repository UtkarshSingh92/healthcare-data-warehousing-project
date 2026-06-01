-- ===========================================================
-- CURATED LOAD - PAYERS
-- ===========================================================

INSERT INTO analytics.curated_payers
(
    payer_id,
    payer_name,
    headquarters_state,
    source_system,
    curated_load_timestamp
)

SELECT

    p.payer_id,

    TRIM(UPPER(p.payer_name)),

    UPPER(TRIM(p.headquarters_state)),

    'SYNTHEA',

    CURRENT_TIMESTAMP

FROM staging.payers_clean p

WHERE

p.payer_id IS NOT NULL;


-- ===========================================================
-- DQ
-- ===========================================================
-- NULL PAYER ID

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

'PAYERS',
'BR-401 NULL PAYER ID',
'payer_id',
'NULL',
'NULL',
'PAYER ID CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.payers_clean

WHERE payer_id IS NULL;

-- ===========================================================
-- RECONCILIATION
-- ===========================================================

SELECT

(
    SELECT COUNT(*)
    FROM staging.payers_clean
) AS staging_total,

(
    SELECT COUNT(*)
    FROM analytics.curated_payers
) AS curated_total,

(
    SELECT COUNT(*)
    FROM analytics.dq_error_records
    WHERE source_table = 'PAYERS'
) AS dq_total,

(
    (
        SELECT COUNT(*)
        FROM analytics.curated_payers
    )

    +

    (
        SELECT COUNT(*)
        FROM analytics.dq_error_records
        WHERE source_table = 'PAYERS'
    )
) AS curated_plus_dq_total;