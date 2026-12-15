# Projektgedächtnis – Index

Zentrale Einstiegsdatei für Cline. Nur die für die Aufgabe nötigen Dateien laden.

**Stand dieser Doku:** 15.12.2026 (Ticket #143), aufbauend auf dem Doku-Stand
zu #142/#124 (`c76e534`, `e95cfc7`). Geprüfter Dart-Code: Arbeitsstand Ticket
#143 (15.12.2026; `lib/services/network_status.dart`,
`lib/services/pack_manager.dart`, `lib/screens/word_screen.dart`); davor
`6f4eb17`. App-Version: `1.37.1+79` laut
`pubspec.yaml` (einzige Quelle, `RELEASE_SIGNING.md:115–121`). Bei größeren
Änderungen wird dieser Kopf aktualisiert.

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
