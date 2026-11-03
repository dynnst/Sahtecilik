@echo off
chcp 65001 >nul
echo ================================================================
echo   EGM PASAPORT VE ADLI BELGE INCELEME SISTEMI
echo   Masaustu Optik Okuyucu Koprusu Otomatik Kurulumu
echo ================================================================
echo.

set SCRIPT_DIR=%~dp0
set STARTUP_DIR=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
set SHORTCUT_VBS=%STARTUP_DIR%\EgmReaderBridge.vbs

echo [1/3] Windows Baslangicina arka plan servisi ekleniyor...
(
echo Set WshShell = CreateObject^("WScript.Shell"^)
echo WshShell.Run """" ^& "%SCRIPT_DIR%EgmReaderBridge.exe" ^& """", 0, False
) > "%SHORTCUT_VBS%"

echo [2/3] Mevcut calisan kopru ornekleri yenileniyor...
taskkill /F /IM EgmReaderBridge.exe >nul 2>&1
timeout /t 1 >nul

echo [3/3] Optik okuyucu koprusu sessizce (arka planda) baslatiliyor...
wscript.exe "%SCRIPT_DIR%Kopru_Arka_Planda_Baslat.vbs"

echo.
echo ================================================================
echo  [TAMAMLANDI] Okuyucu koprusu arka planda baslatildi.
echo  Bilgisayar her acildiginda otomatik olarak sessizce calisacaktir.
echo  Artik merkezi sunucuya (76 vb.) baglanip tarama yapabilirsiniz.
echo ================================================================
timeout /t 4
