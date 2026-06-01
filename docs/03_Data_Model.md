# Data Model

## Overview

The Reporting Mart layer follows a Galaxy Schema design pattern consisting of two fact tables and four conformed dimensions.

The model is designed to support healthcare analytics across encounters, claims, providers, patients, and payers while minimizing query complexity and maximizing reporting flexibility.

Refer to:

* Reporting Mart Model Diagram : ![Reporting Mart Model](../diagrams/reporting_mart_model.png)

---

# Dimensions

## dim_date

### Purpose

Provides standardized calendar attributes for time-based reporting and trend analysis.

### Primary Key

```text
full_date
```

### Attributes

* Year
* Quarter
* Month Number
* Month Name
* Day of Week
* Weekend Indicator

### Notes

The date dimension is pre-populated from 1938 through 2035 to support the full range of source encounter and service dates.

---

## dim_patient

### Purpose

Stores descriptive patient information used for encounter and claims reporting.

### Primary Key

```text
patient_id
```

### Key Attributes

* First Name
* Last Name
* Birth Date
* Gender
* State Code

### Source

* analytics.patients_curated

---

## dim_provider

### Purpose

Stores provider information used across encounters and claims reporting.

### Primary Key

```text
provider_id
```

### Key Attributes

* Provider Name
* Provider Specialty
* Provider State Code

### Organization Attributes

The Provider dimension includes flattened Organization attributes:

* Organization ID
* Organization Name
* Organization State Code

### Source

* analytics.providers_curated
* analytics.organizations_curated

### Design Decision

Organization attributes were denormalized into the Provider dimension to simplify reporting and reduce join complexity.

---

## dim_payer

### Purpose

Stores payer master data used for reporting and segmentation.

### Primary Key

```text
payer_id
```

### Key Attributes

* Payer Name
* Headquarters State

### Source

* analytics.payers_curated

---

# Facts

## fact_encounters

### Purpose

Captures patient-provider healthcare encounters.

### Grain

```text
1 row per encounter
```

### Primary Key

```text
encounter_id
```

### Foreign Keys

* patient_id
* provider_id
* payer_id
* encounter_date

### Measures

* Encounter Duration Minutes

### Source

* analytics.encounters_curated

### Business Process

Represents clinical interactions between patients and healthcare providers.

---

## fact_claim_transactions

### Purpose

Captures financial transactions associated with healthcare claims.

### Grain

```text
1 row per claim line
```

### Primary Key

```text
claim_line_id
```

### Foreign Keys

* patient_id
* provider_id
* primary_payer_id
* service_start_date
* service_end_date

### Measures

* Line Total Amount
* Unit Price
* Total Payments
* Total Adjustments
* Transferred Amount
* Outstanding Balance
* Service Units

### Source

* analytics.claims_transaction_curated
* analytics.claims_curated

### Business Process

Represents claim-level financial activity generated from healthcare services.

---

# Fact Relationships

## Encounter Linkage

Claim transactions can be linked back to encounters through the encounter identifier derived from appointment information.

### Relationship

```text
fact_claim_transactions.encounter_id
    ↕
fact_encounters.encounter_id
```

### Purpose

Supports end-to-end analysis from patient encounters through financial claim processing.

---

# Schema Design

## Modeling Approach

The Reporting Mart follows a Galaxy Schema pattern.

### Conformed Dimensions

The following dimensions are shared across multiple fact tables:

* dim_patient
* dim_provider
* dim_payer
* dim_date

### Benefits

* Reduced redundancy
* Consistent reporting definitions
* Improved query flexibility
* Reusable business dimensions

---

# Future Enhancements

Potential future additions include:

* Coverage Dimension
* Procedure Dimension
* Diagnosis Dimension
* HL7 Integration
* FHIR Resource Modeling
* Slowly Changing Dimensions (SCD Type 2)

---

# Summary

The Reporting Mart provides an analytics-ready dimensional model that supports healthcare operational reporting, financial reporting, payer analysis, provider analysis, and patient-level analytics through a scalable Galaxy Schema design.
