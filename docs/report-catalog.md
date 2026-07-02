# Report Catalog

This catalog documents the SSRS-style reports represented by the sample stored procedures.

## Document Processing Summary Report

### Purpose

Summarizes document processing volume by received date, document type, and processing status. This report is intended for operational review, trend checks, and support discussions about volume, completion, and failure counts.

### Parameters

| Parameter | Type | Required | Notes |
| --- | --- | --- | --- |
| `@StartDate` | `date` | No | Inclusive start of the received date window. |
| `@EndDate` | `date` | No | Inclusive end of the received date window. |
| `@StatusCode` | `nvarchar(30)` | No | Optional processing status filter. |
| `@DocumentTypeId` | `int` | No | Optional document type filter. |
| `@CustomerAccountId` | `int` | No | Optional customer account filter. |

### Dataset Stored Procedure

```sql
dbo.usp_Report_DocumentProcessingSummary
```

### Columns Returned

- `ReportDate`
- `DocumentTypeCode`
- `DocumentTypeName`
- `StatusCode`
- `StatusName`
- `RequestCount`
- `CompletedCount`
- `FailedCount`
- `OpenCount`
- `TotalPages`
- `AverageProcessingMinutes`
- `FirstReceivedAtUtc`
- `LastReceivedAtUtc`

### Sorting And Grouping Notes

The report is sorted by date, document type, and status sort order. In SSRS, the natural layout would group first by `ReportDate`, then by `DocumentTypeName`, with status rows displayed inside each group.

### Performance Considerations

The procedure uses an inclusive/exclusive date filter against `ReceivedAtUtc` so the date predicate remains index-friendly. The sample schema includes an index on `DocumentRequest.ReceivedAtUtc` with commonly selected report columns included.

### Sample Execution

```sql
EXEC dbo.usp_Report_DocumentProcessingSummary
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @StatusCode = NULL,
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL;
```

## Document Processing Detail Report

### Purpose

Provides request-level reporting for support review and operational investigation. It shows customer account, document type, status, batch, timing, page count, and the latest transmission outcome for each request.

### Parameters

| Parameter | Type | Required | Notes |
| --- | --- | --- | --- |
| `@StartDate` | `date` | No | Inclusive start of the received date window. |
| `@EndDate` | `date` | No | Inclusive end of the received date window. |
| `@StatusCode` | `nvarchar(30)` | No | Optional processing status filter. |
| `@DocumentTypeId` | `int` | No | Optional document type filter. |
| `@CustomerAccountId` | `int` | No | Optional customer account filter. |
| `@BatchReference` | `nvarchar(50)` | No | Optional batch reference filter. |

### Dataset Stored Procedure

```sql
dbo.usp_Report_DocumentProcessingDetails
```

### Columns Returned

- `RequestReference`
- `AccountNumber`
- `CustomerDisplayName`
- `Region`
- `DocumentTypeCode`
- `DocumentTypeName`
- `StatusCode`
- `StatusName`
- `BatchReference`
- `PriorityCode`
- `PageCount`
- `SourceSystemName`
- `ReceivedAtUtc`
- `CompletedAtUtc`
- `ProcessingMinutes`
- `LatestTransmissionStatus`
- `LatestDestinationChannel`
- `LatestResponseCode`
- `LatestTransmissionAttemptedAtUtc`

### Sorting And Grouping Notes

The result is sorted by `ReceivedAtUtc` and `RequestReference`. In SSRS, grouping by `BatchReference` or `StatusName` would support support-team review scenarios without changing the dataset.

### Performance Considerations

The detail procedure filters on received date and optional status, document type, customer, and batch values. The `OUTER APPLY` retrieves only the latest transmission attempt per request, avoiding a result set that multiplies one request into multiple audit rows.

### Sample Execution

```sql
EXEC dbo.usp_Report_DocumentProcessingDetails
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @StatusCode = 'FAILED',
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL,
    @BatchReference = NULL;
```

## Batch Processing Status Report

### Purpose

Shows batch-level processing progress, including completed, failed, and open request counts. This report is useful for daily operations review and identifying incomplete or exception-heavy batches.

### Parameters

| Parameter | Type | Required | Notes |
| --- | --- | --- | --- |
| `@StartDate` | `date` | No | Inclusive start of the batch date window. |
| `@EndDate` | `date` | No | Inclusive end of the batch date window. |
| `@BatchReference` | `nvarchar(50)` | No | Optional exact batch reference filter. |
| `@StatusCode` | `nvarchar(30)` | No | Optional filter that returns only batches containing at least one request with this status. Count columns still describe the full returned batch. |

### Dataset Stored Procedure

```sql
dbo.usp_Report_BatchProcessingStatus
```

### Columns Returned

- `BatchReference`
- `BatchDate`
- `StartedAtUtc`
- `CompletedAtUtc`
- `BatchDurationMinutes`
- `TotalRequests`
- `CompletedRequests`
- `FailedRequests`
- `OpenRequests`
- `TotalPages`
- `AverageRequestProcessingMinutes`
- `FirstRequestReceivedAtUtc`
- `LastRequestReceivedAtUtc`

### Sorting And Grouping Notes

The result is sorted by `BatchDate` and `BatchReference`. In SSRS, rows can be grouped by batch date with status count columns displayed as measures.

### Performance Considerations

Batch date filtering is applied to `ProcessingBatch.BatchDate`, which is indexed in the sample schema. The optional status filter uses a batch-level `EXISTS` check so returned counts still describe the full batch instead of only the matching request rows.

### Sample Execution

```sql
EXEC dbo.usp_Report_BatchProcessingStatus
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @BatchReference = NULL,
    @StatusCode = NULL;
```

## Transmission Audit Report

### Purpose

Lists transmission attempts for document requests, including status, destination channel, response code, response message, and duration. This report supports exception review and retry analysis.

### Parameters

| Parameter | Type | Required | Notes |
| --- | --- | --- | --- |
| `@StartDate` | `date` | No | Inclusive start of the transmission attempt date window. |
| `@EndDate` | `date` | No | Inclusive end of the transmission attempt date window. |
| `@TransmissionStatus` | `nvarchar(30)` | No | Optional transmission status filter. |
| `@DocumentTypeId` | `int` | No | Optional document type filter. |
| `@CustomerAccountId` | `int` | No | Optional customer account filter. |
| `@OnlyFailed` | `bit` | No | When set to `1`, returns failed or retry audit rows. |

### Dataset Stored Procedure

```sql
dbo.usp_Report_TransmissionAudit
```

### Columns Returned

- `AttemptedAtUtc`
- `CompletedAtUtc`
- `RequestReference`
- `AccountNumber`
- `CustomerDisplayName`
- `DocumentTypeCode`
- `DocumentTypeName`
- `AttemptNumber`
- `DestinationChannel`
- `TransmissionStatus`
- `ResponseCode`
- `ResponseMessage`
- `TransmissionDurationSeconds`

### Sorting And Grouping Notes

The result is sorted by latest attempt first. In SSRS, grouping by `TransmissionStatus`, `DestinationChannel`, or `DocumentTypeName` can help isolate retry and exception patterns.

### Performance Considerations

The audit procedure filters on `TransmissionAuditLog.AttemptedAtUtc`, which is indexed in the sample schema. The report intentionally keeps audit rows separate from detail rows so request-level reports do not accidentally duplicate records across attempts.

### Sample Execution

```sql
EXEC dbo.usp_Report_TransmissionAudit
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @TransmissionStatus = NULL,
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL,
    @OnlyFailed = 1;
```
