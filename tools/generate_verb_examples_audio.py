#!/usr/bin/env python3
"""
generate_verb_examples_audio.py

Schreibt fuer jede Verb-JSON der Pack-Repos (<..>/packs_<lang>) pro Zeitform
einen `examples_audio`-Block (Ticket #115):

    "examples_audio": {
        "male":   [ "..._m.mp3", ... ],   # Index = Person (0..5)
        "female": [ "..._f.mp3", ... ]
    }

Zuordnung: Satztext -> Dateiname `ex_<normalisiert>_<m|f>.mp3` im Audio-Ordner
des Verbs. Der Ordner wird aus den bestehenden `audio`-Pfaden abgeleitet
(z. B. `audio/de/verbs/de_audio_to_be/`), Fallback
`audio/<lang>/verbs/<lang>_audio_<verbKey>`.

Grundsaetze:
- Es werden NUR tatsaechlich existierende Dateien referenziert (fehlende
  Stimme bleibt "" -> audio_service-Fallback auf die andere Stimme).
- Ist fuer einen Satz im eigenen Ordner keine Datei vorhanden, wird sprachweit
  nach demselben Satztext gesucht (`--alias`, Standard an). Beispiel el:
  to_should nutzt 6 Saetze wortgleich mit to_must -> Alias auf deren Dateien.
- Idempotent: unveraenderte Bloecke werden nicht geschrieben; die Key-Reihenfolge
  der JSON bleibt erhalten (json.dump indent=2, ensure_ascii=False, "\\n").
- Report je Pack: build/verb-examples-audio.txt (fehlend / Alias / Waisen).

Aufruf:
    python generate_verb_examples_audio.py --dry-run
    python generate_verb_examples_audio.py --lang de --dry-run
    python generate_verb_examples_audio.py --lang el
    python generate_verb_examples_audio.py --no-alias
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import unicodedata

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PACKS_ROOT = os.path.dirname(PROJECT_ROOT)
APP_ROOT = PROJECT_ROOT

LANGS = ("de", "el", "en", "es", "fr", "it", "pt", "ru")
TENSES = ("past", "present", "future")
PERSON_COUNT = 6
VOICES = (("male", "m"), ("female", "f"))

# Transliteration RU (aus den realen Dateinamen abgeleitet, z. B.
# "Я был в парке." -> "ya_byl_v_parke").
RU_MAP = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "yo",
    "ж": "zh", "з": "z", "и": "i", "й": "y", "к": "k", "л": "l", "м": "m",
    "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u",
    "ф": "f", "х": "kh", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "shch",
    "ъ": "", "ы": "y", "ь": "", "э": "e", "ю": "yu", "я": "ya",
}

# Transliteration EL (aus den realen Dateinamen abgeleitet, z. B.
# "Έπρεπε να δουλέψω." -> "eprepe_na_doylepso"). Akzente werden vorher
# entfernt (NFC -> NFD -> combining marks weg).
EL_MAP = {
    "α": "a", "β": "v", "γ": "g", "δ": "d", "ε": "e", "ζ": "z", "η": "i",
    "θ": "th", "ι": "i", "κ": "k", "λ": "l", "μ": "m", "ν": "n", "ξ": "x",
    "ο": "o", "π": "p", "ρ": "r", "σ": "s", "ς": "s", "τ": "t", "υ": "y",
    "φ": "f", "χ": "ch", "ψ": "ps", "ω": "o",
}

# Lateinische Sonderzeichen, die in Dateinamen als Buchstabenfolge erscheinen
# (de: müde -> muede; fr: sœur -> soeur; es/pt/it: Akzente werden entfernt).
LATIN_MAP = {
    "ä": "ae", "ö": "oe", "ü": "ue", "ß": "ss",
    "œ": "oe", "æ": "ae", "ø": "o", "ł": "l",
}


def _strip_marks(text: str) -> str:
    """Entfernt kombinierende Akzente (NFD), z. B. é -> e, ή -> η."""
    text = unicodedata.normalize("NFD", text)
    return "".join(c for c in text if unicodedata.category(c) != "Mn")


def slug(text: str, lang: str) -> str:
    """Normalisiert einen Beispielsatz zum Datei-Basisnamen `ex_<slug>`."""
    s = text.strip().lower()
    if lang == "ru":
        # Transliteration VOR der Akzent-Entfernung: ё -> yo (nicht e).
        s = "".join(RU_MAP.get(c, c) for c in s)
        s = _strip_marks(s)
    elif lang == "el":
        s = _strip_marks(s)
        s = "".join(EL_MAP.get(c, c) for c in s)
    else:
        s = "".join(LATIN_MAP.get(c, c) for c in s)
        s = _strip_marks(s)
    s = re.sub(r"[^a-z0-9]+", "_", s)
    return re.sub(r"_+", "_", s).strip("_")


def load_json(path: str):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def save_json(path: str, data) -> None:
    """Schreibt exakt im bestehenden Pack-Format (indent=2, UTF-8, "\\n")."""
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")


def pack_dir(lang: str) -> str:
    return os.path.join(PACKS_ROOT, f"packs_{lang}")


def verb_json_files(lang: str) -> list[str]:
    """Alle Verb-JSONs eines Packs (Einzeldateien in <lang>_verbs*/)."""
    base = os.path.join(pack_dir(lang), "language_dict", lang, f"{lang}_verbs")
    files: list[str] = []
    for root, _dirs, names in os.walk(base):
        for name in sorted(names):
            if not name.endswith(".json"):
                continue
            path = os.path.join(root, name)
            try:
                if "infinitive" in load_json(path):
                    files.append(path)
            except (OSError, ValueError):
                continue
    return sorted(files)


def verb_key_of(path: str, lang: str) -> str:
    """`.../de_to_be.json` -> `to_be`."""
    name = os.path.basename(path)
    prefix = f"{lang}_"
    return name[len(prefix):-5] if name.startswith(prefix) else name[:-5]


def audio_dir_of(block: dict, lang: str, verb_key: str) -> str:
    """Audio-Ordner (relativ zum Pack) aus den bestehenden `audio`-Pfaden."""
    audio = block.get("audio")
    if isinstance(audio, list):
        for voice in audio:
            if isinstance(voice, list):
                for path in voice:
                    if isinstance(path, str) and path.strip():
                        return os.path.dirname(path.strip())
    return f"audio/{lang}/verbs/{lang}_audio_{verb_key}"


def row_text(row) -> str:
    """Erster nicht-leerer Satz einer Personen-Zeile (String oder Liste)."""
    if isinstance(row, str):
        return row.strip()
    if isinstance(row, list):
        for item in row:
            if isinstance(item, str) and item.strip():
                return item.strip()
    return ""


def paths_for(pack: str, rel_dir: str, sentence: str, lang: str) -> tuple[str, str]:
    """(male, female)-Pfade eines Satzes; '' = Datei existiert nicht."""
    base = slug(sentence, lang)
    if not base:
        return ("", "")
    out: list[str] = []
    for _voice, suffix in VOICES:
        rel = f"{rel_dir}/ex_{base}_{suffix}.mp3"
        out.append(rel if os.path.isfile(os.path.join(pack, rel)) else "")
    return (out[0], out[1])


def sentence_entries(data: dict):
    """(tense, person, satz) aller nicht-leeren Beispielsaetze eines Verbs."""
    for tense in TENSES:
        block = data.get(tense)
        if not isinstance(block, dict):
            continue
        rows = block.get("examples")
        if not isinstance(rows, list):
            continue
        for person, row in enumerate(rows):
            text = row_text(row)
            if text:
                yield tense, person, text


def process_language(lang: str, use_alias: bool = True,
                     dry_run: bool = False, verbose: bool = False) -> int:
    pack = pack_dir(lang)
    if not os.path.isdir(pack):
        print(f"[{lang}] Pack-Ordner fehlt: {pack}")
        return 1

    files = verb_json_files(lang)
    if not files:
        print(f"[{lang}] keine Verb-JSONs gefunden.")
        return 1

    data_by_file: dict[str, dict] = {}
    dir_by_file: dict[str, str] = {}
    own: dict[tuple[str, str, int], tuple[str, str]] = {}
    alias_index: dict[str, tuple[str, str, str]] = {}

    # Pass 1: eigene Pfade bestimmen + Alias-Index (Satztext -> Pfade).
    for path in files:
        data = load_json(path)
        data_by_file[path] = data
        verb_key = verb_key_of(path, lang)
        rel_dir = f"audio/{lang}/verbs/{lang}_audio_{verb_key}"
        for tense in TENSES:
            block = data.get(tense)
            if isinstance(block, dict):
                rel_dir = audio_dir_of(block, lang, verb_key)
                break
        dir_by_file[path] = rel_dir
        for tense, person, text in sentence_entries(data):
            paths = paths_for(pack, rel_dir, text, lang)
            own[(path, tense, person)] = paths
            if (paths[0] or paths[1]) and text not in alias_index:
                alias_index[text] = (paths[0], paths[1],
                                     f"{verb_key}/{tense}/{person}")

    used_refs: set[str] = set()
    missing: list[str] = []
    partial: list[str] = []
    alias_hits: list[str] = []
    stats = {"verbs": len(files), "sentences": 0, "both": 0,
             "male_only": 0, "female_only": 0, "none": 0}

    # Pass 2: examples_audio je Zeitform bauen (Index = Person 0..5).
    for path in files:
        data = data_by_file[path]
        verb_key = verb_key_of(path, lang)
        changed = False
        for tense in TENSES:
            block = data.get(tense)
            if not isinstance(block, dict):
                continue
            rows = block.get("examples")
            if not isinstance(rows, list):
                continue
            male: list[str] = []
            female: list[str] = []
            for person in range(PERSON_COUNT):
                text = row_text(rows[person]) if person < len(rows) else ""
                m = f = ""
                if text:
                    stats["sentences"] += 1
                    m, f = own.get((path, tense, person), ("", ""))
                    if not (m or f) and use_alias:
                        alias = alias_index.get(text)
                        if alias:
                            m, f = alias[0], alias[1]
                            if m or f:
                                alias_hits.append(
                                    f"ALIAS {verb_key}/{tense}/{person} -> "
                                    f"{m or f} (Quelle {alias[2]}): \"{text}\"")
                    if m and f:
                        stats["both"] += 1
                    elif m or f:
                        stats["male_only" if m else "female_only"] += 1
                        partial.append(f"EINSEITIG {verb_key}/{tense}/{person} "
                                       f"{'m' if m else 'f'} \"{text}\"")
                    else:
                        stats["none"] += 1
                        missing.append(
                            f"FEHLEND {verb_key}/{tense}/{person} \"{text}\"")
                    used_refs.update(p for p in (m, f) if p)
                male.append(m or "")
                female.append(f or "")

            new_block = ({"male": male, "female": female}
                         if any(male + female) else None)
            old = block.get("examples_audio")
            if new_block is None:
                if old is not None:
                    block.pop("examples_audio", None)
                    changed = True
            elif old != new_block:
                block["examples_audio"] = new_block
                changed = True

        if changed and not dry_run:
            save_json(path, data)

    # Waisen: ex_-Dateien im Verb-Ordner, die keine Referenz haben.
    orphans: list[str] = []
    for rel_dir in sorted(set(dir_by_file.values())):
        full = os.path.join(pack, rel_dir)
        if not os.path.isdir(full):
            continue
        for name in sorted(os.listdir(full)):
            if not name.startswith("ex_") or not name.endswith(".mp3"):
                continue
            rel = f"{rel_dir}/{name}"
            if rel not in used_refs:
                orphans.append(f"WAISE {rel}")

    summary_lines = [
        "# Verb-Beispielaudio (Ticket #115)",
        "# erzeugt von learn_A_language/tools/generate_verb_examples_audio.py",
        f"Sprache: {lang}",
        f"Verben: {stats['verbs']}",
        f"Saetze gesamt: {stats['sentences']}",
        f"referenziert m+f: {stats['both']}",
        f"nur m: {stats['male_only']}, nur f: {stats['female_only']}, "
        f"ohne Datei: {stats['none']}",
        f"Alias-Treffer: {len(alias_hits)}",
        f"Waisen: {len(orphans)}",
        "",
    ]
    detail_lines = missing + partial + alias_hits + orphans
    report = "\n".join(summary_lines + detail_lines) + "\n"

    if dry_run:
        print(report if verbose else "\n".join(summary_lines))
    else:
        out_dir = os.path.join(pack, "build")
        os.makedirs(out_dir, exist_ok=True)
        with open(os.path.join(out_dir, "verb-examples-audio.txt"), "w",
                  encoding="utf-8") as f:
            f.write(report)
        print(f"[{lang}] {stats['sentences']} Saetze, m+f {stats['both']}, "
              f"ohne Datei {stats['none']}, Alias {len(alias_hits)}, "
              f"Waisen {len(orphans)} -> build/verb-examples-audio.txt")
        if verbose:
            print("\n".join(detail_lines))

    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Schreibt examples_audio-REFERENZEN in die Verb-JSONs der "
                    "Pack-Repos (Ticket #115). Es werden KEINE Audiodateien "
                    "erzeugt - nur Pfade auf bereits vorhandene ex_*.mp3.")
    parser.add_argument("--lang", default=",".join(LANGS),
                        help="kommagetrennte Sprachcodes (Default: alle)")
    parser.add_argument("--dry-run", action="store_true",
                        help="nichts schreiben, Report nur ausgeben")
    parser.add_argument("--no-alias", action="store_true",
                        help="kein Alias auf textgleiche Saetze anderer Verben")
    parser.add_argument("--verbose", action="store_true",
                        help="alle FEHLEND/EINSEITIG/ALIAS/WAISE-Zeilen ausgeben")
    args = parser.parse_args(argv)

    langs = [x.strip() for x in args.lang.split(",") if x.strip()]
    unknown = [x for x in langs if x not in LANGS]
    if unknown:
        print(f"Unbekannte Sprache(n): {', '.join(unknown)}", file=sys.stderr)
        return 2

    rc = 0
    for lang in langs:
        rc |= process_language(lang, use_alias=not args.no_alias,
                               dry_run=args.dry_run, verbose=args.verbose)
    return rc


if __name__ == "__main__":
    raise SystemExit(main())

