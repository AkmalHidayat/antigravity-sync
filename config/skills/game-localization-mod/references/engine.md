# Engine: runtime hooking and matching

## Contents
1. Architecture
2. IL2CPP resolution
3. Hook points
4. Hook template (with re-entrancy guard and cache)
5. Matching tiers
6. Dynamic strings
7. Rich-text handling
8. Key context and the "Back" collision
9. Toggle and reload
10. Known limits

## 1. Architecture
Never modify game binaries or asset bundles. A proxy DLL placed beside the game exe is loaded instead of the system one, forwards every export to the real DLL in System32, and starts the mod (hooks + dictionary) on load. Proxy names and conflict handling are in `installer.md`. The proxy must be 64-bit for 64-bit games and must export the full original export table (generate it from the real DLL).

## 2. IL2CPP resolution
Resolve from `GameAssembly.dll` by name, never by hard-coded address:
`il2cpp_domain_get`, `il2cpp_thread_attach`, `il2cpp_domain_get_assemblies`, `il2cpp_assembly_get_image`, `il2cpp_class_from_name`, `il2cpp_class_get_method_from_name`, `il2cpp_string_new_utf16`, `il2cpp_string_chars`, `il2cpp_string_length`, `il2cpp_gchandle_new`, `il2cpp_gchandle_free`.
Wait until `GameAssembly.dll` and the target assemblies are loaded (poll in a worker thread, never in `DllMain`), then attach the thread to the domain before touching managed objects.

## 3. Hook points (hook all that exist; check by name at runtime)
- `TMPro.TMP_Text::set_text`
- `TMPro.TMP_Text::SetText` (all overloads you can find; some games call these, not the setter)
- `UnityEngine.UI.Text::set_text`
- `UnityEngine.Localization.Tables.StringTableEntry::get_Value` and `GetLocalizedString` (here the key is available)
- Game-specific dialogue or subtitle display methods (find them from the dump; they often receive the string before it reaches TMP)
Text baked into textures, Unity `TextMesh`, IMGUI, and video subtitles need other handling or are out of scope. Say so to the user.

## 4. Hook template
```cpp
static thread_local bool t_inHook = false;   // re-entrancy guard

static void hooked_TMP_Text_set_text(Il2CppObject* self, Il2CppString* value, void* method) {
    if (!t_inHook && ModLoader::IsEnabled() && value) {
        t_inHook = true;
        const wchar_t* chars = g_il2cpp_string_chars(value);
        int32_t len = g_il2cpp_string_length(value);
        Il2CppString* replacement = Translator::TranslateToManaged(chars, len); // cached, may be null
        t_inHook = false;
        if (replacement) { orig_TMP_Text_set_text(self, replacement, method); return; }
    }
    orig_TMP_Text_set_text(self, value, method);   // always safe fallback
}
```
Cache: keep `Il2CppString*` results alive with `il2cpp_gchandle_new(obj, false)` (pinned or strong handle), keyed by the input hash, bounded in size (LRU). Never cache pointers without a GC handle: the managed GC can free or move them. Skip the cache for fast-changing text (timers, scores) and rely on dynamic patterns instead.

## 5. Matching tiers (cheap first, original on miss)
1. Exact match in a hash map.
2. Newline normalization (`\r\n` and `\n`).
3. Trim leading/trailing whitespace, re-attach it to the output.
4. Dynamic pattern match (section 6).
5. Rich-text aware match (section 7).
6. Case-insensitive fallback (only for entries flagged `ci`, to avoid wrong matches).
7. Miss: return the original string. Optionally log the miss to `untranslated.log` (deduplicated, off by default) so the translator can find uncovered strings.

## 6. Dynamic strings
Strings like `"Score: 1200"`, `"3 players"`, `"Wave 4/10"` never match exactly. Convert source entries with placeholders into a pattern: split on `{0}`, `{1}`, `%d`, `%s`; match prefix and suffix and capture the middle; translate the template and substitute the captured parts. Rules:
- Index patterns by their literal prefix to keep lookup fast.
- Reject ambiguous patterns that match many strings (too short a literal part).
- Captured parts that are themselves translatable (item names) go through the dictionary recursively once.
- Plural-free: Indonesian rarely needs plural forms; keep the template simple.

## 7. Rich-text handling
Tokenize the string into tags (`<b>`, `</b>`, `<color=#fff>`, `<size=80%>`, `<sprite=3>`, `<br>`) and text runs.
1. Try the whole string with tags stripped, mapping the translation back by placing the original opening tags before and closing tags after (works for the common single-wrapper case).
2. If several runs exist (`Hello <b>X</b> world`), translate each run only if the sentence order is preserved; otherwise look for a full-string entry that includes the tags as written.
3. Nested tags: handled by the tokenizer, never by `find('<')`/`rfind('<')` tricks.
4. `<sprite>`, `<link>` and `<br>` tokens are copied through untouched.
Entries that contain tags may be stored with the tags to make matching exact; the check script verifies tag balance and equality of tag sequences.

## 8. Key context and the "Back" collision
In the StringTable hook the key is known; in the TMP `set_text` hook it is not (only the final text). Consequences:
- Flat lookups by English text cannot tell UI "Back" from a character-customization "Back" (the body part).
- Rule: a flat English entry gets the UI meaning (the most frequent one). Context-specific meanings must be reached through the key (StringTable hook) or through the game-specific method that knows the category.
- The check script reports every English text mapped to more than one Indonesian text, with the keys involved, so each collision is resolved consciously.

## 9. Toggle and reload
`config.ini` `Enabled=true/false` is read at start and on a hotkey or file change. Be precise with the user: disabling stops new translations immediately, but text already on screen stays until the game refreshes it (scene change, reopening a menu). A reload hotkey (e.g. F9) re-reads the dictionary without restarting the game, which speeds up translation review.

## 10. Known limits
- Anti-cheat may treat the proxy as injection (see `distribution-and-risk.md`).
- Game updates can rename or inline methods; keep the hook resolver tolerant and log which hooks attached.
- Font coverage: Indonesian uses Latin letters, usually fine; check special punctuation and quotes in the game font.
- Performance target: lookup under about 1 microsecond average for hits; misses must not allocate.
