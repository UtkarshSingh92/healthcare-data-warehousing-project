# Healthcare Data Warehouse

## Architecture Decision Log

| Attribute   | Value                     |
| ----------- | ------------------------- |
| Version     | 1.0                       |
| Author      | Utkarsh Singh             |
| Environment | PostgreSQL                |
| Project     | Healthcare Data Warehouse |

---

# Purpose

This document captures key architectural, modeling, implementation, and governance decisions made during development of the Healthcare Data Warehouse.

The objective of this log is to provide traceability, rationale, and auditability for significant technical decisions.

---

# Architecture Decisions

| Decision                                                                  | Reason                                                                             |
| ------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Adopt RAW → STAGING → CURATED architecture                                | Separate ingestion, technical validation, and business governance responsibilities |
| RAW optional UUID fields stored as TEXT                                   | Improve ingestion resiliency for incomplete healthcare source data                 |
| Datatype enforcement moved to STAGING                                     | Centralize technical cleansing and casting logic                                   |
| Business rules deferred to CURATED layer                                  | Preserve source fidelity and avoid premature rejection                             |
| Soft FK validation implemented                                            | Avoid ingestion failures caused by late-arriving or incomplete reference data      |
| Data profiling separated from validation                                  | Enable anomaly analysis without enforcing rejection logic                          |
| Duplicate checks implemented before PK enforcement                        | Validate actual source grain before applying constraints                           |
| Claims modeled as header + line tables                                    | Preserve financial grain and support scalable analytics                            |
| Semantic naming adopted in STAGING                                        | Improve readability and downstream business usability                              |
| Diagnosis reference fields preserved as diagnosis_ref1...4                | Maintain semantic distinction between diagnosis codes and positional references    |
| State standardization deferred to CURATED                                 | Centralize business standardization logic                                          |
| CURATED layer designed using minimum-necessary principle                  | Reduce downstream complexity and improve governance                                |
| Vertical SQL formatting adopted for ETL scripts                           | Improve readability and debugging efficiency                                       |
| NULLIF + explicit casting pattern adopted in STAGING loads                | Standardize handling of blank source values                                        |
| RAW layer optimized for ingestion success over strict typing              | Prevent operational pipeline failures from imperfect source data                   |
| Standalone DQ validation scripts implemented                              | Improve auditability and modular data quality testing                              |
| Soft validations preferred over hard constraints in early pipeline stages | Preserve operational flexibility during ingestion and cleansing                    |
| Primary key uniqueness validated before constraint enforcement            | Ensure warehouse constraints align with actual source-system behavior              |
| Claims financial metrics semantically renamed in STAGING                  | Improve analytical clarity for downstream reporting                                |
| STAGING layer positioned as first trusted technical boundary              | Separate raw ingestion from technically validated datasets                         |
| Diagnosis reference fields retained as TEXT in curated layer              | Preserve source fidelity and avoid premature semantic casting                      |

---

# Data Standardization Decisions

| Decision                                        | Reason                                                                                                                                                                           |
| ----------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Centralized State Code Standardization Strategy | Multiple source domains contain state-related attributes in inconsistent formats. Future releases will centralize normalization through a dedicated reference mapping structure. |

### Planned Enhancement

```text id="kmd5bp"
reference.state_code_mapping
```

Purpose:

* Centralized state normalization
* Consistent reporting
* Reusable reference data management

---

# Data Modeling Decisions

| Decision                                                                                         | Reason                                                                                                                                                                                                                                                                  |
| ------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Claims-to-encounter relationship validated using claims.appointment_id → encounters.encounter_id | Validation confirmed populated appointment identifiers successfully resolve to encounter records. Preserving this relationship enables drill-through analysis between clinical events and billing activity while maintaining separate encounter and claims fact tables. |
| Galaxy Schema adopted for Reporting Mart                                                         | Encounters and Claims represent separate healthcare business processes while sharing common conformed dimensions.                                                                                                                                                       |
| Provider dimension flattened with organization attributes                                        | Simplifies reporting and reduces join complexity while preserving organizational context.                                                                                                                                                                               |
| Encounter identifier retained within claims fact model                                           | Supports cross-fact analytics and encounter-to-claim traceability.                                                                                                                                                                                                      |
| Date dimension generated for 1938–2035                                                           | Source profiling identified encounter records beginning in 1938.                                                                                                                                                                                                        |

### Evidence

```text id="gk74bl"
data_profiling_curated.sql
```

---

# Payer Modeling Decisions

| Decision                                                      | Reason                                                                                                                                                                                                      |
| ------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Deferred payer relationship validation for claim transactions | Investigation showed primary_patient_insurance_id does not directly reference payer master data. Additional coverage and enrollment lineage is required before establishing a conformed payer relationship. |
| Coverage modeling deferred to future release                  | Existing source data suggests member enrollment relationships exist independently from payer master records and require dedicated modeling.                                                                 |

### Investigation Findings

Observed:

```text id="rfb6lm"
claims_transaction.primary_patient_insurance_id
```

does not directly resolve to:

```text id="dd4xqs"
payer.payer_id
```

Investigation identified linkage to member enrollment information contained within payer transition data.

### Result

Direct referential integrity validation between Claims Transactions and Payer Master data was removed.

---

# Data Quality Decisions

| Decision                                                                                                                    | Reason                                                                   |
| --------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| Invalid business relationships routed through validation process rather than enforced through physical database constraints | Supports controlled exception handling and auditability.                 |
| DQ validation maintained separately from transformation logic                                                               | Improves maintainability, reusability, and governance.                   |
| Soft validation strategy adopted during early pipeline stages                                                               | Preserves source records while allowing progressive quality enforcement. |
| Business rule enforcement centralized within CURATED layer                                                                  | Provides a single trusted location for enterprise business logic.        |

---

# Governance Decisions

| Decision                                                            | Reason                                                                                   |
| ------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| Business rules documented separately from technical implementation  | Improves maintainability and business ownership.                                         |
| Architecture decisions formally documented                          | Provides traceability and supports future enhancements.                                  |
| Validation findings incorporated into architectural decision-making | Ensures model design is driven by actual source-system behavior rather than assumptions. |

---

# Revision History

| Version | Date            | Author        | Description                       |
| ------- | --------------- | ------------- | --------------------------------- |
| 1.0     | Initial Release | Utkarsh Singh | Initial architecture decision log |
