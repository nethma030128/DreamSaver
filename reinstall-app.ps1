#!/usr/bin/env powershell

# Find ADB
$ADB = "C:\Program Files\Android\Android Studio\platform-tools\adb.exe"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Reinstalling App on Mobile Phone" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if (-not (Test-Path $ADB)) {
    Write-Host "[-] ADB not found at: $ADB" -ForegroundColor Red
    exit 1
}

Write-Host "[+] Found ADB: $ADB" -ForegroundColor Green

# Step 1: Uninstall existing app
Write-Host "`n[1/3] Uninstalling existing app..." -ForegroundColor Yellow
& $ADB uninstall com.team.financeapp
Start-Sleep -Seconds 2

# Step 2: Install APK
Write-Host "`n[2/3] Installing app from APK..." -ForegroundColor Yellow
$APK = "E:\HDSE25.1F\Mobile\Personal-finance-management-app\app\build\outputs\apk\debug\app-debug.apk"

if (-not (Test-Path $APK)) {
    Write-Host "[-] APK not found at: $APK" -ForegroundColor Red
    exit 1
}

& $ADB install -r $APK

if ($LASTEXITCODE -ne 0) {
    Write-Host "[-] Installation failed!" -ForegroundColor Red
    exit 1
}

Write-Host "[+] Installation successful!" -ForegroundColor Green

# Step 3: Launch app
Write-Host "`n[3/3] Launching app..." -ForegroundColor Yellow
& $ADB shell am start -n com.team.financeapp/.HomeActivity

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "[+] App installed and launched!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

