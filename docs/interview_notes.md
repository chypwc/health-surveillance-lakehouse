# Interview Notes

These notes summarise how to explain the project in a job interview for a public health data officer, BI analyst, or ACT Government analytics role.

## Short Project Pitch

I built a small Azure-based public health surveillance lakehouse that simulates REDCap-style case intake and lab test exports. The workflow lands synthetic daily exports in ADLS Gen2, uses Azure Data Factory for raw-to-staging ingestion, creates Synapse serverless SQL staging and validation views, writes quality and curated Parquet outputs, and presents operational surveillance, facility, data quality, and workflow reporting in Power BI.

## Why REDCap-Style Data Was Simulated

REDCap-style exports are common in public health and research workflows because data is often captured through structured forms. I simulated wide case intake exports and repeating lab test exports to reflect that operational pattern. The goal was not to mimic a vendor system perfectly, but to show understanding of form-based surveillance data, controlled values, batch exports, and data quality issues.

## Why Data Quality Matters

Public health surveillance relies on timely and trustworthy data. Missing patient linkage, duplicate case identifiers, future dates, invalid statuses, or inconsistent lab dates can affect case counts, follow-up workload, facility reporting, and stakeholder confidence.

This project makes data quality visible through:

- validation summary counts;
- failed-record detail views;
- severity classification;
- suggested triage actions;
- issue log examples;
- quality flags in curated facts;
- a Power BI Data Quality page.

## Why Synapse Serverless Was Chosen

Synapse serverless SQL is suitable for a small lakehouse portfolio project because it can query ADLS files directly without provisioning a dedicated SQL pool. It supports a simple pattern:

```text
ADLS CSV/Parquet files -> Synapse SQL views -> Power BI
```

This keeps the project cost-conscious and appropriate for a small operational analytics workflow.

## Why ADF Was Used

ADF demonstrates orchestration awareness. In this project it handles:

- copying date-partitioned raw exports to staging;
- parameterising the export-date load;
- refreshing staging views through Script activities.

I kept heavier SQL automation out of ADF for this mini project because the SQL files are clearer and easier to review in source control. In production, those SQL scripts would be executed through a controlled deployment or orchestration process.

## Operational Reporting Workflow

The reporting model supports four operational questions:

| Page | Question |
| --- | --- |
| Surveillance Overview | What are the current case, hospitalisation, ICU, and testing patterns? |
| Facility Monitoring | Which facilities, facility types, and regions are reporting the most activity? |
| Data Quality | Which validation rules are failing and how severe are they? |
| Case Workflow | How many cases are active, open, confirmed, closed, or blocked by quality issues? |

## Production-Like Controls

The project includes lightweight production controls:

- date-partitioned raw and staging folders;
- source and staging row-count reconciliation;
- managed identity access for ADF and Synapse;
- validation run ID and run timestamp;
- quality and curated zones in ADLS;
- materialised Parquet outputs;
- Power BI-facing views;
- documentation for data quality rules, triage, measures, and issue logging.

## How This Maps To The Role

This project demonstrates:

- SQL querying and validation;
- Power BI dashboard design;
- Azure Data Factory and ADLS Gen2 workflow familiarity;
- public health surveillance domain thinking;
- REDCap-style data interpretation;
- operational data quality triage;
- documentation and stakeholder communication.

## Limitations To Acknowledge

- The data is synthetic and does not represent real disease activity.
- The May 2026 export window is a synthetic intake/load pattern, not a real outbreak signal.
- ADF automation is intentionally scoped to ingestion and staging refresh.
- Enterprise deployment automation, access governance, and production monitoring are documented rather than fully implemented.

## Future Improvements To Mention

- Add historical validation run trends.
- Add Power BI drillthrough from summary rules to failed-record detail.
- Add automated source-to-curated reconciliation checks.
- Parameterise SQL deployment through a controlled release process.
- Add dashboard refresh ownership and operational support notes.
