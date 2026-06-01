# Healthcare Data Warehouse using Medallion Architecture and Dimensional Modeling

## Project Overview

This project implements an end-to-end healthcare data warehouse using a layered Medallion Architecture pattern. The solution ingests healthcare data from the Synthea synthetic healthcare dataset, applies data quality controls and business transformations, and publishes analytics-ready data structures through a dimensional reporting mart.

The objective of the project is to demonstrate enterprise data engineering practices including data ingestion, cleansing, standardization, business modeling, data quality validation, referential integrity enforcement, reconciliation, and dimensional modeling.

---

## Project Scope

The project focuses on batch-oriented healthcare analytics using synthetic healthcare data. Real-time interoperability, streaming ingestion, and operational healthcare workflows are outside the scope of the current implementation and are identified as future enhancements.
## Business Problem

Healthcare organizations generate data across multiple domains including patients, providers, organizations, payers, encounters, and claims. Operational datasets are typically normalized and optimized for transaction processing rather than analytics.

Business users require:

* Patient population analysis
* Provider performance reporting
* Encounter utilization analysis
* Claims and financial reporting
* Payer and insurance analysis
* Trend analysis over time

The goal of this project is to transform operational healthcare data into a reporting-friendly dimensional model that supports analytical workloads.

---

## Source Data

The project uses the Synthea synthetic healthcare dataset.

Domains included:

* Patients
* Providers
* Organizations
* Payers
* Encounters
* Claims
* Claim Transactions
* Payer Transitions

Source format:

* CSV files

---

## Technology Stack

| Component            | Technology             |
| -------------------- | ---------------------- |
| Database             | PostgreSQL             |
| Development Language | SQL                    |
| Database Client      | DBeaver                |
| Source Data          | Synthea CSV Files      |
| Version Control      | Git                    |
| Data Modeling        | Dimensional Modeling   |
| Architecture Pattern | Medallion Architecture |

---

## Solution Architecture

The warehouse follows a four-layer architecture:

### Raw Layer

Purpose:

* Landing zone for source data
* Minimal transformations
* Preservation of source system fidelity

### Staging Layer

Purpose:

* Data cleansing
* Standardization
* Type conversion
* Initial data quality checks

### Curated Layer

Purpose:

* Business-ready entities
* Referential integrity validation
* Standardized healthcare domains
* Enterprise reporting foundation

### Reporting Mart

Purpose:

* Dimensional modeling
* Conformed dimensions
* Analytics optimization
* Simplified business reporting

Architecture Diagram: diagrams/architecture_overview.png

---

## Data Domains

### Dimensions

* Date
* Patient
* Provider
* Payer

### Facts

* Encounters
* Claim Transactions

The reporting layer uses a Galaxy Schema approach where multiple fact tables share common dimensions.

---

## Data Quality Framework

The solution implements multiple validation controls including:

* Null checks
* Duplicate detection
* Data profiling
* Referential integrity validation
* Business rule validation
* Source-to-target reconciliation

Examples:

* Encounter start time must precede encounter end time
* Service end date must be greater than or equal to service start date
* Fact records must reference valid dimension members
* Source and target row counts must reconcile

---

## Key Design Decisions

### Provider Dimension Flattening

Organization attributes are flattened into the Provider dimension to simplify reporting and reduce join complexity.

### Date Dimension

A pre-populated date dimension was created covering the period from 1938 through 2035 to support time-based analytics.

### Galaxy Schema

Encounters and Claim Transactions are modeled as separate business processes while sharing common conformed dimensions.

### Insurance Coverage Modeling

Analysis determined that claim transaction insurance identifiers map to enrollment/member records rather than directly to payer master data. Coverage modeling was documented as a future enhancement.

---

## Future Enhancements

### Coverage / Insurance Enrollment Dimension

Implement a dedicated Coverage Dimension using payer transition data to establish complete lineage between claim transactions, insurance enrollment records, and payer organizations.

### Centralized State Reference Dimension

Introduce a reusable reference dimension for state standardization and geographic reporting across multiple healthcare domains.

### Incremental Data Loading

Replace full refresh processing with incremental loading and Change Data Capture (CDC) patterns to support production-scale workloads.

### Slowly Changing Dimensions (SCD Type 2)

Implement historical tracking for:

* Providers
* Organizations
* Payers

to support longitudinal reporting and trend analysis.

### HL7 Data Integration

Extend the ingestion framework to support HL7 v2.x healthcare messaging formats including:

* ADT (Admission, Discharge, Transfer)
* SIU (Scheduling)
* ORM (Orders)
* ORU (Results)

### FHIR Data Integration

Add support for ingesting FHIR resources through REST APIs, including:

* Patient
* Encounter
* Practitioner
* Organization
* Coverage
* Claim
* ExplanationOfBenefit

### Healthcare Interoperability Layer

Implement a canonical healthcare data model capable of integrating multiple source systems through HL7 and FHIR standards.

### API-Based Data Ingestion

Develop API ingestion capabilities to support:

* FHIR REST APIs
* Payer APIs
* EHR integrations
* Healthcare data exchange platforms

### Data Pipeline Orchestration

Introduce workflow orchestration using tools such as:

* Apache Airflow
* Azure Data Factory
* AWS Step Functions

to automate end-to-end data movement and validation.

### Business Intelligence Layer

Build interactive dashboards and KPI reporting for:

* Patient Utilization
* Provider Performance
* Claims Analytics
* Payer Analysis
* Population Health Metrics


---

## Project Outcomes

This project demonstrates:

* End-to-end data warehouse design
* Healthcare domain modeling
* Medallion Architecture implementation
* Data quality and governance controls
* Dimensional modeling techniques
* Business-focused reporting design
* Data lineage and root cause analysis

The final solution provides a scalable analytical foundation for healthcare reporting and decision support.

## Key Learnings

Major findings during implementation included:

- Discovery of an indirect relationship between claim transaction insurance identifiers and payer master data.
- Validation of encounter-to-claim linkage through appointment identifiers.
- Identification of a future Coverage dimension using payer transition data.
- Design and implementation of a Galaxy Schema reporting mart using conformed dimensions.

