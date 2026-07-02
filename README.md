# SSRS-Style Reporting Samples

This repository is a public-safe portfolio project for demonstrating SQL Server reporting patterns commonly used by Senior .NET Backend Engineers who support operational reporting workloads.

The sample domain is a generic document processing workflow. It uses fabricated customer accounts, document requests, processing batches, statuses, and transmission audit rows to show how SSRS-style reports can be backed by stored procedures, parameters, filtering, grouping, and report design documentation.

This is not production code from an employer. It does not contain confidential schemas, business rules, report logic, credentials, endpoints, customer data, or internal system names.

## Why Reporting Design Matters

Enterprise systems often need reliable operational reporting in addition to transactional APIs and background processing. Reporting design matters because report consumers need consistent numbers, explainable filters, stable datasets, predictable performance, and clear documentation.

Stored procedure-backed reports are especially useful when report logic must be versioned, reviewed, tuned, and reused across SSRS reports and support workflows.

## What This Demonstrates

- SSRS-style report stored procedures
- Parameterized reporting queries
- Summary and detail reporting patterns
- Lookup procedures for report parameters
- SQL Server query design for reports
- Public-safe simulation of enterprise reporting work
- Reporting documentation that explains purpose, parameters, datasets, grouping, sorting, and performance considerations

## Repository Structure

```text
.
|-- sql/
|   |-- 00-create-database.sql
|   |-- 01-create-schema.sql
|   |-- 02-seed-data.sql
|   |-- 03-report-procedures.sql
|   |-- 04-report-parameter-lookups.sql
|   |-- 05-sample-executions.sql
|   `-- 06-cleanup.sql
|-- docs/
|   |-- parameter-design.md
|   |-- public-safety-notes.md
|   |-- query-design.md
|   |-- report-catalog.md
|   `-- report-design-notes.md
|-- scripts/
|   |-- reset-reporting-lab.ps1
|   `-- run-reporting-lab.ps1
|-- AGENTS.md
`-- README.md
```

## How To Run Locally

Prerequisites:

- SQL Server Developer, Express, or another local SQL Server instance
- SQL Server Management Studio, Azure Data Studio, or `sqlcmd`

Run the scripts in order:

```text
sql/00-create-database.sql
sql/01-create-schema.sql
sql/02-seed-data.sql
sql/03-report-procedures.sql
sql/04-report-parameter-lookups.sql
sql/05-sample-executions.sql
```

Optional PowerShell helper:

```powershell
.\scripts\run-reporting-lab.ps1 -ServerInstance "localhost"
```

To remove and rebuild the local sample database:

```powershell
.\scripts\reset-reporting-lab.ps1 -ServerInstance "localhost" -Force
```

The sample database name is `ReportingPortfolioSample`.

## Report Catalog

| Report | Dataset stored procedure | Purpose |
| --- | --- | --- |
| Document Processing Summary Report | `dbo.usp_Report_DocumentProcessingSummary` | Summarizes request counts, completion counts, failure counts, page totals, and processing duration by date, document type, and status. |
| Document Processing Detail Report | `dbo.usp_Report_DocumentProcessingDetails` | Lists request-level detail with customer, document type, status, batch, duration, and latest transmission outcome. |
| Batch Processing Status Report | `dbo.usp_Report_BatchProcessingStatus` | Shows batch-level operational status across completed, failed, and pending requests. |
| Transmission Audit Report | `dbo.usp_Report_TransmissionAudit` | Reviews transmission attempts, responses, retry activity, and final transmission status. |

See [docs/report-catalog.md](docs/report-catalog.md) for full report documentation.

## Report Parameter Examples

Common report parameters include:

- `@StartDate` and `@EndDate` for inclusive reporting windows
- `@StatusCode` for filtering by processing state
- `@DocumentTypeId` for filtering by document category
- `@CustomerAccountId` for account-specific operational review
- `@BatchReference` for batch support scenarios
- `@OnlyFailed` for exception-focused audit views

Lookup datasets are provided by:

```sql
EXEC dbo.usp_Report_Parameter_StatusList;
EXEC dbo.usp_Report_Parameter_DocumentTypeList;
```

## Stored Procedure Examples

```sql
EXEC dbo.usp_Report_DocumentProcessingSummary
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @StatusCode = NULL,
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL;

EXEC dbo.usp_Report_DocumentProcessingDetails
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @StatusCode = 'FAILED',
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL;

EXEC dbo.usp_Report_TransmissionAudit
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @TransmissionStatus = NULL,
    @OnlyFailed = 1;
```

## Public-Safety Note

All names, records, statuses, references, and workflows are generic sample data. The repository intentionally avoids confidential company, client, vendor, product, server, database, repository, endpoint, report, stored procedure, and internal system names.

The design is meant to show reporting technique, documentation discipline, and SQL Server query organization without exposing real production behavior.

## What This Intentionally Does Not Cover

- Employer-specific systems, report names, schemas, or workflows
- Real customer, vendor, client, or production data
- Credentials, URLs, server names, endpoints, or deployment details
- Docker, Kubernetes, Kafka, Redis, Microservices, Azure DevOps, or unrelated technologies
- A complete application layer or UI
- Production-ready operational monitoring

## Mapping To Backend And Reporting Work

This project maps to enterprise backend/reporting responsibilities such as:

- Designing stored procedures that serve stable report datasets
- Supporting SSRS-style parameterized reports
- Separating lookup datasets from main report datasets
- Creating summary and detail views over operational data
- Documenting report behavior for maintainability and support
- Thinking about indexes, date filters, grouping, and result shape
- Keeping portfolio examples public-safe while still technically meaningful
