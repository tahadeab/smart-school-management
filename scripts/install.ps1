# =====================================================================
# SmartSchool System - Automated Installation Script
# =====================================================================
# Requires Administrator privileges
# Usage: .\install.ps1 [-InstallPath "C:\SmartSchool"] [-SqlServerInstance ".\SQLEXPRESS"]
# =====================================================================

param (
    [string]$InstallPath = "C:\SmartSchool",
    [string]$SqlServerInstance = ".\SQLEXPRESS"
)

$ErrorActionPreference = "Stop"

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "   SmartSchool Management System - Installation   " -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""

# 1) Check Administrator privileges
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "This script must be executed as Administrator! Please re-run PowerShell as Administrator."
    exit 1
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$RootDir   = Split-Path -Parent $ScriptDir

$AppSource = Join-Path $RootDir "01_Application"
$BakSource = Join-Path $RootDir "02_DatabaseBackup\SmartSchoolDatabase_ReadyForSchool.bak"

if (-not (Test-Path $AppSource)) {
    Write-Error "Source application directory not found: $AppSource"
    exit 1
}

# 2) Copy Application Files
Write-Host "[1/5] Copying application files to $InstallPath ..." -ForegroundColor Yellow
if (-not (Test-Path $InstallPath)) {
    New-Item -ItemType Directory -Path $InstallPath -Force | Out-Null
}
robocopy $AppSource $InstallPath /E /R:3 /W:1 /NJH /NJS /NDL | Out-Null
Write-Host "     Application files copied successfully." -ForegroundColor Green

# 3) Copy Database Backup File to Temp
Write-Host "[2/5] Preparing database backup file ..." -ForegroundColor Yellow
$TempDir = "C:\Temp"
if (-not (Test-Path $TempDir)) {
    New-Item -ItemType Directory -Path $TempDir -Force | Out-Null
}
$TempBakPath = Join-Path $TempDir "SmartSchool_Backup.bak"
Copy-Item -LiteralPath $BakSource -Destination $TempBakPath -Force
Write-Host "     Backup file staged at $TempBakPath." -ForegroundColor Green

# 4) Update Connection String
Write-Host "[3/5] Updating connection string in config ..." -ForegroundColor Yellow
$ConfigFile = Join-Path $InstallPath "SmartSchool.exe.config"
if (Test-Path $ConfigFile) {
    $configXml = [xml](Get-Content $ConfigFile)
    $connNode = $configXml.configuration.connectionStrings.add | Where-Object { $_.name -eq "SmartSchoolDbContext" -or $_.name -eq "SmartSchool" -or $_.connectionString -match "SmartSchoolDatabase" }
    if ($connNode) {
        $connNode.connectionString = "Server=$SqlServerInstance;Database=SmartSchoolDatabase;Trusted_Connection=True;TrustServerCertificate=True;Connect Timeout=5;"
        $configXml.Save($ConfigFile)
        Write-Host "     Connection string updated for instance: $SqlServerInstance" -ForegroundColor Green
    } else {
        Write-Host "     [Warning] Connection string node not found in $ConfigFile" -ForegroundColor Yellow
    }
}

# 5) Restore Database
Write-Host "[4/5] Restoring database ..." -ForegroundColor Yellow
$RestoreScript = Join-Path $ScriptDir "restore-database.ps1"
if (Test-Path $RestoreScript) {
    & $RestoreScript -SqlServerInstance $SqlServerInstance -BakPath $TempBakPath
} else {
    Write-Host "     Restoring database using sqlcmd ..." -ForegroundColor Yellow
    $sqlcmd = Get-Command "sqlcmd" -ErrorAction SilentlyContinue
    if ($sqlcmd) {
        $restoreSql = @"
USE [master];
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'SmartSchoolDatabase')
    ALTER DATABASE [SmartSchoolDatabase] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
RESTORE DATABASE [SmartSchoolDatabase]
FROM DISK = N'$TempBakPath'
WITH FILE = 1, RECOVERY, REPLACE, STATS = 10;
"@
        & sqlcmd -S $SqlServerInstance -E -Q $restoreSql
    } else {
        Write-Host "     [Notice] sqlcmd tool not found. Please restore C:\Temp\SmartSchool_Backup.bak manually via SSMS." -ForegroundColor Yellow
    }
}

# 6) Create Desktop Shortcut
Write-Host "[5/5] Creating Desktop Shortcut ..." -ForegroundColor Yellow
try {
    $DesktopPath = [Environment]::GetFolderPath("Desktop")
    $ShortcutPath = Join-Path $DesktopPath "SmartSchool.lnk"
    $ws = New-Object -ComObject WScript.Shell
    $sc = $ws.CreateShortcut($ShortcutPath)
    $sc.TargetPath = Join-Path $InstallPath "SmartSchool.exe"
    $sc.WorkingDirectory = $InstallPath
    $sc.IconLocation = Join-Path $InstallPath "SmartSchool.ico"
    $sc.Description = "SmartSchool Management System"
    $sc.Save()
    Write-Host "     Desktop shortcut created: SmartSchool.lnk" -ForegroundColor Green
} catch {
    Write-Host "     Could not create shortcut: $_" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Green
Write-Host "   Installation Completed Successfully!             " -ForegroundColor Green
Write-Host "   Default Credentials: Admin / admin123            " -ForegroundColor Green
Write-Host "=====================================================" -ForegroundColor Green
