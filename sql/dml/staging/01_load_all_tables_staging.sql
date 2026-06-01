-- =========================================
-- TRUNCATE STAGING TABLES
-- FACT TABLES FIRST
-- DIMENSION TABLES LAST
-- =========================================

TRUNCATE TABLE
    staging.encounters_clean,
    staging.providers_clean,
    staging.payers_clean,
    staging.organizations_clean,
    staging.patients_clean;

-- =========================================
-- LOAD PATIENTS
-- =========================================

INSERT INTO staging.patients_clean (
    patient_id,
    birth_date,
    death_date,
    ssn,
    drivers_license,
    passport_number,
    prefix,
    first_name,
    last_name,
    suffix,
    maiden_name,
    marital_status,
    race,
    ethnicity,
    gender,
    birth_place,
    address,
    city,
    state,
    county,
    zip_code,
    latitude,
    longitude,
    healthcare_expenses,
    healthcare_coverage,
    income
    )

SELECT
    "id",
    "BIRTHDATE",
    "DEATHDATE",

    -- Standardize blank text fields to NULL
    NULLIF(TRIM("SSN"), ''),
    NULLIF(TRIM("DRIVERS"), ''),
    NULLIF(TRIM("PASSPORT"), ''),
    NULLIF(TRIM("PREFIX"), ''),
    NULLIF(TRIM("FIRST"), ''),
    NULLIF(TRIM("LAST"), ''),
    NULLIF(TRIM("SUFFIX"), ''),
    NULLIF(TRIM("MAIDEN"), ''),
    NULLIF(TRIM("MARITAL"), ''),
    NULLIF(TRIM("RACE"), ''),
    NULLIF(TRIM("ETHNICITY"), ''),
    NULLIF(TRIM("GENDER"), ''),
    NULLIF(TRIM("BIRTHPLACE"), ''),
    NULLIF(TRIM("ADDRESS"), ''),
    NULLIF(TRIM("CITY"), ''),
    NULLIF(TRIM("STATE"), ''),
    NULLIF(TRIM("COUNTY"), ''),
    NULLIF(TRIM("ZIP"), ''),

    "LAT",
    "LON",
    "HEALTHCARE_EXPENSE",
    "HEALTHCARE_COVERAGE",
    "INCOME"

FROM raw_data.patient;

-- =========================================
-- LOAD ORGANIZATIONS
-- =========================================

INSERT INTO staging.organizations_clean (
    organization_id,
    organization_name,
    address,
    city,
    state,
    zip_code,
    latitude,
    longitude,
    phone,
    revenue,
    utilization
)

SELECT
    "ID",

    -- Standardize blank text fields to NULL
    NULLIF(TRIM("NAME"), ''),
    NULLIF(TRIM("ADDRESS"), ''),
    NULLIF(TRIM("CITY"), ''),
    NULLIF(TRIM("STATE"), ''),
    NULLIF(TRIM("ZIP"), ''),

    "LAT",
    "LON",

    NULLIF(TRIM("PHONE"), ''),

    "REVENUE",
    "UTILIZATION"

FROM raw_data.organization;

-- =========================================
-- LOAD PAYERS
-- =========================================

INSERT INTO staging.payers_clean (
    payer_id,
    payer_name,
    ownership,
    address,
    city,
    headquarters_state,
    zip_code,
    phone,
    amount_covered,
    amount_uncovered,
    revenue,
    covered_encounters,
    uncovered_encounters,
    covered_medications,
    uncovered_medications,
    covered_procedures,
    uncovered_procedures,
    covered_immunizations,
    uncovered_immunizations,
    unique_customers,
    qols_average,
    member_months
)

SELECT
    "Id",

    -- Standardize blank text fields to NULL
    NULLIF(TRIM("NAME"), ''),
    NULLIF(TRIM("OWNERSHIP"), ''),
    NULLIF(TRIM("ADDRESS"), ''),
    NULLIF(TRIM("CITY"), ''),
    NULLIF(TRIM("STATE_HEADQUARTERED"), ''),
    NULLIF(TRIM("ZIP"), ''),
    NULLIF(TRIM("PHONE"), ''),

    "AMOUNT_COVERED",
    "AMOUNT_UNCOVERED",
    "REVENUE",
    "COVERED_ENCOUNTERS",
    "UNCOVERED_ENCOUNTERS",
    "COVERED_MEDICATIONS",
    "UNCOVERED_MEDICATIONS",
    "COVERED_PROCEDURES",
    "UNCOVERED_PROCEDURES",
    "COVERED_IMMUNIZATIONS",
    "UNCOVERED_IMMUNIZATIONS",
    "UNIQUE_CUSTOMERS",
    "QOLS_AVG",
    "MEMBER_MONTHS"

