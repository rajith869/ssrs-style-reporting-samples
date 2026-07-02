# Parameter Design

SSRS-style reports usually need parameters that are understandable to users and predictable for the database. This project uses simple nullable parameters to keep the sample behavior clear.

## Common Parameters

| Parameter | Purpose |
| --- | --- |
| `@StartDate` | Inclusive start of the reporting window. |
| `@EndDate` | Inclusive end of the reporting window. |
| `@StatusCode` | Filters processing status values such as `COMPLETED` or `FAILED`; for the batch report, it limits the returned batches while preserving full batch counts. |
| `@DocumentTypeId` | Filters a specific document type. |
| `@CustomerAccountId` | Filters one sample account. |
| `@BatchReference` | Filters one processing batch. |
| `@TransmissionStatus` | Filters transmission audit rows by status. |
| `@OnlyFailed` | Returns exception-focused transmission rows. |

## Lookup Procedures

The repository includes lookup procedures for report dropdowns:

```sql
EXEC dbo.usp_Report_Parameter_StatusList;
EXEC dbo.usp_Report_Parameter_DocumentTypeList;
```

These return:

- `ParameterValue`
- `ParameterLabel`
- `SortOrder`

This shape is intentionally simple for report binding.

## Null Means All

The report procedures treat `NULL` filter parameters as "all values." For example:

```sql
AND (@StatusCode IS NULL OR ps.StatusCode = @StatusCode)
```

This makes sample executions easy to read and aligns with common report behavior.

## Date Window Pattern

For datetime columns, the procedures use an inclusive start and exclusive end:

```sql
dr.ReceivedAtUtc >= @StartDate
AND dr.ReceivedAtUtc < DATEADD(DAY, 1, @EndDate)
```

This avoids applying functions to the table column and keeps the predicate friendlier to indexes.

## Validation

The report procedures validate that `@StartDate` is not later than `@EndDate` when both are provided. This gives report users a clear failure instead of returning confusing results.
