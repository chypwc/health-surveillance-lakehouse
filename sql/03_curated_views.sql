USE health_surveillance;
GO

DROP VIEW IF EXISTS dbo.cur_dim_patient_demographics;
GO

CREATE VIEW dbo.cur_dim_patient_demographics AS
WITH ranked_patients AS (
    SELECT
        patient_id,
        age_group,
        sex,
        gender,
        patient_suburb AS suburb,
        patient_postcode AS postcode,
        indigenous_status,
        country_of_birth,
        preferred_language,
        batch_date AS source_batch_date,
        last_updated_at,
        record_id,

        -- Use the latest source record per patient
        ROW_NUMBER() OVER (
            PARTITION BY patient_id
            ORDER BY last_updated_at DESC, record_id DESC
        ) AS row_num
    FROM dbo.stg_case_intake
    WHERE batch_date = '2026-05-10'
      AND patient_id IS NOT NULL
)
SELECT
    patient_id,
    age_group,
    sex,
    gender,
    suburb,
    postcode,
    indigenous_status,
    country_of_birth,
    preferred_language,
    source_batch_date
FROM ranked_patients
WHERE row_num = 1;
GO


-- SELECT TOP 20 *
-- FROM dbo.cur_dim_patient_demographics
-- ORDER BY patient_id;

-- SELECT COUNT(*) AS patient_count
-- FROM dbo.cur_dim_patient_demographics;

DROP VIEW IF EXISTS dbo.cur_dim_facility;
GO

CREATE VIEW dbo.cur_dim_facility AS
WITH ranked_facilities AS (
    SELECT
        facility_id,
        facility_name,
        facility_type,
        facility_region,
        facility_suburb,
        facility_postcode,
        batch_date AS source_batch_date,
        last_updated_at,
        record_id,
        ROW_NUMBER() OVER (
            PARTITION BY facility_id
            ORDER BY last_updated_at DESC, record_id DESC
        ) AS row_num
    FROM dbo.stg_case_intake
    WHERE batch_date = '2026-05-10'
      AND facility_id IS NOT NULL
)
SELECT
    facility_id,
    facility_name,
    facility_type,
    facility_region,
    facility_suburb,
    facility_postcode,
    source_batch_date
FROM ranked_facilities
WHERE row_num = 1;
GO


-- SELECT *
-- FROM dbo.cur_dim_facility
-- ORDER BY facility_id;

-- SELECT COUNT(*) AS facility_count
-- FROM dbo.cur_dim_facility;

-- Fact tables
DROP VIEW IF EXISTS dbo.cur_fact_case_notifications;
GO

CREATE VIEW dbo.cur_fact_case_notifications AS
SELECT
    case_id,
    patient_id,
    facility_id,
    notification_date,
    onset_date,
    disease_type,
    case_status,
    hospitalised_flag,
    icu_admission_flag,
    outbreak_related_flag,
    exposure_setting,
    created_at,
    last_updated_at,
    data_entry_complete,
    batch_date AS source_batch_date,

    CASE
        WHEN patient_id IS NULL THEN 1
        ELSE 0
    END AS is_missing_patient_id,

    CASE
        WHEN notification_date > batch_date THEN 1
        ELSE 0
    END AS is_future_notification_date,

    CASE
        WHEN case_status IS NULL
          OR case_status NOT IN (
              'New',
              'Under investigation',
              'Confirmed',
              'Recovered',
              'Closed'
          )
        THEN 1
        ELSE 0
    END AS is_invalid_case_status,

    CASE
        WHEN facility_id IS NULL
          OR facility_name IS NULL
          OR facility_type IS NULL
          OR facility_region IS NULL
        THEN 1
        ELSE 0
    END AS is_missing_facility,

    CASE
        WHEN hospitalised_flag = 'N'
         AND icu_admission_flag = 'Y'
        THEN 1
        ELSE 0
    END AS is_icu_without_hospitalisation,

    CASE
        WHEN patient_id IS NULL
          OR notification_date > batch_date
          OR case_status IS NULL
          OR case_status NOT IN (
              'New',
              'Under investigation',
              'Confirmed',
              'Recovered',
              'Closed'
          )
          OR facility_id IS NULL
          OR facility_name IS NULL
          OR facility_type IS NULL
          OR facility_region IS NULL
          OR (
              hospitalised_flag = 'N'
              AND icu_admission_flag = 'Y'
          )
        THEN 1
        ELSE 0
    END AS has_quality_issue
FROM dbo.stg_case_intake
WHERE batch_date = '2026-05-10'
  AND case_id IS NOT NULL;
