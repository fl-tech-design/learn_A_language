# Lizenz- und Herkunftsinventar (Ticket #132)

**Charakter dieses Dokuments:** reines Inventar des Ist-Stands. Es wird **keine**
Lizenz erteilt, geändert oder vorgeschlagen. Alle Angaben sind aus den
Repositories selbst belegt (Datei:Zeile). Was nicht belegt ist, steht als
`OFFEN` und ist unten als offene Frage (Q-ID) geführt.

- Stand: 2026-12-14
- Geprüfter Code-Stand: `main` @ `5966116` (Version 1.32.1+67); dieses Dokument selbst
  wird mit Version 1.32.2+68 ausgeliefert.
- Vorgehen: reine Lese-Prüfung, keine Änderung an Code, Daten oder Lizenzen.

Legende: `BELEGT` = im Repo nachweisbar · `TEILWEISE` = teilweise nachweisbar ·
`OFFEN` = keine Angabe im Repo vorhanden.

## 1. Lizenz des Flutter-Projekts (App-Code)

| Punkt | Befund | Status |
|---|---|---|
| Lizenzdatei | Keine `LICENSE`, `COPYING`, `NOTICE` oder `THIRD_PARTY`-Datei im Repo (Wurzel, `android/`, `assets/`) | OFFEN |
| GitHub-Metadaten | GitHub-API meldet für `learn_A_language` `license: null` | OFFEN |
| README | `README.md:174` Überschrift `## License`, danach nur eine Produktbeschreibung („ad-free, offline-first …“) – kein Lizenztext, keine Bedingungen, kein SPDX-Identifier | OFFEN |
| README_de | `README_de.md:160` Überschrift `## Lizenz`, gleicher Inhalt wie oben | OFFEN |
| CONTRIBUTING | `CONTRIBUTING.md` enthält keine Lizenzangabe | OFFEN |
| RELEASE_SIGNING | `RELEASE_SIGNING.md` enthält keine Lizenzangabe | OFFEN |

## 2. Lizenz der Sprachpakete

| Punkt | Befund | Status |
|---|---|---|
| Zentrales Packs-Repo | `learn_A_language_packs`: keine Lizenzdatei, GitHub-API `license: null` | OFFEN |
| `pack.json`-Feld `license` | Wird beim Build hart gesetzt (`packs_de/tools/build_packs.dart:58` `licenseNote = 'See repository / app license'`, geschrieben in `pack.json` in Zeile 192); der Satz verweist auf eine App-Lizenz, die es nicht gibt (Zirkelverweis) | OFFEN |
| Verbreitung des Platzhalters | Identischer Platzhalter in **allen acht** Sprach-Packs `packs_{de,en,el,es,fr,it,pt,ru}/tools/build_packs.dart` (je 2 Treffer für `licenseNote`) | OFFEN |
| Dokumentation des Feldes | `learn_A_language_packs/README.md:260` (Beispiel `pack.json`) und `:270` („`license` – license/usage note“) beschreiben nur das Feld, nicht den Inhalt | TEILWEISE |

## 3. Grammatikdaten

| Punkt | Befund | Status |
|---|---|---|
| Fundstelle | `packs_<lang>/grammar/grammar_<lang>/*.json`; in `packs_de` neun Dateien (A1, A2, B1, B2, C1, C2 + Sammeldatei + Sprachrichtungen `de→en/es/fr`) | BELEGT |
| Metadaten im Kopf | `grammar_de_en.json`: `schema_version 1.0.0`, `content_version 0.1.0`, `generated: 2026-11-16`, `framework: CEFR`, `content_status: draft`, `german_variant: de-CH`, `english_variant: en-GB` | BELEGT |
| Quelle / Urheber | Kein Feld für Autor, Auftraggeber, Quelle oder Erstellungsmethode | OFFEN |
| Lizenz | Keine Lizenzangabe in den Grammatikdateien oder im Pack-README | OFFEN |

## 4. Übersetzungen, Beispielsätze, Dialoge, Lesetexte

