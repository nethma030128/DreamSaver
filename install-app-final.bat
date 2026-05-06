@echo off
REM Simple script to install and run the Personal Finance App on Android phone

setlocal enabledelayedexpansion

echo ========================================
echo Mobile Phone App Installer
echo ========================================

REM Find ADB
set ADB=
if exist "C:\Program Files\Android\Android Studio\platform-tools\adb.exe" (
    set ADB=C:\Program Files\Android\Android Studio\platform-tools\adb.exe
) else if exist "C:\Users\%USERNAME%\AppData\Local\Android\Sdk\platform-tools\adb.exe" (
    set ADB=C:\Users\%USERNAME%\AppData\Local\Android\Sdk\platform-tools\adb.exe
) else if exist "C:\Android\platform-tools\adb.exe" (
    set ADB=C:\Android\platform-tools\adb.exe
)

if "!ADB!"=="" (
    echo [-] ADB not found!
    echo Please download and install Android SDK Platform Tools
    echo https://developer.android.com/tools/releases/platform-tools
    pause
    exit /b 1
)

echo [+] Found adb at: !ADB!

REM Step 1: Check for connected devices
echo.
echo [1/4] Checking for connected devices...
"!ADB!" devices

REM Step 2: Check APK exists
echo.
echo [2/4] Checking for APK file...
if not exist "app\build\outputs\apk\debug\app-debug.apk" (
    echo [-] APK not found!
    echo Please build the project first:
    echo   .\gradlew.bat assembleDebug
    pause
    exit /b 1
)
echo [+] APK found: app\build\outputs\apk\debug\app-debug.apk

REM Step 3: Install APK
echo.
echo [3/4] Installing app on device...
"!ADB!" install -r "app\build\outputs\apk\debug\app-debug.apk"

if errorlevel 1 (
    echo [-] Installation failed!
    pause
    exit /b 1
)
echo [+] Installation successful!

REM Step 4: Launch app
echo.
echo [4/4] Launching app...
"!ADB!" shell am start -n com.team.financeapp/.HomeActivity

echo.
echo ========================================
echo [+] App installed and launched!
echo ========================================
echo.
echo The app should now be running on your phone.
pause

