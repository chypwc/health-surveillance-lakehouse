# REDCap-Style Data Dictionary

This project simulates REDCap-style raw exports as wide operational files. Patient demographics and facility attributes are included in the case intake export, then split into curated dimensions later.

## Raw Export Files

| Raw export | Grain | Purpose |
| --- | --- | --- |
| `case_intake_redcap_export_YYYYMMDD.csv` | One row per case notification record | Wide REDCap-style case intake export containing patient, facility, case workflow, and form completion fields |
| `lab_tests_redcap_export_YYYYMMDD.csv` | One row per laboratory test | REDCap-style repeating instrument export for lab testing records |

## `case_intake_redcap_export_YYYYMMDD.csv`

Grain: one row per disease notification / case intake record.

This is the main wide REDCap-style export. It contains patient demographic fields, facility fields, case notification fields, workflow status, and form completion values. In the curated layer, this file is split into `dim_patient_demographics`, `dim_facility`, and `fact_case_notifications`.

Fields:

- `record_id`
- `case_id`
- `patient_id`
- `age_group`
- `sex`
- `gender`
- `patient_suburb`
- `patient_postcode`
- `indigenous_status`
- `country_of_birth`
- `preferred_language`
- `facility_id`
- `facility_name`
- `facility_type`
- `facility_region`
- `facility_suburb`
- `facility_postcode`
- `notification_date`
- `onset_date`
- `disease_type`
- `case_status`
- `hospitalised_flag`
- `icu_admission_flag`
- `outbreak_related_flag`
- `exposure_setting`
- `created_at`
- `last_updated_at`
- `data_entry_complete`
- `batch_date`

Required:

- `record_id`
- `case_id`
- `patient_id`
- `age_group`
- `sex`
- `patient_suburb`
- `patient_postcode`
- `facility_id`
- `facility_name`
- `facility_type`
- `facility_region`
- `notification_date`
- `disease_type`
- `case_status`
- `hospitalised_flag`
- `icu_admission_flag`
- `outbreak_related_flag`
- `created_at`
- `last_updated_at`
- `data_entry_complete`
- `batch_date`

Optional:

- `gender`
- `indigenous_status`
- `country_of_birth`
- `preferred_language`
- `facility_suburb`
- `facility_postcode`
- `onset_date`
- `exposure_setting`

## `lab_tests_redcap_export_YYYYMMDD.csv`

Grain: one row per laboratory test.

This file simulates a REDCap-style repeating lab test export linked to patient and case identifiers.

Fields:

- `test_id`
- `patient_id`
- `case_id`
- `test_date`
- `specimen_type`
- `test_type`
- `result`
- `lab_name`
- `result_received_date`
- `batch_date`

Required:

- `test_id`
- `patient_id`
- `case_id`
- `test_date`
- `test_type`
- `result`
- `batch_date`

Optional:

- `specimen_type`
- `lab_name`
- `result_received_date`

## Curated Outputs

The curated layer splits the raw exports into reporting-ready dimensions and facts.

| Curated object | Source | Purpose |
| --- | --- | --- |
| `dim_patient_demographics` | `case_intake_redcap_export` | Patient demographic reporting attributes |
| `dim_facility` | `case_intake_redcap_export` | Facility reference attributes derived from intake records |
| `fact_case_notifications` | `case_intake_redcap_export` | Case notification measures and workflow fields |
| `fact_lab_tests` | `lab_tests_redcap_export` | Lab testing measures and result fields |

## Controlled Values

### `age_group`

- `0-4`
- `5-11`
- `12-17`
- `18-29`
- `30-49`
- `50-69`
- `70+`

### `sex`

- `Female`
- `Male`
- `Intersex`
- `Not stated`

### `gender`

- `Woman`
- `Man`
- `Non-binary`
- `Different term`
- `Prefer not to answer`
- `Not stated`

### `indigenous_status`

- `Aboriginal`
- `Torres Strait Islander`
- `Aboriginal and Torres Strait Islander`
- `Neither Aboriginal nor Torres Strait Islander`
- `Not stated`

### `country_of_birth`

- `Australia`
- `New Zealand`
- `England`
- `India`
- `China`
- `Philippines`
- `Vietnam`
- `Nepal`
- `Other`
- `Not stated`

### `preferred_language`

- `English`
- `Mandarin`
- `Hindi`
- `Vietnamese`
- `Arabic`
- `Nepali`
- `Spanish`
- `Other`
- `Not stated`

### `disease_type`

- `COVID-like respiratory illness`
- `Influenza-like illness`
- `RSV-like illness`
- `Other acute respiratory illness`

### `case_status`

- `New`
- `Under investigation`
- `Confirmed`
- `Recovered`
- `Closed`

### Flags

Allowed values for `hospitalised_flag`, `icu_admission_flag`, and `outbreak_related_flag`:

- `Y`
- `N`

### `exposure_setting`

- `Household`
- `Residential care`
- `Healthcare facility`
- `School or childcare`
- `Workplace`
- `Community`
- `Unknown`

### `data_entry_complete`

- `0` = Incomplete
- `1` = Unverified
- `2` = Complete

### `specimen_type`

- `Nasopharyngeal swab`
- `Throat swab`
- `Saliva`
- `Sputum`
- `Unknown`

### `test_type`

- `PCR`
- `RAT`
- `Culture`
- `Serology`

### `result`

- `Positive`
- `Negative`
- `Inconclusive`
- `Pending`

### `lab_name`

- `ACT Pathology`
- `National Reference Lab`
- `Private Pathology Partner`

### `facility_type`

- `Hospital`
- `Walk-in Centre`
- `General Practice`
- `Residential Care`
- `Community Health Centre`
- `Pathology Collection Centre`

## Shared Reference Values

The location values are a synthetic subset of ACT locations used for demonstration and reporting grouping. They are not intended to be a complete ACT postcode reference dataset.

| Region | Suburb | Postcode |
| --- | --- | --- |
| Belconnen | Belconnen | 2617 |
| Belconnen | Bruce | 2617 |
| Belconnen | Charnwood | 2615 |
| Belconnen | Holt | 2615 |
| Belconnen | Macquarie | 2614 |
| Gungahlin | Gungahlin | 2912 |
| Gungahlin | Amaroo | 2914 |
| Gungahlin | Casey | 2913 |
| North Canberra | Dickson | 2602 |
| North Canberra | Ainslie | 2602 |
| South Canberra | Kingston | 2604 |
| South Canberra | Narrabundah | 2604 |
| South Canberra | Red Hill | 2603 |
| Woden Valley | Phillip | 2606 |
| Woden Valley | Woden | 2606 |
| Woden Valley | Garran | 2605 |
| Tuggeranong | Tuggeranong | 2900 |
| Tuggeranong | Greenway | 2900 |
| Tuggeranong | Kambah | 2902 |
| Weston Creek | Weston Creek | 2611 |

## Shared Operational Field

### `batch_date`

The date the REDCap-style export was generated or loaded. This is different from event dates such as `notification_date`, `onset_date`, `test_date`, or `result_received_date`.
