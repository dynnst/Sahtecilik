# Copy APKs to Desktop
$desktop = "C:\Users\fb\Desktop"
$cezamApk = "C:\Users\fb\source\repos\GZPCEZA\Apk\cezam-calculator.apk"
$sahtecilikApk = "C:\Users\fb\source\repos\Sahtecilik\apk\sahtecilik_mobile.apk"
$logoImg = "C:\Users\fb\source\repos\Sahtecilik\mobile\sahtecilik_mobile\assets\img\app_logo.png"

# 1. Direct Desktop Placement
Copy-Item -Path $cezamApk -Destination (Join-Path $desktop "cezam-calculator.apk") -Force
Copy-Item -Path $sahtecilikApk -Destination (Join-Path $desktop "sahtecilik_mobile.apk") -Force

# 2. Organized Folder Placement
$apkFolder = Join-Path $desktop "MOBİL UYGULAMALAR (APK)"
if (-not (Test-Path $apkFolder)) {
    New-Item -ItemType Directory -Path $apkFolder -Force | Out-Null
}

Copy-Item -Path $cezamApk -Destination (Join-Path $apkFolder "cezam-calculator.apk") -Force
Copy-Item -Path $sahtecilikApk -Destination (Join-Path $apkFolder "sahtecilik_mobile.apk") -Force
if (Test-Path $logoImg) {
    Copy-Item -Path $logoImg -Destination (Join-Path $apkFolder "uygulama_ikonu_3d.png") -Force
}

# 3. Create Installation Guide
$guideContent = @"
=============================================================
  POLİS & HUDUT KONTROL MOBİL UYGULAMALARI (ANDROID APK)
=============================================================

Bu klasörde yer alan Android uygulama paketleri (APK):

1. cezam-calculator.apk (~61.4 MB)
   - CEZAM Vize & İkamet İhlali Ceza Hesaplayıcı Mobil Uygulaması
   - EGM Polnet 1:1 uyumlu 180 günlük geriye dönük hesaplama motoru
   - Hava (Uçak), Deniz (Gemi) ve Kara (Taşıt) Hudut Kapıları hızlı seçim desteği
   - %100 Çevrimdışı (İnternetsiz) çalışma modu

2. sahtecilik_mobile.apk (~62.9 MB)
   - Pasaport ve Adli Belge İnceleme Otomasyonu Mobil Uygulaması
   - 5 Katmanlı Spektral İnceleme (VIS, UV, IR, Filigran, Mikro Yazı)
   - ICAO Doc 9303 optik MRZ sağlama algoritması (7-3-1)
   - Doğrudan telefona yerel adli kayıt & PDF tutanak paylaşımı

-------------------------------------------------------------
KURULUM ADIMLARI (ANDROID TELEFON / TABLET):
-------------------------------------------------------------
1. APK dosyasını telefonunuza veya tabletinize aktarın (USB kablo, WhatsApp, Telegram, Google Drive vb.).
2. Telefonda APK dosyasına dokunun.
3. İlk kurulumda 'Bilinmeyen kaynaklardan uygulama yüklemeye izin ver' uyarısı çıkarsa onay verin.
4. 'Yükle' butonuna basarak kurulumu tamamlayın.
5. Uygulamalar internet veya sunucu bağlantısı olmadan doğrudan çalışacaktır.
=============================================================
"@

Set-Content -Path (Join-Path $apkFolder "KURULUM_REHBERİ.txt") -Value $guideContent -Encoding UTF8

Write-Host "APKs and installation guide successfully placed on Desktop!" -ForegroundColor Green