| Kategorie | Fundstelle / Umfang | Quelle / Urheber | Lizenz | Status |
|---|---|---|---|---|
| Wortschatz / Übersetzungen | `packs_<lang>/language_dict/` – je Pack 35 JSON in `<lang>_nouns`, `_adjectives`, `_verbs`, `_functions`, `_dialogues`, `_reading_texts` | keine Angabe im Repo | keine Angabe | OFFEN |
| Beispielsätze | Felder `examples` in den Adjektiv-/Nomen-/Verb-JSONs; Audio-Referenzen über `tools/generate_adjective_examples_audio.py` und `tools/generate_verb_examples_audio.py` (Skripte erzeugen **nur Pfade**, keine Inhalte) | keine Angabe im Repo | keine Angabe | OFFEN |
| Dialoge | `language_dict/<lang>_dialogues/<lang>_dialogues_<level>.json` | keine Angabe im Repo | keine Angabe | OFFEN |
| Lesetexte | `language_dict/<lang>_reading_texts/` | keine Angabe im Repo | keine Angabe | OFFEN |
| Erzeugungsweg der Inhalte | Keine Vorlagen, Prompts oder Herkunftsnotizen; kein Inhalts-Generator im App-Repo (die Python-Skripte in `tools/` lesen/schreiben nur JSON) | – | – | OFFEN |

## 5. Audio-Dateien

Belegte Mengen (Stand lokal, zentrales Packs-Verzeichnis `Project_lAl/packs_<lang>`):

| Pack | Größe | MP3 |
|---|---|---|
| packs_de | 393 MB | 4301 |
| packs_en | 386 MB | 4097 |
| packs_el | 362 MB | 4301 |
| packs_es | 369 MB | 4265 |
| packs_fr | 288 MB | 3386 |
| packs_it | 413 MB | 4301 |
| packs_pt | 350 MB | 4221 |
| packs_ru | 465 MB | 4297 |

| Punkt | Befund | Status |
|---|---|---|
| Ablage | `packs_<lang>/audio/<lang>/{nouns,adjectives,verbs,functions,dialogues}/…mp3` | BELEGT |
| Datei-Metadaten | Stichprobe (`ffprobe`): nur Encoder-Kennung `Lavf60.16.100` / `Lavc60.31` (ffmpeg); keine ID3-Angaben zu Sprecher, TTS-Engine, Urheber, Rechteinhaber | OFFEN |
| Sprecher / Stimmen | Weder im Repo noch in den Datei-Metadaten dokumentiert | OFFEN |
| Lizenz / Weiterverbreitung | Keine Angabe im Repo | OFFEN |
| Namensnennung | Keine Angabe im Repo | OFFEN |

## 6. TTS-Modelle

| Punkt | Befund | Status |
|---|---|---|
| TTS in der App | Kein TTS-Modul, keine TTS-Abhängigkeit; `lib/services/audio_service.dart` spielt nur vorhandene MP3 über `audioplayers` ab | BELEGT |
| TTS bei der Datenerzeugung | Im Repo nicht dokumentiert; kein Erzeugungsskript, keine Konfiguration, kein Modell- oder Stimmenname | OFFEN |

## 7. Weitere gebündelte Assets

| Asset | Fundstelle | Quelle / Lizenz im Repo | Status |
|---|---|---|---|
| Schriften | `assets/fonts/Jura-{Light,Medium,DemiBold}.otf`, `BOYCOTT_.ttf`, `cmunobx.ttf`, `LiberationSerif-Regular.ttf` (in `pubspec.yaml` als Familien `Jura`, `Boycott`, `Cmunobx`, `LiberationSerif` eingebunden) | Keine Lizenzdatei neben den Schriften, keine Angabe in README | OFFEN |
| Flaggen | `assets/images/flag_{germany,uk,spa,fra,gre,ita,por,rus}.png`, referenziert über `flagAsset` in `assets/data_app/languages.json` | Keine Angabe | OFFEN |
| Sonstige Bilder | `assets/images/{icon,logo_main,spl_start}.png`; `assets/game_assets/{clock,heart,heart_empty,trophy}.png` | Keine Angabe | OFFEN |
| App-Daten | `assets/data_app/{app_data,languages}.json`, `assets/data_base/base_data.json` (Nutzerzustand, Sprachkatalog, Farben/Startzustand) | Eigene Projektdateien, keine Fremdinhalte erkennbar; keine gesonderte Lizenzangabe | TEILWEISE |

## 8. Drittanbieter-Abhängigkeiten

Direkte Abhängigkeiten laut `pubspec.yaml` (transitive Pakete in `pubspec.lock`):

`provider`, `path_provider`, `package_info_plus`, `audioplayers`,
`flutter_localizations` (SDK), `intl`, `http`, `archive`, `crypto`;
dev: `flutter_test` (SDK), `flutter_lints`.

