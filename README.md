# Antigravity Config Sync

Repository untuk menyinkronkan `skills`, `plugins` (termasuk `agy-powertools`, `context-mode`, dan `agy-fast`), `mcp_config.json`, `config.json`, serta aturan global (`GEMINI.md`, `antislop.md`) antar perangkat.

## Cara Pakai di Perangkat Baru (Laptop)

Berikan prompt berikut ke AI Agent di laptop:

```text
Clone repository https://github.com/AkmalHidayat/antigravity-sync.git ke "%USERPROFILE%\.gemini\antigravity\scratch\antigravity-sync" (atau git pull jika sudah ada), lalu jalankan skrip "%USERPROFILE%\.gemini\antigravity\scratch\antigravity-sync\install-to-device.ps1". Setelah selesai, verifikasi jumlah skill di "%USERPROFILE%\.gemini\config\skills", daftar plugin di "%USERPROFILE%\.gemini\config\plugins", dan pastikan agy-powertools, context-mode, serta agy-fast terpasang dengan baik.
```

## Cara Update dari PC Utama

Jalankan di PowerShell pada folder repository ini:

```powershell
.\sync-from-pc.ps1
git add .
git commit -m "chore: sync skills and plugins"
git push
```
