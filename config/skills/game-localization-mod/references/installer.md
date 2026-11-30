# Installer: safe multi-loader deployment

The earlier version claimed "non-conflicting" but overwrote another mod's `version.dll` when all slots were taken, and its uninstaller deleted files that were not ours. This version never overwrites and never deletes a file it did not install.

## Rules
1. **Never overwrite an existing file** in the game folder.
2. **Never delete a file unless its SHA-256 matches the hash recorded at install time.**
3. If no slot is free, **stop with a clear message**; do not guess.
4. Delayed expansion must be enabled where `!VAR!` is used.
5. Folder names are placeholders (`{{MOD_FOLDER}}`), never another game's name.

## Candidate proxies (in order)
`winmm.dll`, `version.dll`, `winhttp.dll`, `dinput8.dll`. Each candidate needs a matching pre-built proxy in `loaders/` that forwards all exports. More candidates mean fewer "no slot" outcomes. `winhttp.dll` is also used by Doorstop/BepInEx; `version.dll` by some DLSS/utility mods; `dxgi.dll`/`d3d11.dll` are usually graphics tools, so avoid them as ours.

## Files
- `installer/install_mod.bat`
- `installer/uninstall_mod.bat`
Both use `install_manifest.txt` inside the mod folder:
```
LOADER=winmm.dll
SHA256=<hash of the file we copied>
```

## Behavior matrix
| Situation | Install | Uninstall |
|---|---|---|
| Clean game folder | uses `winmm.dll` | removes it (hash matches) |
| `winmm.dll` owned by another mod | uses `version.dll` | removes ours only |
| All candidates taken | stops, explains, changes nothing | n/a |
| Already installed | refuses, tells user to uninstall first | works |
| Our file replaced by another mod | n/a | hash differs, file kept, user told |
| Manifest lost | n/a | does nothing destructive, explains manual removal |

## Optional chain mode (advanced, not in the default scripts)
To coexist when every slot is taken, a proxy can load `<name>_orig.dll` (the other mod's DLL renamed) and call through to it. This requires the proxy to implement that forwarding and the installer to rename someone else's file, which is intrusive. Offer it only as a documented manual procedure with a backup, never as an automatic step.

## Test matrix (run before shipping)
1. Clean install, launch, uninstall.
2. Install with `winmm.dll` already present (create a dummy), verify it is untouched.
3. Install with all four candidates present: must stop without changes.
4. Install twice: second run refuses.
5. Replace our DLL with another file, uninstall: must keep it.
6. Paths with spaces and non-ASCII characters.
7. Game folder without write permission (Program Files): message mentions permissions.