| Punkt | Befund | Status |
|---|---|---|
| Lizenzdokumentation der Abhängigkeiten | Keine `THIRD_PARTY`-/`NOTICE`-Datei, kein Lizenz-Scan, keine Zusammenstellung im Repo | OFFEN |

## 9. Betroffene Repositories (Umfang der Dokumentation)

| Repo | Inhalt | Lizenzdatei |
|---|---|---|
| `learn_A_language` | Flutter-App, Basis-Assets | keine |
| `learn_A_language_packs` | zentrales Manifest (`manifest/v2/manifest.json`, v1.8.0) + Validator-Tools | keine |
| `learn_A_language_packs_de` … `_ru` (8 Repos) | Quellen: `language_dict/`, `audio/`, `grammar/`, Build-Skript mit `pack.json` | keine |

Damit betrifft dieses Ticket **10 Repositories**.

## 10. Offene Fragen (ausdrücklich gekennzeichnet, nicht entschieden)

- **Q1 – Code-Lizenz:** Welche Lizenz erhält der Flutter-Code (App-Repo)?
- **Q2 – Paket-Lizenz:** Welche Lizenz erhalten die Sprachpakete inkl. `pack.json`-Feld?
- **Q3 – Inhaltelizenz:** Welche Lizenz gilt für Wortschatz, Beispielsätze, Grammatik,
  Dialoge und Lesetexte (Inhalte getrennt von Code)?
- **Q4 – Herkunft Übersetzungen/Beispielsätze:** Wer/was hat diese erzeugt oder geliefert
  (Eigenarbeit, Übersetzungsdienst, KI-Modell)? Falls KI: welches Modell, welche
  Nutzungsbedingungen?
- **Q5 – Herkunft Dialoge/Lesetexte:** Eigenarbeit oder Fremdquelle? Bei Fremdquelle: Quelle
  und Erlaubnis.
- **Q6 – Audio/TTS:** Welche TTS-Engine, welches Modell und welche Stimmen wurden verwendet?
  Welche Lizenz erlaubt Weiterverbreitung der MP3s (kommerziell und F-Droid)?
- **Q7 – Schriften:** Herkunft und Lizenz der sechs eingebundenen Schriftdateien.
- **Q8 – Bilder/Flaggen:** Herkunft und Lizenz der Flaggen-, Logo- und Spiel-Assets.
- **Q9 – Abhängigkeiten:** Soll eine Lizenzübersicht der Pub-Abhängigkeiten (inkl. transitive
  Pakete) als eigene Datei geführt werden?
- **Q10 – Veröffentlichungsvoraussetzungen:** Welche Nachweise werden für F-Droid und Google
  Play konkret verlangt, und sollen diese im Repo dokumentiert werden?

## 11. Status der Akzeptanzkriterien von Ticket #132

| Kriterium | Status |
|---|---|
| App-Lizenz eindeutig dokumentiert | ❌ nicht erfüllt (keine Lizenzdatei, README ohne Lizenztext) |
| Sprachpaket-Lizenz eindeutig dokumentiert | ❌ nicht erfüllt (`pack.json` nur Platzhalter in allen 8 Packs) |
| Audio-Lizenz und Herkunft dokumentiert | ❌ nicht erfüllt (keine Angaben, Metadaten ohne Urheber) |
| Drittanbieter-Abhängigkeiten berücksichtigt | ❌ nicht erfüllt (keine Übersicht, kein Scan) |
| Offene Lizenzfragen ausdrücklich gekennzeichnet | ✅ erfüllt durch Abschnitt 10 (Q1–Q10) |
| Veröffentlichungsvoraussetzungen F-Droid/Google Play nachvollziehbar | ❌ nicht erfüllt (keine `fastlane`-/Store-Metadaten im Repo) |

**Gesamtstand: 1 von 6 Kriterien erfüllt.** Die verbleibenden Punkte hängen an den
Entscheidungen Q1–Q10 und können nicht aus dem Code abgeleitet werden.

## 12. Nächste Schritte (erst nach Freigabe)

1. Q1–Q10 beantworten (durch den Projektinhaber).
2. Danach Lizenztexte und Herkunftsangaben ergänzen – getrennt nach Code, Inhalten und Audio.
3. Erst dann `pack.json`-Platzhalter ersetzen (alle acht Packs, Versionierung nach Freigabe).

