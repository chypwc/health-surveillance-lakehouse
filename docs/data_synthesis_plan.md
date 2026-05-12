## Synthetic Data Volume

The synthetic dataset is intentionally small enough for a portfolio project but large enough to demonstrate operational reporting, SQL validation, and Power BI dashboarding.

| Raw export | Planned rows in latest snapshot | Grain |
| --- | ---:| --- |
| `case_intake_redcap_export_YYYYMMDD.csv` | 20,000 | One row per disease notification |
| `lab_tests_redcap_export_YYYYMMDD.csv` | 40,000 | One row per laboratory test |

These are the final row counts for the latest export snapshot on `2026-05-10`. Earlier full snapshots contain fewer case intake and lab test records because some records are created or entered during the 10-day export window.

## Date Range

The synthetic records represent surveillance activity from:

`2025-01-01` to `2026-05-10`

## Export Batch Strategy

This project simulates 10 daily full REDCap-style export snapshots from `2026-05-01` to `2026-05-10`.

Each export folder represents the state of the operational dataset on that export date. Records may have event dates before the export date, such as earlier notification dates, onset dates, or test dates.

For reporting, the latest batch `2026-05-10` is used as the main current-state dataset. The 10-day batch history supports validation trend reporting and demonstrates production-style batch traceability.

Expected row counts by export date:

| Export date | Case intake rows | Lab test rows |
| --- | ---: | ---: |
| 2026-05-01 | 18,500 | 37,000 |
| 2026-05-02 | 18,700 | 37,350 |
| 2026-05-03 | 18,900 | 37,700 |
| 2026-05-04 | 19,100 | 38,050 |
| 2026-05-05 | 19,250 | 38,400 |
| 2026-05-06 | 19,400 | 38,750 |
| 2026-05-07 | 19,550 | 39,100 |
| 2026-05-08 | 19,700 | 39,400 |
| 2026-05-09 | 19,850 | 39,700 |
| 2026-05-10 | 20,000 | 40,000 |

The larger growth in the final 10 days creates enough recent operational activity for daily monitoring, validation trends, and row count reconciliation.

Export dates:

```text
2026-05-01
2026-05-02
2026-05-03
2026-05-04
2026-05-05
2026-05-06
2026-05-07
2026-05-08
2026-05-09
2026-05-10
```

Folder convention:

```text
data/raw/redcap_export_date=YYYY-MM-DD/
```

File naming convention:

```text
case_intake_redcap_export_YYYYMMDD.csv
lab_tests_redcap_export_YYYYMMDD.csv
```

## Synthetic Data Distributions

### Case Status Distribution

| `case_status` | Approximate share |
| --- | ---: |
| `New` | 10% |
| `Under investigation` | 20% |
| `Confirmed` | 35% |
| `Recovered` | 25% |
| `Closed` | 10% |

### Disease Type Distribution

| `disease_type` | Approximate share |
| --- | ---: |
| `COVID-like respiratory illness` | 45% |
| `Influenza-like illness` | 30% |
| `RSV-like illness` | 15% |
| `Other acute respiratory illness` | 10% |

### Hospitalisation And ICU

| Field | Approximate share |
| --- | ---: |
| `hospitalised_flag = Y` | 8-12% |
| `icu_admission_flag = Y` | 1-3% |

Production logic:

- ICU admissions should normally be a subset of hospitalised cases.
- Later you will intentionally break this rule for a few records.

### Outbreak Linkage

| Field | Approximate share |
| --- | ---: |
| `outbreak_related_flag = Y` | 15-25% |
| `outbreak_related_flag = N` | 75-85% |

### Test Result Distribution

| `result` | Approximate share |
| --- | ---: |
| `Negative` | 65-75% |
| `Positive` | 15-25% |
| `Pending` | 5-10% |
| `Inconclusive` | 2-5% |

### Test Type Distribution

| `test_type` | Approximate share |
| --- | ---: |
| `PCR` | 45-55% |
| `RAT` | 35-45% |
| `Culture` | 3-7% |
| `Serology` | 3-7% |

### Data Entry Completion

| `data_entry_complete` | Meaning | Approximate share |
| --- | --- | ---: |
| `0` | Incomplete | 5-10% |
| `1` | Unverified | 10-20% |
| `2` | Complete | 70-85% |

## Injected Data Quality Issue Counts

| Issue | Dataset | Planned failed records | Severity |
| --- | --- | ---: | --- |
| Missing patient ID | `case_intake_redcap_export` | 10 | High |
| Missing patient ID | `lab_tests_redcap_export` | 10 | High |
| Duplicate case ID | `case_intake_redcap_export` | 10 duplicate IDs | High |
| Future notification date | `case_intake_redcap_export` | 10 | High |
| Invalid test result | `lab_tests_redcap_export` | 15 | Medium |
| Missing facility fields | `case_intake_redcap_export` | 10 | High |
| Invalid case status | `case_intake_redcap_export` | 10 | Medium |
| Test before onset date | `lab_tests_redcap_export` + `case_intake_redcap_export` | 15 | Medium |
| ICU without hospitalisation | `case_intake_redcap_export` | 10 | Medium |
| Incomplete required fields | `case_intake_redcap_export` | 15 | High |
| Result received before test date | `lab_tests_redcap_export` | 10 | Medium |

## Injected Issue Register

| Issue ID | Dataset | Rule | Planned count | Example value | Severity | Intended validation |
| --- | --- | --- | ---: | --- | --- | --- |
| DQ001 | `case_intake_redcap_export` | Missing patient ID | 10 | Blank `patient_id` | High | Required field check |
| DQ002 | `lab_tests_redcap_export` | Missing patient ID | 10 | Blank `patient_id` | High | Required field check |
| DQ003 | `case_intake_redcap_export` | Duplicate case ID | 10 | Repeated `case_id` | High | Duplicate key check |

## Snapshot Change Logic

This project uses 10 full daily export snapshots from `2026-05-01` to `2026-05-10`.

Each snapshot contains the full dataset as known on that export date. The snapshots are not incremental extracts.

To make the daily snapshots realistic:

- `created_at` should be on or before the export date.
- `last_updated_at` should be on or before the export date.
- Some records can change `case_status` between snapshots.
- Some records can change `data_entry_complete` between snapshots.
- Newer records may appear closer to the later export dates.
- The latest export date, `2026-05-10`, represents the current operational state.

Example case progression:
2026-05-01: case_status = New, data_entry_complete = 0
2026-05-03: case_status = Under investigation, data_entry_complete = 1
2026-05-06: case_status = Confirmed, data_entry_complete = 2
2026-05-10: case_status = Closed, data_entry_complete = 2
