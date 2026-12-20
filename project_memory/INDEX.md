# Projektgedächtnis – Index

Zentrale Einstiegsdatei für Cline. Nur die für die Aufgabe nötigen Dateien laden.

**Am 20.12.2026 (Ticket #168, Teil 2+3 – Daten und Release, Packs `1.10.0` →
`1.11.0`):** **Alle acht A1-Packs liefern jetzt Text und Audio getrennt.** Je
Sprache zwei Einträge im Manifest (`<lang>_a1` = Text, `<lang>_a1_audio` =
Audio), beide `min_app_version 1.48.0`, Releases `a1-v1.11.0` mit zwei Assets.
Text-Grössen (Bytes, ZIP): de 236.487, en 223.191, el 276.999, es 205.023,
fr 213.146, it 214.035, pt 215.414, ru 239.842 – **AK 1 (< 5 MB) mit Faktor
> 17 erfüllt**; Audio 107,4–144,5 MB je Sprache. Werkzeuge:
`packs_*/tools/build_packs.dart` baut beide ZIPs (`_buildPack`, gemeinsame
`minAppVersion = 1.48.0`), `validate_packs.dart` prüft ID-Form
(`<lang>_<level>[_audio]`), Rollen-`contents` (Audio genau `["audio"]`,
Text ohne `audio` sobald Audio-Packs existieren, Audio braucht sein Text-Pack)
und `min_app_version ≥ 1.48.0` für Audio; `build_manifest.dart` akzeptiert
Audio-IDs (Sortierung Text vor Audio). Selbsttest **59/0** (vier neue Fixtures),
Validator über die acht neuen Manifeste **213.869 Prüfungen / 0 Fehler /
0 Warnungen**. Commits: Packs `bd6c118` (de), `af34c36` (en), `b11a421` (el),
`41b53b2` (es), `20f00d3` (fr), `5c7cb8b` (it), `9ca3f29` (pt), `b3a908f` (ru);
Tooling `2e788f96` (Validator + README), `fffeb235` (zentrales Manifest
`1.11.0`, 16 Einträge, 918,0 MB), `99886460` (Fixtures). **Migration alter
Installationen:** Das Text-Update entfernt die bisherigen Audio-Dateien des
kombinierten Pakets (nicht mehr im neuen Dateisatz, kein anderes Paket nutzt
sie); im Kurs pflegt die App das Audio-Paket nach, in der Muttersprachen-Rolle
bleibt es weg – genau das gewünschte Verhalten. **Am 20.12.2026 auf dem Gerät
abgenommen** (moto g35 5G: Release-Build `1.48.0+95` per ADB über `1.47.0`
installiert, Signatur gleich → Fortschritt erhalten; Muttersprache lud kein
Audio, Kurs-Pakete zogen das Audio-Paket nach, Alt-Installation Italienisch
per „Aktualisieren" migriert und Audio automatisch nachinstalliert, keine
Flutter-Fehler im Logcat; Audiomaterial abspielbar). **Issue #168 am
20.12.2026 mit Abnahme-Kommentar als `completed` geschlossen** (AK 1–4
abgehakt).

**Am 20.12.2026 (Ticket #168, Teil 1 – App-Code, Version `1.47.0+94` →
`1.48.0+95`):** **Text und Audio sind getrennte Pakete.** Pro Sprache+Level
gibt es jetzt `<lang>_<level>` = **Text** (Wörterbücher + Grammatik) und
`<lang>_<level>_audio` = **Audio** (`audio/<lang>/…`). Maßgeblich ist die
Messung: Vom Muttersprachen-Pack liest die App nur die Wörterbücher
(`vocab_manager.dart:339–347`) und die Grammatik (`grammar_manager.dart:47`);
ihr Audio wird nie abgespielt (kein `mLang`-Aufruf an `AudioService`) – der
automatische Download zog also 107–145 MB für 1,4 MB Inhalt und blockierte
währenddessen Kurs-Updates. Neu: `audioPackId()`/`parsePackId()`
(`pack_paths.dart`; `parseCoursePackId` bleibt Text-only), `PackEntry.isAudio`
(`pack_models.dart`), `_audio`-IDs in `markerStem` (`pack_layout.dart`),
`PackInstaller.install` und `pack_recovery.dart`; **keine** Änderung an
Marker-Format, Rollback, Deinstallation oder Speicherplatz-Prüfung –
`filesOfOtherPacks` schützt die Audiodateien des anderen Pakets.
`_autoMaintainMotherTongue` ruft `_installPack(..., withAudio: false)` → nur
Text; ein Kurs-Klick installiert Text **und** Audio (zwei Downloads, je eigener
Fortschritt/Marker/Version). Neue Audio-Zeile je Level in „Neue Sprachen
entdecken" (`start_new_languages.dart`, nur wenn im Manifest vorhanden oder
installiert). `AudioService` prüft Audiodateien jetzt über
`FileService.fileExists` – ohne Audio-Paket bleiben Lautsprecher-Knöpfe aus und
die Wiedergabe still (vorher: Pfad-String genügte, Datei fehlte). Neuer
`.arb`-Schlüssel `packAudio` in allen acht Sprachen (`flutter gen-l10n`).
Tests: +13 (`pack_manager_test`: eigenen Marker, Text-Pack ohne Audio,
Text-Update schützt Audio-Dateien, Audio-Deinstallation lässt Text stehen;
neu `pack_paths_test.dart`, `audio_missing_files_test.dart`; `start_screen_test`:
Muttersprache lädt nur Text, Kurs zieht Audio mit), Suite **609 grün**,
`flutter analyze` ohne Befund, acht READMEs auf `1.48.0+95`. **Offen (Teil 2 +
3):** `packs_*/tools/build_packs.dart` (zwei ZIPs je Kurs), Validator,
acht per-Pack-Manifeste + zentrales Manifest, `packVersion` 1.10.0 → 1.11.0,
Release `a1-v1.11.0` mit zwei Assets – dort `min_app_version: 1.48.0` setzen,
weil ältere App-Versionen `_audio`-IDs nicht kennen (Manifest *dieser* Sprache
fällt sonst aus, `pack_manifest_client.dart:203–228`). Commit/Push nach
Freigabe. Offene Issues: #103, #59, #168.

**Am 20.12.2026 (Ticket #170, Teil B – Prüfung, Version `1.46.0+93` →
`1.47.0+94`):** **Prüfung pro Kurs**, freigeschaltet sobald alle Karten (inkl.
Plural-Karten `npl_…`) grün sind. Neuer 6. Button im `CourseMenu`
(`start/start_course_menu.dart`) mit Fortschritt „x / y grün“; ohne
Freischaltung startet ein **Long-Press** einen Testlauf (Rückfrage, setzt
keinen Latch). `ExamProgress` (`lib/managers/exam_progress.dart`) zählt und
verwaltet den Latch `exam_<lang>_<level>` in `UserData.progress`
(kein Schemawechsel, keine Migration); `ExamBuilder`
(`lib/managers/exam_builder.dart`) baut die Prüfung Flutter-frei aus
**vorhandenen** Pack-Daten: 6 Fragen aus 2 `reading_texts`-Texten, 8
`quick_check`-Aufgaben der Grammatik und 16 Wortschatzkarten → **30 Punkte,
bestanden ab 60 %**; Multiple-Choice-Optionen werden gemischt, der Wortschatz
dedupliziert (`a / b`-Alternativen gelten). `ExamScreen`
(`lib/screens/exam_screen.dart`) = Intro → Lauf (eine Aufgabe pro Seite,
**kein** Sofort-Feedback) → Ergebnis (`exam_result_view.dart`: Punkte,
bestanden/nicht bestanden, Auswertung je Teil, falsche Aufgaben mit Lösung,
„Nochmal“/„Fertig“). Route `/exam` (26. Route, ohne Argument – Kurs aus dem
`NavigationState`), 30 neue `.arb`-Schlüssel in allen acht UI-Sprachen,
`UserState.markExamUnlocked` als einziger Schreibpfad. Tests: +15 in zwei neuen
Dateien (`exam_progress_test`, `exam_builder_test`), Suite **596 grün**,
`flutter analyze` ohne Befund, 8 READMEs auf `1.47.0+94`. **Am 20.12.2026 vom Nutzer
auf dem Gerät abgenommen** (Moto G35, Release-Build `1.47.0+94` per ADB über
`1.44.0+90` installiert, Signatur gleich → Fortschritt erhalten; Testlauf per
Long-Press bestätigt, komplette Prüfung durchgearbeitet, keine offenen
Punkte). **Issue #170 am 20.12.2026 als `completed` geschlossen** (AK 1–10
abgehakt, Abnahme-Kommentar im Issue, Commits `deda427`, `4cf768a`,
`229dbf6`, `0ff33f5` gepusht). Nicht enthalten: Hörverstehen, Zeitlimit,
weitere Niveaus (A2+), freies Schreiben, Zertifikat.

