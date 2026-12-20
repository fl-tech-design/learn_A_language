# Datenstrukturen und Sprachpakete

## 1. Ablage im App-Datenverzeichnis

| Pfad | Inhalt |
|---|---|
| `data_base/base_data.json` | `curr_lang`, `colors{color1..3}` (Bundle-Kopie) |
| `data_app/app_data.json` | Benutzerliste, Login-Status, `words_per_session`, `storage_backend` (Ticket #167) |
| `data_app/files_user/data_<user>.json` | Benutzerdaten inkl. Fortschritt |
| `data_app/user_data.sqlite` | Benutzerdaten in SQLite (Ticket #167, ab `1.43.1`; `-wal`/`-shm` daneben) |
| `data_app/last_session.json` | zuletzt geöffnete Route + Argumente |
| `language_dict/<lang>_<category>/…` | Wörterbücher (installierte Packs) |
| `audio/<lang>/<category>/…` | Audiodateien (installierte Packs) |
| `grammar/grammar_<lang>/…` | Grammatik (installierte Packs) |
| `.pack_marker/<packId>.json` | Installationsmarker je Kurs-Pack |
| `.pack_tmp/<packId>/` (+ `staging/`, `txn.json`) | Staging/Journal einer Installation |

Belege: `lib/services/file_service.dart:274–275` (Bundle-Kopien),
`pack_paths.dart:31–57`, `pack_manager.dart:208–226,374–377,1087`.

Wichtig: **Keine Sprache ist vorinstalliert** (seit Ticket #68) – verfügbar ist
nur, was installiert wurde (`DataState._discoverDictLanguages`,
`data_state.dart:24–27,79–84`).

## 2. Wörterbuch-Layouts (`DictLayout`, `file_service.dart:53–71`)

| Layout | Form |
|---|---|
| `library` | `language_dict/<lang>_<cat>/<lang>_<cat>_<level>/<lang>_<entry>.json` |
| `bundle` | `…/<lang>_<cat>_<level>/<lang>_<cat>_<level>.json` (`{entryKey: eintrag}`) |
| `categoryFile` | `language_dict/<lang>_<cat>/<lang>_<cat>_<level>.json` |

Der Loader `loadLanguageDictFromDir()` erkennt alle drei selbst; Sprachdaten
müssen bei Formatwechseln **nicht** umgebaut werden (`pack_paths.dart:22–27`).

Geladene Wortschatz-Kategorien (`dictCategories`, `pack_paths.dart:98–103`):
`verbs`, `adjectives`, `nouns`, `functions`. Nomen/Funktionswörter nutzen
dieselbe Pack-Struktur (Ticket #98). `dialogues`, `reading_texts` und
`sentence_patterns` haben eigene Schemata und werden levelgenau als
Sammeldatei gelesen (`collectionFile()`, `pack_paths.dart:49–57`);
`sentence_patterns` (Ticket #150) hat in der App noch keine Anzeige.

Kategorie-Ordner-Konvention: `<lang>_<category>`; Sprache = 2–3 Kleinbuchstaben
vor dem **ersten** `_` (`parseCategoryDirName`, `pack_paths.dart:66–81`). Der Alt-
Ordner `language_dict/<lang>/…` existiert nicht mehr (Ticket #125); alte
Installationen invalidiert `PackManager.ensureDictLayout()`.

## 3. Datenmodelle (`lib/models/`)

- `VocabEntry` (`app_models.dart:5`): `key`, `word`, `translation`, `examples`,
  `examplesNative`, `level`, `status` (`new`/`seen`), `lastReviewed`,
  `reviewDue`, optional `plural`, `note`. `level` ist seit Ticket #170 nach
  oben offen (Deckel `maxTrackLevel = 13`): 0 = neu, 1–8 = Wartezeit in Tagen,
  ab 9 = 16/32/64/128/256 Tage; gelernt ab 8.
- `UserData` (`app_models.dart:232`): `uName`, `mLang`, `progress`,
  `learnedLanguages`, `language`, `vocabByLang`
  (`Map<lang, Map<key, VocabEntry>>`), `dayStreak`, `gameHighscore`,
  `crosswordBestTimes`, `fillInBestTimes`, `selectedCourses`. `progress` hält
  die Level-Zähler (`A1`…`C2`) und seit Ticket #170 zusätzlich den
  Prüfungs-Latch `exam_<lang>_<level>` (`1` = einmal freigeschaltet); der Block
  ist in JSON wie SQLite ein JSON-Objekt, ein neuer Schlüssel braucht daher
  keine Migration.
- `AppData` (`app_models.dart:394`): `registeredUser`, `loggedUName`,
  `userLoggedIn`, `stayLoggedIn`, `wordsPerSession` (Default 3 in
  `assets/data_app/app_data.json`).
- `LanguageCourse` (`app_models.dart:447`): `id`, `languageCode`,
  `languageName`, `level`, `category`.
- `DayStreak`, `UserStats`, `AnswerCheckResult` (`app_models.dart:113–183`).
- `ReadingDocument/Group/Text/Question` (`reading_models.dart`),
  `DialogueDocument/Entry/Turn` (`dialogue_models.dart:104,53,27`),
  Grammatik in `grammar_models.dart`.

## 4. Sprachkatalog (`languages.json`)

`assets/data_app/languages.json` ist die einzige Quelle für Sprachen (Ticket #52,
`language_registry.dart:6–27`). Felder je Eintrag: `code`, `flagAsset`,
`labelKey`, `nameDe`, `aliases`, `ui`, `seed`, `course`. Eine neue Sprache =
**ein** Eintrag; Code muss nicht angepasst werden.

## 5. Sprachpaket-System

**Repos:** je Sprache ein eigenes Repo `fl-tech-design/learn_A_language_packs_<lang>`
(de, en, el, es, fr, it, pt, ru), plus `learn_A_language_packs` als
Standards-/Tooling-Repo **ohne Sprachdaten** (Ticket #108/#126).

**Manifest-URL der App:** pro Sprache
`https://raw.githubusercontent.com/fl-tech-design/learn_A_language_packs_<lang>/main/manifest/manifest.json`
(`pack_manager.dart:18–36`). Alle Manifeste werden parallel geladen und zu
**einem** Kurskatalog zusammengeführt; ein ausgefallenes Repo kostet nur dessen
Kurse. Ein zentrales Aggregator-Manifest ist nicht nötig.

**Offline-Verhalten (Ticket #143):** Vor jeder Manifest-Abfrage prüft
`NetworkStatus` (`lib/services/network_status.dart`) die Verbindung – ohne
Netz wird sofort `manifestUnavailable` geworfen, statt auf HTTP-Timeouts zu
warten. Damit ist die Update-Prüfung offline ausgesetzt; Startseite und
Install-Buttons bleiben ohne Netz ohne Angebot.
Die Prüfung nutzt nur `dart:io` (kein Connectivity-Paket): erst lokale
Schnittstellen (nur Loopback = offline), dann Namensauflösung von
`raw.githubusercontent.com`; Obergrenze 5 s, Ergebnis-Cache 60 s (online) /
10 s (offline). Parallele `loadManifest()`-Aufrufe teilen sich EINE Abfrage
(Single-Flight), sodass die Startseite statt bis zu 32 Anfragen (4 × 8) nur
einen Batch von 8 auslöst.

**Netz ohne Antwort (Ticket #144):** Ein Captive Portal oder blockierter Host
besteht die Netzprüfung trotzdem (DNS antwortet). Deshalb gilt: Timeout je
Manifest-Abfrage `defaultManifestTimeout = 10 s` statt 30 s
(`pack_manager.dart:411`, für Tests injizierbar über
`PackManagerImpl.manifestTimeout`), und `_fetchAllManifests` (Z. 546) wartet
nicht auf die langsamste Abfrage: Ein Timeout-/Socket-/Client-Fehler
(`_ManifestNetworkError`, Z. 381) beendet das Warten sofort. Bereits
eingetroffene Manifeste werden weiter zusammengeführt; ist keines da, endet
die Abfrage sofort mit `manifestUnavailable`. HTTP-Fehler und ungültige
Manifeste eines einzelnen Repos bleiben lokal – ein ausgefallenes Repo kostet
weiterhin nur dessen Kurse (Semantik aus #108). Tests: Gruppe „Netz ohne
Antwort (Ticket #144)“ in `test/pack_manager_test.dart`.

**Manifest-Schema v2** (Beispiel `packs_de/manifest/manifest.json`, Stand 17.12.2026 `de_a1` 1.9.0):

```json
{ "schema_version": 2, "version": "1.9.0",
  "packs": [ { "id": "de_a1", "lang": "de", "level": "a1", "version": "1.9.0",
               "url": "…/releases/download/a1-v1.9.0/pack_de_a1.zip",
               "size_bytes": 120752627, "sha256": "2f7e0b97…",
               "min_app_version": "1.28.0",
               "contents": ["language_dict","audio","grammar"] } ] }
```

Validierung: `PackEntry.fromJson` (`lib/services/pack_models.dart`) prüft über
`parsePackId` das ID-Format (Text-Pack `<lang>_<level>`, Audio-Pack
`<lang>_<level>_audio`), die `lang`-Passung und doppelte IDs;
`_validateManifestLanguage` (`lib/services/pack_manifest_client.dart:235–244`)
verhindert fremde Kurse in einem Sprach-Repo.

**Text- und Audio-Paket getrennt (Ticket #168, App ab `1.48.0+95`, Daten ab
`1.11.0` ausgeliefert):** Ein Kurs besteht aus **zwei** Packs – `<lang>_<level>`
= **Text** (Wörterbücher + Grammatik) und `<lang>_<level>_audio` = **Audio**
(`audio/<lang>/…`). Beide erscheinen als eigene Manifest-Einträge mit eigener
`url`/`size_bytes`/`sha256`/`version`, eigener Marker-Datei unter
`.pack_marker/` und eigenem Update-/Deinstallations-Zustand. Die
**Muttersprachen-Rolle** lädt nur das Text-Pack (sie liest ausschliesslich
Wörterbücher und Grammatik, spielt nie eigenes Audio), die **Kurs-Rolle**
installiert beim ersten Klick Text **und** Audio. Audiodateien werden erst bei
Wiedergabe geprüft (`FileService.fileExists`): fehlt das Audio-Paket, bleibt der
Lautsprecher-Knopf aus und die Wiedergabe still. Ein Text-Update löscht die
Dateien des Audio-Packs nicht (`filesOfOtherPacks`), ein Deinstallieren des
Text-Packs lässt das Audio-Paket stehen (eigener Lösch-Button in der Audio-Zeile).
**Wichtig für die Datenauslieferung:** App-Versionen vor `1.48.0` kennen die
`_audio`-IDs nicht; ein solcher Eintrag lässt das Manifest *dieser Sprache*
ausfallen (`pack_manifest_client.dart:203–228`), deshalb `min_app_version:
1.48.0` setzen und die App zuerst ausliefern.

**Lieferstand 20.12.2026 (Ticket #168):** Alle acht A1-Packs sind gemeinsam auf
**1.11.0** released (`a1-v1.11.0` überall), je Sprache **zwei** Assets:
`pack_<lang>_a1.zip` (Text: `language_dict` + `grammar`) und
`pack_<lang>_a1-audio.zip` (Audio), beide `min_app_version 1.48.0`.
Text-Grössen (Bytes): de 236.487, en 223.191, el 276.999, es 205.023,
fr 213.146, it 214.035, pt 215.414, ru 239.842; Audio: 120.525.082,
118.171.654, 119.443.742, 112.211.483, 110.666.224, 127.849.657, 107.372.575,
144.485.673. Pack-Commits `bd6c118`, `af34c36`, `b11a421`, `41b53b2`,
`20f00d3`, `5c7cb8b`, `9ca3f29`, `b3a908f`; zentrales Manifest `fffeb235`
(16 Einträge, 918,0 MB). SHA-256 stehen in den Manifesten.

**Lieferstand 19.12.2026:** Alle acht A1-Packs sind gemeinsam auf **1.10.0**
released (`a1-v1.10.0` in jedem Pack-Repo), Manifest-`contents` enthält überall
`["language_dict","audio","grammar"]`, `min_app_version` bleibt `1.28.0`.
Größen/SHA-256: de 120.761.250 / `72a6d097…`, en 118.394.526 / `71c1c914…`,
el 119.720.421 / `3d0cc968…`, es 112.416.187 / `50a365cd…`,
fr 110.879.051 / `5027b716…`, it 128.063.371 / `8838ce2d…`,
pt 107.587.669 / `4f4bbca3…`, ru 144.725.197 / `c2f5f2c6…`. Pack-Commits:
`197be37` (de), `16545c3` (en), `00d3ce7` (el), `a2583ca` (es), `64ccbbc` (fr),
`57ec6a8` (it), `194027c` (pt), `c636114` (ru); zentrales Manifest
`learn_A_language_packs` `fd7367fb` (8 Packs, Top-Level `version: "1.10.0"`,
918,0 MB). App-Version dafür: `1.41.0+84` (#161).

**Lieferstand 17.12.2026:** Version pro Sprachpaket (Konvention in
`learn_A_language_packs/README.md` seit 17.12.2026 angepasst; die App vergleicht
ohnehin pro Kurs-Pack). Neu released: `de_a1` **1.9.0** (Grammatik
Schema 2.0.0, Release `a1-v1.9.0`, 120.752.627 Bytes, SHA-256 `2f7e0b97…`),
`fr_a1` **1.9.0** (Männerstimme „pierre“, Release `a1-v1.9.0`, 110.749.193
Bytes, SHA-256 `80a49459…`) und `el_a1` **1.9.0** (Ticket #141, Release
`a1-v1.9.0`, 119.541.484 Bytes, SHA-256 `5c98282c…`); alle übrigen Packs
stehen weiter auf `1.8.0`. Zentrales Manifest
`learn_A_language_packs/manifest/v2/manifest.json`: `version: "multi"`,
8 Packs (die Grammar-only-Packs `de_a2…de_c2` entfallen, weil nur noch
A1-Grammatikdateien existieren); `el_a1` 1.9.0 mit Commit `419a2ea7`
eingetragen. Validator am 17.12.2026 über `de` + `fr`: 37.604 Prüfungen,
0 Fehler, 0 Warnungen; `el` allein: 18.787 Prüfungen, 0 Fehler, 0 Warnungen.

**IPA in den Packs (Ticket #149, 17.12.2026):** Jedes der 2.488 Lemmata
(311 je Sprache: 81 Nomen, 125 Funktionswörter, 75 Adjektive, 30 Verben) hat ein
Feld `ipa`; `ipa_plural` bleibt leer (optional, #148); `tags` kam mit #153 (siehe
unten).
Der Validator verlangt `ipa` als Pflichtfeld (Sammel-Einträge und Verben,
`learn_A_language_packs` `be455787`); Konventionen und Quellen stehen in
`learn_A_language_packs/README.md`, Abschnitt „IPA conventions (Ticket #149)“.
Kein Versionsbump – die Daten sind noch in keinem Pack-Release.

**Morphologie-Felder in den Packs (Ticket #151, 17.12.2026):** Nomen tragen
`gender` (`m|f|n|pl`; in `en` fehlt das Feld, `pl` = reine Pluralform) und
`plural_type` (`regular|irregular|none`, `none` genau bei `plural: null`);
Verben tragen `conjugation_type` (`regular|irregular|mixed`) und – nur `de` –
`separation` (`separable|inseparable|none`). Der Validator erzwingt die Regeln
(`_validateNounMorphology`, `_validateVerbMorphology`, Konstanten
`allowedGenders`, `allowedPluralTypes`, `allowedConjugationTypes`,
`allowedSeparations`, `languagesWithoutGender`, `languagesWithSeparation`;
`learn_A_language_packs` `57e1236d`). Regeln, Wertelisten und Beispiele stehen in
`learn_A_language_packs/README.md`, Abschnitt „Morphology (Ticket #151)“.
Kein Versionsbump, `id_baseline.json` unverändert; die App liest die Felder
noch nicht aus.

**Kollokationen, Wortfamilien, Synonyme, Antonyme (Ticket #152, 17.12.2026):**
Vier optionale Listenfelder (Wert = Liste nicht-leerer Strings in der
Zielsprache, ohne Duplikate, Lemma nicht in eigener Liste): `collocations`
(genau 2; Nomen und Verben), `word_family` (2–3; nur Verben), `synonyms` (1–2;
Adjektive und Verben), `antonyms` (1–2; nur Verben). Adjektive behalten
`opposite` als Antonym, Funktionswörter haben keines der Felder. Validator:
`optionalEntryFields`/`optionalVerbFields` erweitert, Konstante
`optionalTextListBounds`, Prüfung `_validateTextListFields` (Selbsttest 47/0,
Validator 183.949 Prüfungen / 0 Fehler / 0 Warnungen,
`learn_A_language_packs` `d8cbf933`). Bestückt je Sprache (dieselben IDs in
allen acht Packs): `collocations` bei 10 Verben (`to_begin`, `to_end`,
`to_open`, `to_close`, `to_come`, `to_go`, `to_buy`, `to_sell`, `to_speak`,
`to_work`) und 10 Nomen (`food_06`, `work_01`, `work_04`, `work_05`,
`work_08`, `leisure_01`, `leisure_02`, `leisure_03`, `home_01`, `home_03`);
`word_family` bei 7 Verben (`to_end`, `to_open`, `to_close`, `to_buy`,
`to_sell`, `to_speak`, `to_work`); `synonyms` bei `to_begin`, `to_end`,
`to_come`, `to_go`, `to_speak` und 19 Adjektiven; `antonyms` bei den Paaren
begin/end, open/close, come/go, buy/sell. Felder ohne saubere Entsprechung
fehlen in allen acht Sprachen gleich (`word_family` bei `to_begin`, `to_come`,
`to_go`; `synonyms` bei `state_06` offen/open, `to_open`, `to_close`, `to_buy`,
`to_sell`, `to_work`). Kein Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0),
`tools/id_baseline.json` unverändert; die App liest die Felder nicht aus.

**Tags in den Packs (Ticket #153, 18.12.2026):** Jedes der 2.488 Lemmata
(311 je Sprache) trägt ein Objekt `tags` mit genau `topic`, `freq`, `sublevel`
direkt nach `ipa`; die Zuordnung ist je ID für alle acht Sprachen identisch und
folgt der Bedeutung, nicht der groben `group` (Regeln:
`learn_A_language_packs/README.md`, Abschnitt „Tags (Ticket #153)“). Verteilung
je Sprache: topic time 60, description 52, grammar 52, food 26, home 21,
numbers 20, people 15, work 14, colours 12, leisure 9, family 7, weather 7,
feelings 5, nature 4, transport 4, health 3; freq high 168 / medium 136 / low 7;
sublevel `a1_1` 221 / `a1_2` 90. Pack-Commits `9ae6fc9` (de), `e33dc7d` (en),
`bc003fd` (el), `6bf406a` (es), `93cb034` (fr), `908208d` (it), `3b6bcc1` (pt),
`aac2305` (ru) – je 33 Dateien, 1.555 Einfügungen, 0 Löschungen. Validator
`learn_A_language_packs` `da53728a`: `tags` ist Pflichtfeld in allen vier
Kategorien (Eintrag und Verb-Wurzel), `_checkCrossLanguageTags` vergleicht die
Signatur `topic|freq|sublevel` je `<kategorie>/<level>/<id>` über alle Sprachen
(Mehrheit maßgeblich, Abweichung = Fehler); Selbsttest 51/0, Validator 213.805
Prüfungen / 0 Fehler / 0 Warnungen. Kein Versionsbump (App `1.40.0+83`, Packs
1.9.0/1.8.0), `tools/id_baseline.json` unverändert; die App liest die Tags noch
nicht aus (Filter/Anzeige wären ein eigenes Ticket).

**Konsistenzprüfung Reihenfolge/Gruppen (Ticket #155, 19.12.2026):** Der
Validator (`learn_A_language_packs/tools/validate_packs.dart`) sammelt zusätzlich
die geordneten ID-Listen (`orders` je `<kategorie>/<level>`) und die
Gruppenzuordnung (`groupSigs` je `<kategorie>/<level>/<id>`); die neuen Checks
`_checkCrossLanguageOrder` und `_checkCrossLanguageGroups` melden Abweichungen
als Fehler (Exit-Code 1), maßgeblich ist die Mehrheit der Sprachen (dieselbe
Regel wie bei den Tags). Lesetexte/Satzmuster: Gruppe = umschließende
`groups[].id`; Verben haben kein `group` (nur Dateinamen-Reihenfolge).
Selbsttest 55/0 (4 neue Fixtures `Ticket #155`), Validator-Lauf über alle acht
Sprachen 213.805 Prüfungen / 0 Fehler / 0 Warnungen; Ist-Datenstand am
19.12.2026 in allen Kategorien identisch (0 Abweichungen). Auslösung bei
Pack-Änderungen: neuer reusable Workflow
`learn_A_language_packs/.github/workflows/validate-cross.yml` (`on:
workflow_call`), aufgerufen aus jedem Sprach-Repo über
`.github/workflows/cross-language-validation.yml` bei Push auf
`language_dict/**`, `audio/**`, `manifest/**` (kein Secret nötig).
`tools/id_baseline.json` unverändert, kein Versionsbump (Packs 1.10.0, App
`1.41.0+84`). Issue #155 am 19.12.2026 mit Befund-Kommentar geschlossen; der
Workflow-Lauf bei einer echten Datenänderung in einem Pack-Repo steht noch aus.

**Release 17.12.2026 (`el_a1` 1.9.0, Ticket #141, `packs_el` Commit `8173845`):**
`packVersion` in `tools/build_packs.dart` 1.8.0 → **1.9.0**; die 200
Speaker-A-Dialoge `audio/el/dialogues/*_m.mp3` mit tiny-voca-gr `M`
(CC BY 4.0) neu erzeugt (statt Piper `el_GR-joy-medium`, CC BY-NC 4.0); die 113
`*_f.mp3` (Speaker B, tiny-voca-gr `F`) und die Dialog-JSON blieben unverändert
(Dateinamen/Pfade identisch). `manifest/manifest.json` neu gebaut: `el_a1`
1.9.0, Release-URL `…/releases/download/a1-v1.9.0/pack_el_a1.zip`,
119.541.484 Bytes, SHA-256 `5c98282c…` (4336 Dateien); Release-Asset geprüft
(119.541.484 Bytes). Damit steckt auch die Korrektur aus #139
(`past.examples[5]`) erstmals in einem Pack-Release.

**Grammatikdaten (Schema 2.0.0, Ticket #145):** Dateien liegen bis 17.12.2026
nur im `de`-Pack unter `grammar/grammar_de/grammar_de_<level>/grammar_<level>_de_<l2>.json`
(A1: `de→en/es/fr/it/pt/ru/el`); `examples` enthalten `l1`/`l2`/`hint`, `hint`
und alle Erklärtexte sind nach UI-Sprache keyed (`ui_languages`), nur
`grammar_a1_de_en.json` hat `["de","en"]`. Seit 18.12.2026 hat auch
`learn_A_language_packs_en` Grammatik (Ticket #156, Commit `71f5c6b`):
`grammar/grammar_en/grammar_en_a1/grammar_a1_en_<l2>.json` (7 Dateien, 236
Blöcke, `l1 = en`, `ui_languages ["en"]`, `content_status`/`review.status` =
`draft`); das Pack stand seinerzeit auf 1.8.0 mit Manifest-`contents`
`["language_dict","audio"]` – die Grammatik war damit committet, aber nicht im
Manifest und nicht in einem Release (**überholt seit 19.12.2026: Release
`a1-v1.10.0`, `en` 1.10.0 mit `contents` inkl. `grammar`**). Seit 19.12.2026
hat auch `learn_A_language_packs_el` Grammatik (Ticket #157, Commit `870f1a6`):
`grammar/grammar_el/grammar_el_a1/grammar_a1_el_<l2>.json` (7 Dateien, 252
Blöcke, 756 Beispiele, `l1 = el`, Kategorien 9–11 nach de-Muster,
`ui_languages ["el"]`, `content_version 0.1.0`, `content_status`/`review.status`
= `draft`); `el_a1` blieb 1.9.0 mit Manifest-`contents` ohne `grammar` – die
Grammatik war committet, aber nicht im Manifest und nicht in einem Release
(**überholt seit 19.12.2026: Release `a1-v1.10.0`, `el` 1.10.0 mit `contents`
inkl. `grammar`**). Seit 19.12.2026 hat auch `learn_A_language_packs_fr`
Grammatik (Ticket #158, Commit `c82c729`):
`grammar/grammar_fr/grammar_fr_a1/grammar_a1_fr_<l2>.json` (7 Dateien, 180
Blöcke, 518 Beispiele, `l1 = fr`, Kategorien 11–12, `ui_languages ["fr"]`,
`content_version 0.1.0`, `draft`); `fr_a1` blieb 1.9.0 mit Manifest-`contents`
ohne `grammar` (**überholt seit 19.12.2026: Release `a1-v1.10.0`, `fr` 1.10.0
mit `contents` inkl. `grammar`**). Am 19.12.2026 folgten die vier übrigen
Sprachen (Tickets #159/#160/#162/#163): `packs_es` `fa05dbe` (190 Blöcke/563
Beispiele), `packs_it` `a6cc8e6` (185/502), `packs_pt` `6942382` (183/471),
`packs_ru` `2024dac` (194/474), je 7 Dateien unter
`grammar/grammar_<l1>/grammar_<l1>_a1/`; dort waren zusätzlich die IDs auf
`gr_a1_<l2>_<bereich>_<nnn>` zu normalisieren (Entwürfe teils ohne Zielsprache
oder mit falschem Präfix, `prerequisites` mitgezogen). Damit liegen alle 56
A1-Grammatikdateien (8 Packs × 7) in den Repos. Seit dem Release `a1-v1.10.0`
(19.12.2026) sind sie auch in den Manifesten (`contents` inkl. `grammar`) und in
den Release-Assets. Die App lädt
seit #161 `grammar/grammar_<l1>/grammar_<l1>_<level>/grammar_<level>_<l1>_<l2>.json`
über `GrammarManagerImpl.pathFor(level, language, nativeLanguage:)`
(`lib/managers/grammar_manager.dart`), wobei `l1` = `userData.mLang` (Fallback `de`,
`lastNativeLanguage` liefert das tatsächlich geladene L1), `language` =
`NavigationState.activeLangCode` (Kurssprache) und `level` das Route-Argument von
`/grammar` ist; `SessionManager` speichert `level`, `language` **und `l1`** im
`grammar_block`-Snapshot mit (alte Snapshots ohne `level`/`language` werden
verworfen, solche ohne `l1` fallen auf `de` zurück).

**Satzmuster (Ticket #150):** neue Kategorie
`language_dict/<lang>_sentence_patterns/<lang>_sentence_patterns_a1.json` in
allen acht Packs (je 3 Gruppen `wunsch_besitz`/`fragen`/`person`, 7 Muster,
3 Variationen; IDs `want_01`, `have_01`, `where_01`, `cost_01`, `from_01`,
`live_01`, `work_01`). Wurzel wie Lesetexte (`pack`, `language`, `level`,
`type: "sentence_patterns"`, `version`, `groups[]`); je Muster `id`, `pattern`
(Schablone mit `{X}`), `example`, `variations[]` (genau 3 Strings, gleiche
Positionen über alle Sprachen), optional `note`; `title`/`note` in der
Zielsprache, kein Audio. Validator `_validateSentencePatterns` (Pflichtfelder,
genau 3 Variationen, unbekannte Felder = Fehler, IDs unter
`sentence_patterns/a1` in `tools/id_baseline.json`); Selbsttest 26/0, Validator
175.767 Prüfungen / 0 Fehler / 0 Warnungen. Kein App-Code, kein Versionsbump
(`1.40.0+83`, Packs 1.9.0/1.8.0 bleiben); Commits: `packs_de` `ca4f5ed`,
`packs_en` `e448238`, `packs_el` `7cbef54`, `packs_es` `8fb5bf8`, `packs_fr`
`17484f5`, `packs_it` `b485817`, `packs_pt` `19a7a7e`, `packs_ru` `884a0e7`,
`learn_A_language_packs` `a567a8d2`.

**Update-Verhalten:** `packsWithUpdates()` (`lib/services/pack_manager.dart:716–740`)
vergleicht die Marker-Version je `packId` mit `entry.version` des Manifests;
eine gemeinsame Version über alle Packs ist nicht nötig – die Top-Level-Version
des zusammengeführten Manifests wird nur `'multi'`, wenn die Repos abweichen,
und nicht ausgewertet. Die Startseite zeigt je Level-Zeile den vorhandenen
Button `l10n.packUpdate` (`lib/screens/start_screen.dart`, gespeist aus
`_updatablePackIds`), und `_autoMaintainMotherTongue()` (`start_screen.dart:117–155`)
aktualisiert das **Muttersprachen-Pack** beim Start automatisch, sobald das Manifest
eine höhere Version liefert. Nach einem Pack-Release ist daher **kein** zusätzlicher
Update-Button nötig.

**Installation** (`PackManager.install`, `pack_manager.dart:616–660`):
Manifest → `packNotFound` → `min_app_version` via `isVersionAtLeast`
(Z. 277–299) → freier Platz (`_ensureFreeSpace`) → **streamender** Download
(Ticket #133) → Größenprüfung (`sizeMismatch`) → SHA-256 (`checksumMismatch`)
→ Entpacken in Staging → `pack.json`-ID-Prüfung (Z. 931–953) → Aktivierung.
Phasen für die UI: `PackInstallStep.downloading|verifying|extracting`.
Fehlerarten: `PackErrorKind` (`pack_manager.dart:50–67`).

**Transaktionen (Ticket #127):** Staging unter `.pack_tmp/<packId>/staging`,
Aktivierung mit Backup, atomar geschriebener Marker als Commit-Punkt,
`txn.json` als Journal; `recoverInterruptedOperations()` stellt beim Start den
alten Zustand wieder her (`pack_manager.dart:220–226,377,692`).

**Marker/Update/Deinstallation:** Der Marker speichert die installierten
Dateien; Dateien, die ein anderer Kurs ebenfalls nutzt, werden nicht gelöscht
(`pack_manager.dart:214–218`). Gemeinsame Audio-Dateien sind in mehreren Packs
byte-identisch. Benutzerdaten werden von `install`/`uninstall` nie angefasst.

