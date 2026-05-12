# Data Quality Rules

This project uses SQL validation checks to simulate operational data quality monitoring for a REDCap-style public health surveillance workflow.

The validation layer has two outputs:

- `dq_validation_results`: summary counts by dataset, rule, severity, and run timestamp.
- `dq_failed_records`: triage-level records with rule name, severity, source identifier, and suggested action.

The latest validated batch is `2026-05-10`. The validation run date used in the portfolio build is `2026-05-11`.

## Validation Output Fields

| Field | Purpose |
| --- | --- |
| `validation_run_id` | Identifies the validation run, for example `dq_20260511_latest_batch`. |
| `dataset_name` | Source dataset being checked, such as `case_intake` or `lab_tests`. |
| `rule_name` | Human-readable validation rule name. |
| `failed_records` | Count of records or identifiers failing the rule. |
| `severity` | Operational priority: `High`, `Medium`, or `Low`. |
| `run_timestamp` | Timestamp when the validation view was evaluated. |

## Rule Register

| Rule name | Dataset | Business reason | SQL logic summary | Severity | Suggested triage action |
| --- | --- | --- | --- | --- | --- |
| Missing patient_id | `case_intake` | A case notification needs patient linkage for follow-up, deduplication, and demographic reporting. | `patient_id IS NULL` for latest batch. | High | Check source REDCap record and confirm patient linkage. |
| Duplicate case_id | `case_intake` | Duplicate case identifiers can double-count notifications or confuse case management. | Group by `case_id`; flag identifiers with `COUNT(*) > 1`. | High | Review duplicate identifiers and confirm whether records should be merged or corrected. |
| Future notification_date | `case_intake` | Future notification dates distort surveillance trends and operational timeliness reporting. | `notification_date > batch_date`. | High | Confirm notification date against the source form. |
| Missing facility fields | `case_intake` | Facility reporting needs a valid facility identifier and reference fields for monitoring workload and escalation. | `facility_id`, `facility_name`, `facility_type`, or `facility_region` is null. | High | Check facility reference fields and confirm reporting facility. |
| Invalid case_status | `case_intake` | Status values drive workflow reporting and must match approved REDCap values. | `case_status IS NULL OR case_status NOT IN (...)`. | Medium | Compare status to approved REDCap data dictionary values. |
| ICU without hospitalisation | `case_intake` | ICU admission without hospitalisation is logically inconsistent for this workflow. | `hospitalised_flag = 'N' AND icu_admission_flag = 'Y'`. | Medium | Review hospitalisation and ICU fields for consistency. |
| Missing patient_id | `lab_tests` | Lab results need patient linkage to support case investigation and test outcome reporting. | `patient_id IS NULL` for latest batch. | High | Check source lab test record and confirm patient linkage. |
| Invalid test result | `lab_tests` | Test result values must align to controlled reporting categories. | `result IS NULL OR result NOT IN ('Positive', 'Negative', 'Inconclusive', 'Pending')`. | Medium | Compare result to approved lab result values. |
| Result received before test_date | `lab_tests` | Result receipt cannot occur before specimen/test date in the modelled workflow. | `result_received_date < test_date`. | Medium | Confirm test and result received dates against lab extract. |
| Test date before onset_date | `lab_tests` + `case_intake` | Test chronology should generally align with case onset timing. | Join tests to case onset by `case_id` and `batch_date`; flag `test_date < onset_date`. | Medium | Review case onset date and linked lab test date. |

## Latest Synapse Validation Result

| Dataset | Rule | Failed records | Severity |
| --- | --- | ---: | --- |
| case_intake | Duplicate case_id | 1 | High |
| case_intake | Future notification_date | 10 | High |
| case_intake | Missing facility fields | 10 | High |
| case_intake | Missing patient_id | 10 | High |
| lab_tests | Missing patient_id | 11 | High |
| case_intake | ICU without hospitalisation | 10 | Medium |
| case_intake | Invalid case_status | 10 | Medium |
| lab_tests | Invalid test result | 15 | Medium |
| lab_tests | Result received before test_date | 10 | Medium |
| lab_tests | Test date before onset_date | 15 | Medium |

## Notes

The local Python validation initially counted `Test date before onset_date` differently because duplicate `case_id` values affect simple dictionary lookups. The final Synapse rule counts distinct failed lab tests after resolving duplicate case records with a grouped case-onset lookup.

Failed records are not removed from curated facts. Instead, curated fact tables keep submitted operational records and expose quality flags such as `has_quality_issue`, allowing Power BI users to filter valid records while still seeing data quality workload.