**Am 20.12.2026 (Ticket #170, Teil A – Lernmodell, Version `1.45.1+92` →
`1.46.0+93`):** **Gelernte Wörter bleiben im Umlauf.** Maßgeblich ist die
Festlegung des Nutzers vom 20.12.2026 (sie weicht vom Tickettext ab):
**Level 1–8 warten `level` Tage** (unverändert), **Level 9 = 16 Tage**, dann
32/64/128/256, **Deckel 256 ab Level 13** – die Ticket-Tabelle (16 schon bei
Level 8, Deckel 365) ist damit überholt. Fehlantwort weiter Level 1 + morgen;
`isMastered(level >= 8)` und der Ordner „Gelernte Wörter" bleiben unverändert
(er zeigt weiterhin **alle** Karten ab Level 8). **Kein echtes SM-2** (kein
Leichtigkeitsfaktor, **keine Schemaänderung, keine Migration**), kein
`level_tag` – das Intervall wird weiter aus dem Level berechnet. Code:
`vocab_manager.dart` (`maxTrackLevel = 13`, `maxIntervalDays = 256`,
`intervalDaysFor`, Pass 2 ohne `isInProgress`), `vocab_queries.dart` (`clamp`
auf `maxTrackLevel`, `reviewDue` wird immer gesetzt, keine
`isMastered`-Sprünge mehr in `getDueWords`/`getGroupLearnWords`/
`getGroupDueWords`/`getCategoryCounts`/`getUserStats`; `getLearnedWords` und
`getGroupLearnedWords` bewusst unverändert), `progress_group_screen.dart`
(`_levelColor` bleibt ab Level 8 grün). Tests angepasst/ergänzt
(`vocab_manager_test`, `vocab_queries_test`, `noun_plural_srs_test`,
`start_screen_test`), `flutter test` **581 grün**, `flutter analyze` ohne
Befund, 8 READMEs auf `1.46.0+93`. **Teil B (Prüfungsvorbereitung) offen** –
Inhalt des Screens und Persistenz des Freischalt-Latch sind noch festzulegen;
geplant `1.47.0+94`. Commit/Push nur nach Freigabe. Offene Issues: #103, #59, #168.

**Am 20.12.2026 (Ticket #165, Teil B – Dateiaufteilung, Version `1.45.0+91` →
`1.45.1+92`):** AK 1 erfüllt – **beide Grossdateien sind aufgeteilt**, jede
Datei deutlich unter dem Richtwert 600 Zeilen. `lib/services/pack_manager.dart`
1742 → **299 Zeilen** (nur noch Interface + Fassade `PackManagerImpl`, die ihre
Felder im Konstruktor-Body verdrahtet und `pack_models.dart` re-exportiert, damit
`import 'services/pack_manager.dart'` unverändert bleibt); neue Bausteine:
`pack_models.dart` (215, Enums/`PackException`/`PackEntry`/`PackManifest`/
`PackInstallation`/Manifest-URLs + `semVerAtLeast`/`parseSemVer`),
`pack_manifest_client.dart` (281, `PackManifestClient` mit Batch, Cache und
Netzprüfung), `pack_layout.dart` (253, `PackLayout`: Marker, tmp-Bereich,
`assertSafeRelativePath`, Aufräum-Helfer), `pack_transaction.dart` (165,
`PackTransaction`/`TxnMode`, `writeTxn`/`readTxn`, `rollbackInstall`,
`finishUninstallFiles`), `pack_installer.dart` (550, `PackInstaller`: Download,
Grössen-/SHA-256-Prüfung, ZIP-Validierung, Staging, Aktivierung, `uninstall`) und
`pack_recovery.dart` (191, `PackRecovery`: Start-Recovery, Layout-Migration).
Reihenfolge unverändert: `ensureDictLayout()` → `recoverInterruptedOperations()`
→ installieren/deinstallieren; `PackManagerImpl.dictLayoutVersion`,
`defaultManifestTimeout`, `downloadTimeout` und `requiredFreeBytes` bleiben als
Statics erhalten. `lib/screens/start_screen.dart` 1320 → **590 Zeilen** (nur noch
`StartScreen`/`_StartScreenState`); neue Widgets in `lib/screens/start/`:
`start_user_box.dart` (169, `UserInfoBox` mit Callback `onChangeUser` statt
`findAncestorStateOfType<_StartScreenState>`), `start_course_menu.dart` (131,
`CourseMenu`), `start_my_courses.dart` (153, `MyCoursesSection`) und
`start_new_languages.dart` (319, `NewLanguagesSection`, `CoursePackControls`,
`packStepLabel`). **Kein Verhalten geändert** (AK 2): nur Umbenennungen
(`_X` → `X` für die Widget-Klassen), Delegation und Dateischnitte;
`flutter test` 580 grün, `flutter analyze` ohne Befund; Doku in
`ARCHITECTURE.md` (Abschnitte 3 und 5) nachgezogen, READMEs auf `1.45.1+92`.
Damit ist **#165 vollständig erledigt** (AK 1–4). **Issue #165 wurde am
20.12.2026 mit Abnahme-Kommentar geschlossen** (Commits `50cbee3` Teil A,
`fbd6a0e` Teil B, beide gepusht; AK-Checkboxen im Issue abgehakt).

**Am 20.12.2026 (Ticket #165, Teil A – Lokalisierung, Version `1.44.0+90` →
`1.45.0+91`):** AK 3 erfüllt – **keine fest deutsch codierten
Benutzer-Meldungen** mehr in `lib/managers/` und `lib/screens/` (Log-Texte
ausgenommen). Manager liefern sprachneutrale Ergebnisse: `AnswerOutcome`
(`lib/models/app_models.dart`, ersetzt `AnswerCheckResult.message`),
`CreateUserOutcome`/`DeleteUserOutcome` (`lib/managers/user_manager.dart`,
ersetzt die Klartext-Rückgaben von `createUserFile`/`deleteUser`),
`RegisterUserError` (`lib/managers/user_state.dart`) und `StorageSwitchError`
(`lib/managers/storage_user_manager.dart`, `useDb`/`revertToJson`). **Wichtig:**
`user_state.registerUser` prüfte bisher `result.contains('erfolgreich')` – die
Logik hing an einem deutschen Wort und ist entfallen. Texte entstehen zentral in
`lib/l10n/localized_messages.dart` (`registerUserErrorText`,
`deleteUserOutcomeText`, `storageSwitchErrorText`) sowie in
`word_screen.dart:_answerFeedbackText`; 16 neue Schlüssel (`msgAnswer*`,
`msgUser*`, `msgUserNotRegistered`, `msgStorageTakeoverFailed`) in allen acht
`app_*.arb` (je 229 → 245 Schlüssel), `flutter gen-l10n` neu erzeugt. Damit ist
auch das Duplikat der `createUserFile`-Meldungen (`UserManagerImpl` vs.
`StorageUserManager`) an einer Stelle. Zwei Verhaltenskorrekturen: eine
fehlgeschlagene Registrierung im Settings-Screen wird jetzt gemeldet (vorher
stillschweigend verworfen), ein `deleteUser`-Fehler erzeugt eine SnackBar.
Tests: +15 (`test/localized_messages_test.dart` mit Nachweis für alle acht
Sprachen, `test/no_hardcoded_german_test.dart` als Guard, ein
`StorageSwitchError`-Test), bestehende Erwartungen auf die Enums umgestellt;
`flutter test` 580 grün, `flutter analyze` ohne Befund; READMEs auf
`1.45.0+91`. **AK 1 (Dateien aufteilen) bleibt offen** – `pack_manager.dart`
1742 Zeilen, `start_screen.dart` 1320 Zeilen. Commit/Push nur nach Freigabe.

