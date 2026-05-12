# Data Model

This project starts with two wide REDCap-style exports and derives a simple reporting model in Synapse serverless SQL.

## Raw Inputs

| Dataset | Grain | Description |
| --- | --- | --- |
| `case_intake_redcap_export_YYYYMMDD.csv` | One row per case notification record in each export snapshot. | Wide form export containing patient, facility, case workflow, and date fields. |
| `lab_tests_redcap_export_YYYYMMDD.csv` | One row per lab test record in each export snapshot. | Repeating lab test export linked by `case_id` and `patient_id`. |

## Staging Views

| View | Purpose |
| --- | --- |
| `stg_case_intake` | Reads all staged case intake CSV exports, trims strings, converts blanks to null, and safely casts date fields. |
| `stg_lab_tests` | Reads all staged lab test CSV exports, trims strings, converts blanks to null, and safely casts date fields. |

The staging views preserve `batch_date` so records can be traced back to the REDCap-style export snapshot.

## Curated Model

```mermaid
erDiagram
    dim_patient_demographics ||--o{ fact_case_notifications : "patient_id"
    dim_facility ||--o{ fact_case_notifications : "facility_id"
    fact_case_notifications ||--o{ fact_lab_tests : "case_id"

    dim_patient_demographics {
        string patient_id
        string age_group
        string sex
        string gender
        string suburb
        string postcode
        string indigenous_status
        string country_of_birth
        string preferred_language
    }

    dim_facility {
        string facility_id
        string facility_name
        string facility_type
        string facility_region
        string facility_suburb
        string facility_postcode
    }

    fact_case_notifications {
        string case_id
        string patient_id
        string facility_id
        date notification_date
        date onset_date
        string disease_type
        string case_status
        string hospitalised_flag
        string icu_admission_flag
        int has_quality_issue
    }

    fact_lab_tests {
        string test_id
        string patient_id
        string case_id
        date test_date
        string test_type
        string result
        date result_received_date
        int has_quality_issue
    }
```

## Curated Tables

| Curated output | Grain | Notes |
| --- | --- | --- |
| `dim_patient_demographics` | One row per patient in the latest batch. | Derived from the latest available case intake record per patient. |
| `dim_facility` | One row per facility in the latest batch. | Derived from facility fields in the case intake export. |
| `fact_case_notifications` | One row per case notification in the latest batch. | Keeps invalid records but adds quality flags. |
| `fact_lab_tests` | One row per lab test in the latest batch. | Keeps invalid records but adds quality flags. |

## Reporting Views

| View | Purpose |
| --- | --- |
| `pbi_case_summary` | Surveillance case trends and disease summary. |
| `pbi_test_summary` | Monthly test outcomes and positivity rate. |
| `pbi_facility_summary` | Facility-level case volume and hospitalisation monitoring. |
| `pbi_data_quality_summary` | Failed records by rule and severity. |
| `pbi_case_workflow_summary` | Operational case status and active/open case monitoring. |

## Modelling Decisions

- Raw exports are intentionally wide to reflect REDCap-style operational forms.
- Dimensions are derived in the curated layer instead of generated directly as raw files.
- Invalid records are retained in facts and exposed through quality flags.
- Power BI connects to `pbi_` views over materialised reporting Parquet outputs.