FROM raw_data.payer;

-- =========================================
-- LOAD PROVIDERS
-- =========================================

INSERT INTO staging.providers_clean (
    provider_id,
    organization_id,
    provider_name,
    provider_gender,
    provider_speciality,
    address,
    city,
    state,
    zip_code,
    latitude,
    longitude,
    encounters,
    procedures
)

SELECT
    "ID",
    "Organization",

    -- Standardize blank text fields to NULL
    NULLIF(TRIM("NAME"), ''),
    NULLIF(TRIM("GENDER"), ''),
    NULLIF(TRIM("SPECIALITY"), ''),
    NULLIF(TRIM("ADDRESS"), ''),
    NULLIF(TRIM("CITY"), ''),
    NULLIF(TRIM("STATE"), ''),
    NULLIF(TRIM("ZIP"), ''),

    "LAT",
    "LON",
    "ENCOUNTERS",
    "Procedures"

FROM raw_data.provider;

-- =========================================
-- LOAD ENCOUNTERS
-- FACT TABLEs LOADED LAST
-- =========================================

INSERT INTO staging.encounters_clean (
    encounter_id,
    patient_id,
    encounter_start,
    encounter_stop,
    organization_id,
    provider_id,
    payer_id,
    encounter_class,
    encounter_code,
    encounter_description,
    base_encounter_cost,
    total_claim_cost,
    payer_coverage,
    reason_code,
    reason_description
)

SELECT
    "ID",
    "PATIENT",
    "START",
    "STOP",
    "ORGANIZATION",
    "PROVIDER",
    "PAYER",

    -- Standardize blank text fields to NULL
    NULLIF(TRIM("ENCOUNTERCLASS"), ''),
    NULLIF(TRIM("CODE"), ''),
    NULLIF(TRIM("DESCRIPTION"), ''),
    "BASE_ENCOUNTER_COST",
    "TOTAL_CLAIM_COST",
    "PAYER_COVERAGE",
    NULLIF(TRIM("REASONCODE"), ''),
    NULLIF(TRIM("REASONDESCRIPTION"), '')

FROM raw_data.encounters;

-- =========================================
-- LOAD CLAIMS
-- FACT TABLES LOADED LAST
-- =========================================

insert into staging.claims_clean (
claim_header_id, 
patient_id, 
provider_id, 
primary_patient_insurance_id, 
secondary_patient_insurance_id, 
department_id, patient_department_id, 
diagnosis1, 
diagnosis2, 
diagnosis3, 
diagnosis4, 
diagnosis5, 
diagnosis6, 
diagnosis7, 
diagnosis8, 
referring_provider_id, 
appointment_id, 
current_illness_date, 
service_date, 
supervising_provider_id, 
status1, 
status2, 
statusp, 
outstanding1, 
outstanding2, 
outstandingp, 
last_billed_date1, 
last_billed_date2, 
last_billed_datep, 
healthcare_claim_type_id1, 
healthcare_claim_type_id2
)
select 
"id",
 "PATIENTID",
 "PROVIDERID",
 NULLIF(TRIM("PRIMARYPATIENTINSURANCEID"),'')::uuid,
 NULLIF(TRIM("SECONDARYPATIENTINSURANCEID"),'')::uuid,
 "DEPARTMENTID",
 "PATIENTDEPARTMENTID",
 "DIAGNOSIS1",
 "DIAGNOSIS2",
 "DIAGNOSIS3",
 "DIAGNOSIS4",
 "DIAGNOSIS5",
 "DIAGNOSIS6",
 "DIAGNOSIS7",
 "DIAGNOSIS8",
 NULLIF(TRIM("REFERRINGPROVIDERID"),'')::uuid,
 NULLIF(TRIM("APPOINTMENTID"),'')::uuid,
 "CURRENTILLNESSDATE",
 "SERVICEDATE",
 "SUPERVISINGPROVIDERID",
 "STATUS1",
 "STATUS2",
 "STATUSP",
 "OUTSTANDING1",
 "OUTSTANDING2",
 "OUTSTANDINGP",
 "LASTBILLEDDATE1",
 "LASTBILLEDDATE2",
 "LASTBILLEDDATEP",
 "HEALTHCARECLAIMTYPEID1",
 "HEALTHCARECLAIMTYPEID2"
 from raw_data.claims;

