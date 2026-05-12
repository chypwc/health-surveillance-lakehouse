# SOP: Data Quality Triage

This document describes a lightweight triage process for reviewing data quality issues in the synthetic public health surveillance lakehouse.

## Purpose

The purpose of the triage process is to make validation failures visible, prioritised, and actionable. The process is designed for a public health data officer or BI analyst supporting surveillance reporting.

## Scope

The SOP covers validation results from:

- `case_intake_redcap_export_YYYYMMDD.csv`
- `lab_tests_redcap_export_YYYYMMDD.csv`
- Synapse views beginning with `dq_`
- ADLS quality outputs under `quality/`

## Daily Review Steps

1. Confirm the ADF raw-to-staging pipeline completed successfully.
2. Confirm staging row counts reconcile with expected source row counts.
3. Run or refresh the Synapse data quality views.
4. Review `dq_validation_results` for failed record counts by severity.
5. Review `dq_failed_records` for record-level details.
6. Log significant issues in the issue log.
7. Escalate unresolved high severity issues to the appropriate owner.

## Severity Guide

| Severity | Meaning | Example |
| --- | --- | --- |
| High | May affect linkage, deduplication, official counts, or facility reporting. | Missing `patient_id`, duplicate `case_id`, future `notification_date`. |
| Medium | May affect interpretation, workflow monitoring, or secondary analysis. | Invalid status, invalid test result, inconsistent dates. |
| Low | Minor formatting or completeness issue with limited reporting impact. | Non-critical optional text field issue. |

## Triage Workflow

### 1. Review Summary Results

Use `dq_validation_results` to identify which rules failed and how many records were affected.

Prioritise:

- high severity rules;
- sudden increases in failed record counts;
- failures affecting current-state reporting;
- failures affecting Power BI dashboard refresh or interpretation.

### 2. Review Failed Records

Use `dq_failed_records` or the dataset-specific failed-record views to inspect the affected identifiers.

Useful fields include:

- `dataset_name`
- `rule_name`
- `severity`
- `record_key`
- `case_id`
- `patient_id`
- `suggested_triage_action`

### 3. Classify The Issue

Classify each issue as one of:

| Classification | Description |
| --- | --- |
| Source data issue | The original REDCap-style form or lab export contains missing, invalid, or inconsistent values. |
| Reference data issue | Facility or controlled-value fields do not match the approved data dictionary. |
| Pipeline issue | Files were not copied, row counts do not reconcile, or expected folders are missing. |
| Reporting issue | Curated or Power BI views do not reflect expected business logic. |

### 4. Assign Owner

Example owners:

- surveillance data officer;
- surveillance operations lead;
- lab data liaison;
- technical data engineer;
- BI/report owner.

### 5. Record Outcome

Update the issue log with:

- issue ID;
- date raised;
- dataset and rule;
- severity;
- failed record count;
- likely cause;
- owner;
- status;
- resolution notes.

## Escalation Points

Escalate immediately when:

- high severity failures affect official case counts;
- duplicate case identifiers cannot be resolved by the data officer;
- patient linkage is missing for active investigations;
- facility reporting is materially affected;
- row counts do not reconcile after ingestion;
- permissions or platform issues block refresh.

## Reporting Notes

Failed records are retained in curated facts and exposed with quality flags. This allows reports to show all submitted operational records while also giving stakeholders the ability to filter or monitor records with known quality issues.
