/*
    Seeds deterministic public-safe sample data.
    Re-running this script resets the sample rows.
*/

USE ReportingPortfolioSample;
GO

SET XACT_ABORT ON;

BEGIN TRANSACTION;

DELETE FROM dbo.TransmissionAuditLog;
DELETE FROM dbo.ReportExecutionLog;
DELETE FROM dbo.DocumentRequest;
DELETE FROM dbo.ProcessingBatch;
DELETE FROM dbo.ProcessingStatus;
DELETE FROM dbo.DocumentType;
DELETE FROM dbo.CustomerAccount;

DBCC CHECKIDENT (N'dbo.TransmissionAuditLog', RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.ReportExecutionLog', RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.DocumentRequest', RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.ProcessingBatch', RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.ProcessingStatus', RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.DocumentType', RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.CustomerAccount', RESEED, 0) WITH NO_INFOMSGS;

SET IDENTITY_INSERT dbo.CustomerAccount ON;

INSERT INTO dbo.CustomerAccount
(
    CustomerAccountId,
    AccountNumber,
    DisplayName,
    Region,
    IsActive,
    CreatedAtUtc
)
VALUES
    (1, N'ACCT-1001', N'North Region Sample Account', N'North', 1, '2026-01-01T08:00:00'),
    (2, N'ACCT-1002', N'South Region Sample Account', N'South', 1, '2026-01-01T08:05:00'),
    (3, N'ACCT-1003', N'East Region Sample Account', N'East', 1, '2026-01-01T08:10:00'),
    (4, N'ACCT-1004', N'West Region Sample Account', N'West', 1, '2026-01-01T08:15:00'),
    (5, N'ACCT-1005', N'Archive Review Sample Account', N'Central', 0, '2026-01-01T08:20:00');

SET IDENTITY_INSERT dbo.CustomerAccount OFF;

SET IDENTITY_INSERT dbo.DocumentType ON;

INSERT INTO dbo.DocumentType
(
    DocumentTypeId,
    DocumentTypeCode,
    DocumentTypeName,
    RetentionDays,
    IsActive,
    CreatedAtUtc
)
VALUES
    (1, N'APPLICATION', N'Application Document', 2555, 1, '2026-01-01T08:30:00'),
    (2, N'CONTRACT', N'Contract Document', 3650, 1, '2026-01-01T08:31:00'),
    (3, N'SUPPORTING_DOCUMENT', N'Supporting Document', 1825, 1, '2026-01-01T08:32:00'),
    (4, N'CUSTOMER_NOTICE', N'Customer Notice', 1095, 1, '2026-01-01T08:33:00'),
    (5, N'ARCHIVE_PACKAGE', N'Archive Package', 3650, 0, '2026-01-01T08:34:00');

SET IDENTITY_INSERT dbo.DocumentType OFF;

SET IDENTITY_INSERT dbo.ProcessingStatus ON;

INSERT INTO dbo.ProcessingStatus
(
    ProcessingStatusId,
    StatusCode,
    StatusName,
    SortOrder,
    IsTerminal,
    IsActive,
    CreatedAtUtc
)
VALUES
    (1, N'RECEIVED', N'Received', 10, 0, 1, '2026-01-01T08:40:00'),
    (2, N'VALIDATING', N'Validating', 20, 0, 1, '2026-01-01T08:41:00'),
    (3, N'IN_PROGRESS', N'In Progress', 30, 0, 1, '2026-01-01T08:42:00'),
    (4, N'COMPLETED', N'Completed', 40, 1, 1, '2026-01-01T08:43:00'),
    (5, N'FAILED', N'Failed', 50, 1, 1, '2026-01-01T08:44:00'),
    (6, N'CANCELLED', N'Cancelled', 60, 1, 1, '2026-01-01T08:45:00');

SET IDENTITY_INSERT dbo.ProcessingStatus OFF;

SET IDENTITY_INSERT dbo.ProcessingBatch ON;

