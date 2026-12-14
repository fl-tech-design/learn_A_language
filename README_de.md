# Learn A Language

Eine leistungsstarke, **offline** nutzbare Sprachlern-App **ohne Werbung**, optimiert für Android, Linux Desktop und Windows 11.

**[English](README.md) | [Français](README_fr.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md) | [Português](README_pt.md)**

## Offline-First (Grundanforderung)

Diese App **muss** nach der Installation **ohne Internetverbindung** voll funktionsfähig sein. Das ist eine harte Design-Restriktion, die jede zukünftige Funktion und Abhängigkeit bestimmt.

- **Online nur erlaubt für:** App-Installation/-Updates und das Herunterladen von Sprachpaketen (Language-ZIPs).
- **Online verboten für:** die App-Nutzung, Sync, Analytics, Cloud-Dienste oder jegliche Server-/API-Aufrufe im laufenden Betrieb.

**Regel:** Keine Abhängigkeit darf im laufenden Betrieb Internet voraussetzen. Jedes neue Feature und jede neue Dependency **muss** diese Restriktion erfüllen – andernfalls wird sie nicht akzeptiert.

> `pubspec.yaml`-Prüfung (07.12.2026): keine versteckten Online-Abhängigkeiten. Die einzige Netzwerk-Bibliothek (`http`) dient ausschließlich dem erlaubten Sprachpaket-Download; Audiowiedergabe nutzt ausschließlich lokale Dateien.

## Aktueller Stand

| Komponente | Wert |
|---|---|
| Commit-Hash | `95308f9ccc5121eb2e4a8e6172053e98b599018e` (`95308f9`) |
| Branch | `main` |
| Datum | 26.11.2026 |

