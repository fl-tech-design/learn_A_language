# Architektur (App)

Gilt für den Dart-Code-Stand Ticket #112 (Version `1.38.0+81`, Commit `563afdf`);
davor Ticket #143 (`a14fd25`, Version `1.37.1+79`) und `aad3709`
(Version `1.36.0+74`). Quellen: Code, nicht README.

## 1. Start und Initialisierung

- `lib/main.dart:33–79` `main()`: nur `WidgetsFlutterBinding.ensureInitialized()`,
  Immersive-Mode und Instanziierung der Services/States; `runApp` läuft sofort.
- Schwere Arbeit macht der `LoadingScreen` (Route `/`): Dateisystem-Init,
  Asset-Kopie, Auto-Login, genau **ein** Vocab-Init-/Migrationslauf
  (`lib/screens/loading_screen.dart`, Kommentar in `main.dart:24–32`).
- `DataState.initialize()` (`lib/managers/data_state.dart:65–71`): erst
  Sprach-Config (`loadLanguageConfig`), dann `FileService.initialize()`
  (Asset-Kopie), dann `_discoverDictLanguages()`, dann `loadAppData()`.

## 2. State Management (Provider + ChangeNotifier)

Registriert in `main.dart:62–78` (`MultiProvider`):

| Typ | Datei | Aufgabe |
|---|---|---|
| `DataState` | `lib/managers/data_state.dart` | `base_data.json`/`app_data.json`, Sprache (`currLang`), Farben, installierte Dicts |
| `NavigationState` | `lib/managers/navigation_state.dart` | `wordMode`, `statsVersion`, `selectedCategoryId`, aktiver Kurs (`activeCourseId`/`activeLangCode`) |
| `UserState` | `lib/managers/user_state.dart` | aktiver `UserData`, Fortschritt/Vocab-Operationen |
| `StorageErrorBus` | `lib/services/storage_error_bus.dart:37` | globaler Kanal für Speicherfehler (SnackBar via `StorageWarningListener`) |

Zusätzlich als `Provider.value`: `FileService`, `UserManager`, `VocabQueries`,
`GrammarManager`, `DialogueService`, `ReadingService`, `AudioService`,
`PackManager`, `SessionManager`.

