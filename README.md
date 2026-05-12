# Public Health Surveillance Azure Lakehouse

This portfolio project simulates a REDCap-style public health surveillance workflow for respiratory illness case monitoring. It demonstrates how daily case and lab test exports can be landed in ADLS Gen2, moved through Azure Data Factory, queried with Synapse serverless SQL, validated through SQL data quality rules, curated into reporting-ready Parquet outputs, and presented in Power BI.

## Portfolio Story

Built a small Azure-based public health surveillance workflow simulating REDCap-style notifiable disease case intake. The project uses ADLS Gen2, Azure Data Factory, Synapse serverless SQL, and Power BI to demonstrate case reporting, testing outcomes, facility monitoring, SQL data quality validation, and operational triage of common health data issues.

## Role Alignment

This project is designed for public health data officer, BI analyst, and operational reporting roles. It focuses on:

- REDCap-style structured export data;
- notifiable disease surveillance concepts;
- SQL validation and reporting logic;
- data quality triage and issue logging;
- Azure Data Factory and ADLS Gen2 workflow awareness;
- Power BI reporting for operational stakeholders;
- documentation suitable for handover and interview discussion.

## Architecture

```mermaid
flowchart TD
    A["REDCap-style CSV exports"] --> B["ADLS Gen2 raw zone"]
    B --> C["Azure Data Factory raw-to-staging pipeline"]
    C --> D["ADLS Gen2 staging zone"]
    D --> E["Synapse serverless staging views"]
    E --> F["SQL data quality views"]
    F --> G["ADLS quality zone Parquet outputs"]
    E --> H["Curated dimensions and facts"]
    H --> I["ADLS curated Parquet outputs"]
    I --> J["Materialised reporting summaries"]
    J --> K["Power BI-facing Synapse views"]
    K --> L["Power BI dashboard"]
```

ADF automation is intentionally scoped to the ingestion and staging refresh layer. The remaining Synapse SQL scripts are version-controlled and run manually in this mini project; in production they would be executed through a controlled deployment or orchestration process.

## Tools Used

| Layer | Tool |
| --- | --- |
| Synthetic source data | Python-generated CSV |
| Data lake | Azure Data Lake Storage Gen2 |
| Orchestration | Azure Data Factory |
| Query and transformation | Synapse serverless SQL |
| Validation | SQL data quality views |
| Reporting | Power BI |
| Documentation | Markdown |

## Source Data

The raw dataset simulates 10 daily full REDCap-style export snapshots from `2026-05-01` to `2026-05-10`.

| Raw export | Description |
| --- | --- |
| `case_intake_redcap_export_YYYYMMDD.csv` | Wide case intake export containing patient demographics, facility fields, dates, disease type, case status, and workflow flags. |
| `lab_tests_redcap_export_YYYYMMDD.csv` | Repeating lab test export linked to `case_id` and `patient_id`. |

The latest batch, `2026-05-10`, is used for current-state reporting.

## Lake Zones

```text
raw/
staging/
quality/
curated/
  dim_patient_demographics/
  dim_facility/
  fact_case_notifications/
  fact_lab_tests/
  reporting/
```

## Data Quality Framework

The validation layer checks realistic operational issues:

- missing `patient_id`;
- duplicate `case_id`;
- future `notification_date`;
- missing facility fields;
- invalid `case_status`;
- invalid lab test result;
- result received before test date;
- test date before onset date;
- ICU admission without hospitalisation.

Validation outputs include:

- `dq_validation_results`;
- `dq_failed_records`;
- Parquet outputs in the ADLS `quality/` zone;
- issue log and triage SOP documentation.

## Curated And Reporting Outputs

Curated outputs include:

- `dim_patient_demographics`;
- `dim_facility`;
- `fact_case_notifications`;
- `fact_lab_tests`;
- reporting summaries under `curated/reporting/`.

Power BI connects to Synapse views over materialised reporting Parquet outputs:

- `pbi_case_summary`;
- `pbi_test_summary`;
- `pbi_facility_summary`;
- `pbi_data_quality_summary`;
- `pbi_case_workflow_summary`.

## Power BI Dashboard

Dashboard pages:

1. Surveillance Overview
2. Facility Monitoring
3. Data Quality
4. Case Workflow

Screenshots are stored in `powerbi/`:

- `01_surveillance_overview.png`
- `02_facility_monitoring.png`
- `03_data_quality.png`
- `04_case_workflow.png`

## Refresh And Ownership Notes

Intended audience: public health surveillance analysts, data officers, and operational reporting stakeholders.

Suggested refresh pattern:

- daily REDCap-style export arrives in ADLS raw zone;
- ADF copies raw files to staging and refreshes staging views;
- Synapse SQL scripts refresh validation, quality, curated, and reporting outputs;
- Power BI imports from the `pbi_` reporting views.

Dashboard owner: surveillance data officer or BI analyst supporting the public health surveillance team.

## Handover Notes

- SQL scripts are stored under `sql/` and should be run in numeric order.
- Data dictionary and validation rules are stored under `docs/`.
- Power BI measure definitions are documented in `docs/powerbi_measures.md`.
- Known data quality issues are intentional and used to demonstrate validation and triage.

## Limitations

- All data is synthetic and does not represent real patients, facilities, or disease notifications.
- The dataset is intentionally small for portfolio demonstration.
- Some production concerns are documented rather than fully implemented, such as enterprise deployment automation and access governance.
- ADF automation is scoped to raw-to-staging ingestion and staging view refresh to avoid over-engineering.

## Future Improvements

- Parameterise SQL deployment through a controlled release process.
- Add historical validation run storage for longer data quality trend reporting.
- Add row-level failed-record drillthrough in Power BI.
- Add a formal dashboard refresh schedule and owner register.
- Add automated source-to-curated reconciliation checks.