> Dieser Abschnitt wird bei jeder relevanten Änderung (z. B. vor Analyse-Berichten) aktualisiert, damit der dokumentierte Code-Stand reproduzierbar bleibt (Ticket #57).

## Hauptfunktionen

- **100% Offline & Werbefrei**: Alle Daten werden lokal auf dem Gerät gespeichert. Keine Tracker, keine Werbung, keine externen Abhängigkeiten für den Kernbetrieb.
- **Spaced-Repetition-System**: Wissenschaftlich fundierter Lernrhythmus mit 9 Levels (0–8) zur optimalen Gedächtnisverankerung.
- **Day-Streak-Logik**: Motivationsfördernde Anzeige und Berechnung von aufeinanderfolgenden Lerntagen.
- **Lern- & Spielmodi**: Inklusive eines "Turbo"-Spiels, das gezielt bereits gelernte Vokabeln abfragt, um das Wissen zu festigen.
- **Lokale Benutzerverwaltung**: Einfache Registrierung, Login und Verwaltung mehrerer Benutzerprofile direkt auf dem Gerät.
- **Lernfortschritt-Übersicht**: Eine schreibgeschützte Worttabelle pro Verb-Kategorie mit dem aktuellen Level jedes Wortes und farbigen Level-Badges (grau = neu, grün = gelernt).
- **Cross-Platform**: Läuft nativ und stabil auf Android, Linux Desktop und Windows 11 (x64).

## Technologie-Stack

- **Framework**: Flutter (Dart, SDK >= 3.1.0)
- **State Management**: Provider (ChangeNotifier)
- **Navigation**: `MaterialApp.routes`-Routen-Tabelle mit `Navigator.pushNamed` (deklaratives Routing)
- **Datenpersistenz**: Lokale JSON-Speicherung via path_provider (mit automatischem Asset-Copy beim ersten Start)
- **UI/Design**: Gebündelte Fonts (Jura, Boycott, LiberationSerif) und ein massgeschneidertes AppTheme für ein konsistentes Erscheinungsbild.

## Projektstruktur

Das Projekt folgt einer sauberen, modularen Architektur im `lib/`-Verzeichnis, die Wartbarkeit und Skalierbarkeit gewährleistet:

lib/
├── main.dart            # Einstiegspunkt der App
├── managers/            # Geschäftslogik (AppState, User, Vocab, Language)
├── screens/             # UI-Ansichten (Loading, Start, Learning, Settings, etc.)
│   ├── loading_screen.dart            # Splash-/Lade-Screen mit asynchroner Init & Auto-Login
│   ├── start_screen.dart              # Hauptmenü / Startseite
│   ├── category_screen.dart           # Unterkategorie mit Lern-Modi (Neu/Fällig/Gelernt)
│   ├── collection_screen.dart         # Sammlung mit ihren Unterkategorien
│   ├── learning_screen.dart           # Auswahl der Lern-Kategorien
│   ├── word_screen.dart               # Wort-Lernkarten (Anzeige & Antwortprüfung)
│   ├── due_word_screen.dart           # Wiederholung fälliger Wörter (Spaced Repetition)
│   ├── progress_screen.dart           # Fortschritts-Übersicht (read-only Sammlungen)
│   ├── progress_group_screen.dart     # Read-only Worttabelle je Kategorie mit Level-Badges
│   ├── settings_screen.dart           # Einstellungen (Auto-Login, Wörter pro Sitzung, Benutzer)
│   ├── game_choose_screen.dart        # Hub „Spiel wählen“
│   ├── game_screen.dart               # Turbo-Quiz-Spiel (Leben, Punkte, Timer)
│   ├── turbo_lv_select_screen.dart    # Turbo-Schwierigkeitsauswahl
│   ├── grammar_screen.dart            # Grammatik-Themenliste (optional nach Niveau filterbar)
│   ├── grammar_detail_screen.dart     # Detailansicht eines Grammatik-Themas
│   ├── crossword_screen.dart          # Kreuzworträtsel-Spielscreen
│   ├── crossword_lv_select_screen.dart# Kreuzworträtsel-Schwierigkeitsauswahl
│   ├── fill_in_screen.dart            # Lückentext-Spiel (Beispielsätze mit Lücken)
│   ├── fill_in_lv_select_screen.dart  # Lückentext-Schwierigkeitsauswahl
│   ├── hangman_screen.dart            # Hangman-Spielscreen
│   ├── hangman_lv_select_screen.dart  # Hangman-Schwierigkeitsauswahl
│   ├── word_search_screen.dart        # Wortsuch-Spielscreen
│   ├── crossword_engine.dart          # Kreuzworträtsel-Logik (pure Dart, ohne Flutter)
│   ├── fill_in_engine.dart            # Lückentext-Logik (pure Dart, ohne Flutter)
│   ├── hangman_engine.dart            # Hangman-Logik (pure Dart, ohne Flutter)
│   └── word_search_engine.dart        # Wortsuch-Gitter-Logik (pure Dart, ohne Flutter)
├── services/            # Dienste (z. B. FileService für JSON-Persistenz)
├── models/              # Datenmodelle
├── widgets/             # Wiederverwendbare UI-Komponenten
├── dialogs/             # Pop-ups und Dialoge (Info, Login, GameOver, etc.)
└── test/                # Unit- & Widget-Tests (flutter test)
├── theme/               # Zentrale Farbpalette und ThemeData

## Erste Schritte

### Voraussetzungen
- Flutter SDK (>= 3.1.0) installiert
- Ein Editor Deiner Wahl (z. B. VS Code oder Android Studio)

### Installation & Start

1. Repository klonen:
   git clone https://github.com/fl-tech-design/learn_A_language.git
   cd learn_A_language

2. Abhängigkeiten installieren:
   flutter pub get

3. App starten (z. B. auf Linux Desktop oder einem angeschlossenen Android-Gerät/Emulator):
   flutter run

### Installation über WLAN-Debugging (Android 11+, behält Benutzerdaten)

> Eine Installation über eine bestehende App **löscht niemals** die Daten.
> Daten gehen nur beim **Deinstallieren** der App verloren. Ein Update mit
> `install -r` behält alle lokalen Benutzerdaten (Wörter, Levels, Streaks).

Funktioniert auf Android 11+ mit aktiviertem **Drahtloses Debugging**. Der
Pairing-Port ist **dynamisch** — immer die auf dem Handy angezeigte IP/Port
verwenden.

1. Am Handy **Entwickleroptionen → Drahtloses Debugging** aktivieren und
   **„Gerät mit Code koppeln“** antippen. Das Handy zeigt nun eine IP, einen
   Port und einen 6-stelligen Pairing-Code.
2. Am Rechner koppeln und verbinden:
   adb pair IP:PORT <6-stelliger-Code>
   adb connect IP:PORT            # Port vom Handy verwenden
3. Verbindung prüfen (das Gerät muss in der Liste stehen):
   adb devices
4. Debug-APK bauen und über die aktuelle App installieren (behält alle Daten):
   flutter build apk --debug
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` ersetzt die App und behält ihre Daten. Bei „signature mismatch“ hat die
> installierte App eine andere Signatur (z. B. eine Release-Version) —
> Deinstallieren wäre nötig, daher immer den passenden Build-Typ verwenden
> (Debug → Debug).

### Windows 11 (Desktop)

**Voraussetzungen:** Flutter 3.47.9 (stable) und Visual Studio 2022 mit der
Workload **„Desktop development with C++“** (MSVC-Toolchain + Windows-10/11-SDK).
Ein Windows-Release-Build lässt sich **nur unter Windows** erzeugen — nicht unter
Linux.

1. Abhängigkeiten installieren:
   flutter pub get
2. Aus dem Quellcode starten:
   flutter run -d windows
3. Release-Bundle bauen:
   flutter build windows --release

Das Bundle liegt in `build\windows\x64\runner\Release\` (Programm
`learn_a_language.exe`, der Ordner `data\` und die benötigten DLLs). Es muss
**der komplette Ordner** weitergegeben werden — die EXE allein ist nicht
lauffähig. Auf Rechnern ohne VC++-Runtime ist die **Microsoft Visual C++
Redistributable (x64)** zu installieren.

Benutzerdaten (Profile, Lernfortschritt, installierte Sprachpakete, Audio) liegen
unter `%USERPROFILE%\Documents\` (aufgelöst über `path_provider`). Das
Arbeitsverzeichnis ist irrelevant, das Bundle kann also von einem beliebigen Ort
gestartet werden. Leitet Windows „Dokumente“ um (z. B. via OneDrive), wird
automatisch dieser Ordner verwendet. Der Windows-Build nutzt dieselbe
Datenablage-Struktur wie der Linux-Build, Sprachpakete werden also identisch
installiert und abgespielt.

## Lizenz

Dieses Projekt wird als werbefreie, offline-first Anwendung entwickelt und dient dem Fokus auf effektives, ungestörtes Lernen.

Es steht unter der **GNU General Public License, Version 3 oder später (GPL-3.0-or-later)** – siehe [`LICENSE`](LICENSE).

Die Sprachdaten (Wörterbücher, Grammatik, Dialoge, Lesetexte) stehen unter **CC BY-SA 4.0**. Drittanbieter-Bestandteile, TTS-Modelle und Namensnennungen sind in [`NOTICE`](NOTICE) aufgeführt; das Lizenzinventar mit offenen Fragen steht in [`LICENSES.md`](LICENSES.md).