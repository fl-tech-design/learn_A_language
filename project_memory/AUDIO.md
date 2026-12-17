# Audio

## 1. Service

`lib/services/audio_service.dart` (`class AudioService`, Z. 44) spielt Aussprache
und Beispielsätze über `audioplayers` (`AudioPlayer`, `DeviceFileSource`) direkt
aus dem App-Datenverzeichnis. Die Zielsprache kommt aus dem **Kurs-Kontext**
(`langCode`), nie aus der Muttersprache (Z. 37–39).

Wörterbuch-Cache: `_dictCache` je `lang/category`; der Loader
`FileService.loadLanguageDictFromDir()` kennt die Ablage, der Service bildet
**keine** Dateipfade (Z. 56–63). Nicht installiertes Paket/korrupte Datei →
leeres Dict, also stilles Nichtstun statt Fehler (Z. 82–88).

Tempi: `normalTempo = 0.98`, `slowTempo = 0.65` (Z. 47, 51; Tickets #32/#62).

## 2. Audio-Daten je Kategorie

| Kategorie | Feld | Form | Methoden |
|---|---|---|---|
| Verben | `audio` | Array aus **2** Listen (0 = m, 1 = f), je 6 Einträge in Konjugationsreihenfolge, parallel zu `translations` | `playVerb`/`hasVerbAudio` (`_bothPaths`, Z. 107–119) |
| Verben | `examples_audio` (optional, Ticket #115) | `{male: [pfad…], female: [pfad…]}`, Index = Person 0..5 | `playVerbExampleAudio`/`hasVerbExampleAudio` |
| Adjektive (Ticket #90) | `audio` | Map `{male, female}` (je 1 Pfad) | `playAdjective`/`hasAdjectiveAudio` |
| Adjektive (Ticket #124) | `examples_audio` | `{male: [pfad…], female: [pfad…]}`, Index = `examples`-Index (seit Ticket #140 auch bei fr) | `playAdjectiveExampleAudio`/`hasAdjectiveExampleAudio` (Lemma-Lookup) |
| Nomen/Funktionswörter (Ticket #106) | `audio`, optional `plural_audio`, `examples_audio` | Map bzw. `{male:[…],female:[…]}`; Eintrag über sprachunabhängige `id` | `playNoun`, `playNounPlural`, `playFunction`, `playExampleAudio` … |

Alle Einträge zusammen: Klassenkommentar `audio_service.dart:9–35`.

## 3. Stimmenwahl und Fallback

- Pro Wiedergabe wird die Stimme zufällig gewürfelt (0/1); fehlt die Datei der
  gewürfelten Stimme, wird automatisch die andere genutzt. Fehlen beide, wird
  lautlos nichts getan (Z. 41–43).
- `null`-Pfade/leere Strings bedeuten „keine Datei“ (Z. 103–106).
- **Französisch (Ticket #140, 16.12.2026):** beide Stimmen sind vorhanden –
  weiblich Kokoro `ff_siwis` (SIWIS, CC BY), männlich Piper `fr_FR-upmc-medium`,
  Sprecher „pierre“ (Dataset UPMC, CC BY-SA 4.0). Alle `_m.mp3` (2194 Referenzen,
  2193 Dateien – «les filles» doppelt) wurden mit pierre neu erzeugt; die frühere
  Stimme `fr_FR-tom-medium` (AGPL-Verdacht) ist ersetzt. App-Code und
  Stimmenlogik sind unverändert (weiterhin zwei Stimmen).
- **Griechisch (Ticket #141, 17.12.2026):** alle Audios kommen aus tiny-voca-gr
  (CC BY 4.0) – Wörter/Beispiele mit `F` und `M`, Dialoge Speaker A mit `M`
  (`*_m.mp3`, 200 Dateien) und Speaker B mit `F` (`*_f.mp3`, 113 Dateien). Die
  frühere Speaker-A-Stimme Piper `el_GR-joy-medium` (CC BY-NC 4.0) ist in
  `packs_el` 1.9.0 ersetzt; JSON, Dateinamen und Pfade sind unverändert.

## 4. Pfad-Layout in den Packs

```
audio/<lang>/verbs/<lang>_audio_<verbKey>/audio_<form>_<m|f>.mp3
audio/<lang>/adjectives/<lang>_audio_<lemma>_<m|f>.mp3
audio/<lang>/adjectives/<lang>_audio_<lemma>_ex<N>_<m|f>.mp3
audio/<lang>/nouns|functions/…, audio/<lang>/dialogues/…
```

Beispiel aus dem Code: `audio/de/verbs/de_audio_to_work/audio_ich_arbeite_m.mp3`
(`audio_service.dart:13`). Gespiegelt im Pack-Repo: `packs_de/audio/de/{verbs,
adjectives,nouns,functions,dialogues}` (`packs_de` enthält 4.301 Audiodateien).

Die Pfade stehen **relativ zum App-Datenverzeichnis** in den JSON-Dateien; sie
werden beim Installieren eines Packs mitgeliefert (Ticket #68 – keine
Bundle-Audios mehr, `file_service.dart:268–271`).

## 5. Dialog-Audio

`DialogueTurn.audio` (`lib/models/dialogue_models.dart:36`) verweist je Turn auf
eine Datei; die Dialogansicht spielt sie turn-weise ab (Ticket #134, Commit
`1da8bde`).

## 6. Werkzeuge für Audio-Daten

`tools/generate_audio_entries.py`, `generate_verb_examples_audio.py`,
`generate_adjective_examples_audio.py`, `rename_audio_folders.py`,
`repair_verb_audio_refs.py` erzeugen/reparieren die `audio`-/
`examples_audio`-Blöcke bzw. Ordnernamen in den Pack-Repos (Tickets #115, #119,
#122). Nur ausführen, wenn der Nutzer es freigibt.
Achtung: `generate_audio_entries.py` zeigt noch auf `assets/language_dict` und
`assets/audio` **im App-Repo** – diese Ordner existieren seit Ticket #68 nicht
mehr; das Skript ist für den heutigen Pack-Stand nicht lauffähig (Befund
16.12.2026, Ticket #140).
Audio selbst wird **ausserhalb** der Repos erzeugt:
`~/project_lal_audiocreator` (venv, Piper/Kokoro, `Scripts/generate_*`).
Für Ticket #140 neu: `Scripts/generate_male_audio_fr_pierre.py`
(Piper `fr_FR-upmc`, `speaker_id=1` = pierre, schreibt direkt nach `packs_fr`).
Für Ticket #141 neu: `Scripts/scripts_dialogues/generate_dialogue_audio_el_tinyvoca.py`
(tiny-voca-gr `M` für Speaker A, `F` für Speaker B; liest die Dialog-JSON aus
`packs_el`, schreibt nur MP3, `HF_HUB_OFFLINE=1`, keine Netzanfrage).
