# Script to install and run the app on mobile device

$apkPath = "E:\HDSE25.1F\Mobile\Personal-finance-management-app\app\build\outputs\apk\debug\app-debug.apk"
$packageName = "com.team.financeapp"
$mainActivity = "com.team.financeapp.MainActivity"

Write-Host "Checking ADB devices..."
$devices = & adb devices | Select-String "device$" | Measure-Object | Select-Object -ExpandProperty Count

if ($devices -eq 0) {
    Write-Host "ERROR: No Android device connected!"
    exit 1
}

Write-Host "Found $devices device(s) connected"

if (-not (Test-Path $apkPath)) {
    Write-Host "ERROR: APK not found at $apkPath"
    exit 1
}

Write-Host "Installing app..."
& adb install -r $apkPath

Write-Host "Launching app..."
& adb shell am start -n "$packageName/$mainActivity"

Write-Host "Done! App should be running on your device."

