# Lizenz- und Herkunftsinventar (Ticket #132)

**Charakter dieses Dokuments:** reines Inventar des Ist-Stands. Es wird **keine**
Lizenz erteilt, geändert oder vorgeschlagen. Alle Angaben sind aus den
Repositories selbst belegt (Datei:Zeile). Was nicht belegt ist, steht als
`OFFEN` und ist unten als offene Frage (Q-ID) geführt.

- Stand: 2026-12-14
- Aktualisiert: 2026-12-14 – Q1–Q3 entschieden, Audio-Herkunft (Q6) belegt (Abschnitt 6)
- Geprüfter Code-Stand: `main` @ `5966116` (Version 1.32.1+67); dieses Dokument selbst
  wird mit Version 1.32.3+69 ausgeliefert.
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
| Sprecher / Stimmen | Belegt, siehe Abschnitt 6 (Matrix Sprache → Modell → Stimme) | BELEGT |
| Lizenz / Weiterverbreitung | Siehe Abschnitt 6; zwei Fälle rechtlich offen (CC BY-NC, AGPLv3-Datensatz) | TEILWEISE |
| Namensnennung | Pflichten in Abschnitt 6.1 aufgelistet; im Repo nicht erfüllt (keine NOTICE) | OFFEN |

## 6. TTS-Modelle und Audio-Herkunft

Belege: Projekt `~/project_lal_audiocreator` (Skripte `Scripts/scripts_*/`), virtuelles
Environment (`.venv`: `kokoro 0.9.4`, `tiny-voca 0.2.0`, `tiny-voca-gr-inference 0.1.0`),
lokale Modelldateien (`kokoro-ru-local/`, `~/piper-voices/`). Die Skripte erzeugen die MP3s
lokal und schreiben direkt in die Ordner der Packs.

| Sprache | Stimme weiblich | Stimme männlich | Engine / Modell | Lizenz (belegt) |
|---|---|---|---|---|
| de | `victoria` | `thorsten` | kikiri-tts/kikiri-german-victoria; Thorsten-Voice/Kokoro | Apache-2.0 (Thorsten-Dataset CC0) |
| en | `af_heart` | `am_adam` | hexgrad/Kokoro-82M | Apache-2.0 |
| es | `ef_dora` | `em_alex` | hexgrad/Kokoro-82M | Apache-2.0 |
| it | `if_sara` | `im_nicola` | hexgrad/Kokoro-82M | Apache-2.0 |
| pt | `pf_dora` | `pm_alex` | hexgrad/Kokoro-82M | Apache-2.0 |
| fr | `ff_siwis` | Piper `fr_FR-tom-medium` | hexgrad/Kokoro-82M; rhasspy/piper-voices | `ff_siwis`: CC BY (SIWIS); `tom`: Datensatz **AGPLv3** (Model Card) bei Repo-Angabe MIT – Widerspruch |
| ru | `sveta` | `dima` | zaakirio/kokoro-ru (Kokoro-82M-Port) | Weights **OpenRAIL**, Code Apache-2.0; Stimmen von „consented studio actors“ (Dialogs-Korpus) |
| el | Speaker A: Piper `el_GR-joy-medium`; sonst tiny-voca-gr `F` | tiny-voca-gr `M` | rhasspy/piper-voices; ComputationalLinguisticsPlatform/tiny-voca-gr | `joy`: **CC BY-NC 4.0** (Sprecherin Chara Kaltsou); tiny-voca-gr: CC BY 4.0 |

### 6.1 Erfüllungspflichten aus diesen Lizenzen

| Lizenz | Pflicht | Status im Repo |
|---|---|---|
| Apache-2.0 | Lizenztext + NOTICE beilegen, Änderungen kennzeichnen, keinen Endorsement-Anschein erwecken | keine NOTICE vorhanden |
| CC BY 4.0 (tiny-voca-gr) | Namensnennung + Zitation laut Model Card: Perifanos 2026, STOMA-Korpus (Raptakis/Pantazis/Angelakis), tiny-voca (Nazeem 2026), Lizenz-URI, Hinweis auf Änderungen | nicht vorhanden |
| CC BY (SIWIS / `ff_siwis`) | Namensnennung des SIWIS-Datensatzes | nicht vorhanden |
| OpenRAIL (`zaakirio/kokoro-ru`) | Attribution + Weitergabe der Use-Restrictions, keine kommerzielle Nutzung im Widerspruch zu den Restrictions | nicht vorhanden |
| CC BY-NC 4.0 (`el_GR-joy`) | Namensnennung **und** Beschränkung auf nicht-kommerzielle Nutzung → keine freie Lizenz | nicht vorhanden; Rechtsfolge für F-Droid/Play offen |
| AGPLv3-Datensatz (`fr_FR-tom`) | Rechtslage ungeklärt (Model Card AGPLv3 vs. Repo MIT) | offen |
| Tools (espeak-ng, piper, ffmpeg) | Nur Werkzeuge, nicht mitverteilt; keine Weitergabepflicht der Programme | zutreffend |

