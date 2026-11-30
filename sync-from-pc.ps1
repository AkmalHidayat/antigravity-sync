$ErrorActionPreference = 'Stop'
$geminiDir = Join-Path $env:USERPROFILE '.gemini'
$repoDir = $PSScriptRoot
$repoConfig = Join-Path $repoDir 'config'

if (-not (Test-Path $geminiDir)) {
    throw "Folder .gemini tidak ditemukan di $geminiDir"
}

New-Item -ItemType Directory -Path $repoConfig -Force | Out-Null

# Bersihkan target lama di repo agar sinkronisasi akurat (mirror)
foreach ($sub in @('skills', 'plugins')) {
    $target = Join-Path $repoConfig $sub
    if (Test-Path $target) {
        Remove-Item $target -Recurse -Force
    }
    $source = Join-Path $geminiDir "config\$sub"
    if (Test-Path $source) {
        Copy-Item $source $target -Recurse -Force
    }
}

foreach ($file in @('mcp_config.json', 'config.json')) {
    $src = Join-Path $geminiDir "config\$file"
    if (Test-Path $src) {
        Copy-Item $src (Join-Path $repoConfig $file) -Force
    }
}

foreach ($rootFile in @('GEMINI.md', 'antislop.md')) {
    $src = Join-Path $geminiDir $rootFile
    if (Test-Path $src) {
        Copy-Item $src (Join-Path $repoDir $rootFile) -Force
    }
}

Write-Host "Berhasil menyalin konfigurasi dari $geminiDir ke $repoDir"
