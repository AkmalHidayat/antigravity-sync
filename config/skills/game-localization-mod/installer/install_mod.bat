@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title {{GAME_NAME}} - Mod Bahasa Indonesia - Installer

set "GAME_DIR=%~dp0"
set "MOD_FOLDER={{MOD_FOLDER}}"
set "MOD_DIR=%GAME_DIR%%MOD_FOLDER%"
set "LOADER_DIR=%MOD_DIR%\loaders"
set "MANIFEST=%MOD_DIR%\install_manifest.txt"
set "CANDIDATES=winmm.dll version.dll winhttp.dll dinput8.dll"

echo ========================================================
echo   {{GAME_NAME}} - MOD BAHASA INDONESIA - INSTALLER
echo ========================================================
echo.

if not exist "%MOD_DIR%\" (
    echo [ERROR] Folder "%MOD_FOLDER%" tidak ditemukan.
    echo Letakkan installer ini di folder utama game, di sebelah {{GAME_EXE}}.
    pause & exit /b 1
)
if not exist "%GAME_DIR%{{GAME_EXE}}" (
    echo [PERINGATAN] {{GAME_EXE}} tidak ditemukan di folder ini.
    echo Pastikan ini folder utama game sebelum melanjutkan.
    choice /m "Lanjutkan juga"
    if errorlevel 2 exit /b 1
)
if exist "%MANIFEST%" (
    echo Mod sudah terpasang. Jalankan uninstall_mod.bat dulu bila ingin memasang ulang.
    pause & exit /b 0
)

echo [1/3] Memeriksa file proxy yang sudah ada (tidak ada yang akan ditimpa)...
set "SELECTED="
for %%P in (%CANDIDATES%) do (
    if not defined SELECTED (
        if exist "%LOADER_DIR%\%%P" (
            if exist "%GAME_DIR%%%P" (
                echo  - %%P sudah dipakai file lain, dilewati.
            ) else (
                set "SELECTED=%%P"
            )
        )
    )
)

if not defined SELECTED (
    echo.
    echo [BERHENTI] Semua slot proxy sudah dipakai mod lain.
    echo Tidak ada file yang diubah. Hubungi dukungan atau lihat CARA_PASANG_MOD.txt.
    pause & exit /b 2
)

echo.
echo [2/3] Memasang loader: !SELECTED!
copy "%LOADER_DIR%\!SELECTED!" "%GAME_DIR%!SELECTED!" >nul
if errorlevel 1 (
    echo [ERROR] Gagal menyalin file. Jika game ada di Program Files, jalankan sebagai Administrator.
    pause & exit /b 3
)

call :GetHash "%GAME_DIR%!SELECTED!"
> "%MANIFEST%" echo LOADER=!SELECTED!
>> "%MANIFEST%" echo SHA256=!H!

echo.
echo [3/3] Selesai.
echo ========================================================
echo  Mod terpasang. Loader aktif: !SELECTED!
echo  Mod lain tidak diubah. Jalankan game seperti biasa.
echo  Catatan: untuk game online dengan anti-cheat, matikan mod
echo  (Enabled=false di config.ini) atau jalankan uninstall.
echo ========================================================
pause
exit /b 0

:GetHash
set "H="
for /f "skip=1 delims=" %%X in ('certutil -hashfile "%~1" SHA256 ^| findstr /v /c:"CertUtil"') do if not defined H set "H=%%X"
set "H=!H: =!"
exit /b 0
