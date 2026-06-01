# Technical Implementation

## Purpose

This document describes the technical implementation approach used to build the Healthcare Data Warehouse.

The project was developed using PostgreSQL and follows a Medallion Architecture pattern consisting of Raw, Staging, Curated, and Reporting Mart layers.

The implementation emphasizes data quality, maintainability, dimensional modeling, and healthcare analytics readiness.

---

# Technology Stack

## Database

PostgreSQL

### Responsibilities

* Data storage
* Transformation processing
* Data quality validation
* Dimensional modeling
* Reporting mart implementation

---

## Development Tool

DBeaver

### Responsibilities

* SQL development
* Query execution
* Data profiling
* Validation activities
* Schema management

---

## Source Data

Synthea Synthetic Healthcare Dataset

### Format

CSV Files

### Domains

* Patients
* Providers
* Organizations
* Payers
* Encounters
* Claims
* Claim Transactions
* Payer Transitions

---

# Raw Data Ingestion

## Ingestion Method

Source CSV files were imported into PostgreSQL using the DBeaver Data Import Wizard.

## Purpose

The DBeaver import utility provided a rapid and reliable mechanism for loading healthcare source datasets into the Raw layer while preserving source-system structure and data fidelity.

## Ingestion Process

```text
Source CSV Files
        ↓
DBeaver Data Import Wizard
        ↓
RAW Layer Tables
```

## Scope

The import wizard was used exclusively for initial source data ingestion.

All downstream processing activities were implemented using SQL-based scripts, including:

* Data cleansing
* Data standardization
* Business rule enforcement
* Referential integrity validation
* Data quality checks
* Dimensional model population

## Rationale

Given the size and static nature of the source dataset, utilizing DBeaver's import capabilities reduced implementation complexity while maintaining a clear separation between data ingestion and transformation logic.

## Future Enhancement

Future implementations may replace manual file ingestion with automated ingestion pipelines using:

* API-based ingestion
* Scheduled ETL workflows
* Cloud storage integrations
* HL7 message ingestion
* FHIR resource ingestion

---

# Project Structure

## SQL Folder Organization

```text
sql/

├── ddl/
├── dml/
├── validation/
│   ├── raw/
│   ├── staging/
│   ├── curated/
│   └── reporting_mart/
```

### DDL

Contains schema creation scripts.

### DML

Contains data loading and transformation scripts.

### Validation

Contains profiling, reconciliation, referential integrity, and business rule validation scripts.

---

# Schema Design

## Raw Layer

### Purpose

Store source data with minimal transformation.

### Characteristics

* Source-aligned structure
* Preserves original data
* Supports lineage

---

## Staging Layer

### Purpose

Perform cleansing and standardization.

### Characteristics

* Standardized formats
* Data type normalization
* Initial quality controls

---

## Curated Layer

### Purpose

Create trusted healthcare business entities.

### Characteristics

* Business-rule enforcement
* Referential integrity validation
* Standardized business domains

### Examples

* patients_curated
* providers_curated
* organizations_curated
* payers_curated
* encounters_curated
* claims_curated
* claims_transaction_curated

---

## Reporting Mart

### Purpose

Provide analytics-ready dimensional models.

### Characteristics

* Star schema principles
* Conformed dimensions
* Fact-based reporting

---

# Loading Strategy

## Full Refresh

The warehouse currently utilizes a full refresh loading strategy.

### Process

```text
TRUNCATE TARGET
      ↓
RELOAD DATA
      ↓
VALIDATE
```

### Rationale

The source dataset is relatively small and supports complete reloads without performance concerns.

### Future Enhancement

Incremental loading strategy.

---

# Dimension Implementation

## dim_date

### Generation Method

Generated using PostgreSQL:

```text
generate_series()
```

### Date Range

1938 – 2035

### Rationale

Profiling identified encounter records beginning in 1938.

---

## dim_patient

### Source

patients_curated

### Grain

1 row per patient

---

## dim_provider

### Sources

providers_curated

organizations_curated

### Design

Organization attributes were flattened into the Provider dimension.

### Benefits

* Reduced joins
* Simplified reporting
* Improved usability

### Included Organization Attributes

* organization_id
* organization_name
* organization_state_code

---

## dim_payer

### Source

payers_curated

### Grain

1 row per payer

---

# Fact Implementation

## fact_encounters

### Source

encounters_curated

### Grain

1 row per encounter

### Measures

* encounter_duration_minutes

---

## fact_claim_transactions

### Sources

claims_transaction_curated

claims_curated

### Grain

1 row per claim line

### Measures

* line_total_amount
* unit_price
* total_payments
* total_adjustments
* transferred_amount
* outstanding_balance
* service_units

---

# Dimensional Modeling Strategy

## Schema Type

Galaxy Schema

### Rationale

The solution contains multiple healthcare business processes:

* Clinical Encounters
* Claims Processing

These processes share common dimensions while maintaining independent fact tables.

---

## Conformed Dimensions

Shared dimensions include:

* dim_date
* dim_patient
* dim_provider
* dim_payer

---

## Fact Linkage

Claim transactions maintain linkage to encounters through encounter identifiers.

### Purpose

Supports end-to-end analysis from patient visit through claim generation and financial processing.

### Relationship

```text
fact_encounters
        ↕
fact_claim_transactions
```

Encounter linkage is maintained via appointment identifiers originating from source claims data.

---

# Data Quality Implementation

## Validation Categories

* Profiling
* Referential Integrity
* Business Rule Validation
* Reconciliation
* Duplicate Detection

---

## Validation Execution

Validation scripts are executed independently from transformation scripts.

This separation improves:

* Reusability
* Maintainability
* Auditability

---

# Key Technical Decisions

## UUID Standardization

Identifiers were standardized using UUID data types where appropriate.

### Benefits

* Improved consistency
* Better data integrity
* Reduced ambiguity

---

## Provider Flattening

Organization attributes were incorporated into the Provider dimension.

### Benefits

* Reduced joins
* Simplified reporting
* Improved user experience

---

## Coverage Modeling Deferred

Investigation determined that primary payer identifiers in claims transactions represent member enrollment relationships rather than direct payer references.

### Finding

Claims transaction payer identifiers map to member identifiers found within payer transition data rather than payer master records.

### Decision

Coverage modeling was deferred and documented as a future enhancement.

---

# Performance Considerations

Current dataset volumes do not require advanced performance optimization.

Potential future enhancements include:

* Index optimization
* Partitioning
* Incremental loads
* Materialized views

---

# Future Technical Enhancements

Planned enhancements include:

* Coverage Dimension
* HL7 Message Processing
* FHIR Resource Modeling
* API-Based Data Ingestion
* Incremental Loading Framework
* Workflow Orchestration
* Slowly Changing Dimensions (SCD Type 2)
* Business Intelligence Integration

---

# Summary

The Healthcare Data Warehouse was implemented using PostgreSQL and a Medallion Architecture approach. The solution combines data quality controls, dimensional modeling, healthcare-specific business logic, and pragmatic engineering decisions to create a scalable analytics platform capable of supporting future interoperability and reporting requirements.
