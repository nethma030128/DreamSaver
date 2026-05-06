@echo off
cd /d E:\HDSE25.1F\Mobile\Personal-finance-management-app

echo Installing app on mobile device...
call gradlew.bat installDebug

if %ERRORLEVEL% EQU 0 (
    echo.
    echo App installed successfully!
    echo Launching app...
    adb shell am start -n "com.team.financeapp/.HomeActivity"
) else (
    echo.
    echo Installation failed!
    pause
)

