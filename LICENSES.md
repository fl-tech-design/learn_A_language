# Lizenz- und Herkunftsinventar (Ticket #132)

**Charakter dieses Dokuments:** reines Inventar des Ist-Stands. Es wird **keine**
Lizenz erteilt, geändert oder vorgeschlagen. Alle Angaben sind aus den
Repositories selbst belegt (Datei:Zeile). Was nicht belegt ist, steht als
`OFFEN` und ist unten als offene Frage (Q-ID) geführt.

- Stand: 2026-12-17
- Aktualisiert: 2026-12-14 – Q1–Q3 entschieden, Audio-Herkunft (Q6) belegt (Abschnitt 6);
  2026-12-17 – el-Dialoge auf tiny-voca-gr `M` umgestellt, damit ist Q13 erledigt (Ticket #141)
- Geprüfter Code-Stand: `main` @ `5966116` (Version 1.32.1+67); dieses Dokument selbst
  wird mit Version 1.33.0+71 ausgeliefert.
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
| Fundstelle | `packs_<lang>/grammar/grammar_<lang>/…`; in `packs_de` (Arbeitsstand 17.12.2026) sieben A1-Dateien unter `grammar/grammar_de/grammar_de_a1/` (`de→en/es/fr/it/pt/ru/el`); im ausgelieferten Release 1.8.0 noch die neun alten Dateien (A1, A2, B1, B2, C1, C2 + Sammeldatei + Sprachrichtungen `de→en/es/fr`) | BELEGT |
| Metadaten im Kopf | `grammar_a1_de_en.json`: `schema_version 2.0.0`, `content_version 0.3.0`, `generated: 2026-12-16`, `framework: CEFR`, `content_status: draft`, `l1_variant: de-CH`, `l2_variant: en-GB`, `ui_languages: [de, en]`; die übrigen sechs Dateien `ui_languages: [de]`, `content_version 0.1.0`/`0.2.0`, `generated: 2026-12-16`/`-17`. Die frühere Angabe `schema_version 1.0.0`/`content_version 0.1.0` betraf `grammar_de_en.json` (Release 1.8.0) | BELEGT |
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
| Lizenz / Weiterverbreitung | Siehe Abschnitt 6; keine offenen Fälle – fr seit Ticket #140 und el seit Ticket #141 auf freie Lizenzen umgestellt | BELEGT |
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
| fr | `ff_siwis` | `pierre` (Piper `fr_FR-upmc-medium`) | hexgrad/Kokoro-82M; rhasspy/piper-voices | `ff_siwis`: CC BY (SIWIS); `pierre`: **CC BY-SA 4.0** (Dataset UPMC jessica/pierre, MaryTTS) – seit Ticket #140 ersetzt `pierre` die frühere Stimme `tom` (AGPLv3-Verdacht) |
| ru | `sveta` | `dima` | zaakirio/kokoro-ru (Kokoro-82M-Port) | Weights **OpenRAIL**, Code Apache-2.0; Stimmen von „consented studio actors“ (Dialogs-Korpus) |
| el | tiny-voca-gr `F` | tiny-voca-gr `M` | ComputationalLinguisticsPlatform/tiny-voca-gr | **CC BY 4.0** (Zitationspflicht, siehe `NOTICE`) – seit Ticket #141 ersetzt tiny-voca-gr `M` die frühere Speaker-A-Stimme `joy` (Piper `el_GR-joy-medium`, CC BY-NC 4.0) in den Dialogen |

### 6.1 Erfüllungspflichten aus diesen Lizenzen

| Lizenz | Pflicht | Status im Repo |
|---|---|---|
| Apache-2.0 | Lizenztext + NOTICE beilegen, Änderungen kennzeichnen, keinen Endorsement-Anschein erwecken | keine NOTICE vorhanden |
| CC BY 4.0 (tiny-voca-gr) | Namensnennung + Zitation laut Model Card: Perifanos 2026, STOMA-Korpus (Raptakis/Pantazis/Angelakis), tiny-voca (Nazeem 2026), Lizenz-URI, Hinweis auf Änderungen | seit Ticket #132 in `NOTICE` Abschnitt 3; seit Ticket #141 auch für die el-Dialoge (Stimme `M`) und mit Hinweis auf Änderungen |
| CC BY (SIWIS / `ff_siwis`) | Namensnennung des SIWIS-Datensatzes | nicht vorhanden |
| OpenRAIL (`zaakirio/kokoro-ru`) | Attribution + Weitergabe der Use-Restrictions, keine kommerzielle Nutzung im Widerspruch zu den Restrictions | nicht vorhanden |
| ~~CC BY-NC 4.0 (`el_GR-joy`)~~ | entfällt – kein `joy`-Audio mehr in den Packs | ✅ erledigt (Ticket #141): die 200 `_m.mp3` in `packs_el/audio/el/dialogues` mit tiny-voca-gr `M` neu erzeugt |
| CC BY-SA 4.0 (UPMC `jessica`/`pierre`, fr männlich) | Namensnennung (UPMC Jessica/Pierre data, MaryTTS), Share-Alike, Änderungen kennzeichnen | seit Ticket #140 in `NOTICE` Abschnitt 3 und hier dokumentiert |
| Tools (espeak-ng, piper, ffmpeg) | Nur Werkzeuge, nicht mitverteilt; keine Weitergabepflicht der Programme | zutreffend |

**Betroffene Dateien:** keine mehr. `packs_el/audio/el/dialogues` umfasste 313
MP3: die 200 Speaker-A-Dateien (`*_m.mp3`, zuvor Piper `joy`, CC BY-NC 4.0) sind
seit Ticket #141 mit tiny-voca-gr `M` neu erzeugt (Pack `el_a1` 1.9.0), die 113
Speaker-B-Dateien (`*_f.mp3`) nutzten bereits tiny-voca-gr `F`. Die früheren 1280
`packs_fr/audio/.../_m.mp3` (Piper Tom, AGPLv3-Datensatz) sind seit Ticket #140
durch 2194 mit Piper `fr_FR-upmc` (Sprecher "pierre", CC BY-SA 4.0) neu erzeugte
Dateien ersetzt – auch der FR-Fall ist damit erledigt.

### 6.2 TTS in der App

Kein TTS-Modul und keine TTS-Abhängigkeit in der App; `lib/services/audio_service.dart`
spielt ausschliesslich vorhandene MP3 über `audioplayers` ab.

## 7. Weitere gebündelte Assets

| Asset | Fundstelle | Quelle / Lizenz (belegt) | Status |
|---|---|---|---|
| Schriften | – | **Keine gebündelten Schriften mehr** (Ticket #112, Version `1.38.0+81`): App nutzt die Plattform-Standardschrift plus Fallback-Kette (`AppTheme.fontFallback`, `lib/theme/app_theme.dart`). Die früheren Dateien `assets/fonts/*` wurden entfernt: Jura (OFL), LiberationSerif (OFL 1.1), Boycott (ohne Lizenzangabe, im Code ungenutzt), Cmunobx = CMU Concrete Bold (OFL 1.1 laut Fontdatei – diese Zeile führte Cmunobx zuvor fälschlich als „ohne Angabe“) | ERLEDIGT mit #112 |
| Flaggen, Splash, Spiel-Assets | `assets/images/flag_*.png`, `spl_start.png`; `assets/game_assets/{clock,heart,heart_empty,trophy}.png` | PNG-Chunk „Created with GIMP“; Erzeugung laut Inhaber mit dem Qwen-Bildmodell; Qwen-Image ist laut Model Card **Apache-2.0** | TEILWEISE |
| Logo | `assets/images/logo_main.png`, `assets/images/icon.png` | Herkunft laut Inhaber nicht mehr nachvollziehbar; nur GIMP-Chunk in der Datei | OFFEN |
| App-Daten | `assets/data_app/{app_data,languages}.json`, `assets/data_base/base_data.json` | Eigene Projektdateien, keine Fremdinhalte erkennbar | TEILWEISE |

## 8. Drittanbieter-Abhängigkeiten

Direkte Abhängigkeiten laut `pubspec.yaml` (transitive Pakete in `pubspec.lock`):

`provider`, `path_provider`, `package_info_plus`, `audioplayers`,
`flutter_localizations` (SDK), `intl`, `http`, `archive`, `crypto`;
dev: `flutter_test` (SDK), `flutter_lints`.

| Punkt | Befund | Status |
|---|---|---|
| Lizenzdokumentation der Abhängigkeiten | Flutter erzeugt bei jedem Build `flutter_assets/NOTICES.Z` mit den Lizenztexten aller Pub-Pakete inklusive transitiver Abhängigkeiten (lokaler Build: 100 006 Bytes). In der App ist keine Lizenzseite eingebunden (`showLicensePage` wird nicht verwendet). Eine manuelle THIRD_PARTY-Datei ist damit nicht erforderlich (Entscheid Q9) | BELEGT |

## 9. Betroffene Repositories (Umfang der Dokumentation)

| Repo | Inhalt | Lizenzdatei |
|---|---|---|
| `learn_A_language` | Flutter-App, Basis-Assets | keine |
| `learn_A_language_packs` | zentrales Manifest (`manifest/v2/manifest.json`, v1.8.0) + Validator-Tools | keine |
| `learn_A_language_packs_de` … `_ru` (8 Repos) | Quellen: `language_dict/`, `audio/`, `grammar/`, Build-Skript mit `pack.json` | keine |

Damit betrifft dieses Ticket **10 Repositories**.

## 10. Offene Fragen und Entscheidungen

**Beantwortet bzw. entschieden am 2026-12-14 (Umsetzung noch ausstehend):**

- **Q1 – Code-Lizenz:** GPL-3.0-or-later für das App-Repo.
- **Q2 – Packs-Repo/Build-Code:** GPL-3.0-or-later.
- **Q3 – Dateninhalte** (Wortschatz, Beispielsätze, Grammatik, Dialoge, Lesetexte): CC BY-SA 4.0.
- **Q4/Q5 – Herkunft aller Textinhalte:** Sämtliche Text- und JSON-Inhalte wurden laut
  Projektinhaber mit **DeepSeek** und **Qwen-4** erstellt bzw. übersetzt.
- **Q6 – Audio/TTS:** belegt, siehe Abschnitt 6 (Modelle, Stimmen, Lizenzen).
- **Q7 – Schriften:** Mit Ticket #112 entfallen die gebündelten Schriften vollständig
  (Abschnitt 7); die App nutzt Plattform-Standardschriften plus Fallback-Kette. Frühere
  Angaben: Jura und LiberationSerif belegt OFL 1.1, Cmunobx (CMU Concrete Bold) belegt
  OFL 1.1 laut Fontdatei, Boycott ohne Lizenzangabe und im Code ungenutzt.
- **Q8 – Bilder:** laut Projektinhaber mit dem Qwen-Bildmodell erzeugt; Qwen-Image ist
  Apache-2.0. Logo-Herkunft weiterhin unklar.
- **Q9 – Abhängigkeiten:** Flutter-Automatik `NOTICES.Z` genügt; keine manuelle Datei.
- **Q10 – Veröffentlichungsvoraussetzungen:** dokumentiert in Abschnitt 12.
- **Q13 – Rechtsfolge der Audio-Fälle:** erledigt – fr seit Ticket #140 (2194 `_m.mp3`
  mit Piper `fr_FR-upmc`, Sprecher "pierre", CC BY-SA 4.0), el seit Ticket #141
  (200 Dialog-`_m.mp3` mit tiny-voca-gr `M`, CC BY 4.0); keine Datei mit CC BY-NC
  oder AGPLv3-Lage mehr in den Packs.

**Weiterhin offen:**

- **Q11 – Nutzungsbedingungen DeepSeek/Qwen:** Ob die Bedingungen der beiden Modelle die
  Rechte an den erzeugten Texten vollständig auf das Projekt übertragen, ist nicht geprüft.
- **Q12 – Logo-Herkunft:** `logo_main.png` und `icon.png` sind nicht mehr nachvollziehbar.

## 11. Status der Akzeptanzkriterien von Ticket #132

| Kriterium | Status |
|---|---|
| App-Lizenz eindeutig dokumentiert | 🟡 entschieden (GPL-3.0-or-later), Lizenzdatei noch nicht angelegt |
| Sprachpaket-Lizenz eindeutig dokumentiert | 🟡 entschieden (Code GPL-3.0-or-later, Inhalte CC BY-SA 4.0), `pack.json`-Platzhalter noch nicht ersetzt |
| Audio-Lizenz und Herkunft dokumentiert | ✅ erfüllt – Herkunft vollständig belegt (Abschnitt 6), keine offenen Lizenzfälle mehr (fr seit #140, el seit #141, Q13) |
| Drittanbieter-Abhängigkeiten berücksichtigt | ✅ erfüllt – `NOTICES.Z` mit allen Paketlizenzen, automatisch bei jedem Build |
| Offene Lizenzfragen ausdrücklich gekennzeichnet | ✅ erfüllt durch Abschnitte 6.1, 7 und 10 |
| Veröffentlichungsvoraussetzungen F-Droid/Google Play nachvollziehbar | ✅ dokumentiert in Abschnitt 12 (Audio-Fälle seit #140/#141 erledigt) |

**Gesamtstand:** 4 von 6 Kriterien vollständig erfüllt, 2 teilweise (Entscheidungen liegen vor,
Lizenzdateien und `pack.json`-Angaben noch nicht umgesetzt).

## 12. Veröffentlichungsvoraussetzungen (F-Droid und Google Play)

### 12.1 F-Droid – Inclusion Policy

Quelle: <https://f-droid.org/docs/Inclusion_Policy/> (abgerufen 2026-12-14)

| Anforderung (Policy) | Bedeutung für dieses Projekt |
|---|---|
| „All applications in the repository must be Free, Libre and Open Source Software (FLOSS) – for example, released under a GPL or Apache license.“ Maßstab sind DFSG, FSF, GNU und OSI (SPDX) | GPL-3.0-or-later (Entscheid Q1/Q2) erfüllt das |
| „All assets need to have valid legal licenses or be in the public domain while being free of copyright infringement.“ | CC BY-SA 4.0 (Q3) und Apache-2.0/CC BY/CC BY-SA 4.0 der Audios erfüllen das; die zwei früheren Audio-Fälle sind seit #140/#141 erledigt (Q13) |
| „Non-functional assets including artwork and fonts can utilize less restrictive licenses … but must allow redistribution when using non-commercial licenses.“ | entfällt – seit Ticket #141 keine NC-Audios mehr in den Packs |
| Verbot proprietärer Tracking-/Werbebibliotheken (Google Play Services, Firebase, Crashlytics, Ad-SDKs) | Dieses Projekt nutzt keine davon (Abhängigkeiten siehe Abschnitt 8) |
| Build aus öffentlichem Quellcode, 100 % FLOSS-Toolchain; Flutter-SDK darf offizielle Prebuilt-Binaries nutzen | Flutter/Dart erfüllt die Ausnahme für das Flutter-SDK |
| Eigene Application ID; Library-Abhängigkeiten aus Quellcode oder vertrauenswürdigem Maven-Repo | Application ID ist projektspezifisch gesetzt (Ticket #128) |

### 12.2 Google Play

Quellen: Data-Safety-Pflicht <https://support.google.com/googleplay/android-developer/answer/10787469>,
Policy-Center (u. a. „Intellectual Property“) <https://support.google.com/googleplay/android-developer/answer/9888076>

| Anforderung | Bedeutung für dieses Projekt |
|---|---|
| Data-Safety-Formular ist für **jede** App Pflicht (Angaben zu Erhebung/Weitergabe von Nutzerdaten, auch über SDKs) | Muss vor Veröffentlichung ausgefüllt werden. Die App speichert lokal; Angaben zu Netzwerkzugriffen (Paket-Download) sind zu deklarieren |
| Play-Programmrichtlinien inklusive „Intellectual Property“: Rechte an allen Inhalten müssen vorliegen | Nachweise: Herkunft und Lizenzen in diesem Dokument; die Audio-Fälle (Q13) sind seit #140/#141 erledigt, offen bleiben die externen Modellbedingungen (Q11) |
| Keine Pflicht zu einer Lizenzdatei im Repo | Trotzdem sinnvoll: `LICENSE` (GPL-3.0-or-later) und NOTICE für Inhalte/Audio |

### 12.3 Einordnung der einzelnen Lizenzen für die Veröffentlichung

| Lizenz | F-Droid | Google Play |
|---|---|---|
| GPL-3.0-or-later (Code) | ✅ FLOSS | ✅ |
| CC BY-SA 4.0 (Inhalte) | ✅ freie Lizenz, Attribution/Share-Alike erfüllen | ✅ |
| Apache-2.0 (Audio de/en/es/it/pt, Bilder) | ✅ | ✅ |
| CC BY 4.0 (tiny-voca-gr, el), CC BY (SIWIS, fr weiblich) und CC BY-SA 4.0 (UPMC `pierre`, fr männlich) | ✅ mit Namensnennung | ✅ mit Namensnennung |
| OpenRAIL (ru-Weights) | ⚠️ nicht in DFSG/FSF/OSI-Listen; betrifft nur Trainings-Weights, ausgeliefert werden MP3s – Rechtsfolge offen | ⚠️ offen |
| ~~CC BY-NC 4.0 (`el_GR-joy`)~~ | ✅ erledigt (Ticket #141): die 200 `_m.mp3` in `packs_el/audio/el/dialogues` mit tiny-voca-gr `M` (CC BY 4.0) neu erzeugt | ✅ |
| ~~AGPLv3-Datensatz (`fr_FR-tom`, 1280 MP3)~~ | ✅ erledigt (Ticket #140): 2194 MP3 mit `fr_FR-upmc` (`pierre`, CC BY-SA 4.0) neu erzeugt | ✅ |

## 13. Nächste Schritte (erst nach Freigabe)

1. Umsetzung der Entscheidungen: `LICENSE` (GPL-3.0-or-later), NOTICE mit Inhalte-Attribution
   (CC BY-SA 4.0) und Audio-Attributionen aus Abschnitt 6.1; README-Lizenzabschnitte mit
   echtem Lizenztext ersetzen.
2. `pack.json`-Platzhalter `See repository / app license` ersetzen (alle acht Packs),
   Versionierung der Repos erst nach Freigabe.
3. Offen: Q11 (Nutzungsbedingungen DeepSeek/Qwen), Q12 (Logo-Herkunft), Data-Safety-Formular
   für Google Play (Q13 – Audio-Fälle – ist seit #140/#141 erledigt).
4. Nicht Teil dieses Tickets: Bereinigung oder Neu-Erzeugung der Audio-Dateien.

