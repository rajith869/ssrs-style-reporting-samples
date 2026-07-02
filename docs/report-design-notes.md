# Report Design Notes

This project uses a stored procedure-backed reporting style that is common in SSRS environments. Each report has one primary dataset procedure and can use separate lookup procedures for parameters.

## Design Principles

- Keep report datasets stable and explicitly shaped.
- Keep parameter lookup datasets separate from main report datasets.
- Use clear, generic names for sample columns and report fields.
- Prefer inclusive report parameters with index-friendly predicates.
- Document grouping, sorting, and intended report behavior outside the SQL script.
- Keep sample logic public-safe and easy to reason about.

## Summary Versus Detail

The summary report aggregates request volume by date, document type, and status. It is intended for operational review and trend checks.

The detail report returns one row per document request and includes the latest transmission attempt. It is intended for support review and investigation.

Keeping these reports separate avoids a common reporting problem: one dataset trying to serve both aggregate and row-level use cases. Separate procedures make the result shapes clearer and easier to tune.

## Lookup Datasets

The status and document type lookup procedures return `ParameterValue`, `ParameterLabel`, and `SortOrder`. This mirrors the shape commonly used by SSRS parameter dropdown datasets.

The lookup procedures also support an all-option row. In a real SSRS report, the report definition can choose whether to display that option or treat blank values as `NULL`.

## Operational Reporting Shape

The sample reports are designed around common operational questions:

- How many requests were received?
- Which document types are generating exceptions?
- Which batches are still open?
- Which transmissions failed or retried?
- How long did processing take?

The project focuses on the SQL and report design pattern, not on a complete reporting server configuration.