INSERT INTO dbo.ProcessingBatch
(
    ProcessingBatchId,
    BatchReference,
    BatchDate,
    StartedAtUtc,
    CompletedAtUtc,
    CreatedBy,
    Notes,
    CreatedAtUtc
)
VALUES
    (1, N'BATCH-2026-01-02-AM', '2026-01-02', '2026-01-02T08:00:00', '2026-01-02T08:35:00', N'sample.scheduler', N'Morning sample batch', '2026-01-02T08:00:00'),
    (2, N'BATCH-2026-01-02-PM', '2026-01-02', '2026-01-02T13:00:00', '2026-01-02T13:50:00', N'sample.scheduler', N'Afternoon sample batch', '2026-01-02T13:00:00'),
    (3, N'BATCH-2026-01-03-AM', '2026-01-03', '2026-01-03T08:00:00', '2026-01-03T08:55:00', N'sample.scheduler', N'Morning sample batch', '2026-01-03T08:00:00'),
    (4, N'BATCH-2026-01-04-AM', '2026-01-04', '2026-01-04T08:00:00', NULL, N'sample.scheduler', N'Open sample batch', '2026-01-04T08:00:00');

SET IDENTITY_INSERT dbo.ProcessingBatch OFF;

SET IDENTITY_INSERT dbo.DocumentRequest ON;

INSERT INTO dbo.DocumentRequest
(
    DocumentRequestId,
    RequestReference,
    CustomerAccountId,
    DocumentTypeId,
    ProcessingStatusId,
    ProcessingBatchId,
    ReceivedAtUtc,
    CompletedAtUtc,
    PageCount,
    PriorityCode,
    SourceSystemName,
    CreatedAtUtc
)
VALUES
    (1, N'REQ-2026-0001', 1, 1, 4, 1, '2026-01-02T08:03:00', '2026-01-02T08:12:00', 8, N'NORMAL', N'Sample Intake', '2026-01-02T08:03:00'),
    (2, N'REQ-2026-0002', 1, 2, 4, 1, '2026-01-02T08:04:00', '2026-01-02T08:18:00', 18, N'HIGH', N'Sample Intake', '2026-01-02T08:04:00'),
    (3, N'REQ-2026-0003', 2, 3, 5, 1, '2026-01-02T08:08:00', '2026-01-02T08:23:00', 5, N'NORMAL', N'Sample Upload', '2026-01-02T08:08:00'),
    (4, N'REQ-2026-0004', 3, 4, 4, 1, '2026-01-02T08:12:00', '2026-01-02T08:26:00', 2, N'LOW', N'Sample Intake', '2026-01-02T08:12:00'),
    (5, N'REQ-2026-0005', 4, 1, 4, 1, '2026-01-02T08:15:00', '2026-01-02T08:30:00', 12, N'NORMAL', N'Sample Upload', '2026-01-02T08:15:00'),
    (6, N'REQ-2026-0006', 2, 2, 4, 2, '2026-01-02T13:04:00', '2026-01-02T13:20:00', 22, N'HIGH', N'Sample Intake', '2026-01-02T13:04:00'),
    (7, N'REQ-2026-0007', 3, 3, 4, 2, '2026-01-02T13:07:00', '2026-01-02T13:25:00', 7, N'NORMAL', N'Sample Upload', '2026-01-02T13:07:00'),
    (8, N'REQ-2026-0008', 4, 4, 6, 2, '2026-01-02T13:10:00', '2026-01-02T13:17:00', 3, N'LOW', N'Sample Intake', '2026-01-02T13:10:00'),
    (9, N'REQ-2026-0009', 1, 3, 5, 2, '2026-01-02T13:18:00', '2026-01-02T13:40:00', 9, N'HIGH', N'Sample Upload', '2026-01-02T13:18:00'),
    (10, N'REQ-2026-0010', 2, 1, 4, 2, '2026-01-02T13:24:00', '2026-01-02T13:42:00', 10, N'NORMAL', N'Sample Intake', '2026-01-02T13:24:00'),
    (11, N'REQ-2026-0011', 3, 2, 4, 3, '2026-01-03T08:02:00', '2026-01-03T08:16:00', 16, N'NORMAL', N'Sample Intake', '2026-01-03T08:02:00'),
    (12, N'REQ-2026-0012', 4, 3, 4, 3, '2026-01-03T08:06:00', '2026-01-03T08:21:00', 6, N'LOW', N'Sample Upload', '2026-01-03T08:06:00'),
    (13, N'REQ-2026-0013', 1, 1, 4, 3, '2026-01-03T08:09:00', '2026-01-03T08:28:00', 14, N'HIGH', N'Sample Intake', '2026-01-03T08:09:00'),
    (14, N'REQ-2026-0014', 2, 4, 5, 3, '2026-01-03T08:14:00', '2026-01-03T08:31:00', 4, N'NORMAL', N'Sample Upload', '2026-01-03T08:14:00'),
    (15, N'REQ-2026-0015', 3, 1, 4, 3, '2026-01-03T08:19:00', '2026-01-03T08:39:00', 11, N'NORMAL', N'Sample Intake', '2026-01-03T08:19:00'),
    (16, N'REQ-2026-0016', 4, 2, 3, 4, '2026-01-04T08:04:00', NULL, 20, N'HIGH', N'Sample Intake', '2026-01-04T08:04:00'),
    (17, N'REQ-2026-0017', 1, 3, 2, 4, '2026-01-04T08:08:00', NULL, 5, N'NORMAL', N'Sample Upload', '2026-01-04T08:08:00'),
    (18, N'REQ-2026-0018', 2, 4, 1, 4, '2026-01-04T08:12:00', NULL, 2, N'LOW', N'Sample Intake', '2026-01-04T08:12:00'),
    (19, N'REQ-2026-0019', 3, 2, 4, 4, '2026-01-04T08:18:00', '2026-01-04T08:45:00', 24, N'HIGH', N'Sample Upload', '2026-01-04T08:18:00'),
    (20, N'REQ-2026-0020', 4, 1, 5, 4, '2026-01-04T08:22:00', '2026-01-04T08:48:00', 13, N'NORMAL', N'Sample Intake', '2026-01-04T08:22:00');

