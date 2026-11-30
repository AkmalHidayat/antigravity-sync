@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title {{GAME_NAME}} - Mod Bahasa Indonesia - Uninstaller

set "GAME_DIR=%~dp0"
set "MOD_DIR=%GAME_DIR%{{MOD_FOLDER}}"
set "MANIFEST=%MOD_DIR%\install_manifest.txt"

echo ========================================================
echo   UNINSTALL MOD BAHASA INDONESIA
echo ========================================================
echo.

if not exist "%MANIFEST%" (
    echo Catatan instalasi tidak ditemukan, jadi tidak ada file yang dihapus.
    echo Jika perlu, hapus manual hanya file proxy yang berasal dari paket mod ini.
    pause & exit /b 1
)

set "LOADER="
set "SAVED="
for /f "usebackq tokens=1,* delims==" %%A in ("%MANIFEST%") do (
    if /i "%%A"=="LOADER" set "LOADER=%%B"
    if /i "%%A"=="SHA256" set "SAVED=%%B"
)

if not defined LOADER (
    echo Catatan instalasi rusak. Tidak ada file yang dihapus.
    pause & exit /b 1
)

if not exist "%GAME_DIR%!LOADER!" (
    echo File !LOADER! sudah tidak ada.
) else (
    call :GetHash "%GAME_DIR%!LOADER!"
    if /i "!H!"=="!SAVED!" (
        del /f /q "%GAME_DIR%!LOADER!"
        echo [OK] Menghapus !LOADER! yang dipasang oleh mod ini.
    ) else (
        echo [DILEWATI] !LOADER! sudah berbeda dari yang dipasang mod ini
        echo (kemungkinan digantikan mod lain). File tidak dihapus.
    )
)

del /f /q "%MANIFEST%"
echo.
echo Selesai. Mod lain tidak diganggu.
pause
exit /b 0

:GetHash
set "H="
for /f "skip=1 delims=" %%X in ('certutil -hashfile "%~1" SHA256 ^| findstr /v /c:"CertUtil"') do if not defined H set "H=%%X"
set "H=!H: =!"
exit /b 0
