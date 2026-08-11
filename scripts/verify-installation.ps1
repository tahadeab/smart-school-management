# =====================================================================
# SmartSchool System - Post-Installation Diagnostic & Verification
# =====================================================================

param (
    [string]$InstallPath = "C:\SmartSchool",
    [string]$SqlServerInstance = ".\SQLEXPRESS",
    [string]$DatabaseName = "SmartSchoolDatabase"
)

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "   SmartSchool Installation Verification Tool        " -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Check Application Directory & Files
Write-Host "[1/4] Checking installation directory ..." -ForegroundColor Yellow
if (Test-Path $InstallPath) {
    Write-Host "  [OK] Directory exists: $InstallPath" -ForegroundColor Green
    
    $requiredFiles = @("SmartSchool.exe", "SmartSchool.exe.config", "SmartSchool.ico", "SmartSchool.Data.dll", "SmartSchool.Models.dll")
    foreach ($file in $requiredFiles) {
        $filePath = Join-Path $InstallPath $file
        if (Test-Path $filePath) {
            Write-Host "  [OK] Found core file: $file" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Missing core file: $file" -ForegroundColor Red
        }
    }
} else {
    Write-Host "  [FAIL] Directory does not exist: $InstallPath" -ForegroundColor Red
}

# 2. Check SQL Server Service
Write-Host "[2/4] Checking SQL Server service ..." -ForegroundColor Yellow
$services = Get-Service | Where-Object { $_.Name -match "MSSQL" -and $_.Status -eq "Running" }
if ($services) {
    Write-Host "  [OK] Running SQL Server services:" -ForegroundColor Green
    foreach ($srv in $services) {
        Write-Host "       - $($srv.DisplayName) ($($srv.Name))" -ForegroundColor Gray
    }
} else {
    Write-Host "  [FAIL] No running SQL Server service found!" -ForegroundColor Red
}

# 3. Check Connection String
Write-Host "[3/4] Checking Connection String ..." -ForegroundColor Yellow
$configFile = Join-Path $InstallPath "SmartSchool.exe.config"
if (Test-Path $configFile) {
    $content = Get-Content $configFile -Raw
    if ($content -match 'connectionString="([^"]+)"') {
        Write-Host "  [OK] Connection String found:" -ForegroundColor Green
        Write-Host "       $($Matches[1])" -ForegroundColor Gray
    } else {
        Write-Host "  [FAIL] Connection String not found in config!" -ForegroundColor Red
    }
}

# 4. Check Desktop Shortcut
Write-Host "[4/4] Checking Desktop Shortcut ..." -ForegroundColor Yellow
$desktopShortcut = Join-Path ([Environment]::GetFolderPath("Desktop")) "SmartSchool.lnk"
if (Test-Path $desktopShortcut) {
    Write-Host "  [OK] Desktop shortcut exists." -ForegroundColor Green
} else {
    Write-Host "  [INFO] Desktop shortcut not found." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Verification complete." -ForegroundColor Cyan
