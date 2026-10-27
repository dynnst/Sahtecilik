# Sahtecilik Mobile - Automated APK Release Build Script
$ErrorActionPreference = "Stop"

# 1. Environment Path Resolution
$knownJavaHomes = @(
    "C:\Users\fb\source\repos\CEZAM\.tools\jdk17\jdk-17.0.19+10",
    "C:\Program Files\Java\jdk-17",
    "C:\Program Files\Android\Android Studio\jbr"
)
foreach ($jh in $knownJavaHomes) {
    if (Test-Path $jh) {
        $env:JAVA_HOME = $jh
        $env:PATH = "$env:JAVA_HOME\bin;" + $env:PATH
        break
    }
}

$knownAndroidHomes = @(
    "C:\Users\fb\source\repos\CEZAM\.tools\android-sdk",
    "$env:LOCALAPPDATA\Android\Sdk",
    "C:\Android\Sdk"
)
foreach ($ah in $knownAndroidHomes) {
    if (Test-Path $ah) {
        $env:ANDROID_HOME = $ah
        break
    }
}

# 2. Flutter Binary Resolution
$flutterBin = "flutter"
$knownFlutterPaths = @(
    "C:\Users\fb\source\repos\CEZAM\.tools\flutter\bin\flutter.bat",
    "C:\flutter\bin\flutter.bat",
    "C:\src\flutter\bin\flutter.bat",
    "$env:USERPROFILE\flutter\bin\flutter.bat"
)
foreach ($fp in $knownFlutterPaths) {
    if (Test-Path $fp) {
        $flutterBin = $fp
        break
    }
}

Write-Host "=== Pasaport & Belge İnceleme Mobil APK Build ===" -ForegroundColor Cyan
Write-Host "JAVA_HOME:    $env:JAVA_HOME"
Write-Host "ANDROID_HOME: $env:ANDROID_HOME"
Write-Host "Flutter Exec: $flutterBin"
Write-Host "==============================================="

# 3. Clean & Build
try {
    & $flutterBin clean
    & $flutterBin pub get
    & $flutterBin build apk --release

    $outputApk = "build\app\outputs\flutter-apk\app-release.apk"
    if (Test-Path $outputApk) {
        $sizeMb = [math]::Round(((Get-Item $outputApk).Length / 1MB), 2)
        Write-Host "APK Başarıyla Derlendi: $outputApk ($sizeMb MB)" -ForegroundColor Green
    } else {
        Write-Warning "APK dosyası beklenen konumda bulunamadı."
    }
} catch {
    Write-Error "Derleme sırasında hata oluştu: $_"
}