SET IDENTITY_INSERT dbo.DocumentRequest OFF;

SET IDENTITY_INSERT dbo.TransmissionAuditLog ON;

INSERT INTO dbo.TransmissionAuditLog
(
    TransmissionAuditLogId,
    DocumentRequestId,
    AttemptNumber,
    DestinationChannel,
    TransmissionStatus,
    AttemptedAtUtc,
    CompletedAtUtc,
    ResponseCode,
    ResponseMessage,
    CreatedAtUtc
)
VALUES
    (1, 1, 1, N'Sample Portal', N'SENT', '2026-01-02T08:13:00', '2026-01-02T08:14:00', N'200', N'Sample transmission accepted', '2026-01-02T08:13:00'),
    (2, 2, 1, N'Sample Portal', N'SENT', '2026-01-02T08:19:00', '2026-01-02T08:20:00', N'200', N'Sample transmission accepted', '2026-01-02T08:19:00'),
    (3, 3, 1, N'Sample Portal', N'FAILED', '2026-01-02T08:24:00', '2026-01-02T08:25:00', N'500', N'Sample validation error', '2026-01-02T08:24:00'),
    (4, 4, 1, N'Sample Email', N'SENT', '2026-01-02T08:27:00', '2026-01-02T08:28:00', N'250', N'Sample message accepted', '2026-01-02T08:27:00'),
    (5, 5, 1, N'Sample Portal', N'SENT', '2026-01-02T08:31:00', '2026-01-02T08:32:00', N'200', N'Sample transmission accepted', '2026-01-02T08:31:00'),
    (6, 6, 1, N'Sample Portal', N'SENT', '2026-01-02T13:21:00', '2026-01-02T13:22:00', N'200', N'Sample transmission accepted', '2026-01-02T13:21:00'),
    (7, 7, 1, N'Sample Email', N'SENT', '2026-01-02T13:26:00', '2026-01-02T13:27:00', N'250', N'Sample message accepted', '2026-01-02T13:26:00'),
    (8, 9, 1, N'Sample Portal', N'FAILED', '2026-01-02T13:41:00', '2026-01-02T13:42:00', N'409', N'Sample duplicate reference', '2026-01-02T13:41:00'),
    (9, 9, 2, N'Sample Portal', N'RETRY', '2026-01-02T13:46:00', NULL, N'202', N'Sample retry queued', '2026-01-02T13:46:00'),
    (10, 10, 1, N'Sample Portal', N'SENT', '2026-01-02T13:43:00', '2026-01-02T13:44:00', N'200', N'Sample transmission accepted', '2026-01-02T13:43:00'),
    (11, 11, 1, N'Sample Portal', N'SENT', '2026-01-03T08:17:00', '2026-01-03T08:18:00', N'200', N'Sample transmission accepted', '2026-01-03T08:17:00'),
    (12, 12, 1, N'Sample Email', N'SENT', '2026-01-03T08:22:00', '2026-01-03T08:23:00', N'250', N'Sample message accepted', '2026-01-03T08:22:00'),
    (13, 13, 1, N'Sample Portal', N'SENT', '2026-01-03T08:29:00', '2026-01-03T08:30:00', N'200', N'Sample transmission accepted', '2026-01-03T08:29:00'),
    (14, 14, 1, N'Sample Portal', N'FAILED', '2026-01-03T08:32:00', '2026-01-03T08:33:00', N'400', N'Sample required field missing', '2026-01-03T08:32:00'),
    (15, 15, 1, N'Sample Email', N'SENT', '2026-01-03T08:40:00', '2026-01-03T08:41:00', N'250', N'Sample message accepted', '2026-01-03T08:40:00'),
    (16, 19, 1, N'Sample Portal', N'SENT', '2026-01-04T08:46:00', '2026-01-04T08:47:00', N'200', N'Sample transmission accepted', '2026-01-04T08:46:00'),
    (17, 20, 1, N'Sample Portal', N'FAILED', '2026-01-04T08:49:00', '2026-01-04T08:50:00', N'503', N'Sample downstream unavailable', '2026-01-04T08:49:00');

