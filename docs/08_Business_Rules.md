# Healthcare Data Warehouse

## Curated Layer Business Rules Document

| Attribute   | Value         |
| ----------- | ------------- |
| Version     | 1.0           |
| Author      | Utkarsh Singh |
| Environment | PostgreSQL    |
| Layer       | CURATED       |

---

# 1. Purpose

The CURATED layer represents the trusted enterprise business layer of the healthcare data warehouse.

This layer is responsible for:

* Business standardization
* Semantic transformation
* Business-rule enforcement
* Analytics-ready modeling
* Trusted reporting datasets

The CURATED layer serves as the primary source for:

* Reporting
* Dashboards
* KPI generation
* Operational analytics
* Downstream business consumption

---

# 2. Layer Positioning

```text
RAW → STAGING → CURATED → REPORTING
```

| Layer     | Purpose                                        |
| --------- | ---------------------------------------------- |
| RAW       | Source ingestion with minimal transformation   |
| STAGING   | Technical validation and datatype enforcement  |
| CURATED   | Business standardization and semantic modeling |
| REPORTING | Aggregated analytics and dashboards            |

---

# 3. CURATED Layer Design Principles

| Principle                    | Description                                |
| ---------------------------- | ------------------------------------------ |
| Source Fidelity Preservation | Source values preserved until CURATED      |
| Business Semantics First     | Fields should be business-readable         |
| Trusted Data Only            | Invalid records excluded or quarantined    |
| Minimum Necessary Design     | Only analytics-relevant fields promoted    |
| Stable Grain Enforcement     | Each table maintains clearly defined grain |
| Centralized Business Logic   | Business rules applied consistently        |

---

# 4. Business Rule Categories

| Category              | Description                            |
| --------------------- | -------------------------------------- |
| Standardization Rules | Normalize inconsistent source values   |
| Data Quality Rules    | Reject or quarantine invalid records   |
| Semantic Rules        | Apply business-friendly naming         |
| Relationship Rules    | Validate business relationships        |
| Derived Rules         | Create calculated business fields      |
| Governance Rules      | Enforce enterprise reporting standards |

---

# 5. Standardization Rules

| Rule ID | Rule Description                                      | Action                                             | Applies To                 |
| ------- | ----------------------------------------------------- | -------------------------------------------------- | -------------------------- |
| BR-001  | Standardize state values to 2-character abbreviations | Convert full names to USPS abbreviations           | patients_curated           |
| BR-002  | Normalize encounter_class values                      | Map variants into enterprise-approved vocabulary   | encounters_curated         |
| BR-003  | Standardize claim status values                       | Restrict to OPEN, CLOSED, DENIED, PENDING          | claims_curated             |
| BR-007  | Use business-friendly naming conventions              | Rename technical source fields into semantic names | All curated tables         |
| BR-008  | Standardize financial metric naming                   | Apply enterprise naming standards                  | claims_transaction_curated |
| BR-026  | Standardize blank strings to NULL                     | Convert empty strings to NULL                      | All curated tables         |
| BR-027  | Restrict transaction types to approved values         | Enforce enterprise transaction vocabulary          | claims_transaction_curated |

---

# 6. Data Quality Rules

| Rule ID | Rule Description                                    | Validation Logic                         | Action                             | Applies To                 |
| ------- | --------------------------------------------------- | ---------------------------------------- | ---------------------------------- | -------------------------- |
| BR-004  | Reject future encounter dates                       | encounter_start > CURRENT_DATE           | Route to DQ exception table        | encounters_curated         |
| BR-006  | Prevent duplicate business grain                    | Duplicate business keys                  | Reject duplicate records           | All curated tables         |
| BR-011  | Prevent invalid encounter timelines                 | encounter_stop >= encounter_start        | Reject invalid encounters          | encounters_curated         |
| BR-014  | Prevent invalid negative financial amounts          | amount >= 0                              | Reject invalid records             | claims_transaction_curated |
| BR-015  | Prevent future claim service dates                  | service_date <= CURRENT_DATE             | Reject invalid claims              | claims_curated             |
| BR-017  | Require at least one diagnosis code                 | diagnosis1 IS NOT NULL                   | Reject incomplete claims           | claims_curated             |
| BR-018  | Require valid procedure codes                       | procedure_code IS NOT NULL               | Reject invalid claim lines         | claims_transaction_curated |
| BR-019  | Prevent outstanding balance exceeding charge amount | outstanding_balance <= line_total_amount | Flag financial inconsistency       | claims_transaction_curated |
| BR-022  | Prevent invalid service units                       | service_units > 0                        | Reject invalid utilization records | claims_transaction_curated |
| BR-023  | Prevent outstanding balances on closed claims       | Closed claims must have zero balance     | Flag reconciliation issue          | claims_curated             |
| BR-025  | Prevent invalid service date ranges                 | service_end_date >= service_start_date   | Reject invalid records             | claims_transaction_curated |

