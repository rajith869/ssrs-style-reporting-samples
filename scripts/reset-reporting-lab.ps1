param(
    [string]$ServerInstance = "localhost",
    [string]$SqlDirectory = (Join-Path $PSScriptRoot "..\sql"),
    [switch]$Force
)

$ErrorActionPreference = "Stop"

if (-not $Force) {
    throw "This reset drops and recreates the ReportingPortfolioSample database. Re-run with -Force to continue."
}

$sqlcmd = Get-Command sqlcmd -ErrorAction SilentlyContinue
if (-not $sqlcmd) {
    throw "sqlcmd was not found. Install SQL Server command-line tools or run the SQL scripts manually in SSMS or Azure Data Studio."
}

$resolvedSqlDirectory = (Resolve-Path -LiteralPath $SqlDirectory).Path

$scriptOrder = @(
    "06-cleanup.sql",
    "00-create-database.sql",
    "01-create-schema.sql",
    "02-seed-data.sql",
    "03-report-procedures.sql",
    "04-report-parameter-lookups.sql",
    "05-sample-executions.sql"
)

foreach ($scriptName in $scriptOrder) {
    $scriptPath = Join-Path $resolvedSqlDirectory $scriptName
    if (-not (Test-Path -LiteralPath $scriptPath)) {
        throw "Missing SQL script: $scriptPath"
    }

    Write-Host "Running $scriptName on $ServerInstance"
    & $sqlcmd.Source -S $ServerInstance -i $scriptPath -b
    if ($LASTEXITCODE -ne 0) {
        throw "sqlcmd failed for $scriptName with exit code $LASTEXITCODE."
    }
}

Write-Host "Reporting lab has been reset. Database: ReportingPortfolioSample"
