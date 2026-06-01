# Source Data

This project uses synthetic healthcare data generated using the Synthea patient generator.

Synthea produces realistic, fully synthetic electronic health record (EHR) data, including patients, encounters, conditions, procedures, and claims-like structures. This enables safe and reproducible healthcare analytics without using any real patient data.

## Purpose in this project
The dataset is used to simulate a real-world healthcare data warehouse pipeline, flowing through:

- Raw (Bronze) layer → ingestion of Synthea-generated CSVs  
- Staging (Silver) layer → data cleaning and standardization  
- Curated (Gold) layer → business-ready structured datasets  
- Reporting Mart → dimensional model (Galaxy schema) for analytics

## Reproducibility
The raw dataset can be regenerated locally using Synthea if needed. This ensures full reproducibility of the pipeline.

## Note on repository size
Due to GitHub file size limitations, large CSV files may be partially excluded or omitted from this repository. The focus of this project is on data modeling, transformation logic, and warehouse architecture rather than raw data storage.

## Data Source
Synthea Synthetic Patient Generator  
https://synthea.mitre.org/
