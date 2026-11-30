# Game Bible: making the AI understand the game

The Game Bible is the single source of truth about the game being localized. Use `templates/game_bible.md`. Keep it factual; mark guesses.

## Contents

1. Identity
2. Audience and tone
3. Characters and voice
4. World and terms
5. Story map by chapter
6. Future-knowledge notes (spoiler-safe use)
7. Open questions
8. How to build it from raw material

## 1. Identity
Game name, developer, version, platform/engine, genre, setting, one-paragraph premise, whether the game has an official translation in any language (use it as a reference for intent, not as a source to copy).

## 2. Audience and tone
- Who plays it: kids, teens, general, hardcore fans.
- Emotional register: cozy, comedic, tense, grim, epic, educational.
- Indonesian register decision: formal (saya/Anda), neutral (aku/kamu), casual (aku/kamu with relaxed particles), slang (gue/lo, only if the source voice is truly slang and the audience expects it). Decide for UI vs. narration vs. each character separately.
- Do/Don't list with examples from this game.

## 3. Characters and voice
One row per speaker: name (and whether it stays untranslated), role, age/background, how they speak, pronoun for self, pronoun for others, forms of address (Kak, Pak, Bu, Tuan, Nona...), verbal tics to preserve, relationship changes over time, and **secrets** (see section 6).

Example row (invented):
| Name | Role | Speech | Self | Address | Notes |
|---|---|---|---|---|---|
| Mira | Rookie ranger | Eager, short sentences | aku | "Kak" to Dan, "kamu" to peers | Turns cold toward Dan after ch.7: decide the register shift at ch.7 and log it |

## 4. World and terms
Factions, places, items, abilities, currencies, UI systems. For each: English, Indonesian decision, status (`locked`, `proposed`), first appearance, and reason. Rules of thumb:
- Proper nouns: keep unless the name is a meaningful word the player is meant to understand (then decide once, log it).
- Invented words: keep and transliterate consistently; never translate the same invented word two ways.
- Common-noun systems (inventory, quest, skill tree): follow the Indonesian gaming convention the audience already uses (Inventaris/Tas, Misi, Pohon Keahlian) and lock it.

## 5. Story map by chapter
Per chapter or act: title, location, who appears, what happens (3 to 6 lines), what the player learns, what is foreshadowed, emotional beat, key terms introduced. If the user gives a walkthrough or wiki, condense it. If the game is long and only part is known, record `known up to: chapter N` and list which chapters are unknown.

## 6. Future-knowledge notes
A short, separate section: reveals, twists, hidden identities, running jokes, items that return, lines that are echoed later, and puns that pay off later. Each item states **which early strings it affects**. Translators use this to avoid contradicting the future, never to leak it.

Example: "Ch.2 'The old man smiles.' echoes ch.11 'The old man never smiled.' Use the same verb root in both so the echo survives."

## 7. Open questions
Anything unknown: names with unclear gender, unclear speaker lines, ambiguous terms. These are asked to the user in batches, not guessed.

## 8. Building it from raw material
1. Cluster string keys by prefix to find systems and chapters.
2. Extract proper nouns: capitalized tokens that repeat, and tokens in speaker-name fields.
3. Extract the most frequent short strings (usually UI) and propose the UI vocabulary.
4. Read 30 to 50 dialogue lines from different chapters to detect voices.
5. Search for official synopsis and character lists if allowed; record sources.
6. Draft the bible, show a summary, ask the user to correct it, then lock it.
7. Bump a `bible_version` every time it changes, and note which translated chapters need re-checking.
