/*
    Creates the public-safe reporting portfolio sample database.
    Database name: ReportingPortfolioSample
*/

IF DB_ID(N'ReportingPortfolioSample') IS NULL
BEGIN
    CREATE DATABASE ReportingPortfolioSample;
END;
GO

USE ReportingPortfolioSample;
GO

SELECT
    DB_NAME() AS CurrentDatabase,
    'Database is ready for the reporting sample.' AS Message;
GO

