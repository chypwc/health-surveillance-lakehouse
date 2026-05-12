USE health_surveillance;
GO

DROP VIEW IF EXISTS dbo.dq_case_intake_validation_results;
GO

CREATE VIEW dbo.dq_case_intake_validation_results AS

SELECT
    'case_intake' AS dataset_name,
    'Missing patient_id' AS rule_name,
    COUNT(*) AS failed_records,
    'High' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND patient_id IS NULL

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Duplicate case_id' AS rule_name,
    COUNT(*) AS failed_records,
    'High' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM (
    SELECT case_id
    FROM dbo.stg_case_intake
    WHERE batch_date = '2026-05-10'
      AND case_id IS NOT NULL
    GROUP BY case_id
    HAVING COUNT(*) > 1
) duplicates

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Future notification_date' AS rule_name,
    COUNT(*) AS failed_records,
    'High' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND notification_date > batch_date

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Invalid case_status' AS rule_name,
    COUNT(*) AS failed_records,
    'Medium' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND (
      case_status IS NULL
      OR case_status NOT IN (
          'New',
          'Under investigation',
          'Confirmed',
          'Recovered',
          'Closed'
      )
  )

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'ICU without hospitalisation' AS rule_name,
    COUNT(*) AS failed_records,
    'Medium' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND hospitalised_flag = 'N'
  AND icu_admission_flag = 'Y'

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Missing facility fields' AS rule_name,
    COUNT(*) AS failed_records,
    'High' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND (
      facility_id IS NULL
      OR facility_name IS NULL
      OR facility_type IS NULL
      OR facility_region IS NULL
  );
GO



-- SELECT *
-- FROM dbo.dq_case_intake_validation_results
-- ORDER BY severity, rule_name;


DROP VIEW IF EXISTS dbo.dq_lab_tests_validation_results;
GO

CREATE VIEW dbo.dq_lab_tests_validation_results AS

SELECT
    'lab_tests' AS dataset_name,
    'Missing patient_id' AS rule_name,
    COUNT(*) AS failed_records,
    'High' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_lab_tests
WHERE batch_date = '2026-05-10'
  AND patient_id IS NULL

UNION ALL

SELECT
    'lab_tests' AS dataset_name,
    'Invalid test result' AS rule_name,
    COUNT(*) AS failed_records,
    'Medium' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_lab_tests
WHERE batch_date = '2026-05-10'
  AND (
      result IS NULL
      OR result NOT IN (
          'Positive',
          'Negative',
          'Inconclusive',
          'Pending'
      )
  )

UNION ALL

SELECT
    'lab_tests' AS dataset_name,
    'Result received before test_date' AS rule_name,
    COUNT(*) AS failed_records,
    'Medium' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_lab_tests
WHERE batch_date = '2026-05-10'
  AND result_received_date < test_date

UNION ALL

SELECT
    'lab_tests' AS dataset_name,
    'Test date before onset_date' AS rule_name,
    COUNT(DISTINCT tests.test_id) AS failed_records,
    'Medium' AS severity,
    CAST(GETDATE() AS DATETIME2) AS run_timestamp
FROM dbo.stg_lab_tests AS tests
INNER JOIN (
    SELECT
        case_id,
        batch_date,
        MIN(onset_date) AS onset_date
    FROM dbo.stg_case_intake
    WHERE case_id IS NOT NULL
      AND onset_date IS NOT NULL
    GROUP BY case_id, batch_date
) AS cases
    ON tests.case_id = cases.case_id
   AND tests.batch_date = cases.batch_date
WHERE tests.batch_date = '2026-05-10'
  AND cases.onset_date IS NOT NULL
  AND tests.test_date < cases.onset_date;
GO


-- SELECT *
-- FROM dbo.dq_lab_tests_validation_results
-- ORDER BY severity, rule_name;



-- Combine DQ summary view
DROP VIEW IF EXISTS dbo.dq_validation_results;
GO

CREATE VIEW dbo.dq_validation_results AS
SELECT
    dataset_name,
    rule_name,
    failed_records,
    severity,
    run_timestamp
FROM dbo.dq_case_intake_validation_results

UNION ALL

SELECT
    dataset_name,
    rule_name,
    failed_records,
    severity,
    run_timestamp
FROM dbo.dq_lab_tests_validation_results;
GO


-- SELECT *
-- FROM dbo.dq_validation_results
-- ORDER BY
--     CASE severity
--         WHEN 'High' THEN 1
--         WHEN 'Medium' THEN 2
--         WHEN 'Low' THEN 3
--         ELSE 4
--     END,
--     dataset_name,
--     rule_name;



-- DQ details

