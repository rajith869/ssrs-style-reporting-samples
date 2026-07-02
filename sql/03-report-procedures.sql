/*
    Creates SSRS-style report dataset stored procedures.
*/

USE ReportingPortfolioSample;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Report_DocumentProcessingSummary
    @StartDate date = NULL,
    @EndDate date = NULL,
    @StatusCode nvarchar(30) = NULL,
    @DocumentTypeId int = NULL,
    @CustomerAccountId int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NOT NULL
       AND @EndDate IS NOT NULL
       AND @StartDate > @EndDate
    BEGIN
        THROW 50001, 'Start date must be less than or equal to end date.', 1;
    END;

    SELECT
        CONVERT(date, dr.ReceivedAtUtc) AS ReportDate,
        dt.DocumentTypeCode,
        dt.DocumentTypeName,
        ps.StatusCode,
        ps.StatusName,
        COUNT_BIG(*) AS RequestCount,
        SUM(CASE WHEN ps.StatusCode = N'COMPLETED' THEN 1 ELSE 0 END) AS CompletedCount,
        SUM(CASE WHEN ps.StatusCode = N'FAILED' THEN 1 ELSE 0 END) AS FailedCount,
        SUM(CASE WHEN ps.IsTerminal = 0 THEN 1 ELSE 0 END) AS OpenCount,
        SUM(dr.PageCount) AS TotalPages,
        AVG(CASE
                WHEN dr.CompletedAtUtc IS NOT NULL
                THEN CAST(DATEDIFF(MINUTE, dr.ReceivedAtUtc, dr.CompletedAtUtc) AS decimal(10,2))
            END) AS AverageProcessingMinutes,
        MIN(dr.ReceivedAtUtc) AS FirstReceivedAtUtc,
        MAX(dr.ReceivedAtUtc) AS LastReceivedAtUtc
    FROM dbo.DocumentRequest AS dr
    INNER JOIN dbo.DocumentType AS dt
        ON dt.DocumentTypeId = dr.DocumentTypeId
    INNER JOIN dbo.ProcessingStatus AS ps
        ON ps.ProcessingStatusId = dr.ProcessingStatusId
    WHERE dr.ReceivedAtUtc >= COALESCE(CAST(@StartDate AS datetime2(0)), CAST('19000101' AS datetime2(0)))
      AND dr.ReceivedAtUtc < DATEADD(DAY, 1, COALESCE(CAST(@EndDate AS datetime2(0)), CAST('99991230' AS datetime2(0))))
      AND (@StatusCode IS NULL OR ps.StatusCode = @StatusCode)
      AND (@DocumentTypeId IS NULL OR dr.DocumentTypeId = @DocumentTypeId)
      AND (@CustomerAccountId IS NULL OR dr.CustomerAccountId = @CustomerAccountId)
    GROUP BY
        CONVERT(date, dr.ReceivedAtUtc),
        dt.DocumentTypeCode,
        dt.DocumentTypeName,
        ps.StatusCode,
        ps.StatusName,
        ps.SortOrder
    ORDER BY
        ReportDate,
        dt.DocumentTypeName,
        ps.SortOrder;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Report_DocumentProcessingDetails
    @StartDate date = NULL,
    @EndDate date = NULL,
    @StatusCode nvarchar(30) = NULL,
    @DocumentTypeId int = NULL,
    @CustomerAccountId int = NULL,
    @BatchReference nvarchar(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NOT NULL
       AND @EndDate IS NOT NULL
       AND @StartDate > @EndDate
    BEGIN
        THROW 50001, 'Start date must be less than or equal to end date.', 1;
    END;

    SELECT
        dr.RequestReference,
        ca.AccountNumber,
        ca.DisplayName AS CustomerDisplayName,
        ca.Region,
        dt.DocumentTypeCode,
        dt.DocumentTypeName,
        ps.StatusCode,
        ps.StatusName,
        pb.BatchReference,
        dr.PriorityCode,
        dr.PageCount,
        dr.SourceSystemName,
        dr.ReceivedAtUtc,
        dr.CompletedAtUtc,
        CASE
            WHEN dr.CompletedAtUtc IS NULL THEN NULL
            ELSE DATEDIFF(MINUTE, dr.ReceivedAtUtc, dr.CompletedAtUtc)
        END AS ProcessingMinutes,
        latestLog.TransmissionStatus AS LatestTransmissionStatus,
        latestLog.DestinationChannel AS LatestDestinationChannel,
        latestLog.ResponseCode AS LatestResponseCode,
        latestLog.AttemptedAtUtc AS LatestTransmissionAttemptedAtUtc
    FROM dbo.DocumentRequest AS dr
    INNER JOIN dbo.CustomerAccount AS ca
        ON ca.CustomerAccountId = dr.CustomerAccountId
    INNER JOIN dbo.DocumentType AS dt
        ON dt.DocumentTypeId = dr.DocumentTypeId
    INNER JOIN dbo.ProcessingStatus AS ps
        ON ps.ProcessingStatusId = dr.ProcessingStatusId
    LEFT JOIN dbo.ProcessingBatch AS pb
        ON pb.ProcessingBatchId = dr.ProcessingBatchId
    OUTER APPLY
    (
        SELECT TOP (1)
            tal.TransmissionStatus,
            tal.DestinationChannel,
            tal.ResponseCode,
            tal.AttemptedAtUtc
        FROM dbo.TransmissionAuditLog AS tal
        WHERE tal.DocumentRequestId = dr.DocumentRequestId
        ORDER BY tal.AttemptNumber DESC, tal.TransmissionAuditLogId DESC
    ) AS latestLog
    WHERE dr.ReceivedAtUtc >= COALESCE(CAST(@StartDate AS datetime2(0)), CAST('19000101' AS datetime2(0)))
      AND dr.ReceivedAtUtc < DATEADD(DAY, 1, COALESCE(CAST(@EndDate AS datetime2(0)), CAST('99991230' AS datetime2(0))))
      AND (@StatusCode IS NULL OR ps.StatusCode = @StatusCode)
      AND (@DocumentTypeId IS NULL OR dr.DocumentTypeId = @DocumentTypeId)
      AND (@CustomerAccountId IS NULL OR dr.CustomerAccountId = @CustomerAccountId)
      AND (@BatchReference IS NULL OR pb.BatchReference = @BatchReference)
    ORDER BY
        dr.ReceivedAtUtc,
        dr.RequestReference;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Report_BatchProcessingStatus
    @StartDate date = NULL,
    @EndDate date = NULL,
    @BatchReference nvarchar(50) = NULL,
    @StatusCode nvarchar(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NOT NULL
       AND @EndDate IS NOT NULL
       AND @StartDate > @EndDate
    BEGIN
        THROW 50001, 'Start date must be less than or equal to end date.', 1;
    END;

    SELECT
        pb.BatchReference,
        pb.BatchDate,
        pb.StartedAtUtc,
        pb.CompletedAtUtc,
        CASE
            WHEN pb.CompletedAtUtc IS NULL THEN NULL
            ELSE DATEDIFF(MINUTE, pb.StartedAtUtc, pb.CompletedAtUtc)
        END AS BatchDurationMinutes,
        COUNT(dr.DocumentRequestId) AS TotalRequests,
        SUM(CASE WHEN ps.StatusCode = N'COMPLETED' THEN 1 ELSE 0 END) AS CompletedRequests,
        SUM(CASE WHEN ps.StatusCode = N'FAILED' THEN 1 ELSE 0 END) AS FailedRequests,
        SUM(CASE WHEN ps.IsTerminal = 0 THEN 1 ELSE 0 END) AS OpenRequests,
        SUM(COALESCE(dr.PageCount, 0)) AS TotalPages,
        AVG(CASE
                WHEN dr.CompletedAtUtc IS NOT NULL
                THEN CAST(DATEDIFF(MINUTE, dr.ReceivedAtUtc, dr.CompletedAtUtc) AS decimal(10,2))
            END) AS AverageRequestProcessingMinutes,
        MIN(dr.ReceivedAtUtc) AS FirstRequestReceivedAtUtc,
        MAX(dr.ReceivedAtUtc) AS LastRequestReceivedAtUtc
    FROM dbo.ProcessingBatch AS pb
    LEFT JOIN dbo.DocumentRequest AS dr
        ON dr.ProcessingBatchId = pb.ProcessingBatchId
    LEFT JOIN dbo.ProcessingStatus AS ps
        ON ps.ProcessingStatusId = dr.ProcessingStatusId
    WHERE pb.BatchDate >= COALESCE(@StartDate, CONVERT(date, '19000101'))
      AND pb.BatchDate <= COALESCE(@EndDate, CONVERT(date, '99991230'))
      AND (@BatchReference IS NULL OR pb.BatchReference = @BatchReference)
      AND
      (
          @StatusCode IS NULL
          OR EXISTS
          (
              SELECT 1
              FROM dbo.DocumentRequest AS statusRequest
              INNER JOIN dbo.ProcessingStatus AS statusValue
                  ON statusValue.ProcessingStatusId = statusRequest.ProcessingStatusId
              WHERE statusRequest.ProcessingBatchId = pb.ProcessingBatchId
                AND statusValue.StatusCode = @StatusCode
          )
      )
    GROUP BY
        pb.BatchReference,
        pb.BatchDate,
        pb.StartedAtUtc,
        pb.CompletedAtUtc
    ORDER BY
        pb.BatchDate,
        pb.BatchReference;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Report_TransmissionAudit
    @StartDate date = NULL,
    @EndDate date = NULL,
    @TransmissionStatus nvarchar(30) = NULL,
    @DocumentTypeId int = NULL,
    @CustomerAccountId int = NULL,
    @OnlyFailed bit = 0
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NOT NULL
       AND @EndDate IS NOT NULL
       AND @StartDate > @EndDate
    BEGIN
        THROW 50001, 'Start date must be less than or equal to end date.', 1;
    END;

    SELECT
        tal.AttemptedAtUtc,
        tal.CompletedAtUtc,
        dr.RequestReference,
        ca.AccountNumber,
        ca.DisplayName AS CustomerDisplayName,
        dt.DocumentTypeCode,
        dt.DocumentTypeName,
        tal.AttemptNumber,
        tal.DestinationChannel,
        tal.TransmissionStatus,
        tal.ResponseCode,
        tal.ResponseMessage,
        CASE
            WHEN tal.CompletedAtUtc IS NULL THEN NULL
            ELSE DATEDIFF(SECOND, tal.AttemptedAtUtc, tal.CompletedAtUtc)
        END AS TransmissionDurationSeconds
    FROM dbo.TransmissionAuditLog AS tal
    INNER JOIN dbo.DocumentRequest AS dr
        ON dr.DocumentRequestId = tal.DocumentRequestId
    INNER JOIN dbo.CustomerAccount AS ca
        ON ca.CustomerAccountId = dr.CustomerAccountId
    INNER JOIN dbo.DocumentType AS dt
        ON dt.DocumentTypeId = dr.DocumentTypeId
    WHERE tal.AttemptedAtUtc >= COALESCE(CAST(@StartDate AS datetime2(0)), CAST('19000101' AS datetime2(0)))
      AND tal.AttemptedAtUtc < DATEADD(DAY, 1, COALESCE(CAST(@EndDate AS datetime2(0)), CAST('99991230' AS datetime2(0))))
      AND (@TransmissionStatus IS NULL OR tal.TransmissionStatus = @TransmissionStatus)
      AND (@DocumentTypeId IS NULL OR dr.DocumentTypeId = @DocumentTypeId)
      AND (@CustomerAccountId IS NULL OR dr.CustomerAccountId = @CustomerAccountId)
      AND (@OnlyFailed = 0 OR tal.TransmissionStatus IN (N'FAILED', N'RETRY'))
    ORDER BY
        tal.AttemptedAtUtc DESC,
        dr.RequestReference,
        tal.AttemptNumber DESC;
END;
GO

SELECT 'Report stored procedures are ready.' AS Message;
GO
