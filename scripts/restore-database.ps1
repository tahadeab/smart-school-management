# =====================================================================
# SmartSchool System - Database Restore Script
# =====================================================================

param (
    [string]$SqlServerInstance = ".\SQLEXPRESS",
    [string]$BakPath = "C:\Temp\SmartSchool_Backup.bak",
    [string]$DatabaseName = "SmartSchoolDatabase"
)

$ErrorActionPreference = "Stop"

Write-Host "Restoring database '$DatabaseName' on instance '$SqlServerInstance'..." -ForegroundColor Cyan

if (-not (Test-Path $BakPath)) {
    Write-Error "Backup file not found at: $BakPath"
    exit 1
}

# Find sqlcmd location
$sqlcmdPath = (Get-Command "sqlcmd" -ErrorAction SilentlyContinue).Source
if (-not $sqlcmdPath) {
    $possiblePaths = @(
        "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\SQLCMD.EXE",
        "C:\Program Files\Microsoft SQL Server\110\Tools\Binn\SQLCMD.EXE",
        "C:\Program Files\Microsoft SQL Server\120\Tools\Binn\SQLCMD.EXE",
        "C:\Program Files\Microsoft SQL Server\130\Tools\Binn\SQLCMD.EXE",
        "C:\Program Files\Microsoft SQL Server\140\Tools\Binn\SQLCMD.EXE",
        "C:\Program Files\Microsoft SQL Server\150\Tools\Binn\SQLCMD.EXE"
    )
    foreach ($path in $possiblePaths) {
        if (Test-Path $path) {
            $sqlcmdPath = $path
            break
        }
    }
}

if (-not $sqlcmdPath) {
    Write-Host "[Warning] sqlcmd not found. Please execute the RESTORE DATABASE script in SSMS manually." -ForegroundColor Yellow
    exit 0
}

$restoreSql = @"
USE [master];
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'$DatabaseName')
    ALTER DATABASE [$DatabaseName] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
RESTORE DATABASE [$DatabaseName]
FROM DISK = N'$BakPath'
WITH FILE = 1, RECOVERY, REPLACE, STATS = 10;
"@

try {
    & $sqlcmdPath -S $SqlServerInstance -E -Q $restoreSql
    Write-Host "Database restored successfully." -ForegroundColor Green
} catch {
    Write-Host "Failed to restore database via sqlcmd: $_" -ForegroundColor Red
}