DROP VIEW IF EXISTS dbo.dq_case_intake_failed_records;
GO

CREATE VIEW dbo.dq_case_intake_failed_records AS

SELECT
    'case_intake' AS dataset_name,
    'Missing patient_id' AS rule_name,
    'High' AS severity,
    'Check source REDCap record and confirm patient linkage.' AS suggested_triage_action,
    batch_date,
    record_id,
    case_id,
    patient_id,
    facility_id,
    notification_date,
    onset_date,
    case_status,
    hospitalised_flag,
    icu_admission_flag
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND patient_id IS NULL

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Future notification_date' AS rule_name,
    'High' AS severity,
    'Confirm notification date against source form and correct date entry if needed.' AS suggested_triage_action,
    batch_date,
    record_id,
    case_id,
    patient_id,
    facility_id,
    notification_date,
    onset_date,
    case_status,
    hospitalised_flag,
    icu_admission_flag
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND notification_date > batch_date

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Duplicate case_id' AS rule_name,
    'High' AS severity,
    'Review duplicate case identifiers and confirm whether records should be merged or corrected.' AS suggested_triage_action,
    batch_date,
    record_id,
    case_id,
    patient_id,
    facility_id,
    notification_date,
    onset_date,
    case_status,
    hospitalised_flag,
    icu_admission_flag
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND case_id IN (
      SELECT case_id
      FROM dbo.stg_case_intake
      WHERE batch_date = '2026-05-10'
        AND case_id IS NOT NULL
      GROUP BY case_id
      HAVING COUNT(*) > 1
  )

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Invalid case_status' AS rule_name,
    'Medium' AS severity,
    'Compare status to approved REDCap data dictionary values.' AS suggested_triage_action,
    batch_date,
    record_id,
    case_id,
    patient_id,
    facility_id,
    notification_date,
    onset_date,
    case_status,
    hospitalised_flag,
    icu_admission_flag
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND (
      case_status IS NULL
      OR case_status NOT IN (
          'New',
          'Under investigation',
          'Confirmed',
          'Recovered',
          'Closed'
      )
  )

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'ICU without hospitalisation' AS rule_name,
    'Medium' AS severity,
    'Review hospitalisation and ICU fields for logical consistency.' AS suggested_triage_action,
    batch_date,
    record_id,
    case_id,
    patient_id,
    facility_id,
    notification_date,
    onset_date,
    case_status,
    hospitalised_flag,
    icu_admission_flag
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND hospitalised_flag = 'N'
  AND icu_admission_flag = 'Y'

UNION ALL

SELECT
    'case_intake' AS dataset_name,
    'Missing facility fields' AS rule_name,
    'High' AS severity,
    'Check facility reference fields and confirm reporting facility.' AS suggested_triage_action,
    batch_date,
    record_id,
    case_id,
    patient_id,
    facility_id,
    notification_date,
    onset_date,
    case_status,
    hospitalised_flag,
    icu_admission_flag
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND (
      facility_id IS NULL
      OR facility_name IS NULL
      OR facility_type IS NULL
      OR facility_region IS NULL
  );
GO

-- SELECT TOP 50 *
-- FROM dbo.dq_case_intake_failed_records
-- ORDER BY severity, rule_name, record_id;


DROP VIEW IF EXISTS dbo.dq_lab_tests_failed_records;
GO

CREATE VIEW dbo.dq_lab_tests_failed_records AS

SELECT
    'lab_tests' AS dataset_name,
    'Missing patient_id' AS rule_name,
    'High' AS severity,
    'Check source lab test record and confirm patient linkage.' AS suggested_triage_action,
    tests.batch_date,
    tests.test_id,
    tests.patient_id,
    tests.case_id,
    tests.test_date,
    tests.result,
    tests.result_received_date
FROM dbo.stg_lab_tests AS tests
WHERE tests.batch_date = '2026-05-10'
  AND tests.patient_id IS NULL

UNION ALL

SELECT
    'lab_tests' AS dataset_name,
    'Invalid test result' AS rule_name,
    'Medium' AS severity,
    'Compare result to approved lab result values.' AS suggested_triage_action,
    tests.batch_date,
    tests.test_id,
    tests.patient_id,
    tests.case_id,
    tests.test_date,
    tests.result,
    tests.result_received_date
FROM dbo.stg_lab_tests AS tests
WHERE tests.batch_date = '2026-05-10'
  AND (
      tests.result IS NULL
      OR tests.result NOT IN (
          'Positive',
          'Negative',
          'Inconclusive',
          'Pending'
      )
  )

UNION ALL