GO



-- SELECT
--     SUM(is_missing_patient_id) AS missing_patient_id,
--     SUM(is_future_notification_date) AS future_notification_date,
--     SUM(is_invalid_case_status) AS invalid_case_status,
--     SUM(is_missing_facility) AS missing_facility,
--     SUM(is_icu_without_hospitalisation) AS icu_without_hospitalisation,
--     SUM(has_quality_issue) AS records_with_any_quality_issue
-- FROM dbo.cur_fact_case_notifications;


DROP VIEW IF EXISTS dbo.cur_fact_lab_tests;
GO

CREATE VIEW dbo.cur_fact_lab_tests AS
WITH case_onset AS (
    SELECT
        case_id,
        batch_date,
        MIN(onset_date) AS onset_date
    FROM dbo.stg_case_intake
    WHERE case_id IS NOT NULL
      AND onset_date IS NOT NULL
    GROUP BY case_id, batch_date
)
SELECT
    tests.test_id,
    tests.patient_id,
    tests.case_id,
    tests.test_date,
    tests.specimen_type,
    tests.test_type,
    tests.result,
    tests.lab_name,
    tests.result_received_date,
    tests.batch_date AS source_batch_date,

    CASE
        WHEN tests.patient_id IS NULL THEN 1
        ELSE 0
    END AS is_missing_patient_id,

    CASE
        WHEN tests.result IS NULL
          OR tests.result NOT IN (
              'Positive',
              'Negative',
              'Inconclusive',
              'Pending'
          )
        THEN 1
        ELSE 0
    END AS is_invalid_test_result,

    CASE
        WHEN tests.result_received_date < tests.test_date THEN 1
        ELSE 0
    END AS is_result_before_test_date,

    CASE
        WHEN case_onset.onset_date IS NOT NULL
         AND tests.test_date < case_onset.onset_date
        THEN 1
        ELSE 0
    END AS is_test_before_onset_date,

    CASE
        WHEN tests.patient_id IS NULL
          OR tests.result IS NULL
          OR tests.result NOT IN (
              'Positive',
              'Negative',
              'Inconclusive',
              'Pending'
          )
          OR tests.result_received_date < tests.test_date
          OR (
              case_onset.onset_date IS NOT NULL
              AND tests.test_date < case_onset.onset_date
          )
        THEN 1
        ELSE 0
    END AS has_quality_issue
FROM dbo.stg_lab_tests AS tests
LEFT JOIN case_onset
    ON tests.case_id = case_onset.case_id
   AND tests.batch_date = case_onset.batch_date
WHERE tests.batch_date = '2026-05-10';
GO


SELECT
    SUM(is_missing_patient_id) AS missing_patient_id,
    SUM(is_invalid_test_result) AS invalid_test_result,
    SUM(is_result_before_test_date) AS result_before_test_date,
    SUM(is_test_before_onset_date) AS test_before_onset_date,
    SUM(has_quality_issue) AS records_with_any_quality_issue
FROM dbo.cur_fact_lab_tests;


-- Save tables
IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_cur_dim_patient_demographics_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_cur_dim_patient_demographics_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_cur_dim_patient_demographics_latest
WITH (
    LOCATION = 'curated/dim_patient_demographics/batch_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.cur_dim_patient_demographics;
GO



IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_cur_dim_facility_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_cur_dim_facility_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_cur_dim_facility_latest
WITH (
    LOCATION = 'curated/dim_facility/batch_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.cur_dim_facility;
GO



IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_cur_fact_case_notifications_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_cur_fact_case_notifications_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_cur_fact_case_notifications_latest
WITH (
    LOCATION = 'curated/fact_case_notifications/batch_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.cur_fact_case_notifications;
GO


IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_cur_fact_lab_tests_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_cur_fact_lab_tests_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_cur_fact_lab_tests_latest
WITH (
    LOCATION = 'curated/fact_lab_tests/batch_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.cur_fact_lab_tests;
GO


-- Varify 
-- SELECT COUNT(*) AS patient_dim_rows
-- FROM OPENROWSET(
--     BULK 'curated/dim_patient_demographics/batch_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;

-- SELECT COUNT(*) AS facility_dim_rows
-- FROM OPENROWSET(
--     BULK 'curated/dim_facility/batch_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;

-- SELECT COUNT(*) AS case_fact_rows
-- FROM OPENROWSET(
--     BULK 'curated/fact_case_notifications/batch_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;

-- SELECT COUNT(*) AS lab_fact_rows
-- FROM OPENROWSET(
--     BULK 'curated/fact_lab_tests/batch_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;


