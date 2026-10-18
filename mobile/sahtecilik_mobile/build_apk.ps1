$ErrorActionPreference = "Stop"

$env:JAVA_HOME = "C:\Users\fb\source\repos\CEZAM\.tools\jdk17\jdk-17.0.19+10"
$env:ANDROID_HOME = "C:\Users\fb\source\repos\CEZAM\.tools\android-sdk"
$env:PATH = "$env:JAVA_HOME\bin;" + $env:PATH

Write-Host "Starting Flutter APK Build..."
Write-Host "JAVA_HOME: $env:JAVA_HOME"
Write-Host "ANDROID_HOME: $env:ANDROID_HOME"

& "C:\Users\fb\source\repos\CEZAM\.tools\flutter\bin\flutter.bat" build apk --release

$outputApk = "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $outputApk) {
    Write-Host "APK Built Successfully: $outputApk"
} else {
    Write-Host "APK file not found at expected location."
}
