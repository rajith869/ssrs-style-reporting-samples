/*
    Creates lookup stored procedures for SSRS-style report parameters.
*/

USE ReportingPortfolioSample;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Report_Parameter_StatusList
    @IncludeInactive bit = 0,
    @IncludeAllOption bit = 1
AS
BEGIN
    SET NOCOUNT ON;

    WITH StatusOptions AS
    (
        SELECT
            CAST(NULL AS nvarchar(30)) AS StatusCode,
            CAST(N'All statuses' AS nvarchar(100)) AS StatusName,
            CAST(0 AS int) AS SortOrder
        WHERE @IncludeAllOption = 1

        UNION ALL

        SELECT
            ps.StatusCode,
            ps.StatusName,
            ps.SortOrder
        FROM dbo.ProcessingStatus AS ps
        WHERE @IncludeInactive = 1
           OR ps.IsActive = 1
    )
    SELECT
        StatusCode AS ParameterValue,
        StatusName AS ParameterLabel,
        SortOrder
    FROM StatusOptions
    ORDER BY
        SortOrder,
        ParameterLabel;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Report_Parameter_DocumentTypeList
    @IncludeInactive bit = 0,
    @IncludeAllOption bit = 1
AS
BEGIN
    SET NOCOUNT ON;

    WITH DocumentTypeOptions AS
    (
        SELECT
            CAST(NULL AS int) AS DocumentTypeId,
            CAST(N'All document types' AS nvarchar(100)) AS DocumentTypeName,
            CAST(N'' AS nvarchar(30)) AS DocumentTypeCode,
            CAST(0 AS int) AS SortOrder
        WHERE @IncludeAllOption = 1

        UNION ALL

        SELECT
            dt.DocumentTypeId,
            dt.DocumentTypeName,
            dt.DocumentTypeCode,
            ROW_NUMBER() OVER (ORDER BY dt.DocumentTypeName, dt.DocumentTypeCode) AS SortOrder
        FROM dbo.DocumentType AS dt
        WHERE @IncludeInactive = 1
           OR dt.IsActive = 1
    )
    SELECT
        DocumentTypeId AS ParameterValue,
        CASE
            WHEN DocumentTypeCode = N'' THEN DocumentTypeName
            ELSE CONCAT(DocumentTypeName, N' (', DocumentTypeCode, N')')
        END AS ParameterLabel,
        SortOrder
    FROM DocumentTypeOptions
    ORDER BY
        SortOrder,
        ParameterLabel;
END;
GO

SELECT 'Report parameter lookup procedures are ready.' AS Message;
GO

