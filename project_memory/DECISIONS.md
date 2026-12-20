# Architekturentscheidungen

Kurz, mit Ticketnummer und Begründung. Nur Entscheidungen, die den Code sichtbar
prägen – nicht jede Codeänderung.

| # | Entscheidung | Begründung / Beleg |
|---|---|---|
| D1 | **Offline-First** ist hartes Kriterium: Online nur App-Install/-Update und Pack-Download | `CONTRIBUTING.md:3–17`; PR-Checkliste dort |
| D2 | Keine Analytics-/Crash-/Ads-/Remote-Config-SDKs; `http` nur für Pack-Download | `pubspec.yaml` (keine solchen Pakete), `README.md:16` |
| D3 | Datengetriebener Sprachkatalog: neue Sprache = ein Eintrag in `languages.json` | Ticket #52, `language_registry.dart:6–27` |
| D4 | Kein GoRouter/`onGenerateRoute`: deklarative `MaterialApp.routes` + `Navigator.pushNamed` | Ticket #50 (`routes.dart:1–7`); Umbau nur bei echtem Bedarf → offenes Ticket #59. **Am 16.12.2026 nachgeprüft und bestätigt**: 25 Routen (`routes.dart:40–70,74–100`), davon 8 mit je einem Argument und 11 Übergabestellen, keine nested Navigation/Deep-Links; Argument-Typwissen liegt in den 12 Screens (`settings.arguments`) und in `session_manager.dart:52–77,164–260` |
| D5 | Aufteilung des früheren `AppState`-God-Objects in `DataState`, `NavigationState`, `UserState` | `data_state.dart:11–13`, `navigation_state.dart:12` |
| D6 | Zielsprache folgt dem **Kurs-Kontext**, nicht der Muttersprache; deterministischer Fallback | Tickets #74/#75, `navigation_state.dart:67–90`, `audio_service.dart:37–39` |
| D7 | **Keine Sprache vorinstalliert**; alles über nachinstallierbare Packs | Ticket #68, `data_state.dart:24–27`, `file_service.dart:268–271` |
| D8 | Flache Ablage `language_dict/<lang>_<category>/…`; Alt-Layout `<lang>/<lang>_<cat>` entfernt und beim Start invalidiert | Ticket #125, `pack_paths.dart:1–27`, `file_service.dart` (`ensureDictLayout`) |
| D9 | Ein Manifest **pro Sprach-Repo**, parallel geladen und gemerged; kein zentrales Aggregator-Manifest nötig | Ticket #108, `pack_manager.dart:24–36` |
| D10 | Ein Kurs-ZIP pro Sprache+Level (`pack_<lang>_<level>.zip`, ID `<lang>_<level>`); `min_app_version` je Pack | `pack_paths.dart:105–123`, Manifest v2 |
| D11 | Download **streamend** mit Größen-Vorabprüfung statt Vollpuffer im RAM; Speicherplatz-Check ist Best-Effort | Ticket #133, `pack_manager.dart` (`_downloadToFile`), `storage_space.dart:6–11` |
| D12 | Installation/Deinstallation **transaktional** (Staging + Marker als Commit-Punkt + Journal + Start-Recovery) | Ticket #127, `pack_manager.dart:220–226` |
| D13 | Marker-basierte Deinstallation: gemeinsame Dateien anderer Kurse bleiben erhalten; Benutzerdaten unberührt | `pack_manager.dart:214–218` |
| D14 | Eigene Application ID `io.github.fltechdesign.learn_a_language` + eigener Release-Keystore über `android/key.properties`; AAB ohne Keystore gesperrt | Ticket #128, `android/app/build.gradle.kts:27,39,48` |
| D15 | Größen-/Audio-Schema: zwei Stimmen (m/f), Zufallswahl mit Fallback | `audio_service.dart:41–43` |
| D16 | Wörterbuch-Loader erkennt drei Layouts selbst; Formatwechsel erfordert keine Datenumbauten | `file_service.dart:53–71`, `pack_paths.dart:22–27` |
| D17 | Lizenz: App GPL-3.0-or-later, Sprachdaten CC BY-SA 4.0, TTS-/Drittteile in `NOTICE` | Ticket #132, `README.md:174–180`, `LICENSE`, `NOTICE`, `LICENSES.md` |
| D18 | Testbarkeit über Injektion statt statischer Klassen (`baseDirOverride`, Asset-Loader) | `file_service.dart:128–135`, `test/helpers/fakes.dart` |
| D19 | Windows als dritte Plattform; Windows-Build nur auf Windows, Verteilung als kompletter Ordner | Ticket #129, `README.md:149–172` |
| D20 | CI pinnt Flutter **3.47.9** statt `stable` | `.github/workflows/ci.yml:26–32` (Kommentar) |
| D21 | Offline-Erkennung **vor** Manifest-/Update-Prüfung mit `dart:io`-Bordmitteln (kein Connectivity-Paket); Ergebnis kurz gecacht, Manifest-Abfragen gebündelt | Ticket #143, `network_status.dart`, `pack_manager.dart` (`loadManifest`, `_loadManifestOnce`) |
| D22 | **Keine gebündelten Schriften**: Plattform-Standardschrift + `fontFamilyFallback`-Kette (`AppTheme.fontFallback`) für Skripte ausserhalb der Systemschrift (CJK, Arabisch, Emoji); Dialogtitel nur noch `fontWeight.w700` | Ticket #112, Version `1.38.0+81`: `app_theme.dart:94–103,127`, `pubspec.yaml` ohne `fonts:`/`assets/fonts/`; Begründung: weltweite Sprachpakete ohne Bundle-Wachstum (1,08 MB) und ohne Font-Lizenzfragen (Boycott ohne Lizenzangabe) |
| D23 | **Benutzerdaten in SQLite** (Drift), JSON-Dateien als eingefrorene Sicherung: beim ersten Start einmalige Migration in einer Transaktion mit Feldverifikation, danach ist SQLite maßgeblich; Notausgang „Bei JSON bleiben" in den Einstellungen. Seit `1.44.0` schreiben Antwort/Streak/Rekord **genau eine Zeile** (`updateVocabEntry`/`updateDayStreak`/`updateGameRecord`) | Kein Datenverlustrisiko beim Formatwechsel: die Migration prüft jedes Feld gegen `data_<user>.json` und fällt bei Abweichung auf JSON zurück; JSON wird danach nie mehr beschrieben. Werte in SQL ausschliesslich als gebundene Variablen (Drift-generierte Queries, kein `customSelect` mit Interpolation) → kein SQL-Injection-Pfad. Ticket #167. Belege: `storage_user_manager.dart`, `user_db_store.dart`, `app_database.dart`, `settings_screen.dart` (`_storageSection`), `vocab_queries.dart`, `test/user_db_store_test.dart` (Injection-Regressionstest, „nur eine Zeile", Parallel-Schreiben), `test/storage_user_manager_test.dart` |
| D24 | **Lernmodell ab Level 8**: Level 1–8 warten `level` Tage; ab Level 9 verdoppelt sich die Wartezeit (16, 32, 64, 128, 256), ab Level 13 Deckel 256. `isMastered(level >= 8)` bleibt, das Level wächst im Hintergrund weiter (Deckel `maxTrackLevel = 13`) | Ticket #170: gelernte Wörter bleiben im Umlauf (Wiedervorlage) statt aus dem SRS zu fallen; **kein echtes SM-2**, keine Schemaänderung, keine Migration – das Intervall wird weiterhin aus dem Level berechnet. Belege: `vocab_manager.dart` (`intervalDaysFor`, `maxTrackLevel`, `maxIntervalDays`, Pass 2), `vocab_queries.dart` (`clamp` auf `maxTrackLevel`, `reviewDue` immer gesetzt, keine `isMastered`-Sprünge mehr in Fällig-/Lern-/Zählpfaden), `progress_group_screen.dart` (`_levelColor` bleibt ab Level 8 grün); Tests: `test/vocab_manager_test.dart`, `test/vocab_queries_test.dart`, `test/noun_plural_srs_test.dart` |
| D25 | **Prüfung pro Kurs aus vorhandenen Pack-Daten** (kein neues Datenformat): Leseverstehen aus `reading_texts`-Fragen, Grammatik aus `quick_check`, Wortschatz aus dem Nutzer-Wortschatz; 30 Aufgaben, bestanden ab 60 %. Freischaltung, sobald alle Karten (inkl. `npl_…`) grün sind; „einmal frei bleibt frei“ über den Latch `exam_<lang>_<level>` in `UserData.progress` | Ticket #170, Teil B. Der Latch nutzt den bestehenden `progress`-Block (`Map<String,int>`, in JSON wie SQLite ein JSON-Objekt) → **keine Schemaänderung, keine Migration**. Der Testlauf (Long-Press, nicht freigeschaltet) setzt bewusst keinen Latch. Belege: `exam_progress.dart`, `exam_builder.dart`, `exam_screen.dart`, `exam_result_view.dart`, `start_course_menu.dart`, `user_state.dart` (`markExamUnlocked`), `routes.dart` (`/exam`) |

## Versionierung

- Einzige Quelle: `pubspec.yaml` `<version>+<build>`; `+build` = `versionCode`
  und darf nie kleiner werden (`RELEASE_SIGNING.md:115–121`).
- Ein Versionsbump wird **pro Arbeitsschritt vom Nutzer entschieden**
  (Festlegung 15.12.2026). Reine Doku-/Gedächtnisänderungen sind kein Feature.
- Kopplung beachten: Packs fordern `min_app_version` (aktuell `1.28.0`).