SELECT
    'lab_tests' AS dataset_name,
    'Result received before test_date' AS rule_name,
    'Medium' AS severity,
    'Confirm test and result received dates against lab extract.' AS suggested_triage_action,
    tests.batch_date,
    tests.test_id,
    tests.patient_id,
    tests.case_id,
    tests.test_date,
    tests.result,
    tests.result_received_date
FROM dbo.stg_lab_tests AS tests
WHERE tests.batch_date = '2026-05-10'
  AND tests.result_received_date < tests.test_date

UNION ALL

SELECT
    'lab_tests' AS dataset_name,
    'Test date before onset_date' AS rule_name,
    'Medium' AS severity,
    'Review case onset date and linked lab test date for chronology.' AS suggested_triage_action,
    tests.batch_date,
    tests.test_id,
    tests.patient_id,
    tests.case_id,
    tests.test_date,
    tests.result,
    tests.result_received_date
FROM dbo.stg_lab_tests AS tests
INNER JOIN (
    SELECT
        case_id,
        batch_date,
        MIN(onset_date) AS onset_date
    FROM dbo.stg_case_intake
    WHERE case_id IS NOT NULL
      AND onset_date IS NOT NULL
    GROUP BY case_id, batch_date
) AS cases
    ON tests.case_id = cases.case_id
   AND tests.batch_date = cases.batch_date
WHERE tests.batch_date = '2026-05-10'
  AND tests.test_date < cases.onset_date;
GO


-- SELECT
--     rule_name,
--     COUNT(*) AS failed_detail_records
-- FROM dbo.dq_lab_tests_failed_records
-- GROUP BY rule_name
-- ORDER BY rule_name;


-- Validation results summary table
DROP VIEW IF EXISTS dbo.dq_validation_results;
GO

CREATE VIEW dbo.dq_validation_results AS
SELECT
    CONCAT(
        'dq_',
        CONVERT(VARCHAR(8), CAST(GETDATE() AS DATE), 112),      -- 112 style: YYYYMMDD
        '_latest_batch'
    ) AS validation_run_id,
    dataset_name,
    rule_name,
    failed_records,
    severity,
    run_timestamp
FROM dbo.dq_case_intake_validation_results

UNION ALL

SELECT
    CONCAT(
        'dq_',
        CONVERT(VARCHAR(8), CAST(GETDATE() AS DATE), 112),
        '_latest_batch'
    ) AS validation_run_id,
    dataset_name,
    rule_name,
    failed_records,
    severity,
    run_timestamp
FROM dbo.dq_lab_tests_validation_results;
GO


-- SELECT *
-- FROM dbo.dq_validation_results
-- ORDER BY
--     CASE severity
--         WHEN 'High' THEN 1
--         WHEN 'Medium' THEN 2
--         WHEN 'Low' THEN 3
--         ELSE 4
--     END,
--     dataset_name,
--     rule_name;


-- Save dq_validation_results to ADLS quality/ as Parquet.
IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_dq_validation_results_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_dq_validation_results_latest;
GO


CREATE EXTERNAL TABLE dbo.ext_dq_validation_results_latest
WITH (
    LOCATION = 'quality/dq_validation_results/run_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT
    validation_run_id,
    dataset_name,
    rule_name,
    failed_records,
    severity,
    run_timestamp
FROM dbo.dq_validation_results;
GO



DROP VIEW IF EXISTS dbo.dq_failed_records;
GO

CREATE VIEW dbo.dq_failed_records AS
SELECT
    dataset_name,
    rule_name,
    severity,
    suggested_triage_action,
    batch_date,
    CAST(record_id AS VARCHAR(50)) AS record_key,
    case_id,
    patient_id
FROM dbo.dq_case_intake_failed_records

UNION ALL

SELECT
    dataset_name,
    rule_name,
    severity,
    suggested_triage_action,
    batch_date,
    CAST(test_id AS VARCHAR(50)) AS record_key,
    case_id,
    patient_id
FROM dbo.dq_lab_tests_failed_records;
GO


SELECT
    dataset_name,
    rule_name,
    COUNT(*) AS failed_detail_records
FROM dbo.dq_failed_records
GROUP BY dataset_name, rule_name
ORDER BY dataset_name, rule_name;


IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_dq_failed_records_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_dq_failed_records_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_dq_failed_records_latest
WITH (
    LOCATION = 'quality/dq_failed_records/run_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT
    dataset_name,
    rule_name,
    severity,
    suggested_triage_action,
    batch_date,
    record_key,
    case_id,
    patient_id
FROM dbo.dq_failed_records;
GO

-- SELECT TOP 50 *
-- FROM OPENROWSET(
--     BULK 'quality/dq_failed_records/run_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;



