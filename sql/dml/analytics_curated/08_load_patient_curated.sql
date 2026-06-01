
-- ===========================================================
-- CURATED LOAD - PATIENTS
-- ===========================================================

INSERT INTO analytics.curated_patients
(
    patient_id,
    first_name,
    last_name,
    birth_date,
    gender,
    state_code,
    source_system,
    curated_load_timestamp
)

SELECT

    p.patient_id,

    TRIM(UPPER(p.first_name)),

    TRIM(UPPER(p.last_name)),

    p.birth_date,

    UPPER(TRIM(p.gender)),

    CASE

        WHEN UPPER(TRIM(p.state)) = 'ALABAMA' THEN 'AL'
        WHEN UPPER(TRIM(p.state)) = 'ALASKA' THEN 'AK'
        WHEN UPPER(TRIM(p.state)) = 'ARIZONA' THEN 'AZ'
        WHEN UPPER(TRIM(p.state)) = 'ARKANSAS' THEN 'AR'
        WHEN UPPER(TRIM(p.state)) = 'CALIFORNIA' THEN 'CA'
        WHEN UPPER(TRIM(p.state)) = 'COLORADO' THEN 'CO'
        WHEN UPPER(TRIM(p.state)) = 'CONNECTICUT' THEN 'CT'
        WHEN UPPER(TRIM(p.state)) = 'DELAWARE' THEN 'DE'
        WHEN UPPER(TRIM(p.state)) = 'FLORIDA' THEN 'FL'
        WHEN UPPER(TRIM(p.state)) = 'GEORGIA' THEN 'GA'
        WHEN UPPER(TRIM(p.state)) = 'HAWAII' THEN 'HI'
        WHEN UPPER(TRIM(p.state)) = 'IDAHO' THEN 'ID'
        WHEN UPPER(TRIM(p.state)) = 'ILLINOIS' THEN 'IL'
        WHEN UPPER(TRIM(p.state)) = 'INDIANA' THEN 'IN'
        WHEN UPPER(TRIM(p.state)) = 'IOWA' THEN 'IA'
        WHEN UPPER(TRIM(p.state)) = 'KANSAS' THEN 'KS'
        WHEN UPPER(TRIM(p.state)) = 'KENTUCKY' THEN 'KY'
        WHEN UPPER(TRIM(p.state)) = 'LOUISIANA' THEN 'LA'
        WHEN UPPER(TRIM(p.state)) = 'MAINE' THEN 'ME'
        WHEN UPPER(TRIM(p.state)) = 'MARYLAND' THEN 'MD'
        WHEN UPPER(TRIM(p.state)) = 'MASSACHUSETTS' THEN 'MA'
        WHEN UPPER(TRIM(p.state)) = 'MICHIGAN' THEN 'MI'
        WHEN UPPER(TRIM(p.state)) = 'MINNESOTA' THEN 'MN'
        WHEN UPPER(TRIM(p.state)) = 'MISSISSIPPI' THEN 'MS'
        WHEN UPPER(TRIM(p.state)) = 'MISSOURI' THEN 'MO'
        WHEN UPPER(TRIM(p.state)) = 'MONTANA' THEN 'MT'
        WHEN UPPER(TRIM(p.state)) = 'NEBRASKA' THEN 'NE'
        WHEN UPPER(TRIM(p.state)) = 'NEVADA' THEN 'NV'
        WHEN UPPER(TRIM(p.state)) = 'NEW HAMPSHIRE' THEN 'NH'
        WHEN UPPER(TRIM(p.state)) = 'NEW JERSEY' THEN 'NJ'
        WHEN UPPER(TRIM(p.state)) = 'NEW MEXICO' THEN 'NM'
        WHEN UPPER(TRIM(p.state)) = 'NEW YORK' THEN 'NY'
        WHEN UPPER(TRIM(p.state)) = 'NORTH CAROLINA' THEN 'NC'
        WHEN UPPER(TRIM(p.state)) = 'NORTH DAKOTA' THEN 'ND'
        WHEN UPPER(TRIM(p.state)) = 'OHIO' THEN 'OH'
        WHEN UPPER(TRIM(p.state)) = 'OKLAHOMA' THEN 'OK'
        WHEN UPPER(TRIM(p.state)) = 'OREGON' THEN 'OR'
        WHEN UPPER(TRIM(p.state)) = 'PENNSYLVANIA' THEN 'PA'
        WHEN UPPER(TRIM(p.state)) = 'RHODE ISLAND' THEN 'RI'
        WHEN UPPER(TRIM(p.state)) = 'SOUTH CAROLINA' THEN 'SC'
        WHEN UPPER(TRIM(p.state)) = 'SOUTH DAKOTA' THEN 'SD'
        WHEN UPPER(TRIM(p.state)) = 'TENNESSEE' THEN 'TN'
        WHEN UPPER(TRIM(p.state)) = 'TEXAS' THEN 'TX'
        WHEN UPPER(TRIM(p.state)) = 'UTAH' THEN 'UT'
        WHEN UPPER(TRIM(p.state)) = 'VERMONT' THEN 'VT'
        WHEN UPPER(TRIM(p.state)) = 'VIRGINIA' THEN 'VA'
        WHEN UPPER(TRIM(p.state)) = 'WASHINGTON' THEN 'WA'
        WHEN UPPER(TRIM(p.state)) = 'WEST VIRGINIA' THEN 'WV'
        WHEN UPPER(TRIM(p.state)) = 'WISCONSIN' THEN 'WI'
        WHEN UPPER(TRIM(p.state)) = 'WYOMING' THEN 'WY'

        ELSE NULL

    END AS state_code,

    'SYNTHEA',

    CURRENT_TIMESTAMP

