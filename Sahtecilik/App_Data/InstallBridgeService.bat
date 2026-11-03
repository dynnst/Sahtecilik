@echo off
chcp 65001 >nul
echo ================================================================
echo   EGM PASAPORT VE ADLI BELGE INCELEME SISTEMI
echo   Kurumsal Windows Servisi Kurulumu (GPO / SCCM / Yonetici)
echo ================================================================
echo.

set SCRIPT_DIR=%~dp0
set TARGET_DIR=%ProgramFiles%\EgmReaderBridge
set SERVICE_NAME=EgmReaderBridge

echo [1/5] Yonetici yetkileri kontrol ediliyor...
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Bu script Yonetici (Administrator) olarak calistirilmalidir.
    echo Sag tiklayip "Yonetici olarak calistir" seciniz.
    pause
    exit /b 1
)

echo [2/5] Eski servis ve calisan ornekler durduruluyor...
sc stop %SERVICE_NAME% >nul 2>&1
taskkill /F /IM EgmReaderBridge.exe >nul 2>&1
timeout /t 1 >nul

echo [3/5] Program Files dizinine dosyalar kopyalaniyor...
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"
copy /Y "%SCRIPT_DIR%EgmReaderBridge.exe" "%TARGET_DIR%\" >nul
copy /Y "%SCRIPT_DIR%Kopru_Arka_Planda_Baslat.vbs" "%TARGET_DIR%\" >nul

echo [4/5] Windows Servisi (EgmReaderBridge) olusturuluyor ve baslatiliyor...
sc delete %SERVICE_NAME% >nul 2>&1
sc create %SERVICE_NAME% binPath= "\"%TARGET_DIR%\EgmReaderBridge.exe\"" start= auto DisplayName= "EGM Optik Okuyucu Donanim Servisi"
sc description %SERVICE_NAME% "EGM Adli Belge ve Pasaport Inceleme Sistemi Masaustu Optik Okuyucu (3M/Regula/Desko) Entegrasyon Servisi"
sc start %SERVICE_NAME% >nul 2>&1

echo [5/5] Yerel guvenlik duvari (Port 41102) kurali tanimlaniyor...
netsh advfirewall firewall delete rule name="EGM Optik Okuyucu Koprusu" >nul 2>&1
netsh advfirewall firewall add rule name="EGM Optik Okuyucu Koprusu" dir=in action=allow protocol=TCP localport=41102 >nul 2>&1

echo.
echo ================================================================
echo  [TAMAMLANDI] EGM Optik Okuyucu Servisi basariyla kuruldu!
echo  Artik bu bilgisayara baglanan polis memurlari herhangi bir
echo  ek islem yapmadan web sayfasindan tek tikla 3M, Regula veya Desko
echo  cihazlarini kullanabilirler.
echo ================================================================
timeout /t 3
exit /b 0