SET IDENTITY_INSERT dbo.TransmissionAuditLog OFF;

SET IDENTITY_INSERT dbo.ReportExecutionLog ON;

INSERT INTO dbo.ReportExecutionLog
(
    ReportExecutionLogId,
    ReportName,
    ExecutedAtUtc,
    ExecutedBy,
    ParameterSummary,
    ReturnedRowCount,
    DurationMs,
    CreatedAtUtc
)
VALUES
    (1, N'Document Processing Summary Report', '2026-01-04T09:00:00', N'sample.report.user', N'StartDate=2026-01-01; EndDate=2026-01-04', 18, 42, '2026-01-04T09:00:00'),
    (2, N'Transmission Audit Report', '2026-01-04T09:05:00', N'sample.report.user', N'OnlyFailed=1', 5, 38, '2026-01-04T09:05:00');

SET IDENTITY_INSERT dbo.ReportExecutionLog OFF;

COMMIT TRANSACTION;

SELECT
    (SELECT COUNT(*) FROM dbo.CustomerAccount) AS CustomerAccountCount,
    (SELECT COUNT(*) FROM dbo.DocumentRequest) AS DocumentRequestCount,
    (SELECT COUNT(*) FROM dbo.TransmissionAuditLog) AS TransmissionAuditLogCount,
    'Seed data is ready.' AS Message;
GO
