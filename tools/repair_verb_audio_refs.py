#!/usr/bin/env python3
"""
repair_verb_audio_refs.py

Bereinigt die Verb-Audio-Waisen der Pack-Repos (Ticket #122, Folge von #119),
OHNE neue Audiodateien zu erzeugen. Drei Aktionen, streng getrennt:

1. KORREKTUR: Eine Waise passt eindeutig zu einem Slot, der aktuell auf eine
   ANDERE Datei zeigt (Copy-Paste-Fehler, z. B. el `anoixa_f` fehlt in
   `past[0]`, dort steht `anoixan_f`). Der Slot wird auf die vorhandene,
   namensgleiche Datei umgestellt.
2. FUeLLEN: Ein Slot ist leer und die passende Datei existiert (z. B. it
   `to_end/future[0]`, fr `male`-Arrays). Der Pfad wird eingetragen.
3. ENTFERNEN: Die Datei passt zu KEINEM Slot/Satz (veraltet: en `_pl_`,
   alte Personenformen/Zeiten, `ex_*` ohne Satz im JSON). Sie wird geloescht
   (im Git jederzeit wiederherstellbar).

Normalisierung (identisch zu den bestehenden Generatoren):
- de/en: `norm` (generate_audio_entries.py), inkl. EN-Sonderfall Person 4.
- fr: `norm_fr` (Apostroph-Elision, Akzent-Ersetzung) + Zuordnung der alten
  `j_etais_m`-Namen ueber den namensgleichen Slot ohne Unterstriche.
- el/es/it/pt/ru: `slug` (Transliteration/Akzent-Entfernung), wie bei den
  Dateinamen der Beispielsaetze und Konjugationen.

Format: Verb-JSONs sind indent=2 (Round-Trip-Gate vor dem Schreiben).

Aufruf:
    python repair_verb_audio_refs.py --dry-run
    python repair_verb_audio_refs.py --lang fr --dry-run
    python repair_verb_audio_refs.py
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

LANGS = ("de", "el", "en", "es", "fr", "it", "pt", "ru")
TENSES = ("past", "present", "future")
PERSON_COUNT = 6
INDENT = 2  # Verb-JSONs

FR_ACCENT_MAP = {
    "à": "a", "á": "a", "â": "a", "ä": "a", "ã": "a", "å": "a", "ā": "a",
    "è": "e", "é": "e", "ê": "e", "ë": "e", "ē": "e", "ė": "e", "ę": "e",
    "ì": "i", "í": "i", "î": "i", "ï": "i", "ī": "i", "į": "i",
    "ò": "o", "ó": "o", "ô": "o", "ö": "o", "õ": "o", "ō": "o",
    "ù": "u", "ú": "u", "û": "u", "ü": "u", "ū": "u", "ů": "u",
    "ñ": "n", "ç": "c", "ć": "c", "č": "c",
    "ž": "z", "ź": "z", "ż": "z", "š": "s", "ś": "s",
    "ł": "l", "ø": "o", "æ": "ae", "œ": "oe",
}

RU_MAP = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "yo",
    "ж": "zh", "з": "z", "и": "i", "й": "y", "к": "k", "л": "l", "м": "m",
    "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u",
    "ф": "f", "х": "kh", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "shch",
    "ъ": "", "ы": "y", "ь": "", "э": "e", "ю": "yu", "я": "ya",
}
EL_MAP = {
    "α": "a", "β": "v", "γ": "g", "δ": "d", "ε": "e", "ζ": "z", "η": "i",
    "θ": "th", "ι": "i", "κ": "k", "λ": "l", "μ": "m", "ν": "n", "ξ": "x",
    "ο": "o", "π": "p", "ρ": "r", "σ": "s", "ς": "s", "τ": "t", "υ": "y",
    "φ": "f", "χ": "ch", "ψ": "ps", "ω": "o",
}
LATIN_MAP = {
    "ä": "ae", "ö": "oe", "ü": "ue", "ß": "ss",
    "œ": "oe", "æ": "ae", "ø": "o", "ł": "l",
}


def norm(phrase: str) -> str:
    """de/en-Normalisierung (generate_audio_entries.py)."""
    p = phrase.strip().lower()
    out = re.sub(r"[^0-9a-zäöüßéèàç()]+", "_", p)
    return re.sub(r"_+", "_", out).strip("_")


def norm_fr(phrase: str) -> str:
    """fr-Normalisierung: Apostroph-Elision + Akzent-Ersetzung."""
    p = phrase.strip().lower().replace("'", "").replace("\u2019", "")
    p = "".join(FR_ACCENT_MAP.get(ch, ch) for ch in p)
    return re.sub(r"[^0-9a-z]+", "_", p).strip("_")


def _strip_marks(text: str) -> str:
    text = unicodedata.normalize("NFD", text)
    return "".join(c for c in text if unicodedata.category(c) != "Mn")


def slug(text: str, lang: str) -> str:
    """el/es/it/pt/ru-Normalisierung (Transliteration/Akzente)."""
    s = text.strip().lower()
    if lang == "ru":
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


def konj_base(lang: str, phrase: str) -> str:
    if lang == "fr":
        return norm_fr(phrase)
    if lang in ("de", "en"):
        return norm(phrase)
    return slug(phrase, lang)


def dump_text(data) -> str:
    return json.dumps(data, ensure_ascii=False, indent=INDENT) + "\n"


def load_json(path: str):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def save_json(path: str, data) -> None:
    with open(path, "w", encoding="utf-8") as f:
        f.write(dump_text(data))


def pack_dir(lang: str) -> str:
    return os.path.join(PACKS_ROOT, f"packs_{lang}")


def verb_key(name: str, lang: str) -> str:
    prefix = f"{lang}_"
    return name[len(prefix):-5] if name.startswith(prefix) else name[:-5]


def slot_value(data: dict, tense: str, person: int, voice: int):
    td = data.get(tense)
    if not isinstance(td, dict):
        return None
    lists = td.get("audio")
    if not isinstance(lists, list) or len(lists) <= voice:
        return None
    lst = lists[voice]
    if isinstance(lst, list) and person < len(lst):
        return lst[person]
    return None


def slot_set(data: dict, tense: str, person: int, voice: int,
             rel: str) -> None:
    data[tense]["audio"][voice][person] = rel


def index_language(lang: str) -> dict:
    pack = pack_dir(lang)
    vdir = os.path.join(pack, "language_dict", lang, f"{lang}_verbs")
    if not os.path.isdir(vdir):
        return {}

    files = [os.path.join(dp, f) for dp, _, fs in os.walk(vdir)
             for f in fs if f.endswith(".json")]
    paths = {verb_key(os.path.basename(p), lang): p for p in files}
    data = {k: load_json(p) for k, p in paths.items()}

    refs = set()
    for p in files:
        with open(p, encoding="utf-8") as f:
            refs |= set(re.findall(r'"(audio/[^"\\]+)"', f.read()))

    slot = {}
    for key, d in data.items():
        for tense in TENSES:
            td = d.get(tense)
            if not isinstance(td, dict):
                continue
            tr = td.get("translations") or []
            for i in range(PERSON_COUNT):
                phrase = tr[i] if i < len(tr) else ""
                if lang == "en" and i == 4 and len(tr) > 1:
                    phrase = tr[1]
                if not phrase:
                    continue
                base = konj_base(lang, phrase)
                for voice, g in ((0, "m"), (1, "f")):
                    slot.setdefault((key, base, g), []).append(
                        (tense, i, voice))

    exidx = {}
    for key, d in data.items():
        for tense in TENSES:
            td = d.get(tense)
            if not isinstance(td, dict):
                continue
            rows = td.get("examples") or []
            for person, row in enumerate(rows):
                text = row.strip() if isinstance(row, str) else ""
                if text:
                    exidx.setdefault((key, slug(text, lang)), []).append(
                        (tense, person))

    # FR: alte m-Dateinamen (j_etais) ueber den namensgleichen Slot ohne
    # Unterstriche zuordnen (der f-Slot heisst jetais).
    loose = {}
    if lang == "fr":
        for (k, b, g) in slot:
            loose[(k, b.replace("_", ""), g)] = (k, b, g)

    adir = os.path.join(pack, "audio", lang, "verbs")
    orphans = []
    for dp, _, fs in os.walk(adir):
        for f in fs:
            rel = os.path.relpath(os.path.join(dp, f), pack)
            if rel not in refs:
                orphans.append(rel)

    return {"pack": pack, "paths": paths, "data": data, "slot": slot,
            "exidx": exidx, "loose": loose, "orphans": sorted(orphans)}


def classify(lang: str, idx: dict) -> dict:
    plan = {"fix": [], "fill": [], "remove": [], "keep": []}
    for rel in idx["orphans"]:
        name = os.path.basename(rel)
        dirname = os.path.basename(os.path.dirname(rel))
        key = dirname[len(f"{lang}_audio_"):] if dirname.startswith(
            f"{lang}_audio_") else "?"
        if key not in idx["data"]:
            plan["remove"].append(rel)
            continue
        audio_match = re.match(r"^audio_(.+)_([mf])\.mp3$", name)
        example_match = re.match(r"^ex_(.+)_([mf])\.mp3$", name)
        if audio_match:
            base, g = audio_match.group(1), audio_match.group(2)
            cands = idx["slot"].get((key, base, g), [])
            if not cands and lang == "fr":
                hit = idx["loose"].get((key, base.replace("_", ""), g))
                if hit:
                    cands = idx["slot"][hit]
            if not cands:
                plan["remove"].append(rel)
                continue
            tense, person, voice = cands[0]
            val = slot_value(idx["data"][key], tense, person, voice)
            if val == "":
                plan["fill"].append((rel, key, tense, person, voice))
            elif val == rel:
                plan["keep"].append(rel)
            else:
                plan["fix"].append((rel, key, tense, person, voice, val))
        elif example_match:
            base, g = example_match.group(1), example_match.group(2)
            hits = idx["exidx"].get((key, base), [])
            if not hits:
                plan["remove"].append(rel)
                continue
            tense, person = hits[0]
            voice = 0 if g == "m" else 1
            val = slot_value(idx["data"][key], tense, person, voice)
            if val == "":
                plan["fill"].append((rel, key, tense, person, voice))
            else:
                plan["keep"].append(rel)
        else:
            plan["remove"].append(rel)
    return plan


def consistency(data: dict) -> str:
    """6 Personen x 3 Zeiten x 2 Stimmen je Verb (dein Konsistenz-Prinzip)."""
    blocks = trans_ok = slots = m_filled = f_filled = 0
    for _key, d in data.items():
        for tense in TENSES:
            td = d.get(tense)
            if not isinstance(td, dict):
                continue
            blocks += 1
            tr = td.get("translations") or []
            if len(tr) == PERSON_COUNT:
                trans_ok += 1
            for voice in (0, 1):
                lst = (td.get("audio") or [[], []])
                lst = lst[voice] if len(lst) > voice else []
                for i in range(PERSON_COUNT):
                    slots += 1
                    if i < len(lst) and lst[i]:
                        if voice == 0:
                            m_filled += 1
                        else:
                            f_filled += 1
    per_voice = slots // 2
    return (f"Verben {len(data)}, Bloecke {blocks}, translations=6 "
            f"{trans_ok}/{blocks}, audio m {m_filled}/{per_voice}, "
            f"f {f_filled}/{per_voice}")


def process_language(lang: str, dry_run: bool = False,
                     verbose: bool = False) -> int:
    idx = index_language(lang)
    if not idx:
        print(f"[{lang}] kein Pack")
        return 1

    plan = classify(lang, idx)
    if not any(plan.values()):
        print(f"[{lang}] 0 Waisen - nichts zu tun")
        return 0

    touched = ({key for (_rel, key, *_rest) in plan["fill"]}
               | {key for (_rel, key, *_rest) in plan["fix"]})
    for key in sorted(touched):
        path = idx["paths"][key]
        with open(path, encoding="utf-8") as f:
            original = f.read()
        if dump_text(json.loads(original)) != original:
            print(f"[{lang}] ABBRUCH: {path} ist nicht byte-identisch mit "
                  f"indent={INDENT} reproduzierbar - nichts geschrieben.",
                  file=sys.stderr)
            return 1

    for rel, key, tense, person, voice in plan["fill"]:
        slot_set(idx["data"][key], tense, person, voice, rel)
    for rel, key, tense, person, voice, _old in plan["fix"]:
        slot_set(idx["data"][key], tense, person, voice, rel)

    summary = (f"[{lang}] Waisen {len(idx['orphans'])}: Korrekturen "
               f"{len(plan['fix'])}, Fuellen {len(plan['fill'])}, "
               f"Entfernen {len(plan['remove'])}, behalten "
               f"{len(plan['keep'])}")

    if not dry_run:
        for key in sorted(touched):
            save_json(idx["paths"][key], idx["data"][key])
            if load_json(idx["paths"][key]) != idx["data"][key]:
                print(f"[{lang}] FEHLER: {key} weicht nach dem Schreiben ab.",
                      file=sys.stderr)
                return 1
        for rel in plan["remove"]:
            path = os.path.join(idx["pack"], rel)
            if os.path.isfile(path):
                os.remove(path)

    out_dir = os.path.join(idx["pack"], "build")
    os.makedirs(out_dir, exist_ok=True)
    lines = [
        f"# Verb-Audio-Reparatur (Ticket #122) - {lang}",
        "# erzeugt von learn_A_language/tools/repair_verb_audio_refs.py",
        f"Waisen: {len(idx['orphans'])}",
        f"Korrekturen: {len(plan['fix'])}",
        f"Gefuellt: {len(plan['fill'])}",
        f"Entfernt: {len(plan['remove'])}",
        f"Behalten: {len(plan['keep'])}",
        "",
    ]
    lines += [f"FIX {rel} (war {os.path.basename(old)})"
              for rel, _key, _t, _p, _v, old in plan["fix"]]
    lines += [f"FILL {rel}" for rel, _key, _t, _p, _v in plan["fill"]]
    lines += [f"REMOVE {rel}" for rel in plan["remove"]]
    if dry_run:
        lines.insert(0, "# DRY-RUN (keine Aenderung)")
    with open(os.path.join(out_dir, "verb-audio-repair.txt"), "w",
              encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

    print(summary + " -> build/verb-audio-repair.txt")
    if verbose:
        for rel, _key, _t, _p, _v, old in plan["fix"]:
            print(f"  FIX {rel} (war {os.path.basename(old)})")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Repariert Verb-Audio-Waisen der Pack-Repos (Ticket "
                    "#122): eindeutige Slots korrigieren/fuellen, veraltete "
                    "Dateien entfernen. Es werden KEINE Audios erzeugt.")
    parser.add_argument("--lang", default=",".join(LANGS),
                        help="kommagetrennte Sprachcodes (Default: alle)")
    parser.add_argument("--dry-run", action="store_true",
                        help="nichts schreiben/loeschen, Report erzeugen")
    parser.add_argument("--verbose", action="store_true",
                        help="Korrekturen einzeln ausgeben")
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

    if not args.dry_run:
        print("\n=== Konsistenz (6 Personen x 3 Zeiten x 2 Stimmen) ===")
        for lang in langs:
            idx = index_language(lang)
            if idx:
                print(f"[{lang}] {consistency(idx['data'])}")
    return rc


if __name__ == "__main__":
    sys.exit(main())



