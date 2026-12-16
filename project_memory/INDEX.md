# Projektgedächtnis – Index

Zentrale Einstiegsdatei für Cline. Nur die für die Aufgabe nötigen Dateien laden.

**Stand dieser Doku:** 16.12.2026 (Ticket #112, `563afdf`), aufbauend
auf dem Doku-Stand zu #144 (`4f209b4`) und #143/#142/#124 (`a14fd25`, `c76e534`,
`e95cfc7`). Geprüfter Dart-Code zu #112: `lib/theme/app_theme.dart` (Fallback-Kette)
plus die 10 weiteren Dateien ohne `fontFamily`; davor `390fb49`
(`lib/services/pack_manager.dart`, `test/pack_manager_test.dart`). App-Version:
`1.38.0+81` laut `pubspec.yaml` (einzige Quelle, `RELEASE_SIGNING.md:115–121`).
**Am 16.12.2026 geprüft:** Ticket #59 (Routing-Alternativen) bleibt
zurückgestellt (`lib/routes.dart`, `lib/main.dart`,
`lib/managers/session_manager.dart`; Befund in `KNOWN_ISSUES.md`, Abschnitt 1);
Ticket #139 (el-`past.examples[5]`) geprüft und **geschlossen** – Korrektur
`87f10a9` im Packs-Repo, Auslieferung folgt mit dem nächsten synchronen
Pack-Release (Befund in `KNOWN_ISSUES.md`, Abschnitte 1 und 4);
alle acht READMEs auf `563afdf` / `1.38.0+81` nachgezogen.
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
