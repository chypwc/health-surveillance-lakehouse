## Surveillance Scenario

This project simulates a public health surveillance workflow for a COVID-like respiratory illness. A surveillance team receives daily REDCap-style CSV exports containing a wide case intake file and a lab tests repeating-instrument file.

The workflow supports operational monitoring of new cases, case status, hospitalisations, ICU admissions, testing outcomes, facility-level activity, and data quality issues.

## Core Datasets

| Dataset | Purpose | Grain |
| --- | --- | --- |
| `case_intake_redcap_export_YYYYMMDD.csv` | Wide REDCap-style case intake records containing patient, facility, and case workflow fields | One row per case notification |
| `lab_tests_redcap_export_YYYYMMDD.csv` | REDCap-style lab test repeating-instrument records | One row per laboratory test |

## Architecture Flow

```text
REDCap-style CSV exports
        ↓
ADLS Gen2 raw zone
        ↓
Azure Data Factory pipeline
        ↓
ADLS Gen2 staging zone
        ↓
Synapse serverless staging views
        ↓
SQL data quality validation
        ↓
ADLS Gen2 quality zone
        ↓
ADLS Gen2 curated zone
        ↓
Synapse serverless reporting views
        ↓
Power BI dashboard
```

## Lakehouse Zones

| Zone | Purpose |
| --- | --- |
| Raw | Stores the daily REDCap-style export files as received |
| Staging | Stores files copied by ADF and exposed through Synapse staging views |
| Quality | Stores validation results and failed-record summaries for audit and triage |
| Curated | Stores reporting-ready dimensions, facts, and summary outputs for cases, tests, facilities, patients, and data quality |

This project does not include a Data Vault layer. The source pattern is small and operational, so the curated layer is intentionally simple and reporting-focused.

## Production Load Design

Each synthetic REDCap-style export represents a daily batch.

### Batch Date

Each dataset includes a `batch_date` column representing the export/load date.

### Validation Run ID

Validation runs use the format:

`DQ_YYYYMMDD_001`

Example:

`DQ_20260510_001`

### Folder Convention

Raw files:

`data/raw/redcap_export_date=YYYY-MM-DD/`

Staging files:

`data/staging/redcap_export_date=YYYY-MM-DD/`

Quality outputs:

`data/quality/validation_run_id=DQ_YYYYMMDD_001/`

Curated outputs:

`data/curated/dim_patient_demographics/`

`data/curated/dim_facility/`

`data/curated/fact_case_notifications/`

`data/curated/fact_lab_tests/`

`data/curated/data_quality_summary/`

### File Naming Convention

`case_intake_redcap_export_YYYYMMDD.csv`

`lab_tests_redcap_export_YYYYMMDD.csv`

## Synthetic Data Volume

The synthetic dataset is intentionally small enough for a portfolio project but large enough to demonstrate operational reporting, SQL validation, and Power BI dashboarding.

| Dataset | Planned rows | Grain |
| --- | ---:| --- |
| `case_intake_redcap_export_YYYYMMDD.csv` | 20,000 in latest snapshot | One row per case notification |
| `lab_tests_redcap_export_YYYYMMDD.csv` | 40,000 in latest snapshot | One row per laboratory test |
