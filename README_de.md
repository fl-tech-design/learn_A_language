# Learn A Language

Eine leistungsstarke, **offline** nutzbare Sprachlern-App **ohne Werbung**, optimiert für Android, Linux Desktop und Windows 11.

**[English](README.md) | [Français](README_fr.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md) | [Português](README_pt.md)**

## Offline-First (Grundanforderung)

Diese App **muss** nach der Installation **ohne Internetverbindung** voll funktionsfähig sein. Das ist eine harte Design-Restriktion, die jede zukünftige Funktion und Abhängigkeit bestimmt.

- **Online nur erlaubt für:** App-Installation/-Updates und das Herunterladen von Sprachpaketen (Language-ZIPs).
- **Online verboten für:** die App-Nutzung, Sync, Analytics, Cloud-Dienste oder jegliche Server-/API-Aufrufe im laufenden Betrieb.

**Regel:** Keine Abhängigkeit darf im laufenden Betrieb Internet voraussetzen. Jedes neue Feature und jede neue Dependency **muss** diese Restriktion erfüllen – andernfalls wird sie nicht akzeptiert.

> `pubspec.yaml`-Prüfung (16.12.2026): keine versteckten Online-Abhängigkeiten. Die einzige Netzwerk-Bibliothek (`http`) dient ausschließlich dem erlaubten Sprachpaket-Download; Audiowiedergabe nutzt ausschließlich lokale Dateien.

## Aktueller Stand

| Komponente | Wert |
|---|---|
| Commit-Hash (Code-Stand) | `1789771609742b12ed213759b3c537b22e5210fb` (`1789771`) |
| Branch | `main` |
| App-Version | `1.47.0+94` (`pubspec.yaml`) |
| Datum | 17.12.2026 |

