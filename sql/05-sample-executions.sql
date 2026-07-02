/*
    Sample report and parameter procedure executions.
*/

USE ReportingPortfolioSample;
GO

EXEC dbo.usp_Report_Parameter_StatusList;
GO

EXEC dbo.usp_Report_Parameter_DocumentTypeList;
GO

EXEC dbo.usp_Report_DocumentProcessingSummary
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @StatusCode = NULL,
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL;
GO

EXEC dbo.usp_Report_DocumentProcessingDetails
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @StatusCode = N'FAILED',
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL,
    @BatchReference = NULL;
GO

EXEC dbo.usp_Report_BatchProcessingStatus
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @BatchReference = NULL,
    @StatusCode = NULL;
GO

EXEC dbo.usp_Report_TransmissionAudit
    @StartDate = '2026-01-01',
    @EndDate = '2026-01-31',
    @TransmissionStatus = NULL,
    @DocumentTypeId = NULL,
    @CustomerAccountId = NULL,
    @OnlyFailed = 1;
GO

SELECT
    ReportName,
    ExecutedAtUtc,
    ExecutedBy,
    ParameterSummary,
    ReturnedRowCount,
    DurationMs
FROM dbo.ReportExecutionLog
ORDER BY ExecutedAtUtc DESC;
GO
