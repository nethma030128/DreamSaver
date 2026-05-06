@echo off
REM Comprehensive Installation and Troubleshooting Script
REM Personal Finance Management App

setlocal enabledelayedexpansion
cls

title Personal Finance App - Installation & Run Script

set APK_PATH=E:\HDSE25.1F\Mobile\Personal-finance-management-app\app\build\outputs\apk\debug\app-debug.apk
set PACKAGE=com.team.financeapp
set MAIN_ACTIVITY=.HomeActivity
set HOME_ACTIVITY=.HomeActivity

echo.
echo ================================================================
echo     PERSONAL FINANCE MANAGEMENT APP - MOBILE INSTALLATION
echo ================================================================
echo.

REM Step 1: Check if APK exists
echo [STEP 1] Checking APK file...
if not exist "%APK_PATH%" (
    echo [ERROR] APK not found at: %APK_PATH%
    echo [INFO] Building APK...
    cd /d E:\HDSE25.1F\Mobile\Personal-finance-management-app
    call gradlew.bat assembleDebug
    if !ERRORLEVEL! NEQ 0 (
        echo [ERROR] Build failed!
        pause
        exit /b 1
    )
    echo [OK] APK built successfully
) else (
    echo [OK] APK found
)

echo.

REM Step 2: Check ADB availability
echo [STEP 2] Checking ADB connection...
adb version > nul 2>&1
if !ERRORLEVEL! NEQ 0 (
    echo [ERROR] ADB not found in PATH
    echo [INFO] Please add Android SDK platform-tools to your PATH
    pause
    exit /b 1
)
echo [OK] ADB found

echo.

REM Step 3: List connected devices
echo [STEP 3] Checking connected devices...
for /f "tokens=1" %%A in ('adb devices ^| findstr "device$"') do (
    if not "%%A"=="List" (
        set DEVICE=%%A
        echo [OK] Found device: !DEVICE!
    )
)

if not defined DEVICE (
    echo [ERROR] No Android device connected via ADB
    echo [INFO] Please ensure:
    echo   - Your device is connected via USB
    echo   - USB debugging is enabled on your device
    echo   - You've authorized this computer on your device
    pause
    exit /b 1
)

echo.

REM Step 4: Uninstall previous version (optional)
echo [STEP 4] Checking for previous installation...
adb shell pm list packages | findstr "%PACKAGE%" > nul 2>&1
if !ERRORLEVEL! EQU 0 (
    echo [OK] Found previous installation
    echo [INFO] Uninstalling previous version...
    adb uninstall %PACKAGE% > nul 2>&1
    timeout /t 2 > nul
)

echo.

REM Step 5: Install the APK
echo [STEP 5] Installing APK...
echo [INFO] APK Path: %APK_PATH%
echo [INFO] Package: %PACKAGE%
adb install "%APK_PATH%"

if !ERRORLEVEL! NEQ 0 (
    echo [ERROR] Installation failed!
    echo [INFO] Trying with reinstall flag...
    adb install -r "%APK_PATH%"
    if !ERRORLEVEL! NEQ 0 (
        echo [FATAL] Installation failed twice!
        pause
        exit /b 1
    )
)
echo [OK] Installation successful!

echo.

REM Step 6: Launch the app
echo [STEP 6] Launching application...
timeout /t 2 > nul
adb shell am start -n "%PACKAGE%/%MAIN_ACTIVITY%"

if !ERRORLEVEL! EQU 0 (
    echo [OK] App launched successfully!
) else (
    echo [WARNING] Could not launch with MainActivity, trying HomeActivity...
    adb shell am start -n "%PACKAGE%/%HOME_ACTIVITY%"
)

echo.
echo ================================================================
echo [SUCCESS] Installation and Launch Complete!
echo ================================================================
echo.
echo [INFO] The app should now be running on your device.
echo [INFO] If not, check your device screen for any prompts.
echo.
pause

