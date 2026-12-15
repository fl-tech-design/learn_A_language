# Offene Punkte und bekannte Probleme

Stand: 15.12.2026 (Ticket #142), Doku-Commit `c76e534`; geprüfter Dart-Code
`aad3709`. Unterscheidung: **Fehler** (belegt),
**Risiko** (plausibel, nicht bewiesen), **Idee** (Vorschlag). Keine
Ticket-Duplikate – offene Arbeiten bleiben in GitHub.

## 1. Offene Tickets (verifiziert über GitHub, 9 Issues + 2 PRs = 11 Einträge)

| Ticket | Titel / Bezug |
|---|---|
| #141 | Audio: Lizenzfälle el (CC BY-NC) und fr männlich (AGPLv3-Datensatz) bereinigen |
| #140 | Französisch: zweite Frauenstimme statt männlicher Stimme (Audio-Schema, Generatoren, Validator-Policy) |
| #139 | el-Datenfehler: `past.examples[5]` in `el_to_should.json` hat 1 statt 3 Einträge |
| #136 | Deutsche lokale Sprachausgabe für Cline in VS Code (WSL Ubuntu) |
| #135 | Technische Dokumentation und Projektstruktur aktualisieren |
| #124 | Adjektiv-Beispielsatz-Audio im WordScreen abspielen (Folge von #119) |
| #112 | Schriftarten auf native Schriftarten umschalten |
| #103 | A1-Zieldefinition und Roadmap für den Wortschatz (Epic/Tracking) |
| #59 | Optional: `MaterialApp.routes` → `onGenerateRoute`/Router-Klasse |

## 2. Bestätigte Doku-Diskrepanzen (Fehler) – gehören zu #135

| Befund | Beleg |
|---|---|
| „Aktueller Stand“ nennt Commit `95308f9` / 26.11.2026, real `aad3709` / 15.12.2026 | `README.md:22–24`, `README_de.md:22–24` |
| Strukturbaum nennt `progress_screen.dart` – Datei existiert nicht | `README.md:61`; real: `lib/screens/progress_group_screen.dart` |
| `reading_screen.dart`, `dialogue_screen.dart`, `top_category_screen.dart` fehlen im Baum; `test/`/`theme/` falsch eingeordnet | `README.md:50–86` |

Nicht duplizieren: Korrekturen laufen unter #135; hier nur als Befund geführt.

## 3. Risiken (nicht bewiesen)

| Risiko | Beleg |
|---|---|
| `pack_manager.dart` ist mit 1.603 Zeilen der größte Block (Manifest, Download, ZIP, Transaktion, Recovery in einer Datei) – Änderungen dort sind risikoreich | `lib/services/pack_manager.dart` |
| `docs/` liegt außerhalb des Repos und ist nicht versioniert; Analysen dort können unbemerkt veralten | `find docs` (Workspace-Ebene, kein Git-Repo) |
| `min_app_version` in den Manifesten koppelt App- und Pack-Releases: ein zu niedriger App-Stand blockiert Installationen | `packs_*/manifest/manifest.json` (`1.28.0`) |
| README-Drift entsteht erneut, weil der „Aktuelle Stand“-Block manuell gepflegt wird | `README.md:26` |
| Sprachpakete sind groß (`de_a1` 120,7 MB; `ru_a1` 144,6 MB) – Download/Platz bleibt kritischer Pfad | Manifeste `packs_*` |

## 4. Erledigt, aber für das Verständnis wichtig

- **#142 Projektgedächtnis aufgebaut** – erledigt 15.12.2026 (Doku-Commit
  `c76e534`, Korrektur-Commit mit Version `1.36.2+76`): `project_memory/` +
  `.clinerules/project_context.md`.
- Flache `language_dict`-Ablage (#125), transaktionale Installation (#127),
  streamender Download (#133), Windows-Plattform (#129), Release-Signierung
  (#128), Lizenzinventar (#132), Dialoge & Lesetexte (#134),
  deterministische Kurswahl (#74) – Details in `DECISIONS.md`.

## 5. Pflege dieses Dokuments

Neue Erkenntnisse mit Dateipfad und Befund ergänzen; erledigte Punkte als
„erledigt (Datum/Commit)“ markieren statt löschen. Offene Arbeiten nur mit
Ticketnummer referenzieren.
