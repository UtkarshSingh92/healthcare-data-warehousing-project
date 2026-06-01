-- ==========================================================
-- HEALTHCARE DATA WAREHOUSE
-- REPORTING MART LAYER (DIMENSIONAL MODEL)
-- ==========================================================
-- Dimensional Modeling Approach:
--   Kimball Star Schema
--
-- Design Principles:
--   - Fact tables store business events and measurable metrics
--   - Dimension tables provide descriptive business context
--   - Conformed dimensions are shared across multiple fact tables
--   - Date dimension provides centralized calendar intelligence
--   - Provider dimension is denormalized with organization attributes
--   - Fact tables preserve the lowest analytically useful grain
--
-- Planned Objects:
--   Dimensions
--     - dim_date
--     - dim_patient
--     - dim_provider
--     - dim_payer
--
--   Facts
--     - fact_claim_transactions
--     - fact_encounters
--
-- Purpose:
--   Optimized analytical data model for reporting, dashboarding,
--   KPI computation, trend analysis, and healthcare business insights.
--
-- ==========================================================


--Creating Date Dimension

 create table if not exists reporting_mart.dim_date
 ( full_date date primary key, 
   year integer, 
   quarter varchar(2), 
   month_number integer, 
   month_name varchar(20), 
   day_of_week varchar(20), 
   is_weekend boolean);
 
-- ==========================================================
-- DIM_PROVIDER
-- Grain:
--     One row per provider
--
-- Source:
--     analytics.curated_providers
--     analytics.curated_organizations
--
-- Purpose:
--     Provider descriptive attributes enriched with
--     organization information for reporting and analysis.
-- ==========================================================

CREATE TABLE reporting_mart.dim_provider (

    provider_id UUID PRIMARY KEY,

    provider_name TEXT,
    provider_speciality TEXT,

    provider_state_code TEXT,

    organization_id UUID,
    organization_name TEXT,
    organization_state_code TEXT,

    source_system TEXT,

    mart_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

-- ==========================================================
-- DIM_PATIENT
-- Grain:
--     One row per patient
--
-- Source:
--     analytics.curated_patients
--    
--
-- Purpose:
--     Patient descriptive attributes 
-- ==========================================================

CREATE TABLE reporting_mart.dim_patient (

    patient_id UUID PRIMARY KEY,

    first_name TEXT,
    last_name TEXT,
    birth_date DATE,
    gender TEXT,
    state_code TEXT,

    source_system TEXT,

    mart_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

-- ==========================================================
-- DIM_PAYER
-- Grain:
--     One row per PAYER
--
-- Source:
--     analytics.curated_payers
--    
--
-- Purpose:
--     PAYER descriptive attributes 
-- ==========================================================

CREATE TABLE reporting_mart.dim_payer (

    payer_id UUID PRIMARY KEY,

    payer_name TEXT,
    headquarters_state TEXT,

    source_system TEXT,

    mart_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);


-- ==========================================================
-- DIM_CLAIMS_TRANSACTION
-- Grain:
--     One row per claim transaction
--
-- Source:
--     analytics.curated_claim_transaction
--     analytics.curated_claim_header
--    
--
-- Purpose:
--     PAYER descriptive attributes 
-- ==========================================================


CREATE TABLE reporting_mart.fact_claim_transactions (

    claim_line_id UUID PRIMARY KEY,

    claim_header_id UUID,

    encounter_id UUID,

    patient_id UUID,
    provider_id UUID,
    supervising_provider_id UUID,

    primary_payer_id UUID,

    service_start_date DATE,
    service_end_date DATE,

    transaction_type TEXT,

    line_total_amount NUMERIC,
    unit_price NUMERIC,

    total_payments NUMERIC,
    total_adjustments NUMERIC,

    transferred_amount NUMERIC,
    outstanding_balance NUMERIC,

    procedure_code TEXT,

    service_units NUMERIC,

    source_system TEXT,

    mart_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

-- ==========================================================
-- DIM_ENCOUNTERS
-- Grain:
--     One row per claim transaction
--
-- Source:
--     analytics.encounters_curated
--    
--
-- Purpose:
--     PAYER descriptive attributes 
-- ==========================================================

CREATE TABLE reporting_mart.fact_encounters (

    encounter_id UUID PRIMARY KEY,

    patient_id UUID,
    provider_id UUID,

    payer_id UUID,

    encounter_date DATE,

    encounter_start TIMESTAMP,
    encounter_stop TIMESTAMP,

    encounter_duration_minutes NUMERIC,

    encounter_class TEXT,

    source_system TEXT,

    mart_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);

