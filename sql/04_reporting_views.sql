USE health_surveillance;
GO

-- Case Summary
DROP VIEW IF EXISTS dbo.vw_case_summary;
GO

CREATE VIEW dbo.vw_case_summary AS
SELECT
    notification_date AS report_date,
    disease_type,
    COUNT(*) AS new_cases,
    SUM(CASE WHEN hospitalised_flag = 'Y' THEN 1 ELSE 0 END) AS hospitalisations,
    SUM(CASE WHEN icu_admission_flag = 'Y' THEN 1 ELSE 0 END) AS icu_admissions,
    SUM(CASE WHEN has_quality_issue = 1 THEN 1 ELSE 0 END) AS cases_with_quality_issue
FROM OPENROWSET(
    BULK 'curated/fact_case_notifications/batch_date=2026-05-10/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS cases
GROUP BY
    notification_date,
    disease_type;
GO


-- SELECT TOP 50 *
-- FROM dbo.vw_case_summary
-- ORDER BY report_date DESC, disease_type;


-- SELECT COUNT(*)
-- FROM dbo.vw_case_summary;

-- Test Summary
DROP VIEW IF EXISTS dbo.vw_test_summary;
GO

CREATE VIEW dbo.vw_test_summary AS
SELECT
    test_date AS report_date,
    test_type,
    COUNT(*) AS total_tests,
    SUM(CASE WHEN result = 'Positive' THEN 1 ELSE 0 END) AS positive_tests,
    SUM(CASE WHEN result = 'Negative' THEN 1 ELSE 0 END) AS negative_tests,
    SUM(CASE WHEN result = 'Inconclusive' THEN 1 ELSE 0 END) AS inconclusive_tests,
    SUM(CASE WHEN result = 'Pending' THEN 1 ELSE 0 END) AS pending_tests,
    SUM(CASE WHEN result IN ('Positive', 'Negative') THEN 1 ELSE 0 END) AS final_result_tests,

    CAST(
        SUM(CASE WHEN result = 'Positive' THEN 1 ELSE 0 END) * 1.0
        / NULLIF(
            SUM(CASE WHEN result IN ('Positive', 'Negative') THEN 1 ELSE 0 END),
            0
        )
        AS DECIMAL(10, 4)
    ) AS positivity_rate,

    CASE
        WHEN SUM(CASE WHEN result IN ('Positive', 'Negative') THEN 1 ELSE 0 END) = 0
        THEN 'N/A - no final positive or negative results'
        ELSE 'Calculated'
    END AS positivity_rate_status,

    SUM(CASE WHEN has_quality_issue = 1 THEN 1 ELSE 0 END) AS tests_with_quality_issue
FROM OPENROWSET(
    BULK 'curated/fact_lab_tests/batch_date=2026-05-10/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS tests
GROUP BY
    test_date,
    test_type;
GO



SELECT TOP 50 *
FROM dbo.vw_test_summary
ORDER BY report_date DESC, test_type;


-- Facility summary
DROP VIEW IF EXISTS dbo.vw_facility_summary;
GO

CREATE VIEW dbo.vw_facility_summary AS
SELECT
    COALESCE(cases.facility_id, 'UNKNOWN') AS facility_id,
    COALESCE(facilities.facility_name, 'Unknown / Missing facility') AS facility_name,
    COALESCE(facilities.facility_type, 'Unknown') AS facility_type,
    COALESCE(facilities.facility_region, 'Unknown') AS facility_region,
    COALESCE(facilities.facility_suburb, 'Unknown') AS facility_suburb,
    COALESCE(facilities.facility_postcode, 'Unknown') AS facility_postcode,


    COUNT(*) AS case_count,
    SUM(CASE WHEN cases.hospitalised_flag = 'Y' THEN 1 ELSE 0 END) AS hospitalisations,
    SUM(CASE WHEN cases.icu_admission_flag = 'Y' THEN 1 ELSE 0 END) AS icu_admissions,
    SUM(CASE WHEN cases.outbreak_related_flag = 'Y' THEN 1 ELSE 0 END) AS outbreak_related_cases,
    SUM(CASE WHEN cases.has_quality_issue = 1 THEN 1 ELSE 0 END) AS cases_with_quality_issue
FROM OPENROWSET(
    BULK 'curated/fact_case_notifications/batch_date=2026-05-10/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS cases
LEFT JOIN OPENROWSET(
    BULK 'curated/dim_facility/batch_date=2026-05-10/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS facilities
    ON cases.facility_id = facilities.facility_id
GROUP BY
    cases.facility_id,
    facilities.facility_name,
    facilities.facility_type,
    facilities.facility_region,
    facilities.facility_suburb,
    facilities.facility_postcode;
GO


-- SELECT TOP 50 *
-- FROM dbo.vw_facility_summary
-- ORDER BY case_count DESC;

-- SELECT count(*)
-- FROM dbo.vw_facility_summary;
-- GO


-- Data Quality 
DROP VIEW IF EXISTS dbo.vw_data_quality_summary;
GO

CREATE VIEW dbo.vw_data_quality_summary AS
SELECT
    validation_run_id,
    dataset_name,
    rule_name,
    severity,
    failed_records,
    run_timestamp
FROM OPENROWSET(
    BULK 'quality/dq_validation_results/run_date=2026-05-11/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS dq;
GO


-- SELECT *
-- FROM dbo.vw_data_quality_summary
-- ORDER BY
--     CASE severity
--         WHEN 'High' THEN 1
--         WHEN 'Medium' THEN 2
--         WHEN 'Low' THEN 3
--         ELSE 4
--     END,
--     dataset_name,
--     rule_name;
-- GO


-- SELECT
--     'vw_case_summary' AS view_name,
--     COUNT(*) AS row_count
-- FROM dbo.vw_case_summary

-- UNION ALL

-- SELECT
--     'vw_test_summary' AS view_name,
--     COUNT(*) AS row_count
-- FROM dbo.vw_test_summary

-- UNION ALL

-- SELECT
--     'vw_facility_summary' AS view_name,
--     COUNT(*) AS row_count
-- FROM dbo.vw_facility_summary

-- UNION ALL

-- SELECT
--     'vw_data_quality_summary' AS view_name,
--     COUNT(*) AS row_count
-- FROM dbo.vw_data_quality_summary;




-- SELECT
--     SUM(new_cases) AS total_cases,
--     SUM(hospitalisations) AS total_hospitalisations,
--     SUM(icu_admissions) AS total_icu_admissions,
--     SUM(cases_with_quality_issue) AS cases_with_quality_issue
-- FROM dbo.vw_case_summary;

-- SELECT
--     SUM(total_tests) AS total_tests,
--     SUM(positive_tests) AS positive_tests,
--     SUM(negative_tests) AS negative_tests,
--     SUM(tests_with_quality_issue) AS tests_with_quality_issue
-- FROM dbo.vw_test_summary;


-- SELECT
--     SUM(failed_records) AS total_failed_records
-- FROM dbo.vw_data_quality_summary;



-- Save summary tables to curated/reporting/ as Parquet

IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_reporting_case_summary_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_reporting_case_summary_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_reporting_case_summary_latest
WITH (
    LOCATION = 'curated/reporting/case_summary/batch_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.vw_case_summary;
GO


IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_reporting_test_summary_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_reporting_test_summary_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_reporting_test_summary_latest
WITH (
    LOCATION = 'curated/reporting/test_summary/batch_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.vw_test_summary;
GO


IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_reporting_facility_summary_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_reporting_facility_summary_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_reporting_facility_summary_latest
WITH (
    LOCATION = 'curated/reporting/facility_summary/batch_date=2026-05-10/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.vw_facility_summary;
GO


IF EXISTS (
    SELECT 1
    FROM sys.external_tables
    WHERE name = 'ext_reporting_data_quality_summary_latest'
      AND schema_id = SCHEMA_ID('dbo')
)
    DROP EXTERNAL TABLE dbo.ext_reporting_data_quality_summary_latest;
GO

CREATE EXTERNAL TABLE dbo.ext_reporting_data_quality_summary_latest
WITH (
    LOCATION = 'curated/reporting/data_quality_summary/run_date=2026-05-11/',
    DATA_SOURCE = health_surveillance_lake,
    FILE_FORMAT = parquet_file_format
)
AS
SELECT *
FROM dbo.vw_data_quality_summary;
GO

-- Verify
-- SELECT COUNT(*) AS case_summary_rows
-- FROM OPENROWSET(
--     BULK 'curated/reporting/case_summary/batch_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;

-- SELECT COUNT(*) AS test_summary_rows
-- FROM OPENROWSET(
--     BULK 'curated/reporting/test_summary/batch_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;

-- SELECT COUNT(*) AS facility_summary_rows
-- FROM OPENROWSET(
--     BULK 'curated/reporting/facility_summary/batch_date=2026-05-10/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;

-- SELECT COUNT(*) AS data_quality_summary_rows
-- FROM OPENROWSET(
--     BULK 'curated/reporting/data_quality_summary/run_date=2026-05-11/*.parquet',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'PARQUET'
-- ) AS rows;



--  Power BI-facing views over the materialised reporting Parquet
DROP VIEW IF EXISTS dbo.pbi_case_summary;
GO

CREATE VIEW dbo.pbi_case_summary AS
SELECT *
FROM OPENROWSET(
    BULK 'curated/reporting/case_summary/batch_date=2026-05-10/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS rows;
GO

DROP VIEW IF EXISTS dbo.pbi_test_summary;
GO

CREATE VIEW dbo.pbi_test_summary AS
SELECT *
FROM OPENROWSET(
    BULK 'curated/reporting/test_summary/batch_date=2026-05-10/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS rows;
GO

DROP VIEW IF EXISTS dbo.pbi_facility_summary;
GO

CREATE VIEW dbo.pbi_facility_summary AS
SELECT *
FROM OPENROWSET(
    BULK 'curated/reporting/facility_summary/batch_date=2026-05-10/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS rows;
GO


DROP VIEW IF EXISTS dbo.pbi_data_quality_summary;
GO

CREATE VIEW dbo.pbi_data_quality_summary AS
SELECT *
FROM OPENROWSET(
    BULK 'curated/reporting/data_quality_summary/run_date=2026-05-11/*.parquet',
    DATA_SOURCE = 'health_surveillance_lake',
    FORMAT = 'PARQUET'
) AS rows;
GO


-- SELECT 'pbi_case_summary' AS view_name, COUNT(*) AS row_count
-- FROM dbo.pbi_case_summary

-- UNION ALL

-- SELECT 'pbi_test_summary' AS view_name, COUNT(*) AS row_count
-- FROM dbo.pbi_test_summary

-- UNION ALL

-- SELECT 'pbi_facility_summary' AS view_name, COUNT(*) AS row_count
-- FROM dbo.pbi_facility_summary

-- UNION ALL

-- SELECT 'pbi_data_quality_summary' AS view_name, COUNT(*) AS row_count
-- FROM dbo.pbi_data_quality_summary;

