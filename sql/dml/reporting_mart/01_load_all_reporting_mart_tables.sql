--------------------------------------------------
--------------------------------------------------

-- PURPOSE : TO LOAD DATA IN REPORTING_MART BASED
--           ON KIMBALL STAR DIMENSIONAL MODELING

--------------------------------------------------
--------------------------------------------------


--Load dim_date

INSERT INTO reporting_mart.dim_date (
    full_date,
    year,
    quarter,
    month_number,
    month_name,
    day_of_week,
    is_weekend
)
SELECT 
    datum AS full_date, 
    EXTRACT(YEAR FROM datum)::INTEGER AS year,
    'Q' || EXTRACT(QUARTER FROM datum)::VARCHAR(1) AS quarter,
    EXTRACT(MONTH FROM datum)::INTEGER AS month_number,
    TRIM(to_char(datum, 'Month')) AS month_name,
    TRIM(to_char(datum, 'Day')) AS day_of_week,
    CASE WHEN EXTRACT(ISODOW FROM datum) IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekend
FROM 
    
    generate_series(
        '1938-01-01'::date, 
        '2035-12-31'::date, 
        '1 day'::interval 
    ) AS datum
ON CONFLICT (full_date) DO NOTHING;



--Load dim_patient

INSERT INTO reporting_mart.dim_patient (
    patient_id,
    first_name,
    last_name,
    birth_date,
    gender,
    state_code,
    source_system,
    mart_load_timestamp
)

SELECT
    patient_id,
    first_name,
    last_name,
    birth_date,
    gender,
    state_code,
    source_system,
    CURRENT_TIMESTAMP

FROM analytics.curated_patients;

--Load dim_payer

INSERT INTO reporting_mart.dim_payer (
    payer_id,
    payer_name,
    headquarters_state,
    source_system,
    mart_load_timestamp
)

SELECT
    payer_id,
    payer_name,
    headquarters_state,
    source_system,
    CURRENT_TIMESTAMP

FROM analytics.curated_payers;

--Load dim_provider

INSERT INTO reporting_mart.dim_provider (

    provider_id,
    provider_name,
    provider_speciality,
    provider_state_code,

    organization_id,
    organization_name,
    organization_state_code,

    source_system,
    mart_load_timestamp
)

SELECT

    p.provider_id,
    p.provider_name,
    p.provider_speciality,
    p.state_code,

    o.organization_id,
    o.organization_name,
    o.state_code,

    p.source_system,
    CURRENT_TIMESTAMP

FROM analytics.curated_providers p

LEFT JOIN analytics.curated_organizations o
    ON p.organization_id = o.organization_id;

--loading fact_encounters

INSERT INTO reporting_mart.fact_encounters (

    encounter_id,
    patient_id,
    provider_id,
    payer_id,

    encounter_date,
    encounter_start,
    encounter_stop,

    encounter_duration_minutes,
    encounter_class,

    source_system,
    mart_load_timestamp
)

SELECT

    encounter_id,
    patient_id,
    provider_id,
    payer_id,

    encounter_date,
    encounter_start,
    encounter_stop,

    encounter_duration_minutes,
    encounter_class,

    source_system,
    CURRENT_TIMESTAMP

FROM analytics.encounters_curated;

--loading fact_claim_transaction

INSERT INTO reporting_mart.fact_claim_transactions (

    claim_line_id,
    claim_header_id,
    encounter_id,

    patient_id,
    provider_id,
    supervising_provider_id,

    primary_payer_id,

    service_start_date,
    service_end_date,

    transaction_type,

    line_total_amount,
    unit_price,

    total_payments,
    total_adjustments,

    transferred_amount,
    outstanding_balance,

    procedure_code,
    service_units,

    source_system,
    mart_load_timestamp
)

SELECT

    claim_line_id,
    claim_header_id,

    appointment_id AS encounter_id,

    patient_id,
    provider_id,
    supervising_provider_id,

    primary_patient_insurance_id,

    service_start_date,
    service_end_date,

    transaction_type,

    line_total_amount,
    unit_price,

    total_payments,
    total_adjustments,

    transferred_amount,
    outstanding_balance,

    procedure_code,
    service_units,

    source_system,
    CURRENT_TIMESTAMP

FROM analytics.claims_transaction_curated;
