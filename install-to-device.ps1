$ErrorActionPreference = 'Stop'
$geminiDir = Join-Path $env:USERPROFILE '.gemini'
$configDir = Join-Path $geminiDir 'config'
$repoDir = $PSScriptRoot
$repoConfig = Join-Path $repoDir 'config'

# 1. Backup konfigurasi lama jika ada
if (Test-Path $configDir) {
    $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backupDir = Join-Path $geminiDir "config-backup-$timestamp"
    Write-Host "Membuat backup konfigurasi lama ke $backupDir ..."
    Copy-Item $configDir $backupDir -Recurse -Force
}

New-Item -ItemType Directory -Path $configDir -Force | Out-Null

# 2. Salin skills, plugins, dan config
foreach ($sub in @('skills', 'plugins')) {
    $src = Join-Path $repoConfig $sub
    $dst = Join-Path $configDir $sub
    if (Test-Path $src) {
        if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
        Copy-Item $src $dst -Recurse -Force
    }
}

foreach ($file in @('mcp_config.json', 'config.json')) {
    $src = Join-Path $repoConfig $file
    if (Test-Path $src) {
        Copy-Item $src (Join-Path $configDir $file) -Force
    }
}

foreach ($rootFile in @('GEMINI.md', 'antislop.md')) {
    $src = Join-Path $repoDir $rootFile
    if (Test-Path $src) {
        Copy-Item $src (Join-Path $geminiDir $rootFile) -Force
    }
}

# 3. Jalankan installer agy-powertools jika tersedia
$powertoolsInstaller = Join-Path $configDir 'plugins\agy-powertools\install.ps1'
if (Test-Path $powertoolsInstaller) {
    Write-Host "Menjalankan installer agy-powertools..."
    & powershell -ExecutionPolicy Bypass -File $powertoolsInstaller
}

Write-Host "Sinkronisasi selesai! Silakan restart Antigravity jika diperlukan."
