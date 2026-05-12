# Issue Log Example

This issue log is a small example of how failed validation checks could be tracked by a public health surveillance data team.

| Issue ID | Date raised | Rule name | Dataset | Severity | Failed records | Likely cause | Owner | Status | Resolution notes |
| --- | --- | --- | --- | --- | ---: | --- | --- | --- | --- |
| DQ-20260511-001 | 2026-05-11 | Missing patient_id | case_intake | High | 10 | Case intake records were submitted without patient linkage. | Surveillance data officer | Open | Check source REDCap records and confirm whether patient identifiers were omitted during data entry or export. |
| DQ-20260511-002 | 2026-05-11 | Future notification_date | case_intake | High | 10 | Notification date appears to have been entered incorrectly. | Surveillance data officer | Open | Validate against original notification form and correct source record if confirmed. |
| DQ-20260511-003 | 2026-05-11 | Invalid test result | lab_tests | Medium | 15 | Lab result value does not match controlled result list. | Lab data liaison | In review | Confirm whether `unknown_positive` should be mapped to an approved result category or corrected upstream. |
| DQ-20260511-004 | 2026-05-11 | ICU without hospitalisation | case_intake | Medium | 10 | Hospitalisation and ICU flags are logically inconsistent. | Surveillance operations lead | Open | Review case notes and update flags after clinical workflow confirmation. |

## Escalation Notes

High severity issues should be reviewed first because they may affect linkage, deduplication, or official surveillance counts.

Escalate to a technical specialist when:

- failed records appear after an ADF copy or schema change;
- row counts do not reconcile between raw, staging, and curated layers;
- a validation rule starts failing at a much higher rate than expected;
- ADLS or Synapse permissions prevent validation or reporting outputs from refreshing.

Escalate to a business or surveillance lead when:

- the rule failure requires interpretation of public health workflow;
- source REDCap form values need correction;
- controlled values or data dictionary definitions need to change.
