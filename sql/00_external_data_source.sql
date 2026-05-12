-- 00_external_data_source.sql
-- Purpose:
-- Create the Synapse serverless SQL database connection to ADLS Gen2.
-- This allows serverless SQL views to read staged CSV and Parquet files from the lake.

CREATE DATABASE health_surveillance
COLLATE Latin1_General_100_BIN2_UTF8;
GO

USE health_surveillance;
GO

-- Create a database master key.
-- Do not commit a real password to GitHub.
-- Replace this placeholder only when running manually in Synapse Studio.
CREATE MASTER KEY ENCRYPTION BY PASSWORD = '<replace-with-a-strong-local-password>';
GO

-- Use the Synapse workspace managed identity to access ADLS Gen2.
-- The managed identity must have Storage Blob Data Contributor on the storage account or container.
CREATE DATABASE SCOPED CREDENTIAL synapse_managed_identity
WITH IDENTITY = 'Managed Identity';
GO

-- External data source pointing to the ADLS Gen2 file system.
CREATE EXTERNAL DATA SOURCE health_surveillance_lake
WITH (
    LOCATION = 'https://stacthealthsurvchien.dfs.core.windows.net/health-surveillance-lake',
    CREDENTIAL = synapse_managed_identity
);
GO

-- Parquet file format used by quality, curated, and reporting outputs.
CREATE EXTERNAL FILE FORMAT parquet_file_format
WITH (
    FORMAT_TYPE = PARQUET
);
GO

-- Grant ADF managed identity permission to run staging refresh Script activities.
-- Run this only after confirming the Data Factory managed identity name.
CREATE USER [adf-act-health-surveillance-dev] FROM EXTERNAL PROVIDER;
GO

ALTER ROLE db_datareader ADD MEMBER [adf-act-health-surveillance-dev];
GO

ALTER ROLE db_datawriter ADD MEMBER [adf-act-health-surveillance-dev];
GO

GRANT CONTROL ON DATABASE::health_surveillance TO [adf-act-health-surveillance-dev];
GO

-- Optional smoke test:
-- SELECT TOP 10 *
-- FROM OPENROWSET(
--     BULK 'staging/redcap_export_date=2026-05-10/case_intake_redcap_export_20260510.csv',
--     DATA_SOURCE = 'health_surveillance_lake',
--     FORMAT = 'CSV',
--     PARSER_VERSION = '2.0',
--     HEADER_ROW = TRUE
-- ) AS rows;