**Kurs-Kontext ist zentral:** Die Zielsprache kommt aus dem geöffneten Kurs
(`setActiveCourse`), nicht aus der Muttersprache. Fallback-Kette in
`NavigationState.resolveActiveLang()` (`navigation_state.dart:77–90`, Ticket #74).

## 3. Manager und Services

- `UserManager` (`lib/managers/user_manager.dart`): Benutzer-CRUD, `data_<user>.json`,
  `recoverAppData()`.
- `VocabManager`/`VocabQueries` (`vocab_manager.dart`, `vocab_queries.dart`):
  SRS-Level (`VocabManager.maxLevel = 8`), gelernt ab Level 8 (grüner Haken).
  Wartezeit (Ticket #170, `intervalDaysFor`): Level 1–8 = `level` Tage, ab
  Level 9 verdoppelt (16, 32, 64, 128, 256), ab `maxTrackLevel = 13` Deckel
  `maxIntervalDays = 256`. Gelernte Karten bleiben im Umlauf – sie werden nach
  Ablauf wieder fällig (`getDueWords`, Zähler, Pass 2 der Migration rechnen
  Level ≥ 8 mit), zählen aber weiter als gelernt (`isMastered` unverändert;
  `getLearnedWords`/Ordner „Gelernte Wörter" unverändert).
- `FileService` (`lib/services/file_service.dart`): JSON-I/O, Pfad-Containment
  (`PathRejectedException`), Dict-Loader mit drei Layouts (`DictLayout`, Z. 53–71).
- **Benutzerdaten-Ablage** (`lib/managers/storage_user_manager.dart`,
  Ticket #167): `StorageUserManager` implementiert `UserManager` und hält zwei
  Modi – `db` (SQLite maßgeblich, Standard) und `json` (Notausgang). Die
  Schreib-Warteschlange
  (`synchronized`) bleibt die des JSON-Managers, es gibt weiterhin genau EINE
  Serialisierung. Datenbank: `lib/services/app_database.dart` (Drift,
  `schemaVersion: 1`, WAL), Zugriffsschicht `lib/services/user_db_store.dart`
  (liest/schreibt 1:1 `UserData`, Delta-Upsert beim vollständigen Speichern,
  **punktuelle Zeilen-Updates** `updateVocabEntry`/`updateDayStreak`/
  `updateHighscore`/`updateBestTime` für den Antwort-, Streak- und
  Rekord-Pfad, `diff()` für den Abgleich). Jeder DB-Fehler führt zum Rückfall
  auf JSON.
- `PackManager` (`lib/services/pack_manager.dart`): Manifeste, Installation,
  Deinstallation, Recovery – Details in `DATA_AND_PACKS.md`. Vor jeder
  Manifest-Abfrage prüft der `NetworkStatus` (`lib/services/network_status.dart`,
  Ticket #143) die Verbindung; ohne Netz wird die Abfrage ausgesetzt
  (`manifestUnavailable`) statt auf den 30-s-Timeout zu warten.
  **Aufteilung (Ticket #165, AK 1, ab `1.45.1+92`):** `pack_manager.dart` ist nur
  noch Fassade (Interface + `PackManagerImpl`, 299 Zeilen) und re-exportiert die
  Modelle, damit `import 'services/pack_manager.dart'` unverändert bleibt. Die
  Bausteine: `pack_models.dart` (Enums, `PackException`, `PackEntry`,
  `PackManifest`, `PackInstallation`, Manifest-URLs, `semVerAtLeast`),
  `pack_manifest_client.dart` (`PackManifestClient`: Batch über alle
  Sprach-Repos, Cache, Netzprüfung), `pack_layout.dart` (`PackLayout`: Marker,
  tmp-Bereich, Pfadprüfung, Aufräumen), `pack_transaction.dart`
  (`PackTransaction`/`TxnMode`, Journal, `rollbackInstall`,
  `finishUninstallFiles`), `pack_installer.dart` (`PackInstaller`: Download,
  Grössen-/SHA-256-Prüfung, ZIP-Validierung, Staging, Aktivierung,
  `uninstall`) und `pack_recovery.dart` (`PackRecovery`: Start-Recovery,
  Layout-Migration). Reihenfolge bleibt: `ensureDictLayout()` →
  `recoverInterruptedOperations()` → installieren/deinstallieren.
  **Zwei Rollen je Sprache (Ticket #168, ab `1.48.0+95`):** `<lang>_<level>` ist
  das Text-Pack (Dict + Grammatik), `<lang>_<level>_audio` das Audio-Pack;
  `audioPackId`/`parsePackId` (`pack_paths.dart`) bilden bzw. erkennen beide,
  `PackEntry.isAudio` markiert den Audio-Eintrag. Installer, Marker, Rollback,
  Update-Vergleich und Speicherplatz-Prüfung gelten unverändert je Paket. Die
  Muttersprachen-Pflege (`start_screen.dart:_autoMaintainMotherTongue`) lädt nur
  Text (`_installPack(..., withAudio: false)`), ein Kurs-Klick zieht das
  Audio-Pack mit.
- `AudioService` (`lib/services/audio_service.dart`): Details in `AUDIO.md`.
  Seit Ticket #168 prüfen alle `has…Audio`-Methoden und die Wiedergabe die
  **Existenz** der Audiodatei (`FileService.fileExists`, Z. 423–447): ohne
  installiertes Audio-Paket bleiben die Lautsprecher-Knöpfe aus und die
  Wiedergabe still, statt einen Fehler zu erzeugen.
- `DialogueService`/`ReadingService`: dünne Loader für die Sammeldateien der
  Kategorien `dialogues` bzw. `reading_texts` (`lib/services/dialogue_service.dart`,
  `reading_service.dart`).
- `StorageSpace` (`lib/services/storage_space.dart`): freier Platz via
  Android-MethodChannel `learn_a_language/storage` (`MainActivity.kt`), `df -kP`
  (Linux/macOS), PowerShell (Windows); `null` = Prüfung übersprungen.
- **Prüfung (Ticket #170, Teil B):** `lib/managers/exam_progress.dart`
  (Prüfungsreife: alle Karten inkl. `npl_…` ab Level 8; Freischalt-Latch
  `exam_<lang>_<level>` in `UserData.progress`, `isUnlocked`/`hasLatch`) und
  `lib/managers/exam_builder.dart` (baut die Prüfung Flutter-frei aus
  `reading_texts`-Fragen, `quick_check`-Aufgaben und dem Nutzer-Wortschatz;
  `ExamPaper` mit 60 %-Grenze, `ExamResult` mit Auswertung). Beide sind ohne
  Flutter testbar (`test/exam_progress_test.dart`,
  `test/exam_builder_test.dart`).

## 4. Navigation

- Einzige Quelle: `lib/routes.dart` – **26** `AppRoutes.*`-Konstanten
  (`:41–74`) + **26** Einträge in `appRoutes` (`:78–104`, Ticket #50).
  `main.dart:103–104` nutzt nur diese Tabelle, `initialRoute = '/'`;
  47 echte `pushNamed`-Aufrufe (51 Fundstellen, 4 davon nur Kommentare) und
  11 Argument-Übergaben. Die Route `/exam` (Ticket #170) nimmt **kein**
  Argument: der Prüfungs-Screen liest den aktiven Kurs aus dem
  `NavigationState` (`activeCourseId`).
- Bewusst **kein** GoRouter/`onGenerateRoute` (offene Option: Ticket #59) –
  am 16.12.2026 erneut geprüft und **weiterhin zurückgestellt**: 8 von 25
  Routen nehmen Argumente (je maximal eines: `/category`, `/collection`,
  `/top_category`, `/progress_group`, `/grammardetail` sowie optional
  `/grammar`, `/dialogue`, `/reading`), keine nested Navigation, keine
  Deep-Links/URL-Routen. Belege: `KNOWN_ISSUES.md`, Abschnitt 1.
- Session-Wiederherstellung: `SessionObserver`
  (`lib/managers/session_manager.dart`, 358 Z.) speichert Routenname +
  Argumente (`data_app/last_session.json`) und registriert sich in
  `main.dart:58–60,97`; Wiederaufnahme im `LoadingScreen`.
- `routeObserver` (`navigation_state.dart:9`) für `RouteAware`-Screens
  (z. B. Startseite aktualisiert Statistiken nach `pop`).

## 5. Screens und Widgets

- Screens in `lib/screens/` (Map in `routes.dart:78–104`): Loading, Start,
  Learning, Category, Collection, TopCategory, Word, DueWord, GameChoose, Game,
  Turbo-Lv-Select, WordSearch(+Select), Crossword(+Select), Hangman(+Select),
  FillIn(+Select), Grammar(+Detail), ProgressGroup, Settings, Dialogue, Reading,
  Exam (Ticket #170).
- Prüfung (`lib/screens/exam_screen.dart`, Ticket #170): drei Zustände –
  Intro (Erklärung + Start, bei fehlender Freischaltung als **Testlauf**
  gekennzeichnet), Lauf (eine Aufgabe pro Seite, **ohne** Sofort-Feedback) und
  Ergebnis (`exam_result_view.dart`: Punkte, bestanden/nicht bestanden,
  Auswertung je Teil, falsche Aufgaben mit Lösung, „Nochmal"/„Fertig"). Der
  6. Button im `CourseMenu` (`start/start_course_menu.dart`) zeigt „Prüfung
  <Level>" mit Fortschritt „x / y grün", ist erst bei 100 % aktiv und startet
  per Long-Press einen Testlauf (Rückfrage, kein Latch).
- Start (`lib/screens/start_screen.dart`, Ticket #169): „Meine Sprachen“ zeigt
  die gewählten Kurse als Sprachgruppen mit aufklappbaren Level-Zeilen. Die
  Level-Karte hat links das Level, rechts den Minus-Button (Kurs entfernen) und
  darunter **immer** die Menüauswahl (Lernen/Spiele/Grammatik/Dialoge/Lesetexte,
  `CourseMenu`) – kein eigener Screen, kein Antippen nötig.
  Paket-Buttons (`CoursePackControls`: Installieren/Aktualisieren/
  Deinstallieren) gibt es nur in „Neue Sprachen entdecken“
  (`NewLanguagesSection`).
  **Aufteilung (Ticket #165, AK 1, ab `1.45.1+92`):** `start_screen.dart`
  enthält nur noch `StartScreen`/`_StartScreenState` (Zustand, Pack-Pflege,
  Login/Registrierung, Layout, 590 Zeilen). Die Bausteine liegen in
  `lib/screens/start/`: `start_user_box.dart` (`UserInfoBox`, Callback
  `onChangeUser` statt `findAncestorStateOfType`), `start_course_menu.dart`
  (`CourseMenu`), `start_my_courses.dart` (`MyCoursesSection`) und
  `start_new_languages.dart` (`NewLanguagesSection`, `CoursePackControls`,
  `packStepLabel`).
- Reine Dart-Logik ohne Flutter: `crossword_engine.dart`, `fill_in_engine.dart`,
  `hangman_engine.dart`, `word_search_engine.dart`, `word_search_engine`-Umfeld
  sowie `word_labels.dart` (im selben Ordner, dadurch testbar).
- Wiederverwendbar: `lib/widgets/app_widgets.dart` (u. a. `StorageWarningListener`),
  `lib/widgets/version_label.dart`; Dialogs in `lib/dialogs/`.
- Theme/Farben: `lib/theme/app_theme.dart`, Farben aus `base_data.json`
  (Fallback in `DataState`, `data_state.dart:30–32,113–118`).
- Schriften (Ticket #112, Version `1.38.0+81`): **keine gebündelten Fonts** mehr,
  `assets/fonts/` ist entfernt. Das Theme setzt keine `fontFamily` (Plattform-
  Standardschrift) und übergibt `fontFamilyFallback: AppTheme.fontFallback`
  (`app_theme.dart:94–103,127`) für Skripte ausserhalb der Systemschrift (CJK,
  Arabisch, Emoji). Dialogtitel betonen per `fontWeight: FontWeight.w700`
  (`app_theme.dart:162`) statt über eine eigene Schrift. Voraussetzung für neue
  Skripte sind Systemschriften auf dem Gerät oder später paketgelieferte Fonts
  via `FontLoader`.
- l10n: `lib/l10n/app_<lang>.arb` + generierte `app_localizations_*.dart`
  (`l10n.yaml`, `flutter: generate: true`). UI-Sprachen: de, en, es, fr, ru, el,
  it, pt (`DataState.appLocale`).
- Meldungen (Ticket #165, ab `1.45.0+91`): `lib/managers/` und `lib/screens/`
  enthalten **keine fest deutsch codierten Benutzer-Meldungen** mehr. Manager
  liefern sprachneutrale Ergebnisse – `AnswerOutcome` (`app_models.dart`),
  `CreateUserOutcome`/`DeleteUserOutcome` (`user_manager.dart`),
  `RegisterUserError` (`user_state.dart`), `StorageSwitchError`
  (`storage_user_manager.dart`). Die Texte entstehen in
  `lib/l10n/localized_messages.dart` (`registerUserErrorText`,
  `deleteUserOutcomeText`, `storageSwitchErrorText`) bzw. direkt im Screen
  (`word_screen.dart:_answerFeedbackText`) aus den `.arb`-Schlüsseln
  `msgAnswer*`, `msgUser*`, `msgStorage*`. Log-Texte bleiben deutsch.
  Guard-Test: `test/no_hardcoded_german_test.dart`; Übersetzungs-Nachweis:
  `test/localized_messages_test.dart` (alle acht Sprachen).

## 6. Lokale Datenspeicherung und Fehlerbehandlung

- Ablage: App-Dokumentverzeichnis (`path_provider`; Tests über
  `baseDirOverride`, `file_service.dart:132–135`).
- Fehler: `PersistenceException` / `PathRejectedException`
  (`file_service.dart:20,38`); Benutzer sehen Meldungen über `StorageErrorBus`
  (`StorageErrorKind`: u. a. `saveFailed`, `appDataRecovered`,
  `assetsCopyFailed`). Die Übersetzung dieser Meldungen passiert in der UI
  (`app_widgets.dart`, `.arb`-Schlüssel `msg*`) – der Bus selbst trägt nur den
  Fehler-Grund.
- `DataState.loadAppData()` versucht bei defektem `app_data.json` eine
  Rekonstruktion (`recoverAppData`, `data_state.dart:95–108`).
