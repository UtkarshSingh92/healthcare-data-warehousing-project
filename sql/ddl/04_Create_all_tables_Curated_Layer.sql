- ===========================================================
-- CURATED LAYER DDL
-- Script: 06_curated_layer_ddl.sql
--
-- Purpose:
-- Create curated business-ready analytics tables and
-- centralized data quality rejection table.
-- ===========================================================



-- ===========================================================
-- CURATED PATIENTS
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.curated_patients (
    
    patient_id              uuid PRIMARY KEY,
    first_name              VARCHAR(100),
    last_name               VARCHAR(100),
    birth_date              DATE,
    gender                  VARCHAR(10),
    state_code              VARCHAR(2),

    source_system           VARCHAR(50) DEFAULT 'synthea',
    curated_load_timestamp  TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);



-- ===========================================================
-- CURATED PROVIDERS
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.curated_providers (

    provider_id             uuid PRIMARY KEY,
    organization_id         uuid,
    provider_name           VARCHAR(255),
    provider_speciality     VARCHAR(255),
    state_code              VARCHAR(2),

    source_system           VARCHAR(50) DEFAULT 'synthea',
    curated_load_timestamp  TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);



-- ===========================================================
-- CURATED ORGANIZATIONS 
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.curated_organizations (

    organization_id         uuid PRIMARY KEY,
    organization_name       VARCHAR(255),
    state_code              VARCHAR(2),

    source_system           VARCHAR(50) DEFAULT 'synthea',
    curated_load_timestamp  TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);



-- ===========================================================
-- CURATED PAYERS
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.curated_payers (

    payer_id                uuid PRIMARY KEY,
    payer_name              VARCHAR(255),
    headquarters_state      VARCHAR(2),

    source_system           VARCHAR(50) DEFAULT 'synthea',
    curated_load_timestamp  TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);



-- ===========================================================
-- CURATED TABLE - ENCOUNTERS
--
-- Purpose:
-- Business-standardized encounter dataset for analytics,
-- reporting, KPI generation, and downstream consumption.
--
-- Grain:
-- One encounter per row
--
-- Business Rules Applied:
-- - Valid patient/provider relationships required
-- - Future encounters rejected
-- - Invalid encounter timelines rejected
-- - encounter_class standardized
-- - Derived encounter metrics generated
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.encounters_curated
(
    encounter_id uuid PRIMARY KEY,
    
    patient_id uuid NOT NULL,
    
    provider_id uuid NOT NULL,
    
    payer_id uuid,
    
    organization_id uuid,
    
    encounter_start timestamp NOT NULL,
    
    encounter_stop timestamp NOT NULL,
    
    encounter_date date NOT NULL,
    
    encounter_duration_minutes numeric,
    
    encounter_class text,
    
    source_system text,
    
    curated_load_timestamp timestamp DEFAULT CURRENT_TIMESTAMP
);



-- ===========================================================
-- CENTRALIZED DATA QUALITY ERROR TABLE
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.dq_error_records (

    dq_error_id             BIGSERIAL PRIMARY KEY,

    source_table            VARCHAR(100),
    failed_rule             VARCHAR(255),
    failed_column           VARCHAR(100),

    business_key            VARCHAR(255),
    invalid_value           VARCHAR(500),

    rejection_reason        TEXT,

    rejected_timestamp      TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);


-- ===========================================================
-- CURATED TABLE - CLAIMS HEADER
-- Grain:
-- One row per claim_header_id
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.claims_curated
(
    claim_header_id uuid PRIMARY KEY,

    patient_id uuid,
    provider_id uuid,

    primary_patient_insurance_id uuid,
    secondary_patient_insurance_id uuid,

    referring_provider_id uuid,
    supervising_provider_id uuid,

    appointment_id uuid,

    department_id text,
    patient_department_id text,

    diagnosis1 text,
    diagnosis2 text,
    diagnosis3 text,
    diagnosis4 text,
    diagnosis5 text,
    diagnosis6 text,
    diagnosis7 text,
    diagnosis8 text,

    current_illness_date date,
    service_date date,

    claim_status_primary text,
    claim_status_secondary text,
    claim_status_patient text,

    outstanding_primary numeric,
    outstanding_secondary numeric,
    outstanding_patient numeric,

    last_billed_date_primary date,
    last_billed_date_secondary date,
    last_billed_date_patient date,

    healthcare_claim_type_id_primary text,
    healthcare_claim_type_id_secondary text,

    source_system text,
    curated_load_timestamp timestamp
);



-- ===========================================================
-- CURATED TABLE - CLAIM LINE TRANSACTION
-- Grain:
-- One row per claim_line_id
-- ===========================================================

CREATE TABLE IF NOT EXISTS analytics.claims_transaction_curated
(
    claim_line_id uuid PRIMARY KEY,

    claim_header_id uuid,

    patient_id uuid,
    provider_id uuid,
    supervising_provider_id uuid,

    primary_patient_insurance_id uuid,

    appointment_id uuid,

    charge_id text,

    transaction_type text,

    line_total_amount numeric,
    unit_price numeric,

    total_payments numeric,
    total_adjustments numeric,
    transferred_amount numeric,
    outstanding_balance numeric,

    payment_method text,

    service_start_date date,
    service_end_date date,

    place_of_service_code uuid,

    procedure_code text,

    procedure_modifier_1 text,
    procedure_modifier_2 text,

    diagnosis_ref1 text,
    diagnosis_ref2 text,
    diagnosis_ref3 text,
    diagnosis_ref4 text,

    service_units numeric,

    department_id text,

    claim_notes text,
    line_item_note text,

    transfer_destination_id text,
    transfer_type text,

    fee_schedule_id text,

    source_system text,
    curated_load_timestamp timestamp
);