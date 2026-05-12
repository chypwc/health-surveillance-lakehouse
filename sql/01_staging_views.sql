use health_surveillance;
GO

-- Staging View

DROP VIEW IF EXISTS dbo.stg_case_intake;
GO

CREATE VIEW dbo.stg_case_intake AS
SELECT
    NULLIF(TRIM(record_id), '') AS record_id,
    NULLIF(TRIM(case_id), '') AS case_id,
    NULLIF(TRIM(patient_id), '') AS patient_id,
    NULLIF(TRIM(age_group), '') AS age_group,
    NULLIF(TRIM(sex), '') AS sex,
    NULLIF(TRIM(gender), '') AS gender,
    NULLIF(TRIM(patient_suburb), '') AS patient_suburb,
    NULLIF(TRIM(patient_postcode), '') AS patient_postcode,
    NULLIF(TRIM(indigenous_status), '') AS indigenous_status,
    NULLIF(TRIM(country_of_birth), '') AS country_of_birth,
    NULLIF(TRIM(preferred_language), '') AS preferred_language,

    NULLIF(TRIM(facility_id), '') AS facility_id,
    NULLIF(TRIM(facility_name), '') AS facility_name,
    NULLIF(TRIM(facility_type), '') AS facility_type,
    NULLIF(TRIM(facility_region), '') AS facility_region,
    NULLIF(TRIM(facility_suburb), '') AS facility_suburb,
    NULLIF(TRIM(facility_postcode), '') AS facility_postcode,

    TRY_CAST(NULLIF(TRIM(notification_date), '') AS DATE) AS notification_date,
    TRY_CAST(NULLIF(TRIM(onset_date), '') AS DATE) AS onset_date,

    NULLIF(TRIM(disease_type), '') AS disease_type,
    NULLIF(TRIM(case_status), '') AS case_status,
    NULLIF(TRIM(hospitalised_flag), '') AS hospitalised_flag,
    NULLIF(TRIM(icu_admission_flag), '') AS icu_admission_flag,
    NULLIF(TRIM(outbreak_related_flag), '') AS outbreak_related_flag,
    NULLIF(TRIM(exposure_setting), '') AS exposure_setting,

    TRY_CAST(NULLIF(TRIM(created_at), '') AS DATE) AS created_at,
    TRY_CAST(NULLIF(TRIM(last_updated_at), '') AS DATE) AS last_updated_at,
    TRY_CAST(NULLIF(TRIM(data_entry_complete), '') AS INT) AS data_entry_complete,
    TRY_CAST(NULLIF(TRIM(batch_date), '') AS DATE) AS batch_date

FROM OPENROWSET(
    BULK 'staging/redcap_export_date=*/case_intake_redcap_export_*.csv',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'CSV',
    PARSER_VERSION = '2.0',
    HEADER_ROW = TRUE
)
WITH (
    -- Read the CSV field as a variable-length text value, up to 50 characters, 
    -- using a UTF-8 compatible collation for text interpretation and comparison.

    record_id VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    case_id VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    patient_id VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    age_group VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    sex VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    gender VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    patient_suburb VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    patient_postcode VARCHAR(20) COLLATE Latin1_General_100_BIN2_UTF8,
    indigenous_status VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    country_of_birth VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    preferred_language VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    facility_id VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    facility_name VARCHAR(200) COLLATE Latin1_General_100_BIN2_UTF8,
    facility_type VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    facility_region VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    facility_suburb VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    facility_postcode VARCHAR(20) COLLATE Latin1_General_100_BIN2_UTF8,
    notification_date VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    onset_date VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    disease_type VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    case_status VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    hospitalised_flag VARCHAR(10) COLLATE Latin1_General_100_BIN2_UTF8,
    icu_admission_flag VARCHAR(10) COLLATE Latin1_General_100_BIN2_UTF8,
    outbreak_related_flag VARCHAR(10) COLLATE Latin1_General_100_BIN2_UTF8,
    exposure_setting VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    created_at VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    last_updated_at VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    data_entry_complete VARCHAR(10) COLLATE Latin1_General_100_BIN2_UTF8,
    batch_date VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8
) AS rows;
GO


-- SELECT
--     batch_date,
--     COUNT(*) AS row_count
-- FROM dbo.stg_case_intake
-- GROUP BY batch_date
-- ORDER BY batch_date;


DROP VIEW IF EXISTS dbo.stg_lab_tests;
GO

CREATE VIEW dbo.stg_lab_tests AS
SELECT
    NULLIF(TRIM(test_id), '') AS test_id,
    NULLIF(TRIM(patient_id), '') AS patient_id,
    NULLIF(TRIM(case_id), '') AS case_id,

    TRY_CAST(NULLIF(TRIM(test_date), '') AS DATE) AS test_date,

    NULLIF(TRIM(specimen_type), '') AS specimen_type,
    NULLIF(TRIM(test_type), '') AS test_type,
    NULLIF(TRIM(result), '') AS result,
    NULLIF(TRIM(lab_name), '') AS lab_name,

    TRY_CAST(NULLIF(TRIM(result_received_date), '') AS DATE) AS result_received_date,
    TRY_CAST(NULLIF(TRIM(batch_date), '') AS DATE) AS batch_date
FROM OPENROWSET(
    BULK 'staging/redcap_export_date=*/lab_tests_redcap_export_*.csv',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'CSV',
    PARSER_VERSION = '2.0',
    HEADER_ROW = TRUE
)
WITH (
    test_id VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    patient_id VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    case_id VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    test_date VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    specimen_type VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    test_type VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    result VARCHAR(100) COLLATE Latin1_General_100_BIN2_UTF8,
    lab_name VARCHAR(150) COLLATE Latin1_General_100_BIN2_UTF8,
    result_received_date VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8,
    batch_date VARCHAR(50) COLLATE Latin1_General_100_BIN2_UTF8
) AS rows;
GO


-- SELECT
--     batch_date,
--     COUNT(*) AS row_count
-- FROM dbo.stg_lab_tests
-- GROUP BY batch_date
-- ORDER BY batch_date;


-- SELECT TOP 100
--     test_id,
--     patient_id,
--     case_id,
--     test_date,
--     result,
--     result_received_date,
--     batch_date
-- FROM dbo.stg_lab_tests
-- ORDER BY batch_date DESC, test_id;

--  staging row-count reconciliation query.

-- SELECT
--     'case_intake' AS dataset_name,
--     batch_date,
--     COUNT(*) AS staging_row_count
-- FROM dbo.stg_case_intake
-- GROUP BY batch_date

-- UNION ALL

-- SELECT
--     'lab_tests' AS dataset_name,
--     batch_date,
--     COUNT(*) AS staging_row_count
-- FROM dbo.stg_lab_tests
-- GROUP BY batch_date

-- ORDER BY dataset_name, batch_date;