**Betroffene Dateien bei den zwei offenen Fällen** (nur zur Kenntnis, keine Änderung erfolgt):
`packs_el/audio/el/dialogues` = 313 MP3 (Piper Joy, CC BY-NC 4.0);
`packs_fr/audio/.../_m.mp3` = 1280 MP3 (Piper Tom, AGPLv3-Datensatz).

### 6.2 TTS in der App

Kein TTS-Modul und keine TTS-Abhängigkeit in der App; `lib/services/audio_service.dart`
spielt ausschliesslich vorhandene MP3 über `audioplayers` ab.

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

## 10. Offene Fragen und Entscheidungen

**Entschieden am 2026-12-14 (Umsetzung noch ausstehend):**

- **Q1 – Code-Lizenz:** GPL-3.0-or-later für das App-Repo.
- **Q2 – Packs-Repo/Build-Code:** GPL-3.0-or-later.
- **Q3 – Dateninhalte** (Wortschatz, Beispielsätze, Grammatik, Dialoge, Lesetexte): CC BY-SA 4.0.
- **Q6 – Audio/TTS:** beantwortet, siehe Abschnitt 6 – Modelle, Stimmen und Lizenzen belegt.
  Offen bleibt allein die Rechtsfolge der zwei Fälle `el_GR-joy-medium` (CC BY-NC 4.0) und
  `fr_FR-tom-medium` (AGPLv3-Datensatz, im Widerspruch zur MIT-Repo-Angabe).

**Weiterhin offen:**

- **Q4 – Herkunft Übersetzungen/Beispielsätze:** Wer/was hat die Inhalte erzeugt oder geliefert
  (Eigenarbeit, Übersetzungsdienst, KI-Modell)? Falls KI: welches Modell, welche Bedingungen?
- **Q5 – Herkunft Dialoge/Lesetexte:** Eigenarbeit oder Fremdquelle? Bei Fremdquelle: Quelle und
  Erlaubnis.
- **Q7 – Schriften:** Herkunft und Lizenz der sechs eingebundenen Schriftdateien.
- **Q8 – Bilder/Flaggen:** Herkunft und Lizenz der Flaggen-, Logo- und Spiel-Assets.
- **Q9 – Abhängigkeiten:** Soll eine Lizenzübersicht der Pub-Abhängigkeiten (inkl. transitive
  Pakete) als eigene Datei geführt werden?
- **Q10 – Veröffentlichungsvoraussetzungen:** Welche Nachweise werden für F-Droid und Google Play
  konkret verlangt, und sollen diese im Repo dokumentiert werden?

## 11. Status der Akzeptanzkriterien von Ticket #132

| Kriterium | Status |
|---|---|
| App-Lizenz eindeutig dokumentiert | 🟡 entschieden (GPL-3.0-or-later), Lizenzdatei noch nicht angelegt |
| Sprachpaket-Lizenz eindeutig dokumentiert | 🟡 entschieden (Code GPL-3.0-or-later, Inhalte CC BY-SA 4.0), `pack.json`-Platzhalter noch nicht ersetzt |
| Audio-Lizenz und Herkunft dokumentiert | 🟡 Herkunft vollständig belegt (Abschnitt 6), zwei Lizenzfälle offen |
| Drittanbieter-Abhängigkeiten berücksichtigt | ❌ nicht erfüllt (keine Übersicht, kein Scan) |
| Offene Lizenzfragen ausdrücklich gekennzeichnet | ✅ erfüllt durch Abschnitte 6.1 und 10 |
| Veröffentlichungsvoraussetzungen F-Droid/Google Play nachvollziehbar | ❌ nicht erfüllt (keine `fastlane`-/Store-Metadaten im Repo) |

**Gesamtstand:** 1 von 6 Kriterien vollständig erfüllt, 3 teilweise (jeweils Entscheidung
liegt vor bzw. Herkunft belegt), 2 offen.

## 12. Nächste Schritte (erst nach Freigabe)

1. Offen bleiben Q4, Q5, Q7, Q8, Q9, Q10 (Angaben des Projektinhabers).
2. Umsetzung der Entscheidungen: `LICENSE` (GPL-3.0-or-later) im App-Repo anlegen,
   Inhalte-Attribution (CC BY-SA 4.0) und Audio-Attributionen aus Abschnitt 6.1 als
   NOTICE beilegen, README-Lizenzabschnitte mit echtem Lizenztext ersetzen.
3. `pack.json`-Platzhalter `See repository / app license` ersetzen (alle acht Packs),
   Versionierung der Repos erst nach Freigabe.
4. Nicht Teil dieses Tickets: Bereinigung oder Neu-Erzeugung der Audio-Dateien mit den
   zwei offenen Lizenzfällen (separates Vorhaben).

