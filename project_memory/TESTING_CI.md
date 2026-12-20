# Tests, CI und Werkzeuge

## 1. Testsuite

`test/` enthält **65** Testdateien (`flutter test`). Helfer:
`test/helpers/fakes.dart` (Fake-Services inkl. `FakeNetworkStatus`, damit Tests
ohne Dateisystem und ohne Netz laufen).

Schwerpunkte (Dateinamen = Thema):

| Bereich | Beispiele |
|---|---|
| Spiele-Engines | `crossword_engine_test.dart`, `fill_in_engine_test.dart`, `hangman_engine_test.dart`, `game_alphabet_test.dart` |
| Wortschatz/SRS | `vocab_manager_test.dart` (Intervallreihe 1–8 / 16…256 und Deckel, Ticket #170), `vocab_queries_test.dart` (Level wächst über 8, gelernt bleibt fällig), `noun_plural_srs_test.dart` (Plural-Karten, Pass 2 rechnet Level ≥ 8 mit), `non_verb_games_exclusion_test.dart`, `due_word_screen_test.dart` |
| Prüfung | `exam_progress_test.dart` (Zählung inkl. Plural, 100 %-Grenze, Latch überlebt Paket-Update), `exam_builder_test.dart` (Lesen/Grammatik/Wortschatz, 60 %-Grenze, Auswertung inkl. falscher Aufgaben) |
| Screens/Widgets | `category_screen_test.dart`, `dialogue_screen_test.dart`, `learning_screen_test.dart`, `loading_screen_test.dart`, `game_screen_test.dart`, `create_user_dialog_test.dart`, `noun_plural_card_test.dart`, `word_screen_loading_test.dart` |
| Daten/Persistenz | `data_state_test.dart`, `app_data_roundtrip_test.dart`, `file_service_test.dart`, `navigation_state_test.dart`, `user_db_store_test.dart` (SQLite-Roundtrip, Injection-Regressionstest, „nur eine Zeile geändert", Antwort + Streak + Rekord parallel, `insertVocabIfMissing`), `storage_user_manager_test.dart` (Migration, SQLite als Quelle, JSON eingefroren, Notausgang) |
| Sprache/Kurse | `language_registry_test.dart`, `course_language_test.dart`, `course_top_categories_test.dart` |
| Services/Modelle | `audio_service_verb_example_test.dart`, `audio_missing_files_test.dart` (fehlendes Audio-Paket: `has…Audio` false, Wiedergabe still, Ticket #168), `dialogue_service_test.dart`, `dialogue_models_test.dart`, `grammar_test.dart`, `dict_parser_nouns_functions_test.dart`, `network_status_test.dart`, `pack_manager_test.dart` (inkl. Gruppe „Text- und Audio-Paket getrennt“, Ticket #168), `pack_paths_test.dart` (`audioPackId`, `parsePackId`, Text-only für `parseCoursePackId`) |

Tests nutzen `baseDirOverride` in `FileServiceImpl` (`file_service.dart:132–135`)
und injizierbare Asset-Loader, damit kein echtes App-Verzeichnis nötig ist.

## 2. CI (`.github/workflows/ci.yml`)

Trigger: Push auf `main` und jeder Pull Request. Flutter überall auf
**3.47.9** gepinnt.

| Job | Inhalt |
|---|---|
| `test` | `flutter pub get` → `flutter analyze` → `flutter test` |
| `linux-build` | GTK-/Ninja-Abhängigkeiten installieren, `flutter build linux --release` |
| `android-build` | `flutter build apk --debug` |
| `windows-build` | `unzip` installieren, `flutter build windows --release` |

Dependabot: `.github/dependabot.yml`. Auto-Merge läuft über
`dependabot-automerge.yml` und wird per `workflow_run` auf den CI-Workflow
gestartet (nicht per `pull_request_target`: das sperrt GitHub auf öffentlichen
Repositories per Default-Policy, Läufe enden dann sofort mit
`startup_failure`). Auto-Merge nur für pub + GitHub Actions (patch/minor) nach
vier grünen Pflicht-Checks; Gradle- und Major-Updates bleiben manuell.

## 3. Analyse-Regeln

`analysis_options.yaml` (Basis `flutter_lints`). Vor jedem PR: `flutter test`
(`CONTRIBUTING.md`).

## 4. Werkzeuge

`tools/` (Python 3, nicht Teil des Builds, nie ohne Freigabe ausführen):

| Skript | Zweck |
|---|---|
| `check_assets.py` | Konsistenz `pubspec.yaml`-Assets ↔ vorhandene Dateien (Tickets #48/#58) |
| `fix_json_spaces.py` | Entfernt Leerzeichen/Tabs vor schließenden JSON-Anführungszeichen |
| `generate_audio_entries.py` | Erzeugt `audio`-Blöcke in Verb-JSONs |
| `generate_verb_examples_audio.py` | Erzeugt `examples_audio` für Verben (Ticket #115) |
| `generate_adjective_examples_audio.py` | Erzeugt `examples_audio` für Adjektive (Ticket #119) |
| `rename_audio_folders.py` | Audio-Ordner auf `<lang>_audio_<verbKey>` umbenennen |
| `repair_verb_audio_refs.py` | Repariert verwaiste Verb-Audio-Referenzen (Ticket #122) |

`tools/__pycache__/` ist lokal vorhanden, aber per `.gitignore`
(`__pycache__/`, `*.pyc`) **nicht** getrackt.

## 5. Validatoren der Pack-Repos

`learn_A_language_packs/tools/build_manifest.dart` (Merge/Validierung der
Sprach-Manifeste → `manifest/v2/manifest.json`) und `validate_packs.dart`
(read-only Kurs-Pack-Validator, Ticket #130). Diese laufen im
Standards-Repo, nicht in der App-CI.

Seit 20.12.2026 (Ticket #168) prüft `validate_packs.dart` zusätzlich die
Text-/Audio-Rollen im Manifest: Pack-ID `<lang>_<level>` oder
`<lang>_<level>_audio`, Audio-Pack mit genau `["audio"]` und
`min_app_version ≥ 1.48.0`, Text-Pack mit `language_dict` und – sobald
Audio-Packs existieren – ohne `audio`, Audio-Pack nur mit vorhandenem
Text-Pack. Selbsttest `tools/validate_packs_test.dart` **59 Fixture-Tests**
(vier für #168); Validator-Lauf über die acht 1.11.0-Manifeste: 213.869
Prüfungen / 0 Fehler / 0 Warnungen. `build_manifest.dart` akzeptiert die
Audio-IDs und sortiert Text vor Audio.

Seit 19.12.2026 (Ticket #155) prüft `validate_packs.dart` zusätzlich die
Reihenfolge und die Gruppenzuordnung über alle acht Sprachen
(`_checkCrossLanguageOrder`, `_checkCrossLanguageGroups`); der Selbsttest
`tools/validate_packs_test.dart` hat 55 Fixture-Tests. Die Prüfung wird bei
Pack-Änderungen ausgelöst: reusable Workflow
`.github/workflows/validate-cross.yml` im Standards-Repo (`on: workflow_call`)
plus je eine Aufruf-Datei `.github/workflows/cross-language-validation.yml` in
den acht Sprach-Repos (Push auf `language_dict/**`, `audio/**`, `manifest/**`).
