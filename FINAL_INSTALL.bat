@echo off
REM Complete Installation and Launch Script
REM Personal Finance Management App

setlocal enabledelayedexpansion

cd /d "E:\HDSE25.1F\Mobile\Personal-finance-management-app"

echo.
echo ========================================
echo Mobile App Installation and Launch
echo ========================================
echo.

REM Find ADB
set ADB=C:\Program Files\Android\Android Studio\platform-tools\adb.exe

if not exist "!ADB!" (
    echo ERROR: ADB not found at !ADB!
    pause
    exit /b 1
)

echo [Step 1] ADB Location: !ADB!

REM Check APK
set APK=app\build\outputs\apk\debug\app-debug.apk
if not exist "!APK!" (
    echo ERROR: APK not found at !APK!
    pause
    exit /b 1
)

echo [Step 2] APK Location: !APK!

REM Get full path
for /f %%i in ('cd') do set CURRENT_DIR=%%i
set FULL_APK=!CURRENT_DIR!\!APK!

echo [Step 3] Full APK Path: !FULL_APK!

REM List connected devices
echo.
echo [Step 4] Connected Devices:
"!ADB!" devices

echo.
echo [Step 5] Uninstalling old version...
"!ADB!" uninstall com.team.financeapp

timeout /t 2 /nobreak

echo.
echo [Step 6] Installing new version...
"!ADB!" install -r "!FULL_APK!"

if errorlevel 1 (
    echo ERROR: Installation failed!
    pause
    exit /b 1
)

echo.
echo [Step 7] Installation successful!

timeout /t 2 /nobreak

echo.
echo [Step 8] Launching app...
"!ADB!" shell am start -n com.team.financeapp/.HomeActivity

echo.
echo ========================================
echo Installation and Launch Complete!
echo ========================================
echo.
echo Check your phone for the app.
echo.

pause