-- =========================================
-- LOAD CLAIM TRANSACTION
-- FACT TABLES LOADED LAST
-- =========================================


insert
	into
	staging.claims_transaction_clean 
(claim_line_id,
	claim_header_id,
	charge_id,
	patient_id,
	transaction_type,
	line_total_amount,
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
	unit_price,
	transfer_destination_id,
	transfer_type,
	total_payments,
	total_adjustments,
	transferred_amount,
	outstanding_balance,
	appointment_id,
	line_item_note,
	primary_patient_insurance_id,
	fee_schedule_id,
	provider_id,
	supervising_provider_id
)
select "id",
 "CLAIMID",
 "CHARGEID",
 "PATIENTID",
 "TYPE",
 "AMOUNT",
 "METHOD",
 "FROMDATE",
 "TODATE",
 "PLACEOFSERVICE",
 "PROCEDURECODE",
 "MODIFIER1",
 "MODIFIER2",
 "DIAGNOSISREF1",
 "DIAGNOSISREF2",
 "DIAGNOSISREF3",
 "DIAGNOSISREF4",
 "UNITS",
 "DEPARTMENTID",
 "NOTES",
 "UNITAMOUNT",
 "TRANSFEROUTID",
 "TRANSFERTYPE",
 "PAYMENTS",
 "ADJUSTMENTS",
 "TRANSFERS",
 "OUTSTANDING",
 "APPOINTMENTID",
 "LINENOTE",
 "PATIENTINSURANCEID",
 "FEESCHEDULEID",
 "PROVIDERID",
 "SUPERVISINGPROVIDERID"
 from raw_data.claims_transaction;

-- ===========================================================
-- STAGING TABLE - CLAIMS TRANSACTION - LINE LEVEL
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


insert into  staging.claims_transaction_clean
(claim_line_id ,
claim_header_id ,
charge_id ,
patient_id ,
transaction_type ,
line_total_amount ,
payment_method ,
service_start_date ,
service_end_date ,
place_of_service_code ,
procedure_code ,
procedure_modifier_1 ,
procedure_modifier_2 ,
diagnosis_ref1 ,
diagnosis_ref2 ,
diagnosis_ref3 ,
diagnosis_ref4 ,
service_units ,
department_id ,
claim_notes ,
unit_price ,
transfer_destination_id ,
transfer_type ,
total_payments ,
total_adjustments ,
transferred_amount ,
outstanding_balance ,
appointment_id ,
line_item_note ,
primary_patient_insurance_id ,
fee_schedule_id ,
provider_id ,
supervising_provider_id
)
select 
"id",
 "CLAIMID",
 "CHARGEID",
 "PATIENTID",
 "TYPE",
 "AMOUNT",
 "METHOD",
 "FROMDATE",
 "TODATE",
 nullif(TRIM("PLACEOFSERVICE"),'')::uuid,
 "PROCEDURECODE",
 "MODIFIER1",
 "MODIFIER2",
 "DIAGNOSISREF1",
 "DIAGNOSISREF2",
 "DIAGNOSISREF3",
 "DIAGNOSISREF4",
 "UNITS",
 "DEPARTMENTID",
 "NOTES",
 "UNITAMOUNT",
 "TRANSFEROUTID",
 "TRANSFERTYPE",
 "PAYMENTS",
 "ADJUSTMENTS",
 "TRANSFERS",
 "OUTSTANDING",
 nullif(TRIM("APPOINTMENTID"),'')::uuid,
 "LINENOTE",
 nullif(TRIM("PATIENTINSURANCEID"),'')::uuid,
 "FEESCHEDULEID",
 "PROVIDERID",
 nullif(trim("SUPERVISINGPROVIDERID"),'')::uuid
 from raw_data.claims_transaction;
