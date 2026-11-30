# Packaging, distribution, and risks

## Package layout
```
{{GAME_NAME}}_Mod_Bahasa_Indonesia_v{{GAME_VERSION}}.zip
 |- install_mod.bat
 |- uninstall_mod.bat
 |- CARA_PASANG_MOD.txt
 |- {{MOD_FOLDER}}/
     |- config.ini            (Enabled=true/false)
     |- loaders/              (winmm.dll, version.dll, winhttp.dll, dinput8.dll)
     |- translations/         (id.json runtime dictionary; keep one format unless a second is required by a tool, and say why)
     |- CHECKSUMS.txt         (SHA-256 of every file in the package)
```
Name the zip with the exact game version it was verified against. State the supported versions in the install guide.

## Risks to tell the user (do not omit)
- **Anti-cheat and online games**: EAC, BattlEye, Vanguard and similar can flag proxy DLLs as injection and ban accounts. Recommend the mod only for offline/single-player or party games without anti-cheat, and tell players to disable it before online play where there is any doubt. Do not claim "safe".
- **Antivirus/SmartScreen**: unsigned `.bat` + DLL downloads are often flagged. Mitigate with open source or at least readable scripts, published checksums, a short explanation of what each file does, and code signing if available.
- **Risk label**: this technique is DLL proxy loading. Use `risk: medium`, not `safe`.
- **Licensing and ToS**: check the game's EULA and modding policy. Distribute only your own translation and tooling, never game assets, extracted game files, or unmodified game text dumps beyond what the policy allows. If the developer has a modding policy or contact, follow it.
- **Game updates**: a patch can break hooks; set expectations and keep a changelog.
- **Support load**: include a one-page troubleshooting list (game does not start, text still English, installer says no free slot, antivirus warning).

## Creator platform (Trakteer.id or similar)
Public description: what the mod covers (honestly, with known gaps), tested game version, screenshots English vs Indonesian, what the installer does and that it never overwrites other mods, the anti-cheat note, and the license/disclaimer.
Supporter-only content: download link, step-by-step install, troubleshooting, and a way to report untranslated text.
If the mod is paid, make clear that the game itself is not included and that supporters need their own legitimate copy.