---

# 7. Relationship Rules

| Rule ID | Rule Description                                  | Action                                               | Applies To                                 |
| ------- | ------------------------------------------------- | ---------------------------------------------------- | ------------------------------------------ |
| BR-005  | Reject unresolved critical business relationships | Route invalid records to DQ exception table          | claims_curated                             |
| BR-009  | Require valid claim header for each claim line    | Reject unresolved references                         | claims_transaction_curated                 |
| BR-010  | Require valid patient relationships               | Reject unresolved patient references                 | claims_curated, encounters_curated         |
| BR-012  | Require mandatory patient association             | Reject records missing patient relationship          | encounters_curated, claims_curated         |
| BR-013  | Require valid provider relationships              | Reject unresolved provider references                | claims_curated, encounters_curated         |
| BR-021  | Validate supervising provider references          | Reject unresolved supervising provider relationships | claims_curated, claims_transaction_curated |
| BR-024  | Require payer association on claims               | Reject financially incomplete claims                 | claims_curated                             |
| BR-028  | Log unresolved relationships for audit review     | Insert into DQ audit tables                          | All curated tables                         |

---

# 8. Semantic Modeling Rules

| Rule ID | Rule Description                                                   | Applies To                 |
| ------- | ------------------------------------------------------------------ | -------------------------- |
| BR-016  | Validate consistency between claim header and line service periods | claims_transaction_curated |
| BR-020  | Prevent duplicate patient/provider/date encounter combinations     | encounters_curated         |

---

# 9. Grain Definitions

| Table                      | Grain                    |
| -------------------------- | ------------------------ |
| patients_curated           | One patient per row      |
| providers_curated          | One provider per row     |
| encounters_curated         | One encounter per row    |
| claims_curated             | One claim header per row |
| claims_transaction_curated | One claim line per row   |

---

# 10. Data Quality Exception Handling

Invalid records rejected from CURATED should be redirected into:

* dq_error_claims
* dq_error_encounters
* dq_error_claim_transactions

Each exception record should include:

* Source table
* Failed rule ID
* Rejection timestamp
* Original payload
* Rejection reason

---

# 11. Null Handling Standards

| Rule                    | Standard          |
| ----------------------- | ----------------- |
| Blank strings           | Converted to NULL |
| Invalid UUIDs           | Rejected          |
| Optional attributes     | Allowed as NULL   |
| Mandatory business keys | Rejected if NULL  |

---

# 12. Controlled Vocabulary Standards

| Domain           | Standard                              |
| ---------------- | ------------------------------------- |
| Gender           | M, F                                  |
| Claim Status     | OPEN, CLOSED, DENIED, PENDING         |
| State            | 2-character abbreviation              |
| Transaction Type | PAYMENT, CHARGE, ADJUSTMENT, TRANSFER |

---

# 13. Future Enhancements

Planned enhancements include:

* ICD diagnosis normalization
* CPT procedure enrichment
* Payer dimensional modeling
* Slowly Changing Dimensions (SCD)
* KPI layer
* Metadata-driven DQ framework
* DQ scorecards
* Data lineage framework
* Automated rule execution orchestration

---

# 14. Governance Notes

All business rules should:

* Remain centralized in CURATED
* Be version controlled
* Be documented before deployment
* Support auditability and lineage tracking

Business-rule changes should undergo:

* Impact analysis
* Regression validation
* Governance review

---

# 15. Revision History

| Version | Date            | Author        | Description                      |
| ------- | --------------- | ------------- | -------------------------------- |
| 1.0     | Initial Release | Utkarsh Singh | Initial business rules framework |
