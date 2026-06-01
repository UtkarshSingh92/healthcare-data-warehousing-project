# Architecture Design

## Purpose

The purpose of this architecture is to transform operational healthcare data into an analytics-ready reporting platform using modern data warehousing principles.

The solution follows a Medallion Architecture pattern consisting of Raw, Staging, Curated, and Reporting Mart layers. Data progresses through each layer with increasing levels of standardization, quality enforcement, and business alignment.

The architecture supports healthcare analytics across patient, provider, payer, encounter, and claims domains while maintaining data quality, traceability, and scalability.

---

## Architecture Pattern

This solution implements a Medallion Architecture pattern.

The Medallion Architecture separates data processing into progressively refined layers:

1. Raw Layer
2. Staging Layer
3. Curated Layer
4. Reporting Mart

Each layer has a distinct responsibility and ownership model.

Refer to:

* ![Architecture Overview](../diagrams/architecture_overview.png)

---

## Source System

The project utilizes synthetic healthcare data generated from the Synthea dataset.

Source files are provided in CSV format and contain healthcare entities including:

* Patients
* Providers
* Organizations
* Payers
* Encounters
* Claims
* Claim Transactions
* Payer Transitions

---

## Raw Layer

### Purpose

The Raw layer serves as the system-of-record landing zone.

### Responsibilities

* Ingest source CSV files
* Preserve source structure
* Maintain source fidelity
* Support data lineage and auditing

### Transformations

Minimal transformations are applied.

Typical activities include:

* Initial file loading
* Source metadata capture
* Load timestamp generation

---

## Staging Layer

### Purpose

The Staging layer performs data cleansing and standardization.

### Responsibilities

* Data type normalization
* String standardization
* Null handling
* Initial validation
* Business rule enforcement

### Examples

* State code standardization
* Name normalization
* Date conversion
* Duplicate elimination

---

## Curated Layer

### Purpose

The Curated layer contains business-ready healthcare entities.

### Responsibilities

* Business rule enforcement
* Referential integrity validation
* Domain standardization
* Data enrichment

### Key Entities

* Patients
* Providers
* Organizations
* Payers
* Encounters
* Claims
* Claim Transactions

### Design Notes

Providers and Organizations are maintained as separate business entities within the Curated layer to preserve operational system structure.

Refer to:

* ![Curated Layer Model](../diagrams/curated_layer_model.png)

---

## Reporting Mart Layer

### Purpose

The Reporting Mart provides analytics-optimized dimensional models for reporting and business intelligence workloads.

### Modeling Approach

The reporting layer uses dimensional modeling principles.

The final model follows a Galaxy Schema pattern where multiple fact tables share common conformed dimensions.

### Dimensions

* dim_date
* dim_patient
* dim_provider
* dim_payer

### Facts

* fact_encounters
* fact_claim_transactions

### Design Notes

The Provider dimension contains flattened Organization attributes to simplify reporting and reduce join complexity.

The Encounter and Claim Transaction facts remain separate because they represent distinct business processes.

Refer to:

* ![Reporting Mart Model](../diagrams/reporting_mart_model.png)

---

## Data Flow

Data progresses through the following lifecycle:

```text
Source CSV Files
        ↓
RAW
        ↓
STAGING
        ↓
CURATED
        ↓
REPORTING MART
        ↓
Analytics & Reporting
```

Each layer performs incremental refinement and validation before data is promoted to the next stage.

---

## Data Quality Controls

The architecture incorporates data quality controls throughout the pipeline.

### Profiling

* Row count validation
* Null analysis
* Data distribution analysis

### Referential Integrity

Validation between related healthcare entities including:

* Providers and Organizations
* Encounters and Patients
* Claims and Encounters

### Business Rules

Examples include:

* Encounter start date must precede encounter end date
* Service end date must be greater than or equal to service start date
* Primary identifiers must be unique

### Reconciliation

Source-to-target reconciliation is performed to ensure completeness during transformations.

---

## Key Architectural Decisions

### Medallion Architecture

Adopted to provide clear separation between ingestion, cleansing, business processing, and reporting.

### Galaxy Schema

Implemented to support multiple healthcare business processes while sharing conformed dimensions.

### Provider Dimension Flattening

Organization attributes were incorporated into the Provider dimension to simplify reporting and reduce query complexity.

### Date Dimension

A pre-populated date dimension was implemented covering 1938–2035 to support consistent time-based reporting and calendar analytics.

### Coverage Modeling Deferred

Analysis determined that claim transaction insurance identifiers map to member enrollment data rather than directly to payer master records. A dedicated Coverage dimension has been identified as a future enhancement.

---

## Future Architecture Enhancements

Planned enhancements include:

* Coverage Dimension
* HL7 Message Integration
* FHIR Resource Integration
* API-Based Data Ingestion
* Incremental Loading Framework
* Slowly Changing Dimensions (SCD Type 2)
* Workflow Orchestration
* Business Intelligence Dashboards

---

## Conclusion

The architecture provides a scalable and maintainable healthcare analytics platform that demonstrates modern data engineering practices including Medallion Architecture, dimensional modeling, data quality enforcement, and healthcare domain integration.

The resulting solution establishes a strong foundation for future interoperability, reporting, and healthcare analytics capabilities.
