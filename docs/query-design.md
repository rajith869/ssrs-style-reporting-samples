# Query Design

The SQL scripts demonstrate practical query design choices for stored procedure-backed reports.

## Stable Result Shapes

Each report procedure returns a defined set of columns. This matters because report definitions often bind directly to dataset fields. Unexpected column changes can break report layouts, exports, or subscriptions.

## Sargable Date Filtering

The procedures filter datetime columns with an inclusive start and exclusive end. This allows SQL Server to use indexes on datetime columns more effectively than patterns that wrap the table column in `CONVERT` or `CAST`.

## Optional Filters

The sample procedures use nullable optional filters:

```sql
AND (@DocumentTypeId IS NULL OR dr.DocumentTypeId = @DocumentTypeId)
```

This is easy to read for portfolio purposes. In high-volume systems, teams may choose dynamic SQL, separate procedures, or `OPTION (RECOMPILE)` for heavily skewed parameter patterns. Those options are intentionally not added here to keep the sample focused.

For the batch status report, the status parameter is applied as a batch-level `EXISTS` filter. This keeps the returned count columns meaningful because they still describe the whole batch rather than only the matching request rows.

## Summary Aggregation

The summary report groups by:

- received date
- document type
- processing status

It returns counts, page totals, first and last received timestamps, and average processing duration.

## Latest Audit Row

The detail report uses `OUTER APPLY` to retrieve the latest transmission attempt for each request. This preserves one row per document request while still showing useful audit context.

## Indexes

The schema includes sample nonclustered indexes for report access patterns:

- `IX_DocumentRequest_ReceivedAtUtc`
- `IX_DocumentRequest_ReportFilters`
- `IX_ProcessingBatch_BatchDate`
- `IX_TransmissionAuditLog_AttemptedAtUtc`
- `IX_ReportExecutionLog_ReportName_ExecutedAtUtc`

These indexes are illustrative. They are not a claim that the same indexes would be correct for a production system.

## Performance Considerations

For real reporting systems, query design should consider:

- report date range limits
- parameter selectivity
- expected row counts
- export volume
- grouping and sorting cost
- execution plans across common parameter combinations
- read consistency expectations

This repository keeps those considerations documented without copying any real production behavior.
