@echo off
setlocal enabledelayedexpansion

set APK_PATH=E:\HDSE25.1F\Mobile\Personal-finance-management-app\app\build\outputs\apk\debug\app-debug.apk
set PACKAGE=com.team.financeapp
set ACTIVITY=.HomeActivity

cd /d E:\HDSE25.1F\Mobile\Personal-finance-management-app

echo ============================================
echo Personal Finance App - Mobile Installation
echo ============================================
echo.

if exist "%APK_PATH%" (
    echo [OK] APK found at: %APK_PATH%
    echo.
    echo [*] Checking connected devices...
    adb devices > nul 2>&1

    if !ERRORLEVEL! EQU 0 (
        echo [*] Installing app...
        adb install -r "%APK_PATH%"

        if !ERRORLEVEL! EQU 0 (
            echo [OK] App installed successfully!
            echo.
            echo [*] Launching app...
            adb shell am start -n "%PACKAGE%/%ACTIVITY%"
            echo [OK] App launched!
        ) else (
            echo [ERROR] Installation failed!
        )
    ) else (
        echo [ERROR] ADB not found or device not connected!
    )
) else (
    echo [ERROR] APK not found at: %APK_PATH%
    echo [*] Building the app first...
    call gradlew.bat installDebug
)

echo.
echo Done!
pause

