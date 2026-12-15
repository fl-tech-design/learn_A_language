# Projektkontext (immer geladen)

Flutter-App **learn_A_language** (Offline-Sprachlern-App), Repo
`fl-tech-design/learn_A_language`. Dieses Repo enthält **keine** Sprachdaten –
die liegen in eigenen Repos `learn_A_language_packs_<lang>` (Ticket #108).

## Verbindliche Regeln

1. **Offline-First ist Pflicht** (`CONTRIBUTING.md`): Online nur für App-Install/
   -Update und Sprachpaket-Download. Keine Analytics-, Crash-, Ads- oder
   Remote-Config-SDKs.
2. **Keine optionalen Nacheiferungen**: nur umsetzen, was das Ticket verlangt.
3. **Keine Installation** von Paketen/Werkzeugen ohne ausdrückliche Freigabe.
4. **Keine Commits/Pushes** ohne ausdrückliche Freigabe des Nutzers.
5. **Versionierung** ausschließlich in `pubspec.yaml` (`<version>+<build>`,
   `RELEASE_SIGNING.md`). Ein Versionsbump wird **pro Arbeitsschritt vom Nutzer
   entschieden** – eine reine Dokumentationsänderung ist kein Feature-Bump.
6. **Doku-Quellen-Hierarchie**: Code > `README*.md` > historische Berichte.
   Der Ordner `docs/` liegt **außerhalb** dieses Repos (Workspace-Ebene) und
   enthält nur historische Analysen – nie als aktuellen Stand behandeln.

## Projektgedächtnis

Das aktuelle, geprüfte Wissen liegt in `project_memory/`. Bei Aufgaben zuerst
`project_memory/INDEX.md` lesen und nur die dort genannten Themendateien laden.

Änderungen an Architektur, Pack-Format, Audio-Schema, Tests/CI oder
Architekturentscheidungen: betroffene Gedächtnisdatei aktualisieren und den
Nutzer vor dem Commit fragen.
