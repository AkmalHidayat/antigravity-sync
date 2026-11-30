# Translation workflow: chapter continuity, no guessing

## Contents
1. Data format (source of truth)
2. Session start ritual
3. Per-chapter protocol
4. Ambiguity ladder (what to do when unsure)
5. Continuity rules
6. Lookahead and retro-fix passes
7. Dialogue specifics
8. UI specifics
9. Review status

## 1. Data format
Keep one source-of-truth file with context per entry; generate the flat runtime dictionary from it (`scripts/check_translations.py --export`).

```json
{
  "bible_version": 3,
  "entries": [
    {
      "key": "ch02.npc.old_man.greet",
      "en": "You look lost, traveler.",
      "id": "Kamu kelihatan tersesat, Pengelana.",
      "chapter": "ch02",
      "scene": "village_gate",
      "speaker": "old_man",
      "listener": "player",
      "kind": "dialogue",
      "max_len": 80,
      "status": "reviewed",
      "note": ""
    }
  ]
}
```
Why metadata: the same English text ("Back", "Run", "Light") can need different Indonesian by context. Without `kind`, `speaker`, and `scene`, collisions are invisible.

## 2. Session start ritual
Before translating anything, in every new session or chapter:
1. Read `game_bible.md` (identity, tone, characters, future-knowledge notes).
2. Read `glossary.csv` (locked terms and voices).
3. Read the last 20 entries of `decisions_log.md`.
4. Read the last 10 to 20 translated lines of the previous scene for voice continuity.
5. State to the user in two lines which chapter is next and what constraints apply.

## 3. Per-chapter protocol
1. **Scope**: list the strings of the chapter grouped by scene, in play order, not file order.
2. **Pre-scan**: new names, new terms, new speakers, jokes, references. Add proposed glossary rows; ask the user about the uncertain ones in one batch.
3. **Translate by scene**: read the whole scene first, then translate. Never translate dialogue line by line without the surrounding lines.
4. **Apply voices**: each speaker uses their pronouns, register, and tics from the bible.
5. **Self-check against the bible**: contradictions with future knowledge, glossary violations, tone drift.
6. **Run the check script**.
7. **Log decisions** and update the bible if something new was learned.
8. **Handoff note**: what is `draft`, what is `needs_context`, what the next chapter must keep.

## 4. Ambiguity ladder
Use the first rung that works; never skip to inventing.

1. **Context resolves it**: bible, neighbors, speaker, scene. Use it.
2. **Neutral rendering**: choose wording that stays valid whichever meaning is true (e.g. "dia" instead of a gendered or status-marked address; keep a name untranslated).
3. **Preserve the ambiguity**: if the source is deliberately vague, stay vague.
4. **Flag**: set `status: "needs_context"`, add a `note` with the question and the two candidate readings. Use the neutral rendering as a placeholder.
5. **Ask the user** in a batch (up to about 10 questions at a time, each with the line, the options, and the effect of each).

Forbidden: making up a character's gender, relationship, backstory, a pun explanation, a place name, or an item's function to make a sentence read nicely.

## 5. Continuity rules
- **Glossary wins**: if a locked term appears in the English, its Indonesian form appears in the translation (inflection allowed). The check script enforces this.
- **Names**: same spelling everywhere. Titles and honorifics follow the voice table.
- **Pronoun arcs**: if a relationship changes (enemies to friends, student to rival), change the pronouns at the story beat, not randomly, and log the beat.
- **Repeated lines and echoes**: lines that repeat or callback later must reuse the same wording so the echo is visible.
- **Running jokes and wordplay**: solve a pun once, record the solution, reuse it. If the pun cannot be carried, record the compensation (e.g. note in log, use a similar joke in the same spot) instead of silently flattening it.
- **Tense and mood**: keep the narration voice stable (e.g. second person "kamu" vs. neutral narration).
- **Numbers, units, dates**: format the Indonesian way (1.000 vs 1,000; comma decimals) only where the engine and font support it, and be consistent.

## 6. Lookahead and retro-fix passes
- **Lookahead**: before finishing chapter N, scan the bible for chapter N+1..end items that touch chapter N strings. Adjust now.
- **Retro-fix**: when a later chapter reveals something that makes an earlier line wrong, do not patch only the new chapter. Search all earlier entries touching that character, term, or line (check script `--search`), fix them, log the change as a `RETRO` decision, and bump affected statuses back to `draft`.
- **Bible version bump**: any change to a locked term, a voice, or the story map increments `bible_version`; the check script lists entries translated under an older version.

## 7. Dialogue specifics
- Keep length similar so text boxes do not overflow; use `max_len` where known.
- Keep interjections and sound words natural in Indonesian ("Hah?", "Wah", "Aduh") only when they match the speaker.
- Do not add explanation that the source does not contain.
- Swearing/mature content: match the source intensity and the user's target rating; do not escalate or sanitize unasked.
- Cultural references: adapt only when the reference would be meaningless AND the bible allows localization; otherwise keep and, if essential, add a short log note.

## 8. UI specifics
- Short, consistent verbs: Main, Lanjut, Kembali, Simpan, Muat, Pengaturan, Keluar.
- Same English word in different roles needs different keys (see "Back" collision in `engine.md`).
- Buttons and tabs have strict width: prefer shorter synonyms over truncation.
- Tooltips and tutorial text use the same term list as the glossary.

## 9. Review status
`draft` (machine or first pass) -> `reviewed` (checked against bible) -> `final` (user approved or in-game verified). Only `final` and `reviewed` ship by default; `draft` ships only if the user chooses so, with the file marked.
