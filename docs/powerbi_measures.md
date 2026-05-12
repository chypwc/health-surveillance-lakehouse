# Power BI Measures

This document records the main Power BI measures used in the surveillance dashboard. The dashboard connects to Synapse serverless SQL views over materialised curated/reporting Parquet outputs.

Dashboard screenshots:

- `powerbi/01_surveillance_overview.png`
- `powerbi/02_facility_monitoring.png`
- `powerbi/03_data_quality.png`
- `powerbi/04_case_workflow.png`

## Source Views

| Power BI table | Purpose |
| --- | --- |
| `pbi_case_summary` | Surveillance case trends and disease summary. |
| `pbi_test_summary` | Test outcomes and positivity reporting. |
| `pbi_facility_summary` | Facility-level case and hospitalisation monitoring. |
| `pbi_data_quality_summary` | Validation summary by dataset, rule, and severity. |
| `pbi_case_workflow_summary` | Case status and operational workflow monitoring. |

## Headline KPI Measures

These measures appear as headline cards or key rates in the dashboard.

### Positivity Rate

Used on the Surveillance Overview page.

```DAX
Positive Tests =
SUM ( pbi_test_summary[positive_tests] )
```

```DAX
Final Result Tests =
SUM ( pbi_test_summary[final_result_tests] )
```

```DAX
Positivity Rate =
DIVIDE ( [Positive Tests], [Final Result Tests] )
```

Business definition:

```text
Positive Tests / Final Result Tests
```

`Final Result Tests` includes positive and negative tests only. Pending and inconclusive tests are excluded from the denominator.

### Open Case Rate

Used on the Case Workflow page.

```DAX
Active Workflow Cases =
CALCULATE (
    [Workflow Cases],
    pbi_case_workflow_summary[Case Status Display] IN {
        "New",
        "Under investigation",
        "Confirmed",
        "Invalid / Needs review"
    }
)
```

```DAX
Open Cases =
CALCULATE (
    [Workflow Cases],
    pbi_case_workflow_summary[Case Status Display] IN {
        "New",
        "Under investigation"
    }
)
```

```DAX
Open Case Rate =
DIVIDE ( [Open Cases], [Active Workflow Cases] )
```

Business definition:

```text
Open Cases / Active Workflow Cases
```

This focuses the workflow rate on current operational workload rather than all historical case records.

## Surveillance Overview Measures

```DAX
Total Cases =
SUM ( pbi_case_summary[new_cases] )
```

```DAX
Hospitalisations =
SUM ( pbi_case_summary[hospitalisations] )
```

```DAX
ICU Admissions =
SUM ( pbi_case_summary[icu_admissions] )
```

```DAX
Cases With Quality Issue =
SUM ( pbi_case_summary[cases_with_quality_issue] )
```

```DAX
Total Tests =
SUM ( pbi_test_summary[total_tests] )
```

```DAX
Positive Tests =
SUM ( pbi_test_summary[positive_tests] )
```

```DAX
Negative Tests =
SUM ( pbi_test_summary[negative_tests] )
```

```DAX
Inconclusive Tests =
SUM ( pbi_test_summary[inconclusive_tests] )
```

```DAX
Pending Tests =
SUM ( pbi_test_summary[pending_tests] )
```

```DAX
Final Result Tests =
SUM ( pbi_test_summary[final_result_tests] )
```

```DAX
Positivity Rate =
DIVIDE ( [Positive Tests], [Final Result Tests] )
```

`Positivity Rate` is intentionally blank when there are no final positive or negative results. This avoids reporting pending-only groups as `0%`.

## Facility Monitoring Measures

```DAX
Facility Cases =
SUM ( pbi_facility_summary[case_count] )
```

```DAX
Facility Hospitalisations =
SUM ( pbi_facility_summary[hospitalisations] )
```

```DAX
Facility ICU Admissions =
SUM ( pbi_facility_summary[icu_admissions] )
```

```DAX
Facility Quality Issues =
SUM ( pbi_facility_summary[cases_with_quality_issue] )
```

```DAX
Facility Count =
DISTINCTCOUNT ( pbi_facility_summary[facility_id] )
```

The facility page uses `Unknown / Missing facility` to keep missing facility records visible rather than hiding them as blanks.

## Data Quality Measures

```DAX
Failed Records =
SUM ( pbi_data_quality_summary[failed_records] )
```

```DAX
High Severity Failed Records =
CALCULATE (
    [Failed Records],
    pbi_data_quality_summary[severity] = "High"
)
```

```DAX
Medium Severity Failed Records =
CALCULATE (
    [Failed Records],
    pbi_data_quality_summary[severity] = "Medium"
)
```

```DAX
Failed Rule Count =
DISTINCTCOUNT ( pbi_data_quality_summary[rule_name] )
```

The data quality page separates validation failures from affected case records. `Failed Records` counts rule failures reported by the validation layer.

## Case Workflow Measures

```DAX
Workflow Cases =
SUM ( pbi_case_workflow_summary[case_count] )
```

```DAX
Active Workflow Cases =
CALCULATE (
    [Workflow Cases],
    pbi_case_workflow_summary[Case Status Display] IN {
        "New",
        "Under investigation",
        "Confirmed",
        "Invalid / Needs review"
    }
)
```

```DAX
Open Cases =
CALCULATE (
    [Workflow Cases],
    pbi_case_workflow_summary[Case Status Display] IN {
        "New",
        "Under investigation"
    }
)
```

```DAX
Open Case Rate =
DIVIDE ( [Open Cases], [Active Workflow Cases] )
```

```DAX
Workflow Cases With Quality Issue =
CALCULATE (
    [Workflow Cases],
    pbi_case_workflow_summary[has_quality_issue] = 1
)
```

The workflow page defines open rate as:

```text
Open Cases / Active Workflow Cases
```

This is more operationally meaningful than dividing open cases by all historical case records.

## Calculated Display Columns

### Disease Type Short

Used to reduce label truncation in visuals.

```DAX
Disease Type Short =
SWITCH (
    TRUE (),
    CONTAINSSTRING ( 'pbi_case_summary'[disease_type], "COVID" ), "COVID-like respiratory",
    CONTAINSSTRING ( 'pbi_case_summary'[disease_type], "Influenza" ), "Influenza-like",
    CONTAINSSTRING ( 'pbi_case_summary'[disease_type], "RSV" ), "RSV-like",
    "Other acute respiratory"
)
```

### Case Status Display

Used to show invalid source values as an operational review category.

```DAX
Case Status Display =
SWITCH (
    TRUE (),
    'pbi_case_workflow_summary'[case_status] = "New", "New",
    'pbi_case_workflow_summary'[case_status] = "Under investigation", "Under investigation",
    'pbi_case_workflow_summary'[case_status] = "Confirmed", "Confirmed",
    'pbi_case_workflow_summary'[case_status] = "Recovered", "Recovered",
    'pbi_case_workflow_summary'[case_status] = "Closed", "Closed",
    "Invalid / Needs review"
)
```

## Page-Level Notes

| Page | Notes |
| --- | --- |
| Surveillance Overview | Historical case trend is shown monthly to avoid daily noise. The May 2026 export window is separated because it reflects synthetic intake/load activity. |
| Facility Monitoring | Focuses on facility comparison rather than repeating global KPI cards. |
| Data Quality | Prioritises failed records by rule and severity for triage. |
| Case Workflow | Focuses on active and open workload rather than only historical totals. |
