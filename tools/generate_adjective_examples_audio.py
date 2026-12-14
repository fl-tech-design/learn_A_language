#!/usr/bin/env python3
"""
generate_adjective_examples_audio.py

Schreibt fuer jede Adjektiv-Sammeldatei der Pack-Repos (<..>/packs_<lang>)
einen `examples_audio`-Block pro Lemma (Ticket #119):

    "examples_audio": {
        "male":   [ "..._ex1_m.mp3", "..._ex2_m.mp3" ],   # Index = examples[]
        "female": [ "..._ex1_f.mp3", "..._ex2_f.mp3" ]
    }

Zuordnung: Der Slug kommt aus dem vorhandenen `audio`-Pfad
(`audio/<lang>/adjectives/<lang>_audio_<slug>_m|f.mp3`) - keine
Transliteration noetig. Fuer Beispielsatz-Index i (0-basiert in `examples`,
1-basiert im Dateinamen) wird `<lang>_audio_<slug>_ex<i+1>_<m|f>.mp3` nur
referenziert, wenn die Datei existiert; sonst "". Hat eine Sprache keine
maennliche Stimme (fr), wird der `male`-Key WEGGELASSEN (wie Nomen/Funktionen,
Ticket #106).

Format: Adjektiv-Dateien nutzen indent=4, UTF-8 (ensure_ascii=False) und
abschliessendes "\\n" (Verb-JSONs: indent=2). Der neue Key steht am Ende des
Eintrags (nach `audio`), wie `examples_audio` in den Verb-Bloecken.

Grundsaetze:
- Round-Trip-Gate: jede Datei muss vor dem Schreiben byte-identisch
  reproduzierbar sein, sonst Abbruch ohne Schreiben (kein Formatrauschen).
- Idempotent; bestehende Bloecke werden nie entfernt, nur ergaenzt.
- Gegenpruefung nach dem Schreiben (nur `examples_audio` geaendert).
- Report je Pack: build/adjective-examples-audio.txt (nur ohne --dry-run).

Aufruf:
    python generate_adjective_examples_audio.py --dry-run
    python generate_adjective_examples_audio.py --lang de --dry-run
    python generate_adjective_examples_audio.py
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PACKS_ROOT = os.path.dirname(PROJECT_ROOT)

LANGS = ("de", "el", "en", "es", "fr", "it", "pt", "ru")

# Adjektiv-Sammeldateien sind mit 4 Leerzeichen eingerueckt (Verb-JSONs: 2).
INDENT = 4

# `.../de_audio_gross_m.mp3` -> `gross`
SLUG_RE = re.compile(r"_audio_(.+)_[mf]\.mp3$")

VOICES = (("male", "m"), ("female", "f"))


def dump_text(data) -> str:
    """Serialisiert exakt im Adjektiv-Pack-Format (indent=4, UTF-8, "\\n")."""
    return json.dumps(data, ensure_ascii=False, indent=INDENT) + "\n"


def load_json(path: str):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def save_json(path: str, data) -> None:
    """Schreibt exakt im bestehenden Adjektiv-Format (indent=4, "\\n")."""
    with open(path, "w", encoding="utf-8") as f:
        f.write(dump_text(data))


def pack_dir(lang: str) -> str:
    return os.path.join(PACKS_ROOT, f"packs_{lang}")


def adjective_file(lang: str) -> str:
    return os.path.join(pack_dir(lang), "language_dict", lang,
                        f"{lang}_adjectives", f"{lang}_adjectives_a1.json")


def slug_of(entry: dict) -> str:
    """Slug aus dem bestehenden `audio`-Pfad (`_audio_<slug>_[mf].mp3`)."""
    audio = entry.get("audio")
    if isinstance(audio, dict):
        for voice, _suffix in VOICES:
            path = audio.get(voice)
            if isinstance(path, str) and path.strip():
                match = SLUG_RE.search(path.strip())
                if match:
                    return match.group(1)
    return ""


def build_block(pack: str, lang: str, entry: dict,
                missing: list[str]) -> dict:
    """`examples_audio`-Block eines Lemmas; Dateien werden geprueft."""
    rows = entry.get("examples")
    examples = rows if isinstance(rows, list) else []
    base = slug_of(entry)
    block: dict[str, list[str]] = {}
    for voice, suffix in VOICES:
        paths: list[str] = []
        for index in range(1, len(examples) + 1):
            rel = (f"audio/{lang}/adjectives/{lang}_audio_{base}"
                   f"_ex{index}_{suffix}.mp3") if base else ""
            if rel and os.path.isfile(os.path.join(pack, rel)):
                paths.append(rel)
            else:
                paths.append("")
                if rel:
                    missing.append(rel)
        if any(paths):
            block[voice] = paths
    return block


def verify_untouched(before: dict, after: dict) -> str:
    """Leerer String = alles ausser `examples_audio` unveraendert."""
    if list(before.keys()) != list(after.keys()):
        return "Lemma-Liste geaendert"
    for key, old in before.items():
        new = after.get(key)
        if not isinstance(old, dict) or not isinstance(new, dict):
            return f"{key}: Eintrag ist kein Objekt"
        old_keys = [k for k in old if k != "examples_audio"]
        new_keys = [k for k in new if k != "examples_audio"]
        if old_keys != new_keys:
            return f"{key}: Feldliste geaendert"
        for field in old_keys:
            if old[field] != new[field]:
                return f"{key}.{field} geaendert"
    return ""


def process_language(lang: str, dry_run: bool = False,
                     verbose: bool = False) -> int:
    pack = pack_dir(lang)
    path = adjective_file(lang)
    if not os.path.isfile(path):
        print(f"[{lang}] Adjektiv-Datei fehlt: {path}", file=sys.stderr)
        return 1

    with open(path, encoding="utf-8") as f:
        original = f.read()

    try:
        data = json.loads(original)
    except ValueError as exc:
        print(f"[{lang}] JSON unlesbar: {exc}", file=sys.stderr)
        return 1

    # Round-Trip-Gate: nur schreiben, wenn die Datei byte-identisch
    # reproduzierbar ist (sonst Formatrauschen im Diff).
    if dump_text(data) != original:
        print(f"[{lang}] ABBRUCH: Datei ist nicht byte-identisch mit "
              f"indent={INDENT} reproduzierbar - nichts geschrieben.",
              file=sys.stderr)
        return 1

    before = json.loads(dump_text(data))  # unabhaengige Kopie
    missing: list[str] = []
    expected: dict[str, dict] = {}
    no_slug: list[str] = []
    kept: list[str] = []
    changed = False

    for lemma, entry in data.items():
        if not isinstance(entry, dict):
            continue
        block = build_block(pack, lang, entry, missing)
        if not block:
            if entry.get("examples_audio"):
                kept.append(lemma)  # nie entfernen
            continue
        if not slug_of(entry):
            no_slug.append(lemma)
        expected[lemma] = block
        if entry.get("examples_audio") != block:
            entry["examples_audio"] = block
            changed = True

    # Fehlende Dateien einer Sprache ohne diese Stimme (fr: male) werden
    # zusammengefasst statt einzeln gelistet.
    voice_available: dict[str, bool] = {}
    for voice, _suffix in VOICES:
        voice_available[voice] = any(
            isinstance(entry.get("audio"), dict)
            and bool(entry["audio"].get(voice))
            for entry in data.values() if isinstance(entry, dict)
        )
    missing_relevant = [
        p for p in missing
        if voice_available["male" if p.endswith("_m.mp3") else "female"]
    ]

    error = verify_untouched(before, data)
    if error:
        print(f"[{lang}] ABBRUCH (Gegenpruefung): {error} - nichts "
              f"geschrieben.", file=sys.stderr)
        return 1

    refs_m = sum(sum(1 for p in b.get("male", []) if p)
                 for b in expected.values())
    refs_f = sum(sum(1 for p in b.get("female", []) if p)
                 for b in expected.values())

    summary = (f"[{lang}] Lemmata {len(data)}, Bloecke {len(expected)}, "
               f"Pfade {refs_m + refs_f} (m {refs_m}/f {refs_f}), "
               f"fehlende Dateien {len(missing_relevant)}, "
               f"ohne Slug {len(no_slug)}, "
               f"geaendert {'ja' if changed else 'nein'}")

    if dry_run:
        print(summary)
        if verbose:
            for line in missing_relevant[:20]:
                print(f"  FEHLT {line}")
            if len(missing_relevant) > 20:
                print(f"  ... {len(missing_relevant) - 20} weitere")
            for lemma in kept:
                print(f"  BEHALTEN (keine Dateien gefunden) {lemma}")
        return 0

    if changed:
        save_json(path, data)
        written = load_json(path)
        if dump_text(written) != dump_text(data):
            print(f"[{lang}] FEHLER: geschriebene Datei weicht ab.",
                  file=sys.stderr)
            return 1
        for lemma, block in expected.items():
            if written.get(lemma, {}).get("examples_audio") != block:
                print(f"[{lang}] FEHLER: examples_audio von '{lemma}' weicht "
                      f"nach dem Schreiben ab.", file=sys.stderr)
                return 1

    lines = [
        "# Adjektiv-Beispielaudio (Ticket #119)",
        "# erzeugt von learn_A_language/tools/"
        "generate_adjective_examples_audio.py",
        f"Sprache: {lang}",
        f"Lemmata: {len(data)}",
        f"Bloecke geschrieben: {len(expected)}",
        f"Referenzen: {refs_m + refs_f} (male {refs_m}, female {refs_f})",
        f"Fehlende Dateien (relevante Stimmen): {len(missing_relevant)}",
        f"Lemmata ohne Slug: {len(no_slug)}",
        f"Aenderung: {'ja' if changed else 'nein'}",
        "",
    ]
    lines += [f"FEHLT {p}" for p in missing_relevant]
    lines += [f"OHNE_SLUG {lemma}" for lemma in no_slug]
    lines += [f"BEHALTEN {lemma}" for lemma in kept]
    out_dir = os.path.join(pack, "build")
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, "adjective-examples-audio.txt"), "w",
              encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

    print(summary + " -> build/adjective-examples-audio.txt")
    if verbose:
        for line in lines[10:]:
            print(line)
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Schreibt examples_audio-REFERENZEN in die Adjektiv-"
                    "Sammeldateien der Pack-Repos (Ticket #119). Es werden "
                    "KEINE Audiodateien erzeugt - nur Pfade auf bereits "
                    "vorhandene <lang>_audio_<slug>_ex<i>_<m|f>.mp3.")
    parser.add_argument("--lang", default=",".join(LANGS),
                        help="kommagetrennte Sprachcodes (Default: alle)")
    parser.add_argument("--dry-run", action="store_true",
                        help="nichts schreiben, Zusammenfassung ausgeben")
    parser.add_argument("--verbose", action="store_true",
                        help="fehlende Dateien und Hinweise ausgeben")
    args = parser.parse_args(argv)

    langs = [x.strip() for x in args.lang.split(",") if x.strip()]
    unknown = [x for x in langs if x not in LANGS]
    if unknown:
        print(f"Unbekannte Sprache(n): {', '.join(unknown)}", file=sys.stderr)
        return 2

    rc = 0
    for lang in langs:
        rc |= process_language(lang, dry_run=args.dry_run,
                               verbose=args.verbose)
    return rc


if __name__ == "__main__":
    sys.exit(main())
