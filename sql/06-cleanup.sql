/*
    Drops the public-safe reporting portfolio sample database.
*/

USE master;
GO

IF DB_ID(N'ReportingPortfolioSample') IS NOT NULL
BEGIN
    ALTER DATABASE ReportingPortfolioSample SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ReportingPortfolioSample;
END;
GO

SELECT 'Cleanup complete.' AS Message;
GO

