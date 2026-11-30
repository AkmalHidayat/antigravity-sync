---
name: game-localization-mod
description: Build non-destructive game localization (translation) mods for PC games, especially Unity IL2CPP/Mono (proxy DLL + runtime text hooking), with context-aware, story-consistent translation. Use this skill whenever the user mentions translating a game, a mod bahasa Indonesia / localization mod, game text dumps, string tables, TextMeshPro hooks, proxy DLL loaders, installer/uninstaller .bat for a mod, a mod zip for distribution, or Trakteer-style mod sales, even if they do not say "skill". ALWAYS build or load the Game Bible (genre, tone, characters, story, glossary) before translating a single line, and keep it updated chapter by chapter so early chapters stay consistent with later ones.
---

# Game Localization Modding

Two jobs in one skill:

1. **Translate well**: the translation must fit THIS game (genre, world, characters, story), stay consistent from chapter 1 to the last chapter, and never be made up.
2. **Ship safely**: a non-destructive runtime mod (no game files overwritten, no other mods overwritten) with a correct installer and honest risk notes.

## The one rule that matters most

**No translation work starts before a Game Bible exists.**
A line like "Back", "Spine", "Hunter", "It's you" or "Don't trust him" cannot be translated correctly without knowing the game, who is speaking, to whom, and what happens later. If context is missing, say so, ask, or flag the line. Never guess and move on silently.

## Workflow (follow in order)

| Phase | What | Read |
|---|---|---|
| 0 | **Game Bible intake**: identify game, genre, audience, tone, characters, story, world terms | `references/game-bible.md`, `templates/game_bible.md` |
| 1 | **Dump & triage strings**: group by system (UI, dialogue, items, tutorial, quest, credits) and by chapter/scene | `references/translation-workflow.md` |
| 2 | **Glossary & voice lock**: names, terms, pronouns/register per character | `templates/glossary.csv` |
| 3 | **Translate chapter by chapter** with the continuity protocol | `references/translation-workflow.md`, `references/tone-guide.md` |
| 4 | **Check**: run `scripts/check_translations.py` | `scripts/check_translations.py` |
| 5 | **Engine**: hooks, matching tiers, dynamic strings | `references/engine.md` |
| 6 | **Installer**: safe multi-loader install/uninstall | `references/installer.md`, `installer/` |
| 7 | **Package & risks**: versioned zip, anti-cheat, AV, license, creator platform | `references/distribution-and-risk.md` |

Read only the reference needed for the current phase. If the user only wants one phase (e.g. just the installer), jump there, but still ask for the game's name and genre if translation text is involved.

## Phase 0 summary: getting game context

Order of sources, best first:
1. The user: ask for the game name, version, genre, platform, target audience, and whether the mod is for fans, kids, or a general audience.
2. Files the user provides: string dumps, localization tables, wiki exports, story notes, screenshots, chapter lists.
3. Web search (if available) for official synopsis, wiki, character list, and existing official translations in other languages. Treat the web as a hint, mark it `source: web`, and let the user's knowledge override it.
4. The strings themselves: names, repeated terms, speaker tags, and chapter prefixes in keys (`ch02_`, `npc_`, `quest_`) reveal structure.

Output of phase 0 is `game_bible.md` (use the template). Show the user a short summary and get a "yes, this is right" before translating at scale. A wrong bible poisons everything after it.

## Translation principles (short form)

- **Fit the game**: a horror game, a cozy farming sim, a competitive shooter, a kids' party game, and a historical RPG each need a different register. The bible's `Tone & Register` section decides, not personal taste.
- **Consistency is locked, not remembered**: every name, term, and recurring phrase goes into the glossary the first time it appears. Later chapters must use the glossary entry. Changing a locked term requires a logged decision (see below).
- **Use future knowledge to protect early chapters**: if the bible says a character is revealed to be a traitor in chapter 9, early lines must not contradict it. Indonesian helps (no grammatical gender: "dia"), but pronouns, honorifics, and words like "teman/sahabat/rekan" carry relationship signals. Choose them with the full arc in mind.
- **Never spoil in the other direction**: do not insert knowledge the player does not have yet. Keep the hint at the same level of ambiguity as the source.
- **Do not invent**: no invented lore, names, jokes, gender, relationships, or meanings. When unsure, use the ambiguity ladder in `references/translation-workflow.md` (neutral rendering, `needs_context` flag, ask).
- **Anti-cringe**: natural Indonesian, no forced slang, no literal idioms. Details in `references/tone-guide.md`.
- **Keep the source safe**: placeholders (`{0}`, `%s`, `{playerCount}`), rich-text tags, and line breaks must survive exactly.

## Decision log (continuity memory)

Maintain `decisions_log.md` next to the bible. Whenever a non-obvious choice is made (a name left untranslated, a pronoun fixed for a character, a pun solved a certain way, a term renamed), log: date, chapter, string key, decision, reason, and what later chapters must follow. At the start of every chapter or session, **re-read the bible, the glossary, and the last entries of the decision log** before translating. If the session has no memory of earlier work, these three files ARE the memory.

## Honest limits to state to the user

- "100% coverage" is never promised. Dynamic strings, images with baked-in text, video subtitles, and text set outside the hooked functions need separate handling.
- The mod is not guaranteed safe for online games with anti-cheat. See `references/distribution-and-risk.md`.
- The `risk` of this technique is **medium** (it is DLL proxy loading), not "safe".
- Machine-assisted translation must be reviewed. Mark lines `draft`, `reviewed`, or `final`.

## Placeholders in templates

Files under `installer/` and `templates/` use `{{GAME_NAME}}`, `{{MOD_FOLDER}}`, `{{GAME_EXE}}`, `{{GAME_VERSION}}`. Replace them for the target game. Never leave another game's name hard-coded.

## Deliverables checklist

- [ ] `game_bible.md` confirmed by the user
- [ ] `glossary.csv` with locked terms and per-character voice
- [ ] `translations/id.json` (source of truth with metadata) and generated runtime dictionary
- [ ] `decisions_log.md`
- [ ] Check script passes (placeholders, tags, glossary, collisions)
- [ ] Installer and uninstaller tested on: clean install, existing other mod, reinstall, uninstall
- [ ] Versioned zip and a short install guide
