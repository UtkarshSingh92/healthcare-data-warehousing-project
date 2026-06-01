-- ===========================================================
-- CURATED LOAD - PROVIDERS
-- ===========================================================

INSERT INTO analytics.curated_providers
(
    provider_id,
    organization_id,
    provider_name,
    provider_speciality,
    state_code,
    source_system,
    curated_load_timestamp
)

SELECT

    p.provider_id,
    p.organization_id,

    TRIM(UPPER(p.provider_name)),

    TRIM(UPPER(p.provider_speciality)),

    UPPER(TRIM(p.state)),

    'SYNTHEA',

    CURRENT_TIMESTAMP

FROM staging.providers_clean p

LEFT JOIN staging.organizations_clean o
ON p.organization_id = o.organization_id

WHERE

p.provider_id IS NOT NULL

AND

(
    p.organization_id IS NULL
    OR o.organization_id IS NOT NULL
);

-- ===========================================================
-- DQ RULES
-- ===========================================================

-- NULL PROVIDER ID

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

'PROVIDERS',
'BR-501 NULL PROVIDER ID',
'provider_id',
'NULL',
'NULL',
'PROVIDER ID CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.providers_clean

WHERE provider_id IS NULL;



-- INVALID ORGANIZATION REFERENCE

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

'PROVIDERS',
'BR-502 INVALID ORGANIZATION REFERENCE',
'organization_id',
p.provider_id::text,
p.organization_id::text,
'ORGANIZATION DOES NOT EXIST',
CURRENT_TIMESTAMP

FROM staging.providers_clean p

LEFT JOIN staging.organizations_clean o
ON p.organization_id = o.organization_id

WHERE

p.organization_id IS NOT NULL

AND o.organization_id IS NULL;


-- ===========================================================
-- RECONCILIATION
-- ===========================================================
SELECT

(
    SELECT COUNT(*)
    FROM staging.providers_clean
) AS staging_total,

(
    SELECT COUNT(*)
    FROM analytics.curated_providers
) AS curated_total,

(
    SELECT COUNT(*)
    FROM analytics.dq_error_records
    WHERE source_table = 'PROVIDERS'
) AS dq_total,

(
    (
        SELECT COUNT(*)
        FROM analytics.curated_providers
    )

    +

    (
        SELECT COUNT(*)
        FROM analytics.dq_error_records
        WHERE source_table = 'PROVIDERS'
    )
) AS curated_plus_dq_total;