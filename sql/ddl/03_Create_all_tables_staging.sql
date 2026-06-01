CREATE TABLE staging.patients_clean (
    patient_id UUID PRIMARY KEY,
    birth_date DATE,
    death_date DATE,
    ssn VARCHAR(50),
    drivers_license VARCHAR(50),
    passport_number VARCHAR(50),
    prefix VARCHAR(20),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    suffix VARCHAR(20),
    maiden_name VARCHAR(100),
    marital_status VARCHAR(20),
    race VARCHAR(50),
    ethnicity VARCHAR(50),
    gender VARCHAR(20),
    birth_place VARCHAR(255),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    county VARCHAR(100),
    zip_code VARCHAR(20),
    latitude NUMERIC,
    longitude NUMERIC,
    healthcare_expenses NUMERIC,
    healthcare_coverage NUMERIC,
    income NUMERIC
);

CREATE TABLE staging.encounters_clean (
    encounter_id UUID PRIMARY KEY,
    patient_id UUID NOT NULL,
    encounter_start TIMESTAMP,
    encounter_stop TIMESTAMP,
    organization_id UUID,
    provider_id UUID,
    payer_id UUID,
    encounter_class VARCHAR(50),
    encounter_code VARCHAR(50),
    encounter_description VARCHAR(255),
    base_encounter_cost NUMERIC,
    total_claim_cost NUMERIC,
    payer_coverage NUMERIC,
    reason_code VARCHAR(50),
    reason_description VARCHAR(255),
    constraint fk_patient
        FOREIGN KEY (patient_id)
        REFERENCES staging.patients_clean(patient_id)
);

create table staging.organizations_clean (
organization_id UUID primary key,
organization_name text,
address text,
city text,
state text,
zip_code text,
latitude numeric(9,6),
longitude numeric(9,6),
phone text,
revenue numeric,
utilization numeric
);

CREATE TABLE staging.payers_clean (
	payer_id uuid NOT NULL,
	payer_name text NULL,
	ownership text NULL,
	address text NULL,
	city text NULL,
	headquarters_state text NULL,
	zip_code text NULL,
	phone text NULL,
	amount_covered numeric NULL,
	amount_uncovered numeric NULL,
	revenue numeric NULL,
	covered_encounters numeric NULL,
	uncovered_encounters numeric NULL,
	covered_medications numeric NULL,
	uncovered_medications numeric NULL,
	covered_procedures numeric NULL,
	uncovered_procedures numeric NULL,
	covered_immunizations numeric NULL,
	uncovered_immunizations numeric NULL,
	unique_customers numeric NULL,
	qols_average numeric NULL,
	member_months numeric NULL,
	CONSTRAINT payers_clean_pkey PRIMARY KEY (payer_id)

);


CREATE TABLE staging.providers_clean (
	provider_id uuid NOT NULL,
	organization_id uuid NULL,
	provider_name text NULL,
	provider_gender text NULL,
	provider_speciality text NULL,
	address text NULL,
	city text NULL,
	state text NULL,
	zip_code text NULL,
	latitude numeric(9, 6) NULL,
	longitude numeric(9, 6) NULL,
	encounters numeric NULL,
	"procedures" numeric NULL,
	CONSTRAINT providers_clean_pkey PRIMARY KEY (provider_id);

-- ===========================================================
-- STAGING TABLE - CLAIMS
--
-- Purpose:
-- Technically validated and typed version of raw claims data.
-- Handles:
--   - datatype enforcement
--   - null standardization
--   - source cleansing
--
-- NOTE:
-- Business-rule enforcement should NOT happen in staging.
-- Curated layer will handle business standardization.
-- ===========================================================

CREATE TABLE IF NOT EXISTS staging.claims_clean
(claim_header_id uuid primary key,
    patient_id uuid,
    provider_id uuid,
    primary_patient_insurance_id uuid,
    secondary_patient_insurance_id uuid,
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
    referring_provider_id uuid,
    appointment_id uuid,
    current_illness_date date,
    service_date date,
    supervising_provider_id uuid,
    status1 text,
    status2 text,
    statusp text,
    outstanding1 numeric,
    outstanding2 numeric,
    outstandingp numeric,
    last_billed_date1 date,
    last_billed_date2 date,
    last_billed_datep date,
    healthcare_claim_type_id1 text,
    healthcare_claim_type_id2 text
);


-- ===========================================================
-- STAGING TABLE - CLAIMS TRANSACTION
--
-- Purpose:
-- Technically validated and typed version of raw claims data.
-- Handles:
--   - datatype enforcement
--   - null standardization
--   - source cleansing
--
-- NOTE:
-- Business-rule enforcement should NOT happen in staging.
-- Curated layer will handle business standardization.
-- ===========================================================

CREATE TABLE staging.claims_transaction_clean (
	claim_line_id uuid NOT NULL,
	claim_header_id uuid NULL,
	charge_id text NULL,
	patient_id uuid NULL,
	transaction_type text NULL,
	line_total_amount numeric NULL,
	payment_method text NULL,
	service_start_date date NULL,
	service_end_date date NULL,
	place_of_service_code uuid NULL,
	procedure_code text NULL,
	procedure_modifier_1 text NULL,
	procedure_modifier_2 text NULL,
	diagnosis_ref1 text NULL,
	diagnosis_ref2 text NULL,
	diagnosis_ref3 text NULL,
	diagnosis_ref4 text NULL,
	service_units numeric NULL,
	department_id text NULL,
	claim_notes text NULL,
	unit_price numeric NULL,
	transfer_destination_id text NULL,
	transfer_type text NULL,
	total_payments numeric NULL,
	total_adjustments numeric NULL,
	transferred_amount numeric NULL,
	outstanding_balance numeric NULL,
	appointment_id uuid NULL,
	line_item_note text NULL,
	primary_patient_insurance_id uuid NULL,
	fee_schedule_id text NULL,
	provider_id uuid NULL,
	supervising_provider_id uuid NULL,
	CONSTRAINT claims_transaction_clean_pkey PRIMARY KEY (claim_line_id)
);


