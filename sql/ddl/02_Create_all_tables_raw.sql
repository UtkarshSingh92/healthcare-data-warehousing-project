-- ===========================================================
-- RAW PATIENTS TABLE
-- ===========================================================
CREATE TABLE raw_data.patient (
	id uuid NOT NULL,
	"BIRTHDATE" date NULL,
	"DEATHDATE" date NULL,
	"SSN" varchar(20) NULL,
	"DRIVERS" varchar(20) NULL,
	"PASSPORT" varchar(20) NULL,
	"PREFIX" varchar(10) NULL,
	"FIRST" varchar(50) NULL,
	"MIDDLE" varchar(50) NULL,
	"LAST" varchar(50) NULL,
	"SUFFIX" varchar(50) NULL,
	"MAIDEN" varchar(50) NULL,
	"MARITAL" varchar(3) NULL,
	"RACE" varchar(15) NULL,
	"ETHNICITY" varchar(50) NULL,
	"GENDER" varchar(3) NULL,
	"BIRTHPLACE" varchar(255) NULL,
	"ADDRESS" varchar(255) NULL,
	"CITY" varchar(100) NULL,
	"STATE" varchar(100) NULL,
	"COUNTY" varchar(100) NULL,
	"FIPS" varchar(100) NULL,
	"ZIP" varchar(10) NULL,
	"LAT" numeric NULL,
	"LON" numeric NULL,
	"HEALTHCARE_EXPENSE" numeric NULL,
	"HEALTHCARE_COVERAGE" numeric NULL,
	"INCOME" numeric NULL,
	CONSTRAINT patient_pkey PRIMARY KEY (id);

-- ===========================================================
-- RAW ENCOUNTERS TABLE
-- ===========================================================

CREATE TABLE raw_data.encounters (
    "ID" UUID,
    "START" TIMESTAMP,
    "STOP" TIMESTAMP,
    "PATIENT" UUID,
    "ORGANIZATION" UUID,
    "PROVIDER" UUID,
    "PAYER" UUID,
    "ENCOUNTERCLASS" TEXT,
    "CODE" TEXT,
    "DESCRIPTION" TEXT,
    "BASE_ENCOUNTER_COST" NUMERIC,
    "TOTAL_CLAIM_COST" NUMERIC,
    "PAYER_COVERAGE" NUMERIC,
    "REASONCODE" TEXT,
    "REASONDESCRIPTION" TEXT
);

-- ===========================================================
-- RAW PROVIDER TABLE
-- ===========================================================

CREATE TABLE raw_data.provider (
"ID" UUID,
"Organization" UUID,
"NAME" TEXT,
"GENDER" TEXT,
"SPECIALITY" TEXT,
"ADDRESS" TEXT,
"CITY" TEXT,
"STATE" TEXT,
"ZIP" TEXT,
"LAT" NUMERIC,
"LON" NUMERIC,
"ENCOUNTERS" NUMERIC,
"Procedures" Numeric);

-- ===========================================================
-- RAW ORGANIZATION TABLE
-- ===========================================================

create table raw_data.organization (
"ID" UUID,
"NAME" TEXT,
"ADDRESS" TEXT,
"CITY" TEXT,
"STATE" TEXT,
"ZIP" TEXT,
"LAT" numeric,
"LON" numeric,
"PHONE" TEXT,
"REVENUE" numeric,
"UTILIZATION" numeric);

-- ===========================================================
-- RAW PAYER
-- ===========================================================
create table raw_data.payer (
"Id" UUID,
"NAME" TEXT,
"OWNERSHIP" TEXT,
"ADDRESS" TEXT,
"CITY" TEXT,
"STATE_HEADQUARTERED" text,
"ZIP" TEXT, 
"PHONE" TEXT,
"AMOUNT_COVERED" numeric,
"AMOUNT_UNCOVERED" numeric,
"REVENUE" numeric,
"COVERED_ENCOUNTERS" numeric,
"UNCOVERED_ENCOUNTERS" numeric, 
"COVERED_MEDICATIONS" numeric, 
"UNCOVERED_MEDICATIONS" numeric, 
"COVERED_PROCEDURES" numeric,
"UNCOVERED_PROCEDURES" numeric, 
"COVERED_IMMUNIZATIONS" numeric,
"UNCOVERED_IMMUNIZATIONS" numeric, 
"UNIQUE_CUSTOMERS" numeric, 
"QOLS_AVG" numeric, 
"MEMBER_MONTHS" numeric);

-- ==========================================================
-- RAW CLAIMS TABLE

-- Observation - "PRIMARYPATIENTINSURANCEID" ,
--"SECONDARYPATIENTINSURANCEID" 
--"REFEINGPROVIDERID"  &"APPOINTMENTID" need to be translated to uuid in staging after converting '' to NULL
-- ===========================================================

create table raw_data.claims
("id" uuid,
"PATIENTID" uuid,
"PROVIDERID" uuid,
"PRIMARYPATIENTINSURANCEID" text,
"SECONDARYPATIENTINSURANCEID" text,
"DEPARTMENTID" text,
"PATIENTDEPARTMENTID" text,
"DIAGNOSIS1" text,
"DIAGNOSIS2" text,
"DIAGNOSIS3" text,
"DIAGNOSIS4" text,
"DIAGNOSIS5" text,
"DIAGNOSIS6" text,
"DIAGNOSIS7" text,
"DIAGNOSIS8" text,
"REFEINGPROVIDERID" text, 
"APPOINTMENTID" text,
"CURRENTILLNESSDATE" date ,
"SERVICEDATE" date,
"SUPERVISINGPROVIDERID" uuid,
"STATUS1" text,
"STATUS2" text,
"STATUSP" text,
"OUTSTANDING1" numeric,
"OUTSTANDING2" numeric,
"OUTSTANDINGP" numeric,
"LASTBILLEDDATE1" date,
"LASTBILLEDDATE2" date,
"LASTBILLEDDATEP" date,
"HEALTHCARECLAIMTYPEID1" text,
"HEALTHCARECLAIMTYPEID2" text
);


-- ===========================================================
-- RAW CLAIMS_TRANSACTIONAL TABLE
-- "PLACEOFSERVICE" , 
--"APPOINTMENTID" 
--"PATIENTINSURANCEID" & 
--"SUPERVISINGPROVIDERID" need to be converted to UUID in staging after converting '' to NULL
-- ===========================================================

create table raw_data.claims_transaction
( "id" uuid,
"CLAIMID" uuid,
"CHARGEID" text,
"PATIENTID" uuid,
"TYPE" text,
"AMOUNT" numeric, 
"METHOD" text,
"FROMDATE" DATE,
"TODATE" DATE,
"PLACEOFSERVICE" text, 
"PROCEDURECODE" text,
"MODIFIER1" text,
"MODIFIER2" text, 
"DIAGNOSISREF1" text,
"DIAGNOSISREF2" text,
"DIAGNOSISREF3" text,
"DIAGNOSISREF4" text,
"UNITS" numeric,
"DEPARTMENTID" text,
"NOTES" text,
"UNITAMOUNT" numeric, 
"TRANSFEROUTID" text,
"TRANSFERTYPE" text, 
"PAYMENTS" numeric, 
"ADJUSTMENTS" numeric, 
"TRANSFERS" numeric, 
"OUTSTANDING" numeric, 
"APPOINTMENTID" text, 
"LINENOTE" text, 
"PATIENTINSURANCEID" text, 
"FEESCHEDULEID" text,
"PROVIDERID" uuid, 
"SUPERVISINGPROVIDERID" text
);