**Am 19.12.2026 (Ticket #167, Version `1.44.0+90`):** AC 1 erfüllt –
**punktuelle Schreibpfade**. Neue Methoden im Interface `UserManager`
(`updateVocabEntry`, `updateDayStreak`, `updateGameRecord(kind)`,
`insertVocabEntries`); im DB-Modus schreiben sie genau eine Zeile
(`user_db_store.dart`: `UPDATE … WHERE u_name/lang/word_key`,
`updateDayStreak`, `updateHighscore`, `updateBestTime`,
`insertVocabIfMissing` mit `InsertMode.insertOrIgnore`). Umgestellt:
`vocab_queries.dart` (Antwort richtig/falsch, Tagesstreak),
`crossword_screen.dart`, `fill_in_screen.dart`, `game_screen.dart`,
`vocab_manager.dart` (`_initVocab` fügt nur fehlende Wörter ein und leert das
`language`-Altfeld erst nach frischem Laden – sonst würden neue Wörter als
„nicht mehr vorhanden" gelöscht). `UserManagerImpl` (JSON-Notausgang) bildet
dieselben Aufrufe als Komplett-Write nach, damit alle Aufrufer identisch
bleiben. **Effekt:** eine Antwort schreibt eine Zeile (~60 Byte) statt der
gesamten Benutzerdaten (~155 KB je Kurssprache) – unabhängig von der Anzahl
Kurssprachen. Tests: +4 (`test/user_db_store_test.dart` 11, u. a. „Antwort +
Streak + Rekord parallel" = AC 4 und „nur eine Zeile geändert"),
`flutter test` 565 grün, `flutter analyze` ohne Befund; READMEs auf
`1.44.0+90`. Commits `56a4735`, `3f01b33`, `b0a8dee` (gepusht); APK per ADB auf
dem Gerät installiert. **Issue #167 am 20.12.2026 mit Abnahme-Kommentar
geschlossen** (Geräteabnahme: Fällige 0, Streak +1, „Tag 2" nach Neustart,
Autosave bestätigt). Folge-Ergänzungen in #165 (Lokalisierung), #166
(Schema 1→2), #168 (Text/Audio) als Kommentar hinterlegt.

**Am 19.12.2026 (Ticket #167, Version `1.43.1+89`):** Benutzerdaten-Ablage auf
SQLite umgestellt. Neu: `lib/services/app_database.dart` (Drift/SQLite,
`schemaVersion: 1`; Tabellen `users`, `vocab_entries`, `game_records`,
`db_meta`), `lib/services/user_db_store.dart` (Laden/Schreiben/Abgleich;
rekonstruiert `UserData` über DENSELBEN `UserData.fromJson` wie die JSON-Datei)
und `lib/managers/storage_user_manager.dart` mit zwei Modi: `db` (SQLite
maßgeblich, Standard) und `json` (Notausgang). Beim Start
(`loading_screen.dart`, direkt nach `dataState.initialize()`) wird die DB
geöffnet, `PRAGMA integrity_check` geprüft, jeder fehlende Benutzer aus
`data_app/files_user/data_<user>.json` in EINER Transaktion migriert
(SHA-256 der Quelle in `users.source_sha256`, Zeitpunkt in `users.migrated_at`)
und **feldweise gegen die Quelle verifiziert**; bei jedem Fehler bleibt es bei
den unveränderten JSON-Dateien (`StorageErrorKind.dbUnavailable` /
`dbShadowFailed`). Danach ist SQLite maßgeblich, JSON wird **nicht mehr
beschrieben** (eingefrorene Sicherung). Umschaltung in der App: Einstellungen →
„Speicher" (`settings_screen.dart`, `_storageSection`) mit „Bei JSON bleiben"
(Notausgang) bzw. „SQLite wieder verwenden". Das Flag `storage_backend` liegt in
`data_app/app_data.json` (klein, bleibt JSON, auch bei defekter DB lesbar).
**Wichtig:** AC 1 des Tickets (nur den betroffenen Datensatz schreiben) ist in
dieser Version NOCH NICHT erfüllt – SQLite ist maßgeblich, die Speicherung
erfolgt aber weiter als Komplett-Upsert; zeilenweise Schreibpfade folgen in
`1.44.0`. Sicherheitsnetz: Migration + Feldverifikation +
Injection-Regressionstest (`a'; DROP TABLE users;--`); JSON-Dateien werden beim
Migrieren nur gelesen, nie verändert. Doku:
`DATA_AND_PACKS.md` Abschnitt 1, `ARCHITECTURE.md` (Persistenz),
`DECISIONS.md` D23, `TESTING_CI.md`; App `1.42.1+87` → **`1.43.1+89`**, READMEs
nachgezogen. Commit/Push nur nach ausdrücklicher Nutzerfreigabe.

**Am 19.12.2026 (Nachtrag zu #169):** Startmenü nach Nutzer-Test korrigiert – in
„Meine Sprachen" zeigt die Level-Karte jetzt oben links das Level, oben rechts
den Minus-Button (Kurs entfernen, weiter mit Bestätigungsdialog) und die
Menüauswahl **sofort darunter** (kein Antippen, kein Auswahlrahmen/Häkchen;
`_selectedCourseId` sowie `onTap`/`selectedId` entfallen). Die Paket-Buttons
(Installieren/Aktualisieren/Deinstallieren, `_CoursePackControls`) gibt es
ausschließlich in „Neue Sprachen entdecken" – dort leuchtet „Aktualisieren" bei
anstehendem Update weiterhin auf. Version `1.42.0+86` → **`1.42.1+87`**, Test
angepasst (`test/start_screen_test.dart`, 10/10), `flutter analyze` ohne
Befund, READMEs auf `1.42.1+87` nachgezogen.

**Am 19.12.2026 (Ticket #169):** Startmenü – die Menüauswahl eines Kurses
(Lernen/Spiele/Grammatik/Dialoge/Lesetexte) klappt jetzt **inline** in der
Level-Zeile von „Meine Sprachen" auf (`lib/screens/start_screen.dart`, neuer
privater `_CourseMenu`); der frühere Vollbild-Ersatz `_CourseDetailView` mit
„Zurück"-Button ist entfernt. `_selectedCourseId` steuert nur noch die
aufgeklappte Level-Karte (Antippen der Zeile toggelt), `_MyCoursesSection`
bekommt dafür `hasContent` (`userState.courseHasContent`); „Neue Sprachen
entdecken" bleibt immer sichtbar. Version `1.41.1+85` → **`1.42.0+86`**
(neues UI-Verhalten), +1 Widget-Test in `test/start_screen_test.dart`,
`flutter test` 548 grün, `flutter analyze` „No issues found!", READMEs auf
`1.42.0+86` nachgezogen. Commit `ba21894` (gepusht); Issue #169 am 19.12.2026
mit Befund-Kommentar geschlossen.

**Am 19.12.2026 (Ticket #164):** Vier Review-Findings behoben – Version
`1.41.0+84` → **`1.41.1+85`**. (1) `FileService._mergeBundleFile`
(`lib/services/file_service.dart`) hängt `entries[]`-Listen mehrerer Level
aneinander, statt nur die erste zu behalten (`putIfAbsent` auf dem Schlüssel
`entries` hätte die Wörter eines Levels still verworfen, sobald A2-Dateien
existieren); `loadLanguageDictFromDir` sortiert dafür `levelDirs` und
`categoryBundles` nach Namen (a1 vor a2). (2) `WordScreen._continueLearning`
lädt ohne Offset (das bisherige `offset: _words.length` übersprang auf der
bereits geschrumpften `new`-Liste die nächsten Wörter). (3) Neue gemeinsame
Schreib-Warteschlange `UserManager.synchronized` (`user_manager.dart`, im Fake
nachgebildet); darüber laufen jetzt `checkWordAnswer`, `updateDayStreak`, die
Spielrekorde (`crossword_screen`, `fill_in_screen`, `game_screen`),
`initVocabForUser`/`migrateVocabForUser` und die `UserState`-Schreibpfade
(`_autoSelectCourses`, `addCourse`, `removeCourse`, `changeMotherTongue`).
(4) `DueWordScreen` akzeptiert bei mehrdeutigen Karten alle gültigen Lösungen:
`buildAcceptedAnswers` (Top-Level in `due_word_screen.dart`) gruppiert nach
Übersetzung + Kartenart (Verben, Nomen, Plural, Adjektive, Funktionswörter);
die Anzeige folgt der Eingabe. In den Daten betrifft das 26 von 821 Karten
(Kurs de/l1 en: „read“ 10, „in the morning“, „on“, „from“, „my“, „your“ 4,
„his“, „her“ je 2). Tests: +9 (`file_service_test`, `vocab_queries_test`,
`user_manager_test`, `due_word_screen_test`, neu
`test/word_screen_session_test.dart`), `flutter test` 547 grün,
`flutter analyze` „No issues found!“; READMEs auf `1.41.1+85` nachgezogen.
Beobachtet: `pack_manager_test.dart` (Start-Recovery) schlug im ersten
Gesamtlauf fehl, einzeln 58/58 grün → bekannter Flake im Parallellauf. #164 am
19.12.2026 mit Befund-Kommentar geschlossen; die vier Follow-ups sind eigene
Tickets: #167 (SQLite), #168 (Text/Audio trennen), #166 (SM-2/FSRS), #165
(Wartbarkeit/Lokalisierung). Belege: `KNOWN_ISSUES.md` Abschnitt 1.

**Stand dieser Doku:** 19.12.2026 (**Release `a1-v1.10.0`**: alle acht A1-Packs auf
1.10.0, Manifest-`contents` inkl. `grammar`, zentrales Manifest
`learn_A_language_packs` `fd7367fb`; App-Version `1.42.1+87`). Davor Ticket #161
abgeschlossen – die App lädt Grammatik für
jede Muttersprache: `GrammarManagerImpl.pathFor(level, language, nativeLanguage:)` →
`grammar/grammar_<l1>/grammar_<l1>_<lvl>/grammar_<lvl>_<l1>_<l2>.json`, Fallback `de`,
Getter `lastNativeLanguage`, Session-Snapshot mit `l1`; Version `1.41.0+84`, Commit
`964e76d`, `flutter test` 538 grün, `flutter analyze` ohne Befund).

**Am 19.12.2026 (Ticket #103, erneute Prüfung):** A1-Epic gegen GitHub und den
lokalen Stand geprüft – alle Arbeitspakete #148–#163 (inkl. #155, #161)
geschlossen; acht Packs 1.10.0 inkl. `grammar`, zentrales Manifest `1.10.0`,
App `1.41.0+84`, Validator 213.805 Prüfungen / 0 Fehler / 0 Warnungen. Offen
ist nur der DoD-Punkt „muttersprachliche Kontrolle je Sprache“: alle 56
Grammatikdateien `draft`, `reviewed_by: null`, `language_dict` ohne
Review-Feld, kein dokumentierter Review-Prozess. Befund als Kommentar in #103,
Arbeitspaket-Checkboxen abgehakt; kein Versionsbump. Die App liest
`ipa`/`tags`/`sentence_patterns`/`collocations` noch nicht aus (kein
DoD-Punkt); der Validator prüft Grammatikdateien nicht. Belege:
`KNOWN_ISSUES.md` Abschnitt 1.

Davor am 19.12.2026 die
Daten-Tickets #159 es, #160 pt, #162 it, #163 ru abgeschlossen –
A1-Grammatik aller acht Muttersprachen vollständig: 56 Dateien in acht Packs; Commits
`fa05dbe` (es, 190 Blöcke), `a6cc8e6` (it, 185), `6942382` (pt, 183), `2024dac` (ru, 194),
je 7 Dateien unter `grammar/grammar_<l1>/grammar_<l1>_a1/`; IDs auf
`gr_a1_<l2>_<bereich>_<nnn>` normalisiert und `prerequisites` mitgezogen; `ui_languages
[<l1>]`, `content_version 0.1.0`, `draft`; kein Versionsbump; offen nur #161 App-Code und
der gemeinsame Release-Schritt). Davor am 19.12.2026 Ticket #158 abgeschlossen – A1-Grammatik
Muttersprache fr in `learn_A_language_packs_fr` (Commit `c82c729`, gepusht): 7 Dateien
`grammar/grammar_fr/grammar_fr_a1/grammar_a1_fr_{de,en,el,es,it,pt,ru}.json`, 180 Blöcke
(25–30 je Datei), 518 Beispiele, Schema 2.0.0, Kategorien 11–12 wie im Entwurf
(inkl. `be_and_have`, `cases`, `ser_and_estar`), `content_version 0.1.0`,
`ui_languages ["fr"]`, `l1_variant fr-FR`, `draft`; im Unterschied zu #157 nur Ablage
und Metadaten geändert – Textmaps behalten `fr` + Zielsprache (verlustfrei),
`prerequisites`/`exam_focus` bleiben (App-Modell kennt beide); damit 28/49 Dateien aus
#154; kein Versionsbump (App `1.40.0+83`, `fr_a1` 1.9.0), Issue geschlossen;
offen: #159 es, #160 pt, #162 it, #163 ru und #161). Davor am 19.12.2026 Ticket #157 abgeschlossen – A1-Grammatik
Muttersprache el in `learn_A_language_packs_el` (Commit `870f1a6`, gepusht): 7 Dateien
`grammar/grammar_el/grammar_el_a1/grammar_a1_el_{de,en,es,fr,it,pt,ru}.json`, 252 Blöcke
(36 je Datei), 756 Beispiele, Schema 2.0.0 wie `packs_en`, Kategorien nach de-Muster
(9–11 je Datei, keine leeren), `content_version 0.1.0`, `ui_languages ["el"]`,
`l1_variant el-GR`, `content_status`/`review.status` = `draft`, `reviewed_by: null`;
damit 21/49 Dateien aus #154 (de 7, en 7, el 7), kein Versionsbump (App `1.40.0+83`,
`el_a1` 1.9.0), Issue geschlossen; offen bleiben #158 fr/#159 es/#160 pt/#162 it/#163 ru
und #161 App-Code). Davor am 18.12.2026 Ticket #156 abgeschlossen – A1-Grammatik
Muttersprache en in `learn_A_language_packs_en` (Commit `71f5c6b`): 7 Dateien
`grammar/grammar_en/grammar_en_a1/grammar_a1_en_{de,el,es,fr,it,pt,ru}.json`,
236 Blöcke, Schema 2.0.0 wie `packs_de` (13 Blockfelder, `{en:…}`-Texte,
`pitfall {wrong, correct, why}`, `quick_check {task, solution, accepted}`,
`tags`), Tabellen als Text am Ende der `explanation`, Kategorien je Datei nach
de-Muster (9–11 belegte), `content_version 0.1.0`, `l1_variant en-GB`,
`ui_languages ["en"]`, `draft`, kein Versionsbump (App `1.40.0+83`, Packs
1.9.0/1.8.0 bleiben), Issue geschlossen; Anzeige für L1 ≠ de bleibt #161.
Davor Ticket #153 abgeschlossen – Tags
`topic`/`freq`/`sublevel` für alle 2.488 Lemmata der acht Packs (311 je Sprache),
Validator `tags` als Pflichtfeld plus sprachübergreifende Tag-Gleichheit
(`_checkCrossLanguageTags`), README-Abschnitt „Tags (Ticket #153)“, kein
Versionsbump, `tools/id_baseline.json` unverändert, Issue geschlossen;
Commits `9ae6fc9` (de), `e33dc7d` (en), `bc003fd` (el), `6bf406a` (es),
`93cb034` (fr), `908208d` (it), `3b6bcc1` (pt), `aac2305` (ru),
`learn_A_language_packs` `da53728a`; Selbsttest 51/0, Validator 213.805
Prüfungen / 0 Fehler / 0 Warnungen. Davor am 17.12.2026 die Tickets #152, #151 und #150 abgeschlossen –
#152 Kollokationen, Wortfamilien, Synonyme und Antonyme in acht Packs (vier
optionale Listenfelder, 39 Lemmata je Sprache), Validator + README, kein
Versionsbump, Issue geschlossen; #151
Morphologie-Tags `gender`/`plural_type`/`conjugation_type`/`separation` in acht
Packs plus Validator/README, kein Versionsbump, Issue geschlossen; #150
Satzmuster in
acht Packs, Validator-Kategorie `sentence_patterns`, Baseline
`sentence_patterns/a1`, kein Versionsbump, Issue geschlossen; Ticket #141
abgeschlossen – `packs_el` 1.9.0
released, Issue geschlossen; Ticket #145 abgeschlossen – Commit
`0537540`, Version `1.39.0+82`, Issue geschlossen; Nachtrag „Grammatikdatei pro
Kurs/Sprache“ Commit `1789771`, Version `1.40.0+83`; Ticket #149 abgeschlossen –
IPA-Lautschrift für alle 2.488 Lemmata (311 je Sprache, 8 Packs; Commits
`4fdecfc`, `ea39010`, `34525f8`, `ddec614`, `2d33fbe`, `ee6524b`, `fa3439b`,
`99d54f5`), Validator-Pflichtfeld `ipa` + Konventionen (`be455787`);
Pack-Release 17.12.2026:
`de_a1` 1.9.0 + `fr_a1` 1.9.0, übrige Packs 1.8.0), aufbauend
auf dem Doku-Stand zu #112 (`563afdf`), #144 (`4f209b4`) und
#143/#142/#124 (`a14fd25`, `c76e534`,
`e95cfc7`). Geprüfter Dart-Code zu #145: `lib/models/grammar_models.dart`
(`GrammarExample` mit `l1`/`l2`), `lib/screens/grammar_detail_screen.dart`
(`_ExampleItem`), `lib/managers/grammar_manager.dart` (`pathFor`),
`lib/managers/session_manager.dart`, `lib/screens/grammar_screen.dart`,
`test/grammar_test.dart`, `test/grammar_detail_screen_test.dart`,
`test/session_manager_test.dart`; App-Version:
`1.41.0+84` laut `pubspec.yaml` (einzige Quelle, `RELEASE_SIGNING.md:115–121`).
**Am 17.12.2026 (Ticket #141):** el-Teil der Audio-Lizenzbereinigung umgesetzt –
die 200 Speaker-A-Dialoge (`packs_el/audio/el/dialogues/*_m.mp3`, zuvor Piper
`el_GR-joy-medium`, CC BY-NC 4.0) mit tiny-voca-gr `M` (CC BY 4.0) neu erzeugt
(neues Skript
`~/project_lal_audiocreator/Scripts/scripts_dialogues/generate_dialogue_audio_el_tinyvoca.py`,
venv/lokaler HF-Cache, kein Netzzugriff, keine Paketinstallation); die 113
`*_f.mp3` (tiny-voca-gr `F`) und die Dialog-JSON blieben unverändert.
`packs_el`: `packVersion` 1.8.0 → 1.9.0, Manifest neu gebaut (`el_a1` 1.9.0,
119.541.484 Bytes, SHA-256 `5c98282c…`); Validator `el` 18.787 Prüfungen /
0 Fehler / 0 Warnungen. Doku nachgezogen: `LICENSES.md` (Q13 erledigt),
`NOTICE` Abschnitt 3, `KNOWN_ISSUES.md`, `DATA_AND_PACKS.md`. Kein App-Code,
kein App-Versionsbump (`1.40.0+83` bleibt). Commit `8173845` in `packs_el`,
Release `a1-v1.9.0` (Asset 119.541.484 Bytes), zentrales Manifest
`learn_A_language_packs` `419a2ea7`; Doku-Commit `13fa58f` in
`learn_A_language`; Issue #141 am 17.12.2026 mit Befund-Kommentar geschlossen.
**Am 17.12.2026 (Ticket #145):** Grammatik-Screens auf Schema 2.0.0 umgestellt –
`GrammarExample` führt `l1`/`l2` statt `de`/`en`, die Detailansicht zeigt beide
Sätze (`l1  →  l2`) mit Hint in eigener Zeile; `LocalizedText.pick()` hatte den
Fallback bereits. Nachtrag: `GrammarManager.load(level:, language:)` lädt
`grammar/grammar_de/grammar_de_<level>/grammar_<level>_de_<l2>.json`
(Kurssprache = `NavigationState.activeLangCode`), Session-Snapshot speichert
Level + Sprache. Version `1.40.0+83`, Suite 533 Tests grün. Die
Schema-2.0.0-Grammatikdateien sind im Pack `de_a1` 1.9.0 ausgeliefert; Belege in
`KNOWN_ISSUES.md` (Abschnitt 1) und `DATA_AND_PACKS.md` (Abschnitt 5).
**Am 16.12.2026 geprüft:** Ticket #59 (Routing-Alternativen) bleibt
zurückgestellt (`lib/routes.dart`, `lib/main.dart`,
`lib/managers/session_manager.dart`; Befund in `KNOWN_ISSUES.md`, Abschnitt 1);
Ticket #139 (el-`past.examples[5]`) geprüft und **geschlossen** – Korrektur
`87f10a9` im Packs-Repo, Auslieferung weiter offen (`packs_el` bleibt 1.8.0;
Befund in `KNOWN_ISSUES.md`, Abschnitte 1 und 4);
alle acht READMEs auf `563afdf` / `1.38.0+81` nachgezogen.
**Am 16.12.2026 zusätzlich (Ticket #140):** Französisch hat wieder beide
Stimmen – männlich Piper `fr_FR-upmc` „pierre“ (UPMC, CC BY-SA 4.0), 2193
`_m.mp3` in `packs_fr` neu erzeugt, `male`-Referenzen in allen Kategorien,
Validator-Policy `fr` entfernt (Default `male`+`female`); Validator über acht
Sprachen 150.390 Prüfungen / 0 Fehler / 0 Warnungen. **Kein App-Code, kein
App-Versionsbump**. Pack-Release 17.12.2026: `packs_fr` `91cf042` gepusht,
`fr_a1` 1.9.0 (Release `a1-v1.9.0`, 110.749.193 Bytes); Validator am 17.12.2026
über `de` + `fr`: 37.604 Prüfungen / 0 Fehler / 0 Warnungen.
Belege in `KNOWN_ISSUES.md` (Abschnitt 1 und 4), `AUDIO.md` (Abschnitt 3/6) und
`DATA_AND_PACKS.md` (Abschnitt 5). Issue #140 am 16.12.2026 geschlossen.
**Am 17.12.2026 (Ticket #103):** A1-Zieldefinition gegen Code und Pack-Daten
geprüft – Befund als Kommentar im Issue, DoD-Punkt „Audio für Lesetexte“
gestrichen (Lesetexte sind reines Leseverständnis, `reading_models.dart` ohne
`audio`-Feld); die offenen A1-Arbeitspakete sind als Tickets #148–#155 angelegt
(Schema IPA/Tags, IPA-Daten, Tags, Satzmuster, Grammatik der sieben weiteren
Kurssprachen, Morphologie-Tags, Kollokationen/Synonyme, Konsistenzprüfung) und
in #103 als Abschnitt „Arbeitspakete (Stand 17.12.2026)“ verlinkt. Belege:
`KNOWN_ISSUES.md` Abschnitt 1. Kein App-Code, kein Versionsbump
(`1.40.0+83` bleibt).
**Am 17.12.2026 (Ticket #148):** Datenvertrag für IPA und Tags in
`learn_A_language_packs` festgelegt (Commit `e4fb6b68`): `ipa` (Lautschrift der
Grundform, alle vier Kategorien) + `ipa_plural` (nur Nomen, flach wie
`plural`/`plural_audio`), `tags` = Objekt mit genau `topic`, `freq`, `sublevel`
(alle drei Pflicht, wenn `tags` vorhanden); `topic` 16 Werte (family, people,
home, food, health, work, time, nature, weather, leisure, transport, numbers,
colours, grammar, description, feelings), `freq` high|medium|low, `sublevel`
a1_1|a1_2; Felder optional, unbekannte Felder im Eintrag = Fehler
(`_checkUnknownEntryFields`); Selbsttest 19/0, Validator 167.455 Prüfungen /
0 Fehler; kein Versionsbump (`1.40.0+83` bleibt); Issue geschlossen, #149/#153/
#151 entsperrt. Belege: `KNOWN_ISSUES.md` Abschnitt 1.
**Am 17.12.2026 (Ticket #149):** IPA-Lautschrift in allen acht Packs ergänzt –
2.488 `ipa`-Werte (je 81 Nomen, 125 Funktionswörter, 75 Adjektive, 30 Verben;
`packs_de` `4fdecfc`, `packs_en` `ea39010`, `packs_el` `34525f8`, `packs_es`
`ddec614`, `packs_fr` `2d33fbe`, `packs_it` `ee6524b`, `packs_pt` `fa3439b`,
`packs_ru` `99d54f5`); je Eintrag nur das Feld `ipa` eingefügt (311 Einfügungen,
0 Löschungen je Repo), keine ID-/Manifest-/Versionsänderung. Konventionen:
Lemma ohne Artikel, Klammer-Notizen und Satzzeichen nicht transkribiert,
Alternativen beidseitig mit ` / `, englische Verben inkl. `to`, Stress `ˈ`
(fr ohne Stresszeichen); `en` RP, `es` Kastilisch (θ), `pt` pt-BR (passend zu
Kokoro `p`), `de` Standard (r = ʁ/ɐ̯), `it` mit Gemination, `ru` mit
Vokalreduktion, `el` Standardgriechisch; Quelle espeak-ng 1.51 roh plus manuelle
Korrektur, offline. Validator: `ipa` ist Pflichtfeld in allen vier Kategorien
(`requiredEntryFields`, neues `requiredVerbFields`), `ipa_plural` bleibt leer;
Selbsttest 21/0, Validator 174.679 Prüfungen / 0 Fehler / 0 Warnungen
(`learn_A_language_packs` `be455787`, inkl. README-Abschnitt „IPA conventions“).
Kein Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0 bleiben). Issue
geschlossen; Belege in `KNOWN_ISSUES.md` Abschnitt 1 und `DATA_AND_PACKS.md`
Abschnitt 5.
**Am 17.12.2026 (Ticket #150):** Satzmuster als neue Kategorie
`language_dict/<lang>_sentence_patterns/<lang>_sentence_patterns_a1.json` in
allen acht Packs angelegt – je 3 Gruppen (`wunsch_besitz`, `fragen`, `person`),
7 Muster (`want_01`, `have_01`, `where_01`, `cost_01`, `from_01`, `live_01`,
`work_01`) mit `pattern` (Schablone mit `{X}`), `example`, 3 `variations` und
`note` (Zielsprache), kein Audio. Schema wie Lesetexte (`groups[]`),
`type: "sentence_patterns"`. Validator `_validateSentencePatterns` +
Selbsttest 26/0 (`learn_A_language_packs` `a567a8d2`), Validator 175.767
Prüfungen / 0 Fehler / 0 Warnungen, `tools/id_baseline.json` um
`sentence_patterns/a1` (7 IDs) erweitert; Pack-Commits `ca4f5ed` (de),
`e448238` (en), `7cbef54` (el), `8fb5bf8` (es), `17484f5` (fr), `b485817` (it),
`19a7a7e` (pt), `884a0e7` (ru). Kein App-Code, kein Versionsbump
(`1.40.0+83`, Packs 1.9.0/1.8.0 bleiben); App-Anzeige nicht Teil des Tickets,
Reihenfolge-/Gruppenprüfung bleibt #155.
**Am 17.12.2026 (Ticket #151):** Morphologie-Felder in allen acht Packs –
Nomen `gender` (`m|f|n|pl`, in `en` nicht erlaubt) und `plural_type`
(`regular|irregular|none`), Verben `conjugation_type`
(`regular|irregular|mixed`) und `separation` (nur `de`); Commits `3403a36` (de),
`8de283f` (en), `495a461` (el), `a767be0` (es), `4a52d59` (fr), `203cd71` (it),
`10f69a6` (pt), `4a21069` (ru), Validator/README `learn_A_language_packs`
`57e1236d` (Selbsttest 37/0, Validator 182.085 Prüfungen / 0 Fehler /
0 Warnungen). Kein App-Code, kein Versionsbump (`1.40.0+83`, Packs 1.9.0/1.8.0
bleiben), `tools/id_baseline.json` unverändert; Regeln in
`learn_A_language_packs/README.md` („Morphology (Ticket #151)“).
**Am 17.12.2026 (Ticket #152):** Vier optionale Listenfelder in allen acht Packs –
Verben `collocations` (genau 2; 10 Verben), `word_family` (2–3; 7 der 10 Verben),
`synonyms` (1–2; 5 Verben), `antonyms` (1–2; vier Gegensatzpaare), Nomen
`collocations` (10 Nomen), Adjektive `synonyms` (19 von 20, `opposite`
unverändert); Commits `c3e1171` (de), `2819700` (en), `144c0f4` (el), `913cd6e`
(es), `f10a678` (fr), `15d814b` (it), `e8e867f` (pt), `917a6e2` (ru),
Validator/README `learn_A_language_packs` `d8cbf933` (Selbsttest 47/0,
Validator 183.949 Prüfungen / 0 Fehler / 0 Warnungen). Kein App-Code, kein
Versionsbump (`1.40.0+83`, Packs 1.9.0/1.8.0 bleiben), `tools/id_baseline.json`
unverändert; Regeln in `learn_A_language_packs/README.md` („Collocations, word
families, synonyms, antonyms (Ticket #152)“).
**Am 18.12.2026 (Ticket #153):** Tags in allen acht Packs – je Lemma (311 je
Sprache: 81 Nomen, 125 Funktionswörter, 75 Adjektive, 30 Verben) ein Objekt
`tags` mit `topic`/`freq`/`sublevel` direkt nach `ipa`; Commits `9ae6fc9` (de),
`e33dc7d` (en), `bc003fd` (el), `6bf406a` (es), `93cb034` (fr), `908208d` (it),
`3b6bcc1` (pt), `aac2305` (ru) – je 33 Dateien, +1555 Zeilen, 0 Löschungen.
Verteilung je Sprache: topic time 60, description 52, grammar 52, food 26,
home 21, numbers 20, people 15, work 14, colours 12, leisure 9, family 7,
weather 7, feelings 5, nature 4, transport 4, health 3; freq high 168 / medium
136 / low 7; sublevel a1_1 221 / a1_2 90. Validator `learn_A_language_packs`
`da53728a`: `tags` Pflichtfeld in allen vier Kategorien (Eintrag und
Verb-Wurzel), neue Prüfung `_checkCrossLanguageTags` (Signatur
`topic|freq|sublevel` je `<kategorie>/<level>/<id>`, Mehrheit maßgeblich),
Selbsttest 51/0, Validator 213.805 Prüfungen / 0 Fehler / 0 Warnungen. Regeln und
Verteilung in `learn_A_language_packs/README.md` („Tags (Ticket #153)“). Kein
App-Code, kein Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0 bleiben),
`tools/id_baseline.json` unverändert; App liest die Tags noch nicht aus.
**Am 18.12.2026 (Ticket #154 geprüft, offen):** Ist-Stand bestätigt – nur
`packs_de/grammar/grammar_de/grammar_de_a1/` hat Grammatikdateien (7 Dateien,
`l1: de`, Schema 2.0.0, 27–36 Blöcke, alle `content_status`/`review.status` =
`draft`, `reviewed_by: null`); `packs_en/el/es/fr/it/pt/ru`: `git ls-files
grammar` = 0, Manifest `contents` = `["language_dict","audio"]`. Entscheid:
Zuschnitt `l1` = Muttersprache, Ablage
`grammar/grammar_<l1>/grammar_<l1>_a1/grammar_a1_<l1>_<l2>.json` (passend zu
`packs_*/tools/build_packs.dart:98`) → 49 neue Dateien. Neue Arbeitspakete:
#156 (en), #157 (el), #158 (fr), #159 (es), #160 (pt), #162 (it), #163 (ru) für
die Daten, #161 für den App-Code (`GrammarManagerImpl.pathFor` fest auf
`grammar_de`, `_nativeLang()` nur `de`/`en`, `ui_languages` ungenutzt). Belegte
Lücken: der Validator (`learn_A_language_packs/tools/validate_packs.dart`)
prüft Grammatikdateien nicht (`grammar` nur als Topic-Wert Z. 109 und als
Manifest-`allowedContents` Z. 1651); Sätze mit `l1` ≠ de sind erst nach #161
ladbar. Kein App-Code, kein Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0
bleiben), kein Commit/Push; Befund als Kommentar in #154. Belege:
`KNOWN_ISSUES.md` Abschnitt 1.
**Am 19.12.2026 (Ticket #157):** A1-Grammatik mit **Muttersprache el** in
`learn_A_language_packs_el` angelegt – Commit `870f1a6` (gepusht), 7 Dateien
`grammar/grammar_el/grammar_el_a1/grammar_a1_el_{de,en,es,fr,it,pt,ru}.json`,
+16.029 Zeilen, 252 Blöcke (36 je Datei) und 756 Beispiele. Umgebaut aus den
vorhandenen Entwürfen: Texte als `{el: …}`, Tabellen als Text am Ende der
`explanation` (Vorbild-Stil), `level`/`order` in 10er-Schritten ergänzt,
`contrast` und `tags` neu formuliert, `pitfall {wrong, correct, why}`
(wrong/correct aus den Entwurfstexten, `why` = Original-Erklärung),
`quick_check {task{el}, solution}`. Kategorien je Datei nach de-Muster, nur
belegte: de 11, en 11, es 11, fr 9, it 10, pt 10, ru 10. Metadaten:
`schema_version 2.0.0`, `direction.l1 = el`, `l1_variant el-GR`,
`ui_languages ["el"]`, `content_version 0.1.0`, `content_status`/`review.status`
= `draft`, `reviewed_by: null`. Prüfskript gegen
`packs_en/grammar/grammar_en/grammar_en_a1/grammar_a1_en_de.json`: 15 Top-Level-
und 13 Blockfelder identisch, `order` eindeutig, keine `table`-Reste, 0 Fehler.
Keine Änderung an `language_dict/`, `audio/`, `manifest/`, `tools/`, `README.md`,
`packVersion`; kein Versionsbump (App `1.40.0+83`, `el_a1` 1.9.0 bleibt). Der
Validator prüft Grammatikdateien weiterhin nicht. Damit 21/49 Dateien aus #154.
Belege: `KNOWN_ISSUES.md` Abschnitt 1, `DATA_AND_PACKS.md` Abschnitt 5.
**Am 19.12.2026 (Ticket #158):** A1-Grammatik mit **Muttersprache fr** in
`learn_A_language_packs_fr` – Commit `c82c729` (gepusht): 7 Dateien
`grammar/grammar_fr/grammar_fr_a1/grammar_a1_fr_{de,en,el,es,it,pt,ru}.json`,
180 Blöcke (25–30 je Datei) und 518 Beispiele. Die Dateien lagen bereits
schema-nah im Arbeitsbaum, aber flach unter `grammar/grammar_a1_fr_<l2>.json`
(von `tools/build_packs.dart:98` nicht erfasst). Geändert wurden nur: Ablage
verschoben, `ui_languages` `["fr","<l2>"]` → `["fr"]`, `content_version`
`0.3.0` → `0.1.0`, `l1_variant` `fr-CH` → `fr-FR` vereinheitlicht,
Top-Level-Feldreihenfolge wie Vorbild. Unverändert: Textmaps mit `fr` +
Zielsprache (verlustfrei), `prerequisites`/`exam_focus` (App-Modell
`GrammarBlock` kennt beide), Kategorien 11–12 aus dem Entwurf. Prüfskript:
15 Top-Level-Felder, alle Pflicht-Blockfelder, keine unbekannten Felder,
`order` eindeutig, keine leeren Kategorien, 0 Fehler. Keine Änderung an
`language_dict/`, `audio/`, `manifest/`, `tools/`, `README.md`, `packVersion`;
kein Versionsbump (App `1.40.0+83`, `fr_a1` 1.9.0 bleibt), Issue geschlossen.
Damit 28/49 Dateien aus #154. Belege: `KNOWN_ISSUES.md` Abschnitt 1,
`DATA_AND_PACKS.md` Abschnitt 5.
**Am 19.12.2026 (Tickets #159 es, #160 pt, #162 it, #163 ru):** Die vier letzten
A1-Grammatik-Sätze angelegt – Commits `fa05dbe` (`packs_es`, 190 Blöcke, 563
Beispiele), `a6cc8e6` (`packs_it`, 185/502), `6942382` (`packs_pt`, 183/471),
`2024dac` (`packs_ru`, 194/474), alle gepusht. Ablage wie bei #157/#158:
`grammar/grammar_<l1>/grammar_<l1>_a1/grammar_a1_<l1>_<l2>.json` (die Entwürfe
lagen flach unter `grammar/grammar_a1_<l1>_<l2>.json`, von
`tools/build_packs.dart:98` nicht erfasst). **Zusätzlich waren die IDs zu
normalisieren** – im Entwurf fehlte teils die Zielsprache (`gr_a1_syn_001`), teils
stand die falsche Sprache im Präfix (`pt_a1_bhv_001`, `gr_a1_es_en_qst_001`,
`gr_a1_it_…` in Dateien mit `l2=de/ru`); neues Schema `gr_a1_<l2>_<bereich>_<nnn>`
(Bereiche `vrb, syn, qst, nou, pro, adj, bhv, mdl, con, det, cas, art, cop, par,
pinf`), `prerequisites` mitgezogen und auf existierende IDs geprüft. Weiter:
`ui_languages [<l1>]`, `content_version 0.1.0`, `l1_variant` `es-ES`/`it-IT`/`pt-PT`/
`ru-RU`, Feldreihenfolge wie Vorbild; Textmaps behalten l1 + Zielsprache
(verlustfrei), `prerequisites`/`exam_focus` bleiben. Unabhängige Prüfskripte über
alle vier Packs: 7 Dateien je Pack, 15 Top-Level-Felder, Pflicht-Blockfelder,
keine unbekannten Felder, `order` eindeutig, keine leeren Kategorien, IDs packweit
eindeutig → 0 Fehler. Kein Versionsbump, keine Änderung an `language_dict/`,
`audio/`, `manifest/`, `tools/`, `README.md`, `packVersion`; Issues geschlossen.
**Damit sind alle 49 neuen Dateien aus #154 vorhanden** (8 Packs × 7 = 56). Offen:
#161 (App-Code) und der gemeinsame Release-Schritt (`packVersion` + Manifest +
Release + zentrales Manifest). Belege: `KNOWN_ISSUES.md` Abschnitt 1,
`DATA_AND_PACKS.md` Abschnitt 5.
**Am 19.12.2026 (Ticket #161):** Grammatik für Muttersprachen ≠ de ladbar – Commit
`964e76d` (gepusht), Version `1.40.0+83` → **`1.41.0+84`**. `GrammarManager.load()`
hat den Parameter `nativeLanguage`; `GrammarManagerImpl.pathFor(level, language,
nativeLanguage:)` bildet `grammar/grammar_<l1>/grammar_<l1>_<lvl>/grammar_<lvl>_<l1>_<l2>.json`
(Default `l1` = `de`). Fehlt der L1-Satz, fällt der Loader auf den deutschen Satz
zurück ([`defaultNativeLanguage`], `_isMissing` erkennt fehlende Dateien auch im
Fake-/Real-FileService); `lastNativeLanguage` liefert das tatsächlich geladene L1 für
den Session-Snapshot. `grammar_screen.dart:_nativeLang()` gibt jetzt `userData.mLang`
(Fallback `de`) zurück statt nur `de`/`en`. `SessionManager` schreibt `l1` in die
`grammar_block`-Args und lädt beim Restore damit; Snapshots ohne `l1` werden auf `de`
gesetzt. Tests: +3 in `test/grammar_test.dart`, +2 in `test/session_manager_test.dart`;
`flutter test` 538 grün, `flutter analyze` „No issues found!“. Hinweis: Im ersten
Gesamt-Testlauf schlug `pack_manager_test.dart › Start-Recovery entfernt verwaiste
temporäre Dateien` fehl (nicht von #161 berührt) – einzeln und im zweiten Gesamtlauf
grün, also ein Flake im Parallellauf. Kein Daten-Repo berührt. Belege:
`KNOWN_ISSUES.md` Abschnitt 1, `DATA_AND_PACKS.md` Abschnitt 5.
**Am 19.12.2026 (Release `a1-v1.10.0`, Abschluss von #154):** Alle acht Packs
gemeinsam released – `packVersion` 1.9.0/1.8.0 → **1.10.0**, Build je Pack
(`dart tools/build_packs.dart`), Manifest-`contents` überall
`["language_dict","audio","grammar"]`, `min_app_version` bleibt `1.28.0`.
Größen/SHA-256: de 120.761.250 / `72a6d097…`, en 118.394.526 / `71c1c914…`,
el 119.720.421 / `3d0cc968…`, es 112.416.187 / `50a365cd…`, fr 110.879.051 /
`5027b716…`, it 128.063.371 / `8838ce2d…`, pt 107.587.669 / `4f4bbca3…`,
ru 144.725.197 / `c2f5f2c6…`. Pack-Commits `197be37` (de), `16545c3` (en),
`00d3ce7` (el), `a2583ca` (es), `64ccbbc` (fr), `57ec6a8` (it), `194027c` (pt),
`c636114` (ru); GitHub-Releases `a1-v1.10.0` je Repo (Assets geprüft, Größen
identisch zum Manifest). Zentrales Manifest `learn_A_language_packs` `fd7367fb`
(8 Packs, Top-Level `version: "1.10.0"`, 918,0 MB). Doku: Pack-README
Abschnitt „Versioning / Releasing“ ergänzt, App-READMEs auf `1.41.0+84`
nachgezogen. Kein neuer Code-Bump nötig (App `1.41.0+84` aus #161 liest die
neuen Dateien). Belege: `KNOWN_ISSUES.md` Abschnitt 1,
`DATA_AND_PACKS.md` Abschnitt 5.
**Am 19.12.2026 (Ticket #155):** Konsistenzprüfung erweitert – der Validator
(`learn_A_language_packs/tools/validate_packs.dart`) vergleicht jetzt zusätzlich
Reihenfolge und Gruppenzuordnung über alle acht Sprachen
(`_checkCrossLanguageOrder`, `_checkCrossLanguageGroups`; Mehrheit maßgeblich,
Abweichung = Fehler/Exit 1; Lesetexte/Satzmuster über `groups[].id`, Verben
ohne `group`); Selbsttest 55/0 (4 neue Fixtures), Validator-Lauf 213.805
Prüfungen / 0 Fehler / 0 Warnungen, Ist-Datenstand in allen Kategorien
identisch (0 Abweichungen). Auslösung bei Pack-Änderungen: reusable Workflow
`learn_A_language_packs/.github/workflows/validate-cross.yml`
(`on: workflow_call`) plus je `.github/workflows/cross-language-validation.yml`
in den acht Sprach-Repos (Push auf `language_dict/**`, `audio/**`,
`manifest/**`, kein Secret nötig). README-Abschnitt „Cross-language order and
groups (Ticket #155)"; `tools/id_baseline.json` unverändert, kein Versionsbump
(App `1.41.0+84`, Packs 1.10.0); Issue #155 am 19.12.2026 mit Befund-Kommentar
geschlossen (Workflow-Lauf bei einer echten Datenänderung steht noch aus). Die
Versionen der Sprachpakete dürfen weiterhin auseinanderlaufen – der
Validator vergleicht sie nicht über Sprachen. Belege: `KNOWN_ISSUES.md`
Abschnitt 1, `DATA_AND_PACKS.md` Abschnitt 5.
Bei größeren Änderungen wird dieser Kopf aktualisiert.

## Wann welche Datei?

| Aufgabe | Lies |
|---|---|
| Einstieg, State Management, Navigation, Screens, Fehlerbehandlung | `ARCHITECTURE.md` |
| JSON-Daten, Benutzer/Fortschritt, Sprachpakete, Manifest, Installation | `DATA_AND_PACKS.md` |
| Aussprache, Audiodateien, Stimmen, Beispielsätze | `AUDIO.md` |
| Tests, CI, Validatoren, Werkzeuge | `TESTING_CI.md` |
| Warum etwas so gebaut ist (Offline-First, Routing, Pack-Ablage …) | `DECISIONS.md` |
| Offene Tickets, bekannte Doku-Diskrepanzen, Risiken | `KNOWN_ISSUES.md` |

## Pflicht-Kontext (kurz)

- Flutter (Dart SDK >= 3.1.0), Provider/ChangeNotifier, `MaterialApp.routes`.
- Lokale Persistenz als JSON im App-Dokumentverzeichnis (`path_provider`).
- Sprachdaten sind **nicht** im App-Bundle: sie werden als Kurs-ZIPs installiert.
- Offline-First ist hartes Kriterium (`CONTRIBUTING.md`).

## Pflege-Regeln

- Nach Architektur-/Format-/CI-Änderungen: betroffene Datei prüfen und anpassen.
- Jede technische Aussage nennt eine konkrete Datei (möglichst mit Zeile/Klasse).
- Erledigte Punkte in `KNOWN_ISSUES.md` als erledigt markieren, nicht löschen.
- Keine Kopien von README oder Quellcode; keine Datei „auf Vorrat“.
- Veraltete Angaben korrigieren statt überschreiben (kurze Historie genügt).
- Kleine Codeänderungen ohne Architekturwirkung brauchen keine Doku-Änderung.
- Cline weist bei relevanten Änderungen auf nötige Aktualisierungen hin; die
  Entscheidung über Änderungen und Commits trifft der Nutzer.