> Dieser Abschnitt wird bei jeder relevanten Änderung (z. B. vor Analyse-Berichten) aktualisiert, damit der dokumentierte Code-Stand reproduzierbar bleibt (Ticket #57). Die Version wird ausschließlich in `pubspec.yaml` gepflegt (`<version>+<build>`).

## Hauptfunktionen

- **100% Offline & Werbefrei**: Alle Daten werden lokal auf dem Gerät gespeichert. Keine Tracker, keine Werbung, keine externen Abhängigkeiten für den Kernbetrieb.
- **Spaced-Repetition-System**: 9 Levels (0–8) mit linearen Wiederholungsintervallen von 1–8 Tagen; ab Level 8 gilt ein Wort als gelernt und bleibt im Umlauf (16, 32, 64, 128, 256 Tage – Deckel 256).
- **Prüfung pro Kurs**: Freischaltung, sobald alle Wörter den grünen Haken haben; 30 Aufgaben aus Leseverstehen, Grammatik und Wortschatz (60 % zum Bestehen, offline, ohne Zeitlimit).
- **Day-Streak-Logik**: Motivationsfördernde Anzeige und Berechnung von aufeinanderfolgenden Lerntagen.
- **Lernmodi**: Pro Kategorie neue Wörter, fällige Wörter und bereits gelernte Wörter; die Sitzungsgröße ist wählbar (3, 5 oder 10 Wörter).
- **Lernfortschritt-Übersicht**: Eine schreibgeschützte Worttabelle pro Kategorie mit dem aktuellen Level jedes Wortes und farbigen Level-Badges (grau = neu, grün = gelernt).
- **Spielmodi**: Ein „Turbo"-Quiz für bereits gelernte Vokabeln sowie Kreuzworträtsel, Hangman, Lückentext und Wortsuche – jeweils mit eigener Schwierigkeitsauswahl.
- **Grammatik**: Themenliste mit optionalem CEFR-Niveau-Filter und einer Detailansicht pro Thema.
- **Dialoge**: Die Dialoge des Kurses als Liste; jeder Gesprächsbeitrag ist als Audio abspielbar.
- **Lesetexte**: Gruppierte Lesetexte mit Verständnisfragen, die sofort ausgewertet werden (es wird kein Fortschritt gespeichert).
- **Lokale Benutzerverwaltung**: Registrierung, Login und Verwaltung mehrerer Benutzerprofile direkt auf dem Gerät.
- **Sprachpaketverwaltung**: Sprachen werden bei Bedarf als Kurs-ZIPs installiert, aktualisiert und entfernt – keine Sprache ist vorinstalliert.
- **Cross-Platform**: Läuft nativ auf Android, Linux Desktop und Windows 11 (x64).

## Technologie-Stack

- **Framework**: Flutter (Dart, SDK >= 3.1.0; die CI baut mit Flutter 3.47.9)
- **State Management**: Provider (ChangeNotifier)
- **Navigation**: `MaterialApp.routes`-Routen-Tabelle mit `Navigator.pushNamed` (deklaratives Routing)
- **Datenpersistenz**: Lokale JSON-Speicherung via path_provider (mit automatischem Asset-Copy beim ersten Start)
- **Audio**: `audioplayers`, ausschließlich lokale Dateien
- **Netzwerk**: `http` ausschließlich für Sprachpaket-Downloads; `archive` entpackt die Kurs-ZIPs
- **Lokalisierung**: Flutter l10n (`lib/l10n/app_<lang>.arb`, `generate: true`); UI-Sprachen de, en, es, fr, ru, el, it, pt
- **UI/Design**: Plattform-Standardschriften mit Fallback-Kette (keine gebündelten Fonts, Ticket #112) und ein massgeschneidertes AppTheme für ein konsistentes Erscheinungsbild.

## Unterstützte Plattformen

| Plattform | Status | Hinweise |
|---|---|---|
| Android | unterstützt | Application ID `io.github.fltechdesign.learn_a_language`; Installation via ADB, Drahtlos-Debugging ab Android 11 |
| Linux Desktop | unterstützt | Build benötigt die GTK-3- und GStreamer-Entwicklungspakete aus dem CI-Workflow |
| Windows 11 (x64) | unterstützt | Ein Release-Build ist nur unter Windows möglich; der komplette Bundle-Ordner wird weitergegeben |

## Architektur

- **Start**: `main.dart` verdrahtet nur Services und States; der `LoadingScreen` (Route `/`) erledigt Dateisystem-Init, Asset-Copy, Auto-Login und genau einen Vokabel-Init-/Migrationslauf.
- **State (Provider/ChangeNotifier)**: `DataState` (Base-/App-Daten, UI-Sprache, Farben, installierte Wörterbücher), `NavigationState` (Wortmodus, gewählte Kategorie, aktiver Kurs) und `UserState` (aktiver Benutzer und Fortschritt). Speicherprobleme laufen über den `StorageErrorBus`.
- **Services**: `FileService` (JSON-I/O, Pfad-Containment, Erkennung der Wörterbuch-Layouts), `UserManager`, `VocabManager`/`VocabQueries` (Level und Fälligkeit), `PackManager` (Manifeste, Installation/Deinstallation, Recovery), `AudioService`, `GrammarManager`, `DialogueService`, `ReadingService`, `SessionManager` (Session-Wiederherstellung) und `StorageSpace` (Speicherplatz-Prüfung).
- **Routing**: `lib/routes.dart` ist die einzige Quelle (`AppRoutes`-Konstanten plus `appRoutes`-Tabelle); bewusst kein GoRouter.
- **Datenablage**: Im App-Dokumentverzeichnis (aufgelöst über `path_provider`) liegen `data_base/base_data.json`, `data_app/app_data.json`, die Benutzerprofile in `data_app/files_user/data_<user>.json`, der Session-Stand `data_app/last_session.json` sowie `language_dict/`, `audio/`, `grammar/` und die Pack-Marker.
- **Kurs-Kontext**: Die Zielsprache folgt dem geöffneten Kurs, nicht der Muttersprache; Wörterbuch-Zugriffe und Audio nutzen denselben Kurs-Kontext.
- **Fehler**: I/O-Probleme lösen `PersistenceException`/`PathRejectedException` aus und werden über den `StorageErrorBus` angezeigt; ein defektes `app_data.json` wird beim Start rekonstruiert.

## Projektstruktur

Das Projekt folgt einer sauberen, modularen Architektur im `lib/`-Verzeichnis, die Wartbarkeit und Skalierbarkeit gewährleistet:

```
lib/
├── main.dart                          # Einstiegspunkt der App (Services + Provider-Verdrahtung)
├── routes.dart                        # Zentrale Routen-Tabelle (AppRoutes + appRoutes)
├── managers/                          # DataState, NavigationState, UserState und die Manager
│                                      # (User, Vocab, VocabQueries, Grammar, Session)
├── models/                            # JSON-Modelle (App, Vocab, Grammar, Dialogue,
│                                      # Reading, Alphabet, Sprachkatalog)
├── screens/                           # UI-Ansichten und reine Dart-Spiel-Logik
│   ├── loading_screen.dart            # Splash/Init, Asset-Copy, Auto-Login, Vokabel-Migration
│   ├── start_screen.dart              # Hauptmenü / Startseite
│   ├── learning_screen.dart           # Auswahl von Kurs und Kategorie
│   ├── top_category_screen.dart       # Sammlungsliste einer Dach-Kategorie
│   ├── collection_screen.dart         # Sammlung mit ihren Unterkategorien
│   ├── category_screen.dart           # Unterkategorie mit Lern-Modi (Neu/Fällig/Gelernt)
│   ├── word_screen.dart               # Wort-Lernkarten (Anzeige & Antwortprüfung)
│   ├── due_word_screen.dart           # Wiederholung fälliger Wörter (Spaced Repetition)
│   ├── progress_group_screen.dart     # Read-only Worttabelle je Kategorie mit Level-Badges
│   ├── dialogue_screen.dart           # Kurs-Dialoge mit Audio pro Gesprächsbeitrag
│   ├── reading_screen.dart            # Lesetexte mit Verständnisfragen
│   ├── grammar_screen.dart            # Grammatik-Themenliste (optional nach Niveau filterbar)
│   ├── grammar_detail_screen.dart     # Detailansicht eines Grammatik-Themas
│   ├── game_choose_screen.dart        # Hub „Spiel wählen“
│   ├── game_screen.dart               # Turbo-Quiz (Leben, Punkte, Timer)
│   ├── turbo_lv_select_screen.dart    # Turbo-Schwierigkeitsauswahl
│   ├── crossword_screen.dart          # Kreuzworträtsel-Spielscreen
│   ├── crossword_lv_select_screen.dart# Kreuzworträtsel-Schwierigkeitsauswahl
│   ├── hangman_screen.dart            # Hangman-Spielscreen
│   ├── hangman_lv_select_screen.dart  # Hangman-Schwierigkeitsauswahl
│   ├── fill_in_screen.dart            # Lückentext-Spiel (Beispielsätze mit Lücken)
│   ├── fill_in_lv_select_screen.dart  # Lückentext-Schwierigkeitsauswahl
│   ├── word_search_screen.dart        # Wortsuch-Spielscreen
│   ├── word_search_lv_select_screen.dart  # Wortsuch-Schwierigkeitsauswahl
│   ├── crossword_engine.dart          # Kreuzworträtsel-Logik (pure Dart, ohne Flutter)
│   ├── fill_in_engine.dart            # Lückentext-Logik (pure Dart, ohne Flutter)
│   ├── hangman_engine.dart            # Hangman-Logik (pure Dart, ohne Flutter)
│   ├── word_search_engine.dart        # Wortsuch-Gitter-Logik (pure Dart, ohne Flutter)
│   ├── settings_screen.dart           # Einstellungen (Auto-Login, Wörter pro Sitzung, Benutzer)
│   └── word_labels.dart               # Label-Helfer für die Wort-UI
├── services/                          # FileService, PackManager, AudioService, GrammarManager,
│                                      # DialogueService, ReadingService, StorageSpace,
│                                      # StorageErrorBus und die Pack-Pfad-Konventionen
├── widgets/                           # Wiederverwendbare UI-Komponenten (app_widgets, version_label)
├── dialogs/                           # Info-, Login-, Benutzer-, Limit-, GameOver-,
│                                      # Bestätigungs-Dialoge
├── theme/                             # Zentrale Farbpalette und ThemeData
└── l10n/                              # ARB-Dateien + generierte AppLocalizations

test/                                  # Unit- und Widget-Tests (flutter test)
assets/                                # data_app, data_base, fonts, game_assets, images
```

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

**Build-Policy:** immer den **Release**-Build verwenden. Einen **Debug**-Build
nur als Ausnahme, wenn ein Release-Build nicht installierbar ist oder explizit
debuggt werden muss.

> Release-Builds werden mit dem **Release-Keystore** des Projekts signiert,
> gelesen aus `android/key.properties` (nie committet; siehe
> [RELEASE_SIGNING.md](RELEASE_SIGNING.md) für Einrichtung, Backup und
> Store-Hinweise). Debug-Builds nutzen weiterhin den Android-**Debug-Keystore**.
> Release- und Debug-Builds haben daher *unterschiedliche* Signaturen: Ein
> Release-APK lässt sich nicht über einen Debug-Build — oder über ältere,
> debug-signierte `com.example…`-Builds — installieren, ohne ihn vorher zu
> deinstallieren (Deinstallieren löscht lokale Benutzerdaten). Ohne
> `android/key.properties` fallen Release-APKs auf Debug-Signierung zurück und
> Bundle-(AAB-)Builds werden abgelehnt.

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
4. **Release**-APK bauen und über die aktuelle App installieren (behält alle
   Daten):
   flutter build apk --release
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-release.apk

Nur als Ausnahme (z. B. wenn die Release-Installation fehlschlägt oder zum
Debuggen):
   flutter build apk --debug
   adb -s IP:PORT install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` ersetzt die App und behält ihre Daten. Bei „signature mismatch“ hat die
> installierte App eine andere Signatur — **nicht deinstallieren** (das löscht
> Benutzerdaten); stattdessen den passenden Build-Typ/Keystore verwenden.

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

## Benutzerverwaltung

- Profile liegen lokal in `data_app/files_user/data_<user>.json`; die Liste der registrierten Benutzer und der aktive Login stehen in `data_app/app_data.json`. Nichts verlässt das Gerät.
- Profile werden in den Einstellungen angelegt, angemeldet und gelöscht; mehrere Profile können auf einem Gerät nebeneinander bestehen.
- Der optionale automatische Login („Angemeldet bleiben“) überspringt den Login-Dialog beim Start.
- Die Muttersprache und die Sitzungsgröße (3, 5 oder 10 Wörter) werden ebenfalls in den Einstellungen festgelegt.
- Das Löschen eines Profils entfernt seine Fortschrittsdatei (`data_<user>.json` inklusive Backup). Installierte Sprachpakete und die App-Daten bleiben unberührt.

## Lernsystem

- Jeder Vokabel-Eintrag hat ein Level ab 0: 0 = neu, 1–8 = Wartezeit 1–8 Tage, ab 9 = 16, 32, 64, 128, 256 Tage (Deckel 256); als gelernt zählt ab Level 8 (grüner Haken, bleibt im Umlauf).
- Eine Kategorie bietet die neuen Wörter, die fälligen Wörter (Spaced Repetition) und die gelernten Wörter; die Fällig-Liste ergibt sich aus Level und dem gespeicherten `review_due`-Datum.
- Die Sitzungsgröße (3, 5 oder 10 Wörter) wird in den Einstellungen gewählt und begrenzt, wie viele Karten eine Sitzung zeigt.
- Der Day-Streak zählt aufeinanderfolgende Lerntage und wird auf der Startseite angezeigt.
- Die Fortschrittstabelle pro Kategorie ist schreibgeschützt und zeigt jedes Wort mit seinem Level-Badge (grau = neu, grün = gelernt).

## Spielmodi

- **Turbo** fragt ausschließlich bereits gelernte Vokabeln ab und läuft mit Leben, Punkten und Timer.
- **Kreuzworträtsel**, **Hangman**, **Lückentext** und **Wortsuche** haben jeweils eine eigene Schwierigkeitsauswahl und nutzen den Wortschatz des aktiven Kurses.
- Die gesamte Spiel-Logik steckt in reinen Dart-Engines (`crossword_engine.dart`, `fill_in_engine.dart`, `hangman_engine.dart`, `word_search_engine.dart`) und wird ohne Flutter getestet.
- **Grammatik** ist unabhängig vom SRS: Eine Themenliste (optional nach CEFR-Niveau gefiltert) öffnet eine Detailansicht.
- **Dialoge** listet die Dialoge des aktiven Kurses; jeder Gesprächsbeitrag spielt sein Audio ab.
- **Lesetexte** arbeiten dreistufig (Gruppen → Texte → Text mit Fragen); Antworten werden sofort ausgewertet, es wird kein Fortschritt gespeichert.

## Sprachpaketverwaltung

- Keine Sprache ist vorinstalliert (Ticket #68). Eine Sprache wird bei Bedarf in der App installiert, aktualisiert und entfernt.
- Quelle: ein Repository pro Sprache (`fl-tech-design/learn_A_language_packs_<lang>`). Die App lädt das Manifest `main/manifest/manifest.json` aller Kurssprachen parallel und führt sie zu einem Kurskatalog zusammen; fällt ein Repository aus, fehlen nur dessen Kurse.
- Ein Kurs-Pack pro Sprache und Level (ID `<lang>_<level>`). Ein Manifest-Eintrag enthält Version, Größe, SHA-256, Release-URL und `min_app_version`.
- Installationsablauf: Prüfung gegen `min_app_version` → Speicherplatz-Vorabprüfung → streamender Download → Größen- und SHA-256-Prüfung → Entpacken. Die Installation ist transaktional (Staging + Backup + Journal); unterbrochene Vorgänge werden beim nächsten Start wiederhergestellt.
- Installierte Wörterbücher liegen in der flachen Ablage `language_dict/<lang>_<category>/…`; Audio- und Grammatikdateien liegen daneben.
- Die App vergleicht die Manifest-Version mit dem installierten Marker und bietet Updates pro Kurs an. Die Deinstallation arbeitet marker-basiert: Dateien, die andere Kurse mitnutzen, bleiben erhalten, der Benutzerfortschritt bleibt unberührt.
- Nach der Installation arbeitet die App vollständig offline; Quellen, Formate und Release-Ablauf der Pakete sind im Repository `learn_A_language_packs` dokumentiert.

## Entwicklung und Tests

- Voraussetzungen: Flutter SDK (Dart >= 3.1.0); die CI pinnt Flutter **3.47.9**, damit lokale und CI-Ergebnisse übereinstimmen.
- `flutter pub get` installiert die Abhängigkeiten; die Lokalisierung wird aus `lib/l10n/app_*.arb` generiert (`generate: true` in `pubspec.yaml`, Konfiguration in `l10n.yaml`).
- `flutter analyze` prüft mit den Regeln aus `analysis_options.yaml` (`flutter_lints` plus Projektregeln).
- `flutter test` führt die Unit- und Widget-Tests in `test/` aus. Die Services akzeptieren injizierte Abhängigkeiten (`baseDirOverride`, eigene Asset-/HTTP-Clients), daher brauchen die Tests weder Gerätespeicher noch Netzwerk.
- `.github/workflows/ci.yml` führt Analyze + Tests aus und baut Linux (Release), Android (Debug-APK — die CI hat keinen Keystore) sowie Windows (Release). Der Linux-Job installiert GTK 3, CMake/Ninja/Clang und die GStreamer-Entwicklungspakete; der Windows-Job installiert `unzip`.
- `CONTRIBUTING.md` verlangt ein erfolgreiches `flutter test` vor jedem Pull Request.

## Release-Prozess

- **Version**: ausschließlich in `pubspec.yaml` als `<version>+<build>` gepflegt; der Build-Teil ist der Android-`versionCode` und darf nie kleiner werden. Gradle übernimmt `versionName`/`versionCode` aus Flutter.
- **Android**: Application ID `io.github.fltechdesign.learn_a_language`. Die Signierung wird aus `android/key.properties` gelesen (nie committet). Damit werden APK und AAB mit dem echten Schlüssel signiert; ohne die Datei bleibt ein Release-APK debug-signiert und ein AAB-Build wird abgelehnt. Einrichtung, Backups und Store-Hinweise: [`RELEASE_SIGNING.md`](RELEASE_SIGNING.md).
- **Builds**: `flutter build apk --release`, `flutter build appbundle --release` (benötigt `key.properties`), `flutter build linux --release`, `flutter build windows --release` (nur auf einem Windows-Host; der komplette Bundle-Ordner wird weitergegeben).
- **Installation/Update auf dem Gerät**: bevorzugt der Release-Build mit `adb install -r` (behält Benutzerdaten); siehe WLAN-Abschnitt oben.
- **Sprachpakete** werden separat in den Sprach-Repositories veröffentlicht und in `learn_A_language_packs` zusammengeführt; jedes Pack nennt die benötigte `min_app_version`.

## Lizenz

Dieses Projekt wird als werbefreie, offline-first Anwendung entwickelt und dient dem Fokus auf effektives, ungestörtes Lernen.

Es steht unter der **GNU General Public License, Version 3 oder später (GPL-3.0-or-later)** – siehe [`LICENSE`](LICENSE).

Die Sprachdaten (Wörterbücher, Grammatik, Dialoge, Lesetexte) stehen unter **CC BY-SA 4.0**. Drittanbieter-Bestandteile, TTS-Modelle und Namensnennungen sind in [`NOTICE`](NOTICE) aufgeführt; das Lizenzinventar mit offenen Fragen steht in [`LICENSES.md`](LICENSES.md).