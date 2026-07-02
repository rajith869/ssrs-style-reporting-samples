/*
    Creates generic reporting sample tables for a document processing workflow.
    All names and records are public-safe examples.
*/

USE ReportingPortfolioSample;
GO

IF OBJECT_ID(N'dbo.TransmissionAuditLog', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TransmissionAuditLog
    (
        TransmissionAuditLogId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_TransmissionAuditLog PRIMARY KEY,
        DocumentRequestId int NOT NULL,
        AttemptNumber int NOT NULL,
        DestinationChannel nvarchar(50) NOT NULL,
        TransmissionStatus nvarchar(30) NOT NULL,
        AttemptedAtUtc datetime2(0) NOT NULL,
        CompletedAtUtc datetime2(0) NULL,
        ResponseCode nvarchar(30) NULL,
        ResponseMessage nvarchar(200) NULL,
        CreatedAtUtc datetime2(0) NOT NULL
            CONSTRAINT DF_TransmissionAuditLog_CreatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_TransmissionAuditLog_AttemptNumber CHECK (AttemptNumber > 0),
        CONSTRAINT CK_TransmissionAuditLog_Status CHECK (TransmissionStatus IN (N'QUEUED', N'SENT', N'FAILED', N'RETRY'))
    );
END;
GO

IF OBJECT_ID(N'dbo.ReportExecutionLog', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ReportExecutionLog
    (
        ReportExecutionLogId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_ReportExecutionLog PRIMARY KEY,
        ReportName nvarchar(100) NOT NULL,
        ExecutedAtUtc datetime2(0) NOT NULL,
        ExecutedBy nvarchar(100) NOT NULL,
        ParameterSummary nvarchar(500) NULL,
        ReturnedRowCount int NULL,
        DurationMs int NULL,
        CreatedAtUtc datetime2(0) NOT NULL
            CONSTRAINT DF_ReportExecutionLog_CreatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_ReportExecutionLog_ReturnedRowCount CHECK (ReturnedRowCount IS NULL OR ReturnedRowCount >= 0),
        CONSTRAINT CK_ReportExecutionLog_DurationMs CHECK (DurationMs IS NULL OR DurationMs >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.DocumentRequest', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DocumentRequest
    (
        DocumentRequestId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_DocumentRequest PRIMARY KEY,
        RequestReference nvarchar(50) NOT NULL,
        CustomerAccountId int NOT NULL,
        DocumentTypeId int NOT NULL,
        ProcessingStatusId int NOT NULL,
        ProcessingBatchId int NULL,
        ReceivedAtUtc datetime2(0) NOT NULL,
        CompletedAtUtc datetime2(0) NULL,
        PageCount int NOT NULL,
        PriorityCode nvarchar(20) NOT NULL,
        SourceSystemName nvarchar(80) NOT NULL,
        CreatedAtUtc datetime2(0) NOT NULL
            CONSTRAINT DF_DocumentRequest_CreatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_DocumentRequest_RequestReference UNIQUE (RequestReference),
        CONSTRAINT CK_DocumentRequest_PageCount CHECK (PageCount > 0),
        CONSTRAINT CK_DocumentRequest_PriorityCode CHECK (PriorityCode IN (N'LOW', N'NORMAL', N'HIGH'))
    );
END;
GO

IF OBJECT_ID(N'dbo.CustomerAccount', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CustomerAccount
    (
        CustomerAccountId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_CustomerAccount PRIMARY KEY,
        AccountNumber nvarchar(30) NOT NULL,
        DisplayName nvarchar(100) NOT NULL,
        Region nvarchar(50) NOT NULL,
        IsActive bit NOT NULL
            CONSTRAINT DF_CustomerAccount_IsActive DEFAULT (1),
        CreatedAtUtc datetime2(0) NOT NULL
            CONSTRAINT DF_CustomerAccount_CreatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_CustomerAccount_AccountNumber UNIQUE (AccountNumber)
    );
END;
GO

IF OBJECT_ID(N'dbo.DocumentType', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DocumentType
    (
        DocumentTypeId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_DocumentType PRIMARY KEY,
        DocumentTypeCode nvarchar(30) NOT NULL,
        DocumentTypeName nvarchar(100) NOT NULL,
        RetentionDays int NOT NULL,
        IsActive bit NOT NULL
            CONSTRAINT DF_DocumentType_IsActive DEFAULT (1),
        CreatedAtUtc datetime2(0) NOT NULL
            CONSTRAINT DF_DocumentType_CreatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_DocumentType_DocumentTypeCode UNIQUE (DocumentTypeCode),
        CONSTRAINT CK_DocumentType_RetentionDays CHECK (RetentionDays > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.ProcessingStatus', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ProcessingStatus
    (
        ProcessingStatusId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_ProcessingStatus PRIMARY KEY,
        StatusCode nvarchar(30) NOT NULL,
        StatusName nvarchar(100) NOT NULL,
        SortOrder int NOT NULL,
        IsTerminal bit NOT NULL,
        IsActive bit NOT NULL
            CONSTRAINT DF_ProcessingStatus_IsActive DEFAULT (1),
        CreatedAtUtc datetime2(0) NOT NULL
            CONSTRAINT DF_ProcessingStatus_CreatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_ProcessingStatus_StatusCode UNIQUE (StatusCode)
    );
END;
GO

IF OBJECT_ID(N'dbo.ProcessingBatch', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ProcessingBatch
    (
        ProcessingBatchId int IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_ProcessingBatch PRIMARY KEY,
        BatchReference nvarchar(50) NOT NULL,
        BatchDate date NOT NULL,
        StartedAtUtc datetime2(0) NOT NULL,
        CompletedAtUtc datetime2(0) NULL,
        CreatedBy nvarchar(100) NOT NULL,
        Notes nvarchar(300) NULL,
        CreatedAtUtc datetime2(0) NOT NULL
            CONSTRAINT DF_ProcessingBatch_CreatedAtUtc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_ProcessingBatch_BatchReference UNIQUE (BatchReference)
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_DocumentRequest_CustomerAccount'
)
BEGIN
    ALTER TABLE dbo.DocumentRequest
        ADD CONSTRAINT FK_DocumentRequest_CustomerAccount
        FOREIGN KEY (CustomerAccountId)
        REFERENCES dbo.CustomerAccount (CustomerAccountId);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_DocumentRequest_DocumentType'
)
BEGIN
    ALTER TABLE dbo.DocumentRequest
        ADD CONSTRAINT FK_DocumentRequest_DocumentType
        FOREIGN KEY (DocumentTypeId)
        REFERENCES dbo.DocumentType (DocumentTypeId);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_DocumentRequest_ProcessingStatus'
)
BEGIN
    ALTER TABLE dbo.DocumentRequest
        ADD CONSTRAINT FK_DocumentRequest_ProcessingStatus
        FOREIGN KEY (ProcessingStatusId)
        REFERENCES dbo.ProcessingStatus (ProcessingStatusId);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_DocumentRequest_ProcessingBatch'
)
BEGIN
    ALTER TABLE dbo.DocumentRequest
        ADD CONSTRAINT FK_DocumentRequest_ProcessingBatch
        FOREIGN KEY (ProcessingBatchId)
        REFERENCES dbo.ProcessingBatch (ProcessingBatchId);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_TransmissionAuditLog_DocumentRequest'
)
BEGIN
    ALTER TABLE dbo.TransmissionAuditLog
        ADD CONSTRAINT FK_TransmissionAuditLog_DocumentRequest
        FOREIGN KEY (DocumentRequestId)
        REFERENCES dbo.DocumentRequest (DocumentRequestId);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.DocumentRequest') AND name = N'IX_DocumentRequest_ReceivedAtUtc')
BEGIN
    CREATE INDEX IX_DocumentRequest_ReceivedAtUtc
        ON dbo.DocumentRequest (ReceivedAtUtc)
        INCLUDE (DocumentTypeId, ProcessingStatusId, CustomerAccountId, ProcessingBatchId, PageCount, CompletedAtUtc);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.DocumentRequest') AND name = N'IX_DocumentRequest_ReportFilters')
BEGIN
    CREATE INDEX IX_DocumentRequest_ReportFilters
        ON dbo.DocumentRequest (ProcessingStatusId, DocumentTypeId, CustomerAccountId, ReceivedAtUtc);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.ProcessingBatch') AND name = N'IX_ProcessingBatch_BatchDate')
BEGIN
    CREATE INDEX IX_ProcessingBatch_BatchDate
        ON dbo.ProcessingBatch (BatchDate)
        INCLUDE (BatchReference, StartedAtUtc, CompletedAtUtc);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.TransmissionAuditLog') AND name = N'IX_TransmissionAuditLog_AttemptedAtUtc')
BEGIN
    CREATE INDEX IX_TransmissionAuditLog_AttemptedAtUtc
        ON dbo.TransmissionAuditLog (AttemptedAtUtc)
        INCLUDE (DocumentRequestId, TransmissionStatus, DestinationChannel, ResponseCode);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.ReportExecutionLog') AND name = N'IX_ReportExecutionLog_ReportName_ExecutedAtUtc')
BEGIN
    CREATE INDEX IX_ReportExecutionLog_ReportName_ExecutedAtUtc
        ON dbo.ReportExecutionLog (ReportName, ExecutedAtUtc DESC);
END;
GO

SELECT 'Schema is ready.' AS Message;
GO
