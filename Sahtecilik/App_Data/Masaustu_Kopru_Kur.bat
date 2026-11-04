@echo off
chcp 65001 >nul
echo ================================================================
echo   EGM PASAPORT VE ADLI BELGE INCELEME SISTEMI
echo   Masaustu Optik Okuyucu Koprusu Otomatik Kurulumu
echo ================================================================
echo.

set SCRIPT_DIR=%~dp0
set TARGET_DIR=%LOCALAPPDATA%\EgmReaderBridge
set STARTUP_DIR=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
set SHORTCUT_VBS=%STARTUP_DIR%\EgmReaderBridge.vbs

echo [1/4] Calisan mevcut kopru ve cakisabilecek eski servisler temizleniyor...
taskkill /F /IM EgmReaderBridge.exe >nul 2>&1
taskkill /F /IM OutputWedgeSysTray.exe >nul 2>&1
taskkill /F /IM OutputWedge.exe >nul 2>&1
timeout /t 1 >nul

echo [2/4] Kopru dosyalari yerel sisteme yukleniyor...
if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%"
copy /Y "%SCRIPT_DIR%EgmReaderBridge.exe" "%TARGET_DIR%\" >nul
copy /Y "%SCRIPT_DIR%Kopru_Arka_Planda_Baslat.vbs" "%TARGET_DIR%\" >nul

echo [3/4] Windows Baslangicina ve Web Protokolune otomatik kayit ekleniyor (Yonetici yetkisi gerekmez)...
(
echo Set WshShell = CreateObject^("WScript.Shell"^)
echo WshShell.Run """" ^& "%TARGET_DIR%\Kopru_Arka_Planda_Baslat.vbs" ^& """", 0, False
) > "%SHORTCUT_VBS%"

reg add "HKCU\Software\Classes\egm-reader" /ve /d "URL:EgmReaderBridge Protocol" /f >nul 2>&1
reg add "HKCU\Software\Classes\egm-reader" /v "URL Protocol" /d "" /f >nul 2>&1
reg add "HKCU\Software\Classes\egm-reader\shell\open\command" /ve /d "wscript.exe \"%TARGET_DIR%\Kopru_Arka_Planda_Baslat.vbs\"" /f >nul 2>&1

echo [4/4] Optik okuyucu koprusu sessizce (arka planda) baslatiliyor...
wscript.exe "%TARGET_DIR%\Kopru_Arka_Planda_Baslat.vbs"

echo.
echo ================================================================
echo  [TAMAMLANDI] Okuyucu koprusu basariyla kuruldu ve arka planda baslatildi.
echo  Bilgisayar her acildiginda otomatik olarak sessizce calisacaktir.
echo  Artik merkezi sunucuya (76 vb.) baglanip masanizdaki okuyucuyla
echo  kesintisiz olarak pasaport tarama yapabilirsiniz.
echo ================================================================
timeout /t 4