FROM staging.patients_clean p

WHERE

p.patient_id IS NOT NULL

AND p.birth_date <= CURRENT_DATE

AND
(
    p.death_date IS NULL
    OR p.death_date >= p.birth_date
)

AND
(
    p.gender IS NULL
    OR UPPER(TRIM(p.gender)) IN ('M','F')
);

-- ===========================================================
-- PATIENTS DQ RULES
-- ===========================================================



-- ===========================================================
-- BR-601
-- NULL PATIENT ID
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

'PATIENTS',
'BR-601 NULL PATIENT ID',
'patient_id',
'NULL',
'NULL',
'PATIENT ID CANNOT BE NULL',
CURRENT_TIMESTAMP

FROM staging.patients_clean

WHERE patient_id IS NULL;



-- ===========================================================
-- BR-602
-- FUTURE BIRTH DATE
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

'PATIENTS',
'BR-602 FUTURE BIRTH DATE',
'birth_date',
p.patient_id::text,
p.birth_date::text,
'BIRTH DATE CANNOT BE FUTURE DATED',
CURRENT_TIMESTAMP

FROM staging.patients_clean p

WHERE p.birth_date > CURRENT_DATE;



-- ===========================================================
-- BR-603
-- INVALID DEATH DATE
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

'PATIENTS',
'BR-603 INVALID DEATH DATE',
'death_date',
p.patient_id::text,
p.death_date::text,
'DEATH DATE CANNOT BE BEFORE BIRTH DATE',
CURRENT_TIMESTAMP

FROM staging.patients_clean p

WHERE

p.death_date IS NOT NULL

AND p.death_date < p.birth_date;



-- ===========================================================
-- BR-604
-- INVALID GENDER VALUE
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

'PATIENTS',
'BR-604 INVALID GENDER VALUE',
'gender',
p.patient_id::text,
p.gender,
'GENDER MUST BE M OR F',
CURRENT_TIMESTAMP

FROM staging.patients_clean p

WHERE

p.gender IS NOT NULL

AND UPPER(TRIM(p.gender)) NOT IN ('M','F');

-- ===========================================================
-- PATIENTS RECONCILIATION
-- ===========================================================

SELECT

(
    SELECT COUNT(*)
    FROM staging.patients_clean
) AS staging_total,

(
    SELECT COUNT(*)
    FROM analytics.curated_patients
) AS curated_total,

(
    SELECT COUNT(*)
    FROM analytics.dq_error_records
    WHERE source_table = 'PATIENTS'
) AS dq_total,

(
    (
        SELECT COUNT(*)
        FROM analytics.curated_patients
    )

    +

    (
        SELECT COUNT(*)
        FROM analytics.dq_error_records
        WHERE source_table = 'PATIENTS'
    )
) AS curated_plus_dq_total,

(
    (
        SELECT COUNT(*)
        FROM staging.patients_clean
    )

    -

    (
        (
            SELECT COUNT(*)
            FROM analytics.curated_patients
        )

        +

        (
            SELECT COUNT(*)
            FROM analytics.dq_error_records
            WHERE source_table = 'PATIENTS'
        )
    )
) AS variance;