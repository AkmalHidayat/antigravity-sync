#!/usr/bin/env python3
"""Check a translation file against glossary and safety rules; optionally export the runtime dictionary.

Usage:
  check_translations.py translations/id.json --glossary glossary.csv [--export runtime_id.json]
  check_translations.py translations/id.json --search "old man"
Exit code 1 if any error is found.
"""
import argparse, csv, json, re, sys
from collections import defaultdict

PLACEHOLDER = re.compile(r"\{[^{}]*\}|%[sdif]|%\d*\$?[sdif]|\$\{[^}]*\}")
TAG = re.compile(r"<[^<>]+>")


def load_entries(path):
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    return data, data["entries"]


def load_glossary(path):
    rows = []
    if not path:
        return rows
    with open(path, encoding="utf-8-sig", newline="") as f:
        for r in csv.DictReader(f):
            if (r.get("status") or "").strip().lower() == "locked" and r.get("en") and r.get("id"):
                rows.append((r["en"].strip(), r["id"].strip()))
    return rows


def tag_sequence(s):
    return [re.sub(r"=.*", "", t.strip("<>/ ")).lower() + ("/" if t.startswith("</") else "") for t in TAG.findall(s)]


def tags_balanced(s):
    stack = []
    for t in TAG.findall(s):
        name = re.sub(r"[=\s].*", "", t.strip("<>").lstrip("/")).lower()
        if name in ("br", "sprite", "space", "nobr", "pos", "line-height", "w", "wait", "waitfor", "speed", "waitadvance", "show", "emote", "forceadvance", "companyname", "anim", "align", "do"):
            continue
        if t.startswith("</"):
            if not stack or stack[-1] != name:
                return False
            stack.pop()
        elif not t.endswith("/>"):
            stack.append(name)
    return not stack


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("translations")
    ap.add_argument("--glossary")
    ap.add_argument("--export")
    ap.add_argument("--search")
    ap.add_argument("--max-ratio", type=float, default=1.6, help="warn if id longer than en by this ratio")
    ap.add_argument("--ship-status", default="reviewed,final", help="statuses included in export")
    a = ap.parse_args()

    data, entries = load_entries(a.translations)

    if a.search:
        q = a.search.lower()
        for e in entries:
            blob = " ".join(str(e.get(k, "")) for k in ("key", "en", "id", "speaker", "listener", "note")).lower()
            if q in blob:
                print(f'{e.get("chapter","?")} | {e.get("key")} | {e.get("en")} -> {e.get("id")} [{e.get("status")}]')
        return 0

    glossary = load_glossary(a.glossary)
    errors, warns = [], []
    by_en = defaultdict(set)
    keys_seen = set()
    bible_v = data.get("bible_version")
    status_count = defaultdict(int)

    for e in entries:
        k, en, idt = e.get("key", "?"), e.get("en", ""), e.get("id", "")
        status = e.get("status", "draft")
        status_count[status] += 1
        if k in keys_seen:
            errors.append(f"{k}: duplicate key")
        keys_seen.add(k)
        if not idt:
            if status != "needs_context":
                warns.append(f"{k}: empty translation")
            continue
        if sorted(PLACEHOLDER.findall(en)) != sorted(PLACEHOLDER.findall(idt)):
            errors.append(f"{k}: placeholders differ: {PLACEHOLDER.findall(en)} vs {PLACEHOLDER.findall(idt)}")
        if tag_sequence(en) != tag_sequence(idt):
            errors.append(f"{k}: rich-text tag sequence differs")
        if tags_balanced(en) and not tags_balanced(idt):
            errors.append(f"{k}: unbalanced tags in translation")
        if en.count("\n") != idt.count("\n"):
            warns.append(f"{k}: newline count differs")
        ml = e.get("max_len")
        if ml and len(idt) > ml:
            errors.append(f"{k}: length {len(idt)} > max_len {ml}")
        elif len(en) >= 8 and len(idt) > len(en) * a.max_ratio:
            warns.append(f"{k}: translation {len(idt)/len(en):.1f}x longer than source (overflow risk)")
        for g_en, g_id in glossary:
            if re.search(r"\b" + re.escape(g_en) + r"\b", en, re.I) and g_id.lower() not in idt.lower():
                if not e.get("glossary_exempt"):
                    warns.append(f"{k}: glossary term '{g_en}' -> '{g_id}' not found")
        by_en[en].add((idt, k))
        if e.get("bible_version") and bible_v and e["bible_version"] < bible_v:
            warns.append(f"{k}: translated under older bible_version {e['bible_version']} (current {bible_v})")

    for en, vals in by_en.items():
        distinct = {v for v, _ in vals}
        if len(distinct) > 1:
            ks = ", ".join(sorted(k for _, k in vals))
            warns.append(f"COLLISION '{en}' has {len(distinct)} translations ({' | '.join(sorted(distinct))}); keys: {ks}")

    print("Status counts:", dict(status_count))
    for w in warns:
        print("WARN ", w)
    for er in errors:
        print("ERROR", er)
    print(f"{len(entries)} entries, {len(errors)} errors, {len(warns)} warnings")

    if a.export:
        ship = {s.strip() for s in a.ship_status.split(",")}
        runtime, skipped = {}, 0
        # UI entries first so the navigation meaning wins flat lookups
        for e in sorted(entries, key=lambda x: 0 if x.get("kind") == "ui" else 1):
            if e.get("status", "draft") in ship and e.get("id"):
                if e["en"] in runtime and runtime[e["en"]] != e["id"]:
                    skipped += 1  # collision: first (UI-priority) entry wins, listed above as COLLISION
                    continue
                runtime[e["en"]] = e["id"]
        with open(a.export, "w", encoding="utf-8", newline="\n") as f:  # UTF-8 without BOM
            json.dump(runtime, f, ensure_ascii=False, indent=1)
        print(f"Exported {len(runtime)} entries to {a.export} ({skipped} collision entries skipped)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
