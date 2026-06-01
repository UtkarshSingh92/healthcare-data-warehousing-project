-- ===========================================================
-- CURATED LOAD - ORGANIZATIONS
-- ===========================================================

INSERT INTO analytics.curated_organizations
(
    organization_id,
    organization_name,
    state_code,
    source_system,
    curated_load_timestamp
)

SELECT

    o.organization_id,

    TRIM(UPPER(o.organization_name)),

    UPPER(TRIM(o.state)),

    'SYNTHEA',

    CURRENT_TIMESTAMP

FROM staging.organizations_clean o

WHERE

o.organization_id IS NOT NULL;

-- ===========================================================
-- ORGANIZATION DQ RULES
-- ===========================================================



-- NULL ORGANIZATION ID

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

'ORGANIZATIONS',
'BR-301 NULL ORGANIZATION ID',
'organization_id',
'NULL',
'NULL',
'ORGANIZATION ID CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.organizations_clean

WHERE organization_id IS NULL;

-- ===========================================================
-- ORGANIZATION RECONCILIATION
-- ===========================================================

SELECT

(
    SELECT COUNT(*)
    FROM staging.organizations_clean
) AS staging_total,

(
    SELECT COUNT(*)
    FROM analytics.curated_organizations
) AS curated_total,

(
    SELECT COUNT(*)
    FROM analytics.dq_error_records
    WHERE source_table = 'ORGANIZATIONS'
) AS dq_total,

(
    (
        SELECT COUNT(*)
        FROM analytics.curated_organizations
    )

    +

    (
        SELECT COUNT(*)
        FROM analytics.dq_error_records
        WHERE source_table = 'ORGANIZATIONS'
    )
) AS curated_plus_dq_total;