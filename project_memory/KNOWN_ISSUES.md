# Offene Punkte und bekannte Probleme

Stand: 20.12.2026 (Lernziel neu geschnitten: **Phase 1 Level 0–8 bleibt
unverändert**, ab Level 8 Wiedervorlage mit wachsenden Intervallen
16/32/64 … 365 Tage Deckel, **kein echtes SM-2, keine Schemaänderung**; dazu
Prüfungsvorbereitung pro Kurs freischalten. **#166 am 20.12.2026 als
`completed` geschlossen**, Ziel in **#170** überführt. Kein Code geändert,
kein Versionsbump, App `1.45.1+92`; Details in Abschnitt 1). Davor: Ticket #103 am 19.12.2026 erneut geprüft – alle
Arbeitspakete #148–#163 inkl. #155/#161 geschlossen, Daten- und Release-Teil
von A1 abgeschlossen (acht Packs 1.10.0 inkl. `grammar`, zentrales Manifest
`1.10.0`, App `1.41.0+84`, Validator 213.805 Prüfungen / 0 Fehler /
0 Warnungen); offen ist nur der DoD-Punkt „muttersprachliche Kontrolle je
Sprache“: 56 Grammatikdateien `content_status`/`review.status` = `draft`,
`reviewed_by: null`, `language_dict` ohne Review-Feld, kein dokumentierter
Review-Prozess; Befund als Kommentar in #103, Arbeitspaket-Checkboxen
abgehakt, kein Versionsbump. Davor Stand: 18.12.2026 (Ticket #156 am 18.12.2026 abgeschlossen – A1-Grammatik
Muttersprache en: 7 Dateien `grammar/grammar_en/grammar_en_a1/grammar_a1_en_<l2>.json`
in `learn_A_language_packs_en` (Commit `71f5c6b`, +15524 Zeilen), Schema 2.0.0
wie `packs_de`, 236 Blöcke, kein Versionsbump, Issue geschlossen; davor Ticket #153 am 18.12.2026 abgeschlossen – `tags`
(`topic`/`freq`/`sublevel`) bei allen 2.488 Lemmata der acht Packs, Validator
`tags` Pflicht + `_checkCrossLanguageTags` (`da53728a`), kein Versionsbump,
Issue geschlossen; davor Ticket #152 am 17.12.2026 abgeschlossen – vier optionale
Listenfelder (`collocations`, `word_family`, `synonyms`, `antonyms`) in acht
Packs, Validator + README, kein Versionsbump, Issue geschlossen; Ticket #150 am 17.12.2026 abgeschlossen – Satzmuster in acht
Packs (3 Gruppen, 7 Muster, 3 Variationen), Validator-Kategorie
`sentence_patterns`, Baseline-Schlüssel `sentence_patterns/a1`, kein
Versionsbump; Ticket #149 am 17.12.2026 abgeschlossen – IPA für 2.488
Lemmata in acht Packs, Validator `ipa` Pflicht (`be455787`), kein Versionsbump,
Issue geschlossen; Ticket #141 am 17.12.2026 abgeschlossen – el-Dialoge auf
tiny-voca-gr `M` umgestellt, `packs_el` 1.9.0 released (Commit `8173845`),
Issue geschlossen; Ticket #145 am 17.12.2026 abgeschlossen – Commit
`0537540`, Version `1.39.0+82`, Issue geschlossen; Nachtrag „Grammatikdatei pro
Kurs/Sprache“ Commit `1789771`, Version `1.40.0+83`; Pack-Release 17.12.2026:
`de_a1` 1.9.0 (Grammatik Schema 2.0.0), `fr_a1` 1.9.0 (Männerstimme „pierre“,
#140) und `el_a1` 1.9.0 (#141, Commit `8173845`), alle übrigen Packs bleiben
1.8.0; davor Ticket #112
abgeschlossen, Commit `563afdf`; Ticket #59 am 16.12.2026 geprüft – bleibt
optional offen; Ticket #139 am 16.12.2026 geprüft und geschlossen – Korrektur
`87f10a9` im Packs-Repo, seit #141 im Release `el_a1` 1.9.0 ausgeliefert;
davor #144/#143/#142/#124).
App-Version `1.42.1+87` (`pubspec.yaml`), zuletzt geprüfter Dart-Code vor #112:
`390fb49`
(`lib/services/pack_manager.dart`, `test/pack_manager_test.dart`). Ticket #135
am 15.12.2026 abgeschlossen (Commits `76a2c02` App-Repo, `c700fcb8`
Packs-Repo), Ticket #124 abgeschlossen und Issue geschlossen (15.12.2026,
Version `1.37.0+78`). Ticket #143 am 15.12.2026 abgeschlossen (Commit
`a14fd25`, Version `1.37.1+79`, Issue geschlossen); das dort dokumentierte
Restrisiko ist am 16.12.2026 als **#144** im Code umgesetzt (Version
`1.37.2+80`: Manifest-Timeout 10 s, Fail-fast im Batch) und das Issue am
16.12.2026 geschlossen (Commit `390fb49`).
Ticket #136 (deutsche Sprachausgabe für Cline) am 15.12.2026 abgeschlossen
und Issue geschlossen – reines Tooling ausserhalb des App-Repos, kein
App-Code und kein Versionsbump betroffen.
Unterscheidung: **Fehler** (belegt),
**Risiko** (plausibel, nicht bewiesen), **Idee** (Vorschlag). Keine
Ticket-Duplikate – offene Arbeiten bleiben in GitHub.

Am 17.12.2026 wurde #103 (A1-Zieldefinition) gegen Code und Pack-Daten geprüft:
Der Prüfbefund steht als Kommentar im Issue; der DoD-Punkt „Audio für Lesetexte“
ist gestrichen (Lesetexte sind reines Leseverständnis, `reading_models.dart`
hat kein `audio`-Feld). Die offenen A1-Arbeitspakete sind als Tickets #148–#155
angelegt und in #103 als Abschnitt „Arbeitspakete (Stand 17.12.2026)“ verlinkt
(Details in Abschnitt 1). Kein App-Code, kein Versionsbump (`1.40.0+83` bleibt).

Am 17.12.2026 wurde #148 (Datenvertrag für IPA und Tags) abgeschlossen – Entscheid
und Belege stehen als Kommentar im Issue; umgesetzt in `learn_A_language_packs`,
Commit `e4fb6b68` (`tools/validate_packs.dart`, `tools/validate_packs_test.dart`,
`README.md`). Feldnamen: `ipa` (Grundform) und `ipa_plural` (nur Nomen), `tags` =
Objekt mit genau `topic`/`freq`/`sublevel`; `topic` 16 Werte, `freq`
high|medium|low, `sublevel` a1_1|a1_2; Felder optional, unbekannte Felder =
Fehler. Validator 167.455 Prüfungen / 0 Fehler / 0 Warnungen, Selbsttest 19/0;
kein Versionsbump (`1.40.0+83` bleibt), `id_baseline.json` unverändert. #149,
#153 und #151 sind damit entsperrt.

Am 17.12.2026 wurde #149 (IPA-Lautschrift) abgeschlossen – Belege im Issue;
8 Pack-Repos: `packs_de` `4fdecfc`, `packs_en` `ea39010`, `packs_el` `34525f8`,
`packs_es` `ddec614`, `packs_fr` `2d33fbe`, `packs_it` `ee6524b`, `packs_pt`
`fa3439b`, `packs_ru` `99d54f5` (je 33 Dateien, 311 Einfügungen = 2.488 `ipa`,
0 Löschungen); `learn_A_language_packs` `be455787` (Validator: `ipa` Pflicht in
allen vier Kategorien, `requiredVerbFields = ['ipa']`, `optionalVerbFields =
['tags']`; README-Abschnitt „IPA conventions (Ticket #149)“). Konventionen:
Lemma ohne Artikel, Klammern/Satzzeichen nicht transkribiert, Alternativen
beidseitig mit ` / `, englische Verben inkl. `to`, `ipa_plural` leer; `en` RP,
`es` Kastilisch (θ), `pt` pt-BR (Kokoro `p`), `de` r = ʁ/ɐ̯, `fr` ohne
Stresszeichen, `it` mit Gemination, `ru` mit Vokalreduktion, `el`
Standardgriechisch; Quelle espeak-ng 1.51 roh plus manuelle Korrektur (offline,
keine Paketinstallation). Validator 174.679 Prüfungen / 0 Fehler / 0 Warnungen,
Selbsttest 21/0; kein Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0 bleiben);
Issue geschlossen.

Am 17.12.2026 wurde #150 (Satzmuster) abgeschlossen – Belege im Issue. Neue
Kategorie `language_dict/<lang>_sentence_patterns/<lang>_sentence_patterns_a1.json`
in allen acht Packs (je 3 Gruppen `wunsch_besitz`/`fragen`/`person`, 7 Muster
`want_01`, `have_01`, `where_01`, `cost_01`, `from_01`, `live_01`, `work_01`,
je 3 Variationen, `title`/`note` in der Zielsprache, kein Audio); Schema wie
Lesetexte (`groups[]`). Validator `_validateSentencePatterns`
(Pflichtfelder `id`/`pattern`/`example`/`variations`, genau 3 Variationen,
optional `note`, unbekannte Felder = Fehler, IDs unter `sentence_patterns/a1`),
Selbsttest 26/0, Validator 175.767 Prüfungen / 0 Fehler / 0 Warnungen;
`tools/id_baseline.json` um `sentence_patterns/a1` (7 IDs) erweitert. Commits:
`packs_de` `ca4f5ed`, `packs_en` `e448238`, `packs_el` `7cbef54`, `packs_es`
`8fb5bf8`, `packs_fr` `17484f5`, `packs_it` `b485817`, `packs_pt` `19a7a7e`,
`packs_ru` `884a0e7`, `learn_A_language_packs` `a567a8d2`. Kein App-Code, kein
Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0 bleiben); Anzeige in der App
ist nicht Teil des Tickets. Reihenfolge-/Gruppenprüfung bleibt #155.

Am 17.12.2026 wurde #151 (Morphologie-Tags) abgeschlossen – das Schema wurde am
Code festgelegt, weil das Schema-Ticket #148 keine Morphologie-Felder enthielt:
Nomen `gender` (`m|f|n|pl`; Pflicht, in `en` nicht erlaubt; `pl` = reine
Pluralform: fr `les fruits`/`les légumes`, pt `os legumes`, el `τα φρούτα`/`τα
λαχανικά`, ru `фрукты`/`овощи`/`часы`), `plural_type`
(`regular|irregular|none`; `none` genau bei `plural: null`), Verben
`conjugation_type` (`regular|irregular|mixed`; `mixed` nur ru `хотеть`) und
`separation` (`separable|inseparable|none`; nur `de`: 3 untrennbar `beginnen`,
`verstehen`, `verkaufen`, 0 trennbar). Daten je Pack 31 Dateien, 0 Löschungen
(de +222, en +111, übrige +192 Zeilen): `packs_de` `3403a36`, `packs_en`
`8de283f`, `packs_el` `495a461`, `packs_es` `a767be0`, `packs_fr` `4a52d59`,
`packs_it` `203cd71`, `packs_pt` `10f69a6`, `packs_ru` `4a21069`;
`learn_A_language_packs` `57e1236d` (`_validateNounMorphology`,
`_validateVerbMorphology`, README-Abschnitt „Morphology (Ticket #151)“),
Selbsttest 37/0, Validator 182.085 Prüfungen / 0 Fehler / 0 Warnungen,
`tools/id_baseline.json` unverändert. Kein App-Code, kein Versionsbump (App
`1.40.0+83`, Packs 1.9.0/1.8.0 bleiben), Adjektivfelder unverändert; die Daten
sind noch in keinem Pack-Release.

Am 17.12.2026 wurde #152 (Kollokationen, Wortfamilien, Synonyme, Antonyme)
abgeschlossen – Belege im Issue. Vier optionale Listenfelder (Strings in der
Zielsprache, ohne Duplikate, Lemma nicht in eigener Liste): `collocations`
(genau 2; Nomen + Verben), `word_family` (2–3; nur Verben), `synonyms` (1–2;
Adjektive + Verben), `antonyms` (1–2; nur Verben); Adjektive behalten `opposite`.
Bestückt je Sprache: 10 Verben (`to_begin`, `to_end`, `to_open`, `to_close`,
`to_come`, `to_go`, `to_buy`, `to_sell`, `to_speak`, `to_work`; `word_family`
nur bei 7, `synonyms` nur bei to_begin/to_end/to_come/to_go/to_speak,
`antonyms` bei den Paaren begin/end, open/close, come/go, buy/sell), 10 Nomen
(`collocations`: food_06, work_01, work_04, work_05, work_08, leisure_01,
leisure_02, leisure_03, home_01, home_03), 20 Adjektive (`synonyms` bei 19,
`state_06` ohne). Felder ohne saubere Entsprechung fehlen in allen acht Sprachen
gleich. Commits `c3e1171`, `2819700`, `144c0f4`, `913cd6e`, `f10a678`, `15d814b`,
`e8e867f`, `917a6e2` (de/en/el/es/fr/it/pt/ru), `learn_A_language_packs`
`d8cbf933` (`_validateTextListFields`, `optionalTextListBounds`, README
„Collocations, word families, synonyms, antonyms (Ticket #152)“), Selbsttest
47/0, Validator 183.949 Prüfungen / 0 Fehler / 0 Warnungen. Kein App-Code, kein
Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0 bleiben),
`tools/id_baseline.json` unverändert, Issue geschlossen.

Am 18.12.2026 wurde #153 (Tags: Thema, Häufigkeit, A1.1/A1.2) abgeschlossen –
alle 2.488 Lemmata (311 je Sprache) tragen `tags` (`topic`/`freq`/`sublevel`)
direkt nach `ipa`; Commits `9ae6fc9` (de), `e33dc7d` (en), `bc003fd` (el),
`6bf406a` (es), `93cb034` (fr), `908208d` (it), `3b6bcc1` (pt), `aac2305` (ru)
– je 33 Dateien, 1.555 Einfügungen, 0 Löschungen, keine ID-Änderung. Verteilung
je Sprache: topic time 60, description 52, grammar 52, food 26, home 21,
numbers 20, people 15, work 14, colours 12, leisure 9, family 7, weather 7,
feelings 5, nature 4, transport 4, health 3; freq high 168 / medium 136 / low 7;
sublevel `a1_1` 221 / `a1_2` 90. `learn_A_language_packs` `da53728a`: `tags`
ist Pflichtfeld in allen vier Kategorien (Eintragsfeld und Verb-Wurzel),
`_checkCrossLanguageTags` vergleicht die Signatur `topic|freq|sublevel` je
`<kategorie>/<level>/<id>` über alle Sprachen (Mehrheit maßgeblich,
Abweichung = Fehler); README-Abschnitt „Tags (Ticket #153)“ mit den
Zuordnungsregeln. Selbsttest 51/0, Validator 213.805 Prüfungen / 0 Fehler /
0 Warnungen. Kein App-Code, kein Versionsbump (App `1.40.0+83`, Packs
1.9.0/1.8.0 bleiben), `tools/id_baseline.json` unverändert, Issue geschlossen.
Die App liest die Tags noch nicht aus (Anzeige/Filter wären ein eigenes
Ticket).

Am 18.12.2026 wurde #154 (A1-Grammatik der Muttersprachen) geprüft – Ist-Stand
bestätigt (nur `packs_de` hat 7 Grammatikdateien `packs_de/grammar/grammar_de/grammar_de_a1/grammar_a1_de_<l2>.json`,
Schema 2.0.0, 27–36 Blöcke, alle `draft`; die sieben anderen Packs: `git ls-files grammar`
= 0, Manifest `contents` = `["language_dict","audio"]`). Entscheid: Zuschnitt mit `l1` =
Muttersprache, Ablage `grammar/grammar_<l1>/grammar_<l1>_a1/grammar_a1_<l1>_<l2>.json`
(passend zu `packs_*/tools/build_packs.dart:98`) → 49 neue Dateien. Arbeitspakete als
Issues angelegt: #156 (en), #157 (el), #158 (fr), #159 (es), #160 (pt), #162 (it),
#163 (ru) für die Daten und #161 für den App-Code (`GrammarManagerImpl.pathFor` ist
auf `grammar_de` fest verdrahtet, `_nativeLang()` kennt nur `de`/`en`). Zwei belegte
Lücken: der Validator prüft Grammatikdateien **nicht** (`grammar` nur als Topic-Wert
und als Manifest-`allowedContents`), und Sätze mit `l1` ≠ de kann die App erst nach
#161 laden. Kein App-Code, kein Versionsbump (App `1.40.0+83`, Packs 1.9.0/1.8.0
bleiben), kein Commit in den Pack-Repos; #154 bleibt offen.

Am 18.12.2026 wurde #156 (A1-Grammatik Muttersprache en) abgeschlossen – Belege
im Issue. `learn_A_language_packs_en` Commit `71f5c6b` (7 Dateien,
+15524 Zeilen, nur `grammar/grammar_en/grammar_en_a1/`):
`grammar_a1_en_{de,el,es,fr,it,pt,ru}.json`, 236 Blöcke (33/29/34/34/35/35/36),
IDs `gr_a1_<l2>_<bereich>_<nnn>` und alle Originaltexte unverändert. Aufbau wie
`packs_de/grammar/grammar_de/grammar_de_a1/grammar_a1_de_en.json` (Schema 2.0.0,
13 Blockfelder, `level`/`order` in 10er-Schritten, `title`/`summary`/
`explanation`/`contrast` als `{en:…}`, `pitfall {wrong, correct, why}`,
`quick_check {task, solution, accepted}`, `tags`), `content_version 0.1.0`,
`l1_variant en-GB`, `ui_languages ["en"]`, `content_status`/`review.status` =
`draft`, `reviewed_by: null`. Die 236 Tabellen der Ausgangsdateien stehen als
Textzeilen am Ende der `explanation` (das App-Modell kennt kein Tabellenfeld,
`lib/models/grammar_models.dart`). Kategorien je Datei nach de-Muster, nur
belegte: en_de 10 (inkl. `sein_haben_werden`, `modal_verbs`), en_el 10 (inkl.
`imai_exo`), en_es 9 (`ser_estar_hay`, `gustar_verbs`), en_fr 10
(`etre_avoir`), en_it 9 (`essere_avere`), en_pt 9 (`ser_estar`), en_ru 11
(`cases`, `verb_aspect`). `contrast`, `pitfall.wrong`/`correct`,
`quick_check.solution`/`accepted` und `tags` waren in den Ausgangsdateien nicht
enthalten und wurden neu formuliert (Status bleibt `draft`). Geprüft per Skript
gegen das de-Schema und die App-Modelle: 0 Abweichungen; keine leere Kategorie,
IDs eindeutig. Keine Änderung an `language_dict/`, `audio/`, `manifest/`,
`tools/`, `README.md`, `packVersion`; kein Versionsbump (App `1.40.0+83`, Packs
1.9.0/1.8.0 bleiben); Issue geschlossen. Der Validator
(`learn_A_language_packs/tools/validate_packs.dart`) prüft Grammatikdateien
weiterhin nicht. Offen bleibt #161 (Laden/Anzeige für L1 ≠ de).

Am 19.12.2026 wurde #157 (A1-Grammatik Muttersprache el) abgeschlossen –
`learn_A_language_packs_el` Commit `870f1a6` (gepusht, +16.029 Zeilen):
7 Dateien `grammar/grammar_el/grammar_el_a1/grammar_a1_el_{de,en,es,fr,it,pt,ru}.json`,
je 36 Blöcke (252) und 108 Beispiele (756). Umgebaut aus den vorhandenen, zuvor
unversionierten Entwürfen: `title`/`summary`/`explanation` von String auf
`{el: …}`, `table`-Objekt in Text am Ende der `explanation` überführt,
`level`/`order` ergänzt, `contrast`/`tags` neu, `pitfall {wrong, correct, why}`
(wrong/correct aus den Entwurfstexten, `why` = Originalsatz), `quick_check` mit
Lösung in der Zielsprache. Kategorien nach de-Muster (de 11, en 11, es 11, fr 9,
it 10, pt 10, ru 10, keine leeren). Prüfskript gegen
`packs_en/.../grammar_a1_en_de.json`: 15 Top-Level- und 13 Blockfelder
identisch, `order` eindeutig, keine `table`-Reste, 0 Fehler. Keine Änderung an
`language_dict/`, `audio/`, `manifest/`, `tools/`, `README.md`, `packVersion`;
kein Versionsbump (App `1.40.0+83`, `el_a1` 1.9.0), Issue geschlossen. Damit
21/49 Dateien aus #154; offen: #158 fr, #159 es, #160 pt, #162 it, #163 ru
(Entwürfe liegen unversioniert und mit flacher Ablage
`grammar/grammar_a1_<l1>_<l2>.json` in den Arbeitsbäumen – dieser Pfad wird von
`tools/build_packs.dart:98` nicht erfasst) und #161 (App-Code).

Am 19.12.2026 wurde #158 (A1-Grammatik Muttersprache fr) abgeschlossen –
`learn_A_language_packs_fr` Commit `c82c729` (gepusht): 7 Dateien
`grammar/grammar_fr/grammar_fr_a1/grammar_a1_fr_{de,en,el,es,it,pt,ru}.json`,
180 Blöcke (25–30 je Datei), 518 Beispiele. Die Entwürfe waren bereits
schema-nah, lagen aber flach unter `grammar/grammar_a1_fr_<l2>.json`; geändert
wurden nur Ablage, `ui_languages` (`["fr","<l2>"]` → `["fr"]`), `content_version`
(`0.3.0` → `0.1.0`), `l1_variant` (`fr-CH` → `fr-FR`) und die Feldreihenfolge.
Textmaps behalten `fr` + Zielsprache (verlustfrei), `prerequisites`/`exam_focus`
bleiben (App-Modell kennt beide), Kategorien 11–12 wie im Entwurf. Prüfskript:
0 Fehler. Keine Änderung an `language_dict/`, `audio/`, `manifest/`, `tools/`,
`README.md`, `packVersion`; kein Versionsbump (App `1.40.0+83`, `fr_a1` 1.9.0),
Issue geschlossen. Damit 28/49 Dateien aus #154; offen: #159 es, #160 pt,
#162 it, #163 ru (Entwürfe liegen dort noch flach und unversioniert) und #161.

Am 19.12.2026 wurden #159 (es), #160 (pt), #162 (it) und #163 (ru) abgeschlossen –
Commits `fa05dbe` (`packs_es`, 190 Blöcke/563 Beispiele), `a6cc8e6` (`packs_it`,
185/502), `6942382` (`packs_pt`, 183/471), `2024dac` (`packs_ru`, 194/474), alle
gepusht, Issues geschlossen. Nebst Ablage (`grammar/grammar_<l1>/grammar_<l1>_a1/`)
und Metadaten (`ui_languages [<l1>]`, `content_version 0.1.0`) waren hier die IDs
auf `gr_a1_<l2>_<bereich>_<nnn>` zu normalisieren (Entwürfe teils ohne Zielsprache
oder mit falschem Präfix); `prerequisites` wurden mitgezogen. Unabhängige
Prüfskripte: 0 Fehler (7 Dateien je Pack, 15 Top-Level-Felder, Pflicht-Blockfelder,
`order` eindeutig, keine leeren Kategorien, IDs packweit eindeutig). Kein
Versionsbump. **Damit sind alle 49 neuen Dateien aus #154 vorhanden.** Offen:
#161 (App-Code) und der gemeinsame Release-Schritt der acht Packs.

Am 19.12.2026 wurde #161 (Grammatik für Muttersprachen ≠ de) abgeschlossen –
`learn_A_language` Commit `964e76d` (gepusht), Version `1.40.0+83` → **`1.41.0+84`**.
`GrammarManagerImpl.pathFor(level, language, nativeLanguage:)` bildet
`grammar/grammar_<l1>/grammar_<l1>_<lvl>/grammar_<lvl>_<l1>_<l2>.json`; fehlt der
L1-Satz, greift der deutsche (bisheriges Verhalten, kein Absturz).
`grammar_screen.dart:_nativeLang()` liefert jetzt `userData.mLang` (Fallback `de`);
`SessionManager` speichert `l1` in den `grammar_block`-Args und fällt bei alten
Snapshots ohne `l1` auf `de` zurück. Tests: +5 (L1-Pfad, L1-Laden, de-Fallback,
Snapshot mit/ohne `l1`), `flutter test` 538 grün, `flutter analyze` ohne Befund.
**Flake beobachtet:** Im ersten Gesamt-Testlauf schlug
`pack_manager_test.dart › Start-Recovery entfernt verwaiste temporäre Dateien` fehl
(nicht von #161 berührt); der Test läuft einzeln und im zweiten Gesamtlauf grün →
Flake im Parallellauf, kein offener Fehler.

Am 19.12.2026 wurden alle acht A1-Packs gemeinsam auf **1.10.0** released
(`a1-v1.10.0`, Abschluss von #154): `packVersion` 1.9.0/1.8.0 → 1.10.0, Build je
Pack (`dart tools/build_packs.dart`), Manifest-`contents` überall
`["language_dict","audio","grammar"]`, `min_app_version` bleibt `1.28.0`.
Pack-Commits `197be37` (de), `16545c3` (en), `00d3ce7` (el), `a2583ca` (es),
`64ccbbc` (fr), `57ec6a8` (it), `194027c` (pt), `c636114` (ru); Release-Assets je
Repo verifiziert (Größen = Manifest). Zentrales Manifest
`learn_A_language_packs` `fd7367fb` (8 Packs, `version: "1.10.0"`, 918,0 MB).
App-READMEs auf `1.41.0+84` nachgezogen, Pack-README Abschnitt „Versioning /
Releasing“ ergänzt. Ab jetzt liefert der reguläre Update-Mechanismus die
Grammatik mit aus (`packsWithUpdates()`, `_autoMaintainMotherTongue()`); ein
zusätzlicher Button ist nicht nötig.

Am 19.12.2026 wurde #103 erneut geprüft (read-only): alle Arbeitspakete
#148–#163 inkl. #155 und #161 sind geschlossen, der Daten- und Release-Teil
von A1 ist abgeschlossen (acht Packs 1.10.0 inkl. `grammar`, zentrales
Manifest `1.10.0`, App `1.41.0+84`, Validator 213.805 Prüfungen / 0 Fehler /
0 Warnungen). Offen ist nur der DoD-Punkt „muttersprachliche Kontrolle je
Sprache“: alle 56 Grammatikdateien `content_status`/`review.status` = `draft`,
`reviewed_by: null`; `language_dict` hat kein Review-Feld, ein Review-Prozess
ist weder im Projektgedächtnis noch in `learn_A_language_packs/README.md`
dokumentiert. Zusätzlich festgestellt: Die App liest `ipa`, `tags`,
`sentence_patterns`, `collocations`, `word_family` und `synonyms` nicht aus
(kein DoD-Punkt); der Validator prüft Grammatikdateien nicht (`grammar` nur
als Topic-Wert und in `allowedContents`). Befund als Kommentar in #103,
Arbeitspaket-Checkboxen abgehakt; kein Versionsbump (App `1.41.0+84`, Packs
1.10.0 bleiben). Die Ticket-Tabelle in Abschnitt 1 ist auf den Stand
19.12.2026 gebracht (#154, #157–#163, #161 geschlossen).

Am 19.12.2026 wurde #164 (Review-Findings) umgesetzt – Version `1.41.0+84` →
**`1.41.1+85`**. Vier Fehler behoben: (1) `FileService._mergeBundleFile` führt
`entries[]`-Listen mehrerer Level zusammen (vorher `putIfAbsent` auf dem
Schlüssel `"entries"`, wodurch mit A2-Dateien die Wörter eines Levels verloren
gegangen wären; `loadLanguageDictFromDir` sortiert `levelDirs`/`categoryBundles`
nach Namen, a1 vor a2); (2) `WordScreen._continueLearning` lädt ohne `offset`
(übersprang Wörter der bereits geschrumpften `new`-Liste); (3) gemeinsame
Schreib-Warteschlange `UserManager.synchronized`, über die jetzt
`checkWordAnswer`, `updateDayStreak`, die Spielrekorde von Crossword/Fill-in/Game,
`initVocabForUser`/`migrateVocabForUser` und die `UserState`-Schreibpfade
laufen; (4) `DueWordScreen` akzeptiert bei mehrdeutigen Karten alle gültigen
Lösungen (`buildAcceptedAnswers`; 26 von 821 Karten, z. B. „I read“ → ich lese /
ich las). Die vier konzeptionellen Punkte (SQLite, Text/Audio trennen, SM-2/FSRS,
Dateien aufteilen + Meldungen lokalisieren) sind **nicht** umgesetzt; sie laufen
als eigene Tickets **#167** (SQLite), **#168** (Text/Audio trennen), **#166**
(SM-2/FSRS) und **#165** (Wartbarkeit/Lokalisierung). #164 wurde am 19.12.2026
mit Befund-Kommentar geschlossen (Commit `886fe97`). Tests: +9, `flutter test`
547 grün, `flutter analyze`
„No issues found!“, READMEs auf `1.41.1+85`. Flake beobachtet:
`pack_manager_test.dart` (Start-Recovery) im ersten Gesamtlauf rot, einzeln
58/58 grün.

## 1. Offene Tickets (verifiziert über GitHub am 20.12.2026; offene Issues: #103, #59; am 20.12.2026 geschlossen: #168 (completed, Text/Audio getrennt, Geräteabnahme bestanden), #170 (completed, Geräteabnahme bestanden) und #166 (completed, Ziel in #170); geschlossen: #165, #167, #169, #164, #154, #155, #161, #163, #162, #160, #159, #158, #157, #156, #153, #152, #151, #150, #149, #148, #145, #141, #140, #112, #135, #124, #143, #136, #144 und #139)

| Ticket | Titel / Bezug |
|---|---|
| #145 | Grammatik-Screens auf Schema 2.0.0 umstellen (`l1`/`l2` in `GrammarExample`, beide Sätze in der Detailansicht) – **erledigt 17.12.2026** (Commit `0537540`, Version `1.39.0+82`), Issue geschlossen; Nachtrag „Grammatikdatei pro Kurs/Sprache“ in `1789771` (Version `1.40.0+83`) |
| #144 | Manifest-Abfragen bei «Netz ohne Antwort» härten (Timeout senken, Fail-fast) – Restrisiko aus #143; **erledigt 16.12.2026** (Version `1.37.2+80`, Commit `390fb49`), Issue geschlossen |
| #141 | Audio: Lizenzfälle el (CC BY-NC) und fr männlich (AGPLv3-Datensatz) bereinigen – **FR-Teil am 16.12.2026 mit #140 erledigt** (alle `_m.mp3` neu mit Piper `fr_FR-upmc` „pierre“, CC BY-SA 4.0); **el-Teil am 17.12.2026 erledigt**: die 200 Dialog-`_m.mp3` (Speaker A) mit tiny-voca-gr `M` (CC BY 4.0) neu erzeugt, `packs_el` 1.9.0 released (`8173845`), Doku nachgezogen, **Issue geschlossen** |
| #140 | Französisch: zweite Frauenstimme statt männlicher Stimme – **am 16.12.2026 entschieden und umgesetzt**: keine zweite Frauenstimme, sondern lizenzsaubere Männerstimme Piper `fr_FR-upmc` „pierre“ (CC BY-SA 4.0); 2194 Male-Dateien in `packs_fr` ersetzt/ergänzt, `male`-Referenzen in allen Kategorien, Validator-Policy `fr` = Default. Kein App-Code, kein App-Versionsbump; **Issue geschlossen**; **Pack-Release 17.12.2026**: `packs_fr` `91cf042` gepusht, `fr_a1` 1.9.0 (Release `a1-v1.9.0`, 110.749.193 Bytes) |
| #139 | el-Datenfehler: `past.examples[5]` in `el_to_should.json` hatte 1 statt 3 Einträge – **erledigt 16.12.2026**: Korrektur `87f10a9` (Packs-Repo) auf `main`, Validator 0 Fehler, Issue geschlossen; **Auslieferung**: seit 17.12.2026 im Release `el_a1` 1.9.0 (Ticket #141, `packs_el` `8173845`) |
| #103 | A1-Zieldefinition und Roadmap für den Wortschatz (Epic/Tracking) – **am 17.12.2026 geprüft**: Befund als Kommentar im Issue, DoD-Punkt „Audio für Lesetexte“ gestrichen (Entscheid 17.12.2026); **am 19.12.2026 erneut geprüft**: alle Arbeitspakete #148–#163 inkl. #155/#161 geschlossen, Daten- und Release-Teil abgeschlossen (acht Packs 1.10.0 inkl. `grammar`, zentrales Manifest `1.10.0`, Validator 213.805 Prüfungen / 0 Fehler / 0 Warnungen), Befund als Kommentar, Checkboxen abgehakt; **offen nur noch DoD „muttersprachliche Kontrolle je Sprache“** (alle 56 Grammatikdateien `draft`, `reviewed_by: null`, `language_dict` ohne Review-Feld, kein dokumentierter Review-Prozess); Ticket bleibt offen, kein Versionsbump |
| #148 | A1-Daten: Schema und Wertelisten für IPA und Tags festlegen (Voraussetzung; blockiert #149/#153/#151) – **erledigt 17.12.2026** (Commit `e4fb6b68` in `learn_A_language_packs`, Selbsttest 19/0, Validator 0 Fehler), Issue geschlossen |
| #149 | A1-Daten: IPA-Lautschrift für alle Lemmata der acht Sprachen – **erledigt 17.12.2026**: 2.488 `ipa`-Werte (311 je Sprache), Commits in allen 8 Pack-Repos (`4fdecfc`/`ea39010`/`34525f8`/`ddec614`/`2d33fbe`/`ee6524b`/`fa3439b`/`99d54f5`), Validator `ipa` Pflicht + Konventionen (`be455787`), kein Versionsbump, Issue geschlossen |
| #150 | A1-Daten: Satzmuster (Beispielsatz + Variationen) in acht Sprachen – **erledigt 17.12.2026**: Kategorie `sentence_patterns` in allen 8 Packs (3 Gruppen, 7 Muster, 3 Variationen), Validator `_validateSentencePatterns` (`a567a8d2`), Baseline `sentence_patterns/a1`, kein Versionsbump, Issue geschlossen |
| #151 | A1-Daten: Morphologie-Tags Nomen (Genus, Pluraltyp) und Verben (Konjugationstyp, trennbar/untrennbar) – **erledigt 17.12.2026**: `gender`/`plural_type` (81 Nomen), `conjugation_type` (30 Verben), `separation` nur `de`, alle 8 Packs (31 Dateien, 0 Löschungen), Validator `57e1236d`, Selbsttest 37/0, Validator 182.085/0/0, kein Versionsbump, Issue geschlossen |
| #152 | A1-Daten: Kollokationen, Wortfamilien, Verb-Synonyme und -Antonyme (Priorität 4) – **erledigt 17.12.2026**: vier optionale Listenfelder in allen 8 Packs (10 Verben, 10 Nomen, 20 Adjektive je Sprache), Validator `d8cbf933` (Selbsttest 47/0, 183.949 Prüfungen / 0 Fehler / 0 Warnungen), kein Versionsbump, Issue geschlossen |
| #153 | A1-Daten: Tags (Thema, Häufigkeit, A1.1/A1.2) für alle Lemmata der acht Sprachen – **erledigt 18.12.2026**: `tags` bei allen 2.488 Lemmata (311 je Sprache), Commits `9ae6fc9`/`e33dc7d`/`bc003fd`/`6bf406a`/`93cb034`/`908208d`/`3b6bcc1`/`aac2305` (de/en/el/es/fr/it/pt/ru), Validator `da53728a` (`tags` Pflicht + `_checkCrossLanguageTags`, Selbsttest 51/0, 213.805 Prüfungen / 0 Fehler / 0 Warnungen), kein Versionsbump, Issue geschlossen |
| #154 | A1-Grammatik: Referenzdaten für die Kurssprachen en, el, es, fr, it, pt, ru – **am 18.12.2026 geprüft**: damals offen, Ist-Stand unverändert (nur `packs_de` hat 7 Grammatikdateien, 27–36 Blöcke, alle `draft`); Zuschnitt `l1` = Muttersprache entschieden, Ablage `grammar/grammar_<l1>/grammar_<l1>_a1/grammar_a1_<l1>_<l2>.json` → 49 Dateien; Arbeitspakete #156–#160, #162, #163 (Daten) und #161 (App-Code); #156 (en) am 18.12.2026 erledigt (Commit `71f5c6b` in `learn_A_language_packs_en`); Validator prüft Grammatik weiterhin nicht; **abgeschlossen 19.12.2026**: alle 56 Dateien (8 Packs × 7) vorhanden, Release `a1-v1.10.0` (alle acht Packs 1.10.0, `contents` inkl. `grammar`, zentrales Manifest `fd7367fb`), App lädt sie seit #161; Issue geschlossen |
| #156 | A1-Grammatik Muttersprache en: 7 Dateien `grammar_a1_en_<l2>.json` in `learn_A_language_packs_en` – **erledigt 18.12.2026** (Commit `71f5c6b`, 7 Dateien, 236 Blöcke, Schema 2.0.0 wie `packs_de`, Ablage `grammar/grammar_en/grammar_en_a1/`, kein Versionsbump, Issue geschlossen) |
| #157 | A1-Grammatik Muttersprache el: 7 Dateien `grammar_a1_el_<l2>.json` in `learn_A_language_packs_el` – **erledigt 19.12.2026** (Commit `870f1a6`, 252 Blöcke, im Release `a1-v1.10.0`), Issue geschlossen |
| #158 | A1-Grammatik Muttersprache fr: 7 Dateien `grammar_a1_fr_<l2>.json` in `learn_A_language_packs_fr` – **erledigt 19.12.2026** (Commit `c82c729`, 180 Blöcke, im Release `a1-v1.10.0`), Issue geschlossen |
| #159 | A1-Grammatik Muttersprache es: 7 Dateien `grammar_a1_es_<l2>.json` in `learn_A_language_packs_es` – **erledigt 19.12.2026** (Commit `fa05dbe`, 190 Blöcke, IDs normalisiert, im Release `a1-v1.10.0`), Issue geschlossen |
| #160 | A1-Grammatik Muttersprache pt: 7 Dateien `grammar_a1_pt_<l2>.json` in `learn_A_language_packs_pt` – **erledigt 19.12.2026** (Commit `6942382`, 183 Blöcke, im Release `a1-v1.10.0`), Issue geschlossen |
| #161 | App-Code: Grammatik für Muttersprachen ≠ de laden (`GrammarManagerImpl.pathFor`, `_nativeLang`/`mLang`, Session-Snapshot `l1`, Tests) – **erledigt 19.12.2026** (Commit `964e76d`, Version `1.41.0+84`, `flutter test` 538 grün, `flutter analyze` ohne Befund), Issue geschlossen |
| #162 | A1-Grammatik Muttersprache it: 7 Dateien `grammar_a1_it_<l2>.json` in `learn_A_language_packs_it` – **erledigt 19.12.2026** (Commit `a6cc8e6`, 185 Blöcke, IDs normalisiert, im Release `a1-v1.10.0`), Issue geschlossen |
| #163 | A1-Grammatik Muttersprache ru: 7 Dateien `grammar_a1_ru_<l2>.json` in `learn_A_language_packs_ru` – **erledigt 19.12.2026** (Commit `2024dac`, 194 Blöcke, IDs normalisiert, im Release `a1-v1.10.0`), Issue geschlossen |
| #155 | A1-Daten: Konsistenzprüfung um Reihenfolge/Gruppenzuordnung und Auslösung bei Pack-Änderungen erweitern – **am 19.12.2026 umgesetzt** (Validator-Checks `_checkCrossLanguageOrder`/`_checkCrossLanguageGroups`, Selbsttest 55/0, Workflow `validate-cross.yml` + 8 Aufruf-Dateien, 213.805 Prüfungen / 0 Fehler / 0 Warnungen, kein Versionsbump); **Issue am 19.12.2026 mit Befund-Kommentar geschlossen** |
| #164 | Review-Findings: vier Bugs + Speicherarchitektur – **am 19.12.2026 umgesetzt** (Version `1.41.1+85`): `_mergeBundleFile` führt `entries[]` zusammen + Sortierung (`a1` vor `a2`), `_continueLearning` ohne Offset, `UserManager.synchronized` als gemeinsame Schreib-Warteschlange (`checkWordAnswer`, `updateDayStreak`, Spielrekorde, `initVocabForUser`/`migrateVocabForUser`, `UserState`-Schreibpfade), `DueWordScreen.buildAcceptedAnswers` für mehrdeutige Karten (26 von 821); +9 Tests, 547 grün, `flutter analyze` ohne Befund, READMEs auf `1.41.1+85`; **Issue am 19.12.2026 mit Befund-Kommentar geschlossen** (Commit `886fe97`); die vier Follow-ups laufen als #165–#168 |
| #165 | Wartbarkeit: `pack_manager.dart` und `start_screen.dart` aufteilen, fest deutsch codierte Meldungen lokalisieren (Folge-Ticket aus #164) – **am 20.12.2026 vollständig erledigt (AK 1–4)**: AK 3 Lokalisierung in `1.45.0+91` (sprachneutrale Ergebnisse `AnswerOutcome`, `CreateUserOutcome`, `DeleteUserOutcome`, `RegisterUserError`, `StorageSwitchError`; 16 neue `.arb`-Schlüssel in acht Sprachen; Texte zentral in `lib/l10n/localized_messages.dart`; Guard-Test `test/no_hardcoded_german_test.dart`), AK 1 Dateiaufteilung in `1.45.1+92` (`pack_manager.dart` 1742 → 299 Zeilen + sechs Bausteine `pack_models`/`pack_manifest_client`/`pack_layout`/`pack_transaction`/`pack_installer`/`pack_recovery`; `start_screen.dart` 1320 → 590 Zeilen + vier Widgets in `lib/screens/start/`), AK 2 ohne Verhaltensänderung (`flutter test` 580 grün, `flutter analyze` ohne Befund), AK 4 acht `.arb` je 245 Schlüssel; Belege in `ARCHITECTURE.md` Abschnitte 3/5; Commits `50cbee3` (Teil A) und
`fbd6a0e` (Teil B), **Issue am 20.12.2026 mit Abnahme-Kommentar geschlossen** |
| #166 | Lernmodell: SM-2 oder FSRS statt linearer Intervalle (Folge-Ticket aus #164) – **am 20.12.2026 als `completed` geschlossen** (Statusnachtrag im Issue): Das Lernziel wurde neu geschnitten (Phase 1 Level 0–8 unverändert, ab Level 8 wachsende Intervalle ohne Schemaänderung); echtes SM-2 mit Leichtigkeitsfaktor, Schema 1→2 und `level_tag` bewusst verworfen, **in diesem Ticket nichts umgesetzt** – die Umsetzung läuft in **#170** |
| #167 | Speicherung: Benutzerdaten auf SQLite (z. B. Drift) umstellen (Folge-Ticket aus #164) – **umgesetzt und abgenommen am 20.12.2026 bis `1.44.0+90`, Issue geschlossen**: `1.43.1+89` Migration + SQLite als Quelle (JSON eingefroren, Notausgang), `1.44.0+90` **AC 1 erfüllt** – punktuelle Schreibpfade (eine Antwort = eine Zeile statt ~155 KB); Geräteabnahme: Fällige 0, Streak +1, „Tag 2" nach Neustart, Autosave bestätigt. Commits `56a4735`, `3f01b33`, `b0a8dee` |
| #168 | Downloads: Text und Audio in getrennten Sprachpaketen ausliefern (Folge-Ticket aus #164) – **abgeschlossen und am 20.12.2026 auf dem Gerät abgenommen, Issue geschlossen**: je Sprache zwei Packs (`<lang>_a1` Text, `<lang>_a1_audio` Audio), Muttersprachen-Rolle lädt nur Text (116 MB tote Bytes je Sprache entfallen), Kurs-Klick zieht das Audio-Pack mit; Text-Packs 205–277 KB (AK 1 < 5 MB), Audio 107–144 MB, `min_app_version 1.48.0`; Releases `a1-v1.11.0` mit zwei Assets, zentrales Manifest `1.11.0` (16 Einträge); App `1.48.0+95` (Commits `ff7ae8d`, `badc97c`), Packs `bd6c118`/`af34c36`/`b11a421`/`41b53b2`/`20f00d3`/`5c7cb8b`/`9ca3f29`/`b3a908f`, Tooling `2e788f96`/`fffeb235`/`99886460` |
| #169 | Startmenü: Menüauswahl des Kurses inline in „Meine Sprachen“ – **am 19.12.2026 umgesetzt** (Version `1.42.0+86`): `_CourseMenu` ersetzt `_CourseDetailView` (kein eigener Screen, kein „Zurück“), `_selectedCourseId` toggelt die Level-Karte, `hasContent` aus `courseHasContent`; +1 Test, 548 grün, `flutter analyze` ohne Befund, READMEs auf `1.42.0+86`; **Issue am 19.12.2026 mit Befund-Kommentar geschlossen** (Commit `ba21894`, gepusht). **Nachtrag 19.12.2026 nach Nutzer-Test** (Version `1.42.1+87`): in „Meine Sprachen“ keine Paket-Buttons mehr (kein Papierkorb/`Aktualisieren`), Level-Karte = Level links + Minus-Button (Kurs entfernen) rechts, Menüauswahl **sofort sichtbar**; `_CoursePackControls` nur noch in „Neue Sprachen entdecken“ |
| #170 | **Lernmodell ab Level 8 + Prüfung pro Level (löst #166 ab)** – **abgeschlossen am 20.12.2026** (Teil A `1.46.0+93`, Teil B `1.47.0+94`); maßgeblich ist die Nutzer-Festlegung: Level 1–8 warten `level` Tage (unverändert), **ab Level 9 verdoppelt** (16, 32, 64, 128, 256) mit **Deckel 256 ab Level 13** – die Ticket-Tabelle (16 bei Level 8, Deckel 365) ist damit überholt; Fehlantwort → Level 1 + morgen (unverändert), grüner Haken bleibt (`isMastered(level >= 8)`), „Gelernte Wörter“ zeigt weiterhin alle Karten ab Level 8; **keine Schemaänderung/Migration**; umgesetzt in `vocab_manager.dart` (`maxTrackLevel = 13`, `maxIntervalDays = 256`, `intervalDaysFor`, Pass 2 ohne `isInProgress`), `vocab_queries.dart` (`clamp` auf `maxTrackLevel`, `reviewDue` immer gesetzt, keine `isMastered`-Sprünge mehr in `getDueWords`/`getGroupLearnWords`/`getGroupDueWords`/`getCategoryCounts`/`getUserStats`; `getLearnedWords` + `getGroupLearnedWords` unverändert) und `progress_group_screen.dart` (`_levelColor` ab Level 8 grün); Tests angepasst/ergänzt (`vocab_manager_test`, `vocab_queries_test`, `noun_plural_srs_test`, `start_screen_test`), `flutter test` 581 grün, `flutter analyze` ohne Befund, READMEs auf `1.46.0+93`; **Teil B am 20.12.2026 umgesetzt (Version `1.47.0+94`)**: Freischaltung am Kurs bei „alle Karten grün“ inkl. `npl_…`; 6. Button im `CourseMenu` mit Fortschritt „x / y grün“, Testlauf per Long-Press ohne Latch; Latch `exam_<lang>_<level>` in `UserData.progress` (kein Schemawechsel, keine Migration); Prüfung aus vorhandenen Pack-Daten (2 Lesetexte à 3 Fragen, 8 `quick_check`, 16 Wortschatzkarten = 30 Punkte, bestanden ab 60 %); `exam_progress.dart`, `exam_builder.dart` (Flutter-frei testbar), `exam_screen.dart`, `exam_result_view.dart`, `UserState.markExamUnlocked`, Route `/exam`; 30 neue `.arb`-Schlüssel × 8 Sprachen; Tests +15, Suite 596 grün, `flutter analyze` ohne Befund, READMEs auf `1.47.0+94`; **am 20.12.2026 auf dem Gerät abgenommen** (Release-Build `1.47.0+94` per ADB installiert, Testlauf bestätigt, Prüfung durchgearbeitet) und **Issue am 20.12.2026 als `completed` geschlossen** (AK 1–10 abgehakt) |
| #59 | Optional: `MaterialApp.routes` → `onGenerateRoute`/Router-Klasse – **am 16.12.2026 geprüft: weiterhin nicht fällig**, bleibt offen (Befund unten) |

### Ticket #169 am 19.12.2026 umgesetzt – Startmenü: Menüauswahl inline

Befund am Code (vor der Änderung): Ein Tipp auf die Level-Zeile in „Meine
Sprachen“ setzte `_selectedCourseId` und ersetzte den **gesamten** Body des
Startbildschirms durch `_CourseDetailView` (Flagge + „<Sprache> <Level>“,
„Zurück“-Button, darunter Lernen/Spiele/Grammatik/Dialoge/Lesetexte); „Meine
Sprachen“ und „Neue Sprachen entdecken“ waren so lange unsichtbar. Das Ticket
war damit inhaltlich aktuell; die Zielvorgabe wurde per Button entschieden
(Variante: Menüauswahl klappt inline auf).

Umgesetzt (`lib/screens/start_screen.dart`): `_CourseDetailView` entfällt, neu
ist der private `_CourseMenu` (nur die fünf Buttons im bisherigen Stil,
deaktiviert ohne Inhalte, Hinweis `noContentYet`); `_MyCoursesSection` rendert
ihn bei `selected` innerhalb der Level-Karte und bekommt dafür den Callback
`hasContent` (`UserState.courseHasContent`, `user_state.dart:303`). Der
Startbildschirm zeigt immer beide Abschnitte; die Auswahl klappt per Tipp auf
die Level-Zeile wieder zu (kein „Zurück“). Portrait und Landscape nutzen
dasselbe Widget. Version `1.41.1+85` → `1.42.0+86` (Feature-Bump, vom Nutzer
per Button freigegeben); Test `test/start_screen_test.dart` +1 (inline auf,
„Neue Sprachen entdecken“ sichtbar, kein „Zurück“, wieder zu); `flutter test`
548 grün, `flutter analyze` „No issues found!“, READMEs (`README*.md`) auf
`1.42.0+86`. Commit `ba21894` (gepusht); Issue #169 am 19.12.2026 mit
Befund-Kommentar geschlossen.

Nachtrag (19.12.2026, nach Nutzer-Test): In „Meine Sprachen“ waren das
Aufklappen per Tipp und die Paket-Buttons (Papierkorb/„Aktualisieren“) nicht
gewünscht. Umgesetzt (Version `1.42.1+87`): Level-Karte = Level links,
Minus-Button rechts (Kurs entfernen, weiter mit Bestätigungsdialog), darunter
**immer** die Menüauswahl; `_selectedCourseId`, `onTap` und `selectedId`
entfernt, `_MyCoursesSection` braucht die Paket-Parameter
(`installedPackIds`/`updatablePackIds`/`availablePackIds`/`busyPackId`/
`installSteps`/`onInstall`/`onUninstall`) nicht mehr. `_CoursePackControls`
bleibt ausschließlich in `_NewLanguagesSection` (Installieren/Aktualisieren/
Deinstallieren, Update-Hinweis leuchtet dort auf). Test angepasst
(`start_screen_test.dart`, 10/10).

### Ticket #155 am 19.12.2026 geprüft und umgesetzt – Reihenfolge/Gruppen + Auslösung

Befund am Code: `_checkCrossLanguage` prüfte nur ID-Mengen
(`Map<String, Map<String, Set<String>>> ids`, Sets ohne Reihenfolge); `group`
war nur Pflichtfeld (`_requireNonEmptyString`), die Tag-Gleichheit kam mit #153
(`_checkCrossLanguageTags`). Der Workflow `validate.yml` triggerte nur auf
`push`/`pull_request` im Tooling-Repo; die acht Sprach-Repos hatten keinen
`.github`-Ordner. Daten-Ist-Stand: Reihenfolge und Gruppen in allen Kategorien
über alle acht Sprachen identisch (0 Abweichungen), Validator-Lauf 213.805
Prüfungen / 0 Fehler / 0 Warnungen. Umgesetzt (Variante „reusable Workflow",
vom Nutzer freigegeben, **kein Versionsbump**): `orders`/`groupSigs` im
Validator, `_checkCrossLanguageOrder` und `_checkCrossLanguageGroups`
(Mehrheit der Sprachen maßgeblich, Abweichung = Fehler, Exit 1; Lesetexte und
Satzmuster mit `groups[].id`, Verben ohne `group`), Selbsttest 55/0 (4 neue
Fixtures `Ticket #155`), README-Abschnitt „Cross-language order and groups
(Ticket #155)"; Auslösung über
`learn_A_language_packs/.github/workflows/validate-cross.yml`
(`on: workflow_call`) und je
`.github/workflows/cross-language-validation.yml` in `packs_de` … `packs_ru`
(Push auf `language_dict/**`, `audio/**`, `manifest/**`, kein Secret/Token).
`tools/id_baseline.json` unverändert. Issue #155 ist am 19.12.2026 mit
Befund-Kommentar geschlossen; der Workflow-Lauf bei einer echten Datenänderung
in einem Pack-Repo steht noch aus (der nächste Daten-Commit löst ihn aus).
Versionierung: keine – die Versionen der Sprachpakete
dürfen laut Entscheid auseinanderlaufen und werden vom Validator nicht über
Sprachen verglichen.

### Ticket #59 am 16.12.2026 geprüft – weiterhin offen, kein Bedarf

Befund am Code (nicht aus der Doku): `lib/routes.dart` enthält **25**
`AppRoutes.*`-Konstanten (`:40–70`) und **25** `appRoutes`-Einträge
(`:74–100`); `lib/main.dart:103–104` übergibt nur `initialRoute` + `routes`.
Suche nach `onGenerateRoute|onUnknownRoute|GoRouter|go_router` in `lib/`
**und** `pubspec.yaml`: **0 Treffer**. Es gibt 47 echte `pushNamed`-Aufrufe
(51 Fundstellen, 4 davon nur Kommentare) und **11 Argument-Übergaben** an
**8 der 25** Routen, je Route maximal **eines** (`/category`, `/collection`,
`/top_category`, `/progress_group`, `/grammardetail` sowie optional
`/grammar`, `/dialogue`, `/reading`). Keine nested Navigation, keine
Deep-Links/URL-Routen.

Damit ist der im Ticket genannte Auslöser nicht eingetreten; die eigene
Sperrklausel („Nicht starten, solange der einfache `routes:`-Ansatz
ausreicht“) gilt weiter. Einzige festgehaltene Doppelung: das Wissen
„Route → Argument-Typ“ steht in **12 Screens** (`ModalRoute…settings.arguments`
mit untypisiertem Cast: category, collection, crossword, dialogue, fill_in,
grammar, grammar_detail, hangman, progress_group, reading, top_category,
word_search) **und** in `SessionManager` (`restorableRoutes`,
`stringArgRoutes`, `collectionArgRoutes`, `grammarBlockArgRoutes` sowie
`_encodeArgs`/`_decodeRoute`; `session_manager.dart:52–77,164–260`).
`TopCategoryScreenArgs` (`app_models.dart:622`) ist dort nicht kodiert, die
Route `/top_category` fehlt in `restorableRoutes` und wird beim Wiederherstellen
übersprungen. Das ist Refactoring ohne belegtes Fehlerbild – nach Projektregel
keine optionale Nacheiferung. Kein App-Code geändert, kein Versionsbump
(`1.38.0+81` bleibt); Issue #59 bleibt **offen**.

### Ticket #145 am 17.12.2026 im Code umgesetzt – Grammatik-Beispiele Schema 2.0.0

Befund am Code (nicht aus der Doku): `LocalizedText.pick()`
(`grammar_models.dart:29–34`) hat den im Ticket geforderten Fallback auf den
ersten verfügbaren Key **bereits seit dem Initial-Commit** `ecedc7d` – Aufgabe 3
des Tickets war damit schon erledigt. Offen waren Aufgabe 1 und 2:
`GrammarExample` las noch `de`/`en` (mit Schema-2.0.0-Dateien blieben alle
Beispiele leer) und `_buildExamples()` zeigte nur einen Satz. Umgesetzt:
`GrammarExample` mit `l1`/`l2` (`grammar_models.dart:37–53`), `pick()` und
`_firstNonEmpty()` entfernt; `_ExampleItem` in `grammar_detail_screen.dart`
zeigt `l1  →  l2` in einer Zeile, den Hint (`hint.pick(lang)`) in eigener Zeile
darunter; `grammar_screen.dart` unverändert (Ticket-Aufgabe 4 bestätigt).
Kein Alt-Schema-Fallback auf `de`/`en` (Entscheid des Nutzers) – die im Release
1.8.0 ausgelieferten Schema-1.0.0-Grammatikdateien liefern mit dieser Version
keine Beispielsätze mehr; Abhilfe ist das Grammatik-Pack-Release (Arbeitsstand
in `packs_de/grammar/grammar_de/grammar_de_a1/`). Tests: `test/grammar_test.dart`
(15 Tests, Fixtures auf Schema 2.0.0, ES-Dokument mit `ui_languages: [de]`),
neu `test/grammar_detail_screen_test.dart` (4 Tests: `mLang` de/en, Fallback).
Validierung: `flutter analyze` „No issues found!“, Suite **528 Tests grün**.
Version `1.39.0+82` (`pubspec.yaml`); Commit `0537540` am 17.12.2026 gepusht,
Issue #145 mit Befund-Kommentar geschlossen. **Nachtrag am 17.12.2026 –
Grammatikdatei pro Kurs/Sprache** (im Ticket ausgeklammert, Commit `1789771`,
Version `1.40.0+83`): `GrammarManager.load({level, language})` lädt
`grammar/grammar_de/grammar_de_<level>/grammar_<level>_de_<language>.json`
(`GrammarManagerImpl.pathFor`, `grammar_manager.dart`); `GrammarScreen` übergibt
`level` (Route-Argument) und `language = NavigationState.activeLangCode`;
`SessionManager` speichert `level` + `language` im `grammar_block`-Snapshot
(ältere Snapshots ohne diese Felder werden verworfen). Tests: `grammar_test.dart`
(18 Tests), `session_manager_test.dart` (+2). `flutter analyze` sauber, Suite
**533 Tests grün**. Die Schema-2.0.0-Grammatikdateien sind seit 17.12.2026 im
Paket `de_a1` 1.9.0 ausgeliefert (`packs_de` `b50d799`).

### Ticket #141 am 17.12.2026 abgeschlossen – el-Dialoge auf tiny-voca-gr `M`

Befund am Bestand (nicht aus der Doku): im Ticket stand „313 MP3 in
`packs_el/audio/el/dialogues` mit Piper `el_GR-joy-medium`“. Tatsächlich waren
nur die **200 Speaker-A-Dateien** (`*_m.mp3`) aus Piper `joy` (CC BY-NC 4.0);
die 113 `*_f.mp3` (Speaker B) kamen schon aus tiny-voca-gr `F` (CC BY 4.0) –
Beleg: `generate_dialogue_audio_el.py` (Speaker A → Piper, Suffix `m`;
Speaker B → tiny-voca-gr, Suffix `f`). Der FR-Teil war am 16.12.2026 mit #140
erledigt (Piper `fr_FR-upmc` „pierre“, CC BY-SA 4.0).

Umgesetzt am 17.12.2026: neues Skript
`~/project_lal_audiocreator/Scripts/scripts_dialogues/generate_dialogue_audio_el_tinyvoca.py`
(das alte Skript bleibt unverändert) erzeugt Speaker A mit tiny-voca-gr `M`;
venv `~/project_lal_audiocreator/.venv` (`tiny-voca 0.2.0`,
`tiny-voca-gr-inference 0.1.0`), Checkpoint aus lokalem HF-Cache
(`HF_HUB_OFFLINE=1`, kein Netzzugriff, keine Paketinstallation), G2P über
lokales `espeak-ng` (`ESPEAK_VOICE = "el"`), MP3 über `ffmpeg` (128 kbit/s
mono, 24 kHz), Peak-Normalisierung 0.95 wie bisher. Textquelle ist
`packs_el/language_dict/el_dialogues/el_dialogues_a1.json` (nur gelesen; die
313 Audio-Pfade bleiben unverändert, 200 × `_m`, 113 × `_f`). Ergebnis:
200/200 Dateien, 0 Fehler; `git status` in `packs_el` = genau 200 `M
audio/el/dialogues/*_m.mp3`, keine `.wav`-Reste; Stichprobe
`el_dialogue_greet_01_turn1_m.mp3`: 1,70 s (alt 1,99 s), mean −17,6 dB
(tiny-voca `F`: −18,3 dB). `packs_el`: `packVersion` 1.8.0 → **1.9.0**
(`tools/build_packs.dart`), Manifest neu gebaut (`el_a1` 1.9.0, 119.541.484
Bytes, SHA-256 `5c98282c…`, 4336 Dateien) – damit ist auch die #139-Korrektur
erstmals in einem Pack. Validator `el`: 18.787 Prüfungen, 0 Fehler,
0 Warnungen. Doku nachgezogen: `LICENSES.md` (Abschnitte 5, 6, 6.1, 10/Q13,
11, 12.1, 12.3, 13), `NOTICE` (Abschnitt 3), `project_memory`
(`INDEX.md`, `KNOWN_ISSUES.md`, `DATA_AND_PACKS.md`). Kein App-Code, kein
App-Versionsbump (`1.40.0+83` bleibt). Ausgeliefert am 17.12.2026: `packs_el`
Commit `8173845`, Release `a1-v1.9.0` (Asset 119.541.484 Bytes), zentrales
Manifest `learn_A_language_packs` `419a2ea7`; Doku-Commit `13fa58f` in
`learn_A_language`; Issue #141 mit Befund-Kommentar geschlossen.

## 2. Doku-Diskrepanzen – für `README.md`/`README_de.md` erledigt (15.12.2026, Ticket #135)

| Befund (vorher) | Beleg | Status |
|---|---|---|
| „Aktueller Stand“ nannte Commit `95308f9` / 26.11.2026 statt `8c22506` / 15.12.2026; App-Version fehlte | `README.md:18–27`, `README_de.md:18–27` | erledigt 15.12.2026 |
| Strukturbaum nannte `progress_screen.dart` – Datei existiert nicht | beide READMEs; real: `lib/screens/progress_group_screen.dart` | erledigt |
| `reading_screen.dart`, `dialogue_screen.dart`, `top_category_screen.dart`, `word_search_lv_select_screen.dart`, `word_labels.dart` fehlten; `test/`/`theme/` falsch eingeordnet | ehemaliger Baum in beiden READMEs | erledigt |
| EN/DE widersprüchliche Android-Installation (EN Release-first, DE nur Debug-APK) | ehemaliger WLAN-Abschnitt beider READMEs | erledigt |
| Pflichtabschnitte des Tickets fehlten (Architektur, Benutzerverwaltung, Lernsystem, Spielmodi, Sprachpaketverwaltung, Entwicklung/Tests, Release-Prozess) | Heading-Liste beider READMEs | erledigt |

Paket B (sechs Übersetzungen `README_fr/es/ru/el/it/pt`) und die Restprüfung des
Packs-Repos sind erledigt (15.12.2026): Commits `76a2c02` (App) und `c700fcb8`
(Packs-README, D1–D7 korrigiert). Die Packs-Daten selbst waren bereits konsistent
(Validator: 148.356 Prüfungen, 0 Fehler/0 Warnungen; Release-Tags, Asset-Größen
und SHA-256 deckungsgleich mit den Manifesten).

## 3. Risiken (nicht bewiesen)

| Risiko | Beleg |
|---|---|
| `pack_manager.dart` ist mit 1.603 Zeilen der größte Block (Manifest, Download, ZIP, Transaktion, Recovery in einer Datei) – Änderungen dort sind risikoreich | `lib/services/pack_manager.dart` |
| `docs/` liegt außerhalb des Repos und ist nicht versioniert; Analysen dort können unbemerkt veralten | `find docs` (Workspace-Ebene, kein Git-Repo) |
| `min_app_version` in den Manifesten koppelt App- und Pack-Releases: ein zu niedriger App-Stand blockiert Installationen | `packs_*/manifest/manifest.json` (`1.28.0`) |
| README-Drift entsteht erneut, weil der „Aktuelle Stand“-Block manuell gepflegt wird – **am 16.12.2026 nachgezogen** (alle acht READMEs auf `563afdf` / `1.38.0+81`); erneuter Drift bei jedem Code-Commit möglich | `README.md:19–26` (analog `README_de/el/es/fr/it/pt/ru.md`) |
| Sprachpakete sind groß (`de_a1` 120,7 MB; `ru_a1` 144,6 MB) – Download/Platz bleibt kritischer Pfad | Manifeste `packs_*` |
| „Immutable“ Release-Tags sind Policy, keine Plattformgarantie: GitHub-Releases sind technisch mutierbar (`immutable: false`); Überschreiben verhindert nur die Release-Disziplin | Packs-`README.md:385–397`, Release-Metadaten (D8) |
| **erledigt 16.12.2026 (#144)** – Manifest-Abfragen konnten auch MIT gemeldeter Verbindung bis zu 30 s hängen (Captive Portal, blockierter Host); die Netzprüfung aus #143 fängt nur „kein Netz“ ab. Jetzt Manifest-Timeout 10 s und Fail-fast im Batch | `pack_manager.dart` (`defaultManifestTimeout`, `_fetchAllManifests`, `_ManifestNetworkError`), `network_status.dart` |

## 4. Erledigt, aber für das Verständnis wichtig

- **#140 Französische Männerstimme (16.12.2026)** – Entscheid des Projektinhabers
  nach Hörtest: **keine** zweite Frauenstimme, sondern eine lizenzsaubere
  Männerstimme. Piper `fr_FR-upmc-medium`, Sprecher „pierre“ (Dataset UPMC,
  **CC BY-SA 4.0**, Model-Card-Beleg `fr/fr_FR/upmc/medium/MODEL_CARD`), ersetzt
  die frühere Stimme `fr_FR-tom-medium` (AGPL-Verdacht). Umgesetzt:
  **2194 Referenzen / 2193 Dateien** `_m.mp3` in `packs_fr` erzeugt (1080 Verb-
  Konjugationen, 540 Verb-Beispielsätze, 200 Dialog-Turns, 225 Adjektiv-, 314
  Nomen-, 375 Funktionswort-Audio), `male`-Referenzen in Adjektiven, Nomen und
  Funktionswörtern ergänzt (633 JSON-Änderungen, Format byte-identisch erhalten).
  App-Code, Schema und Stimmenlogik **unverändert** (weiterhin zwei Stimmen,
  Zufall+Fallback); Validator-Policy `fr` entfällt (`voicePolicy = {}`, Default
  `male`+`female`). Validierung: alle acht Sprachen **150.390 Prüfungen, 0 Fehler,
  0 Warnungen**; Stichprobe 300 Male-Dateien: 22050 Hz, keine leeren/überlangen
  Dateien. Generator (ausserhalb der Repos):
  `~/project_lal_audiocreator/Scripts/generate_male_audio_fr_pierre.py`.
  Lizenzen: `NOTICE` Abschnitt 3 (Namensnennung UPMC) und `LICENSES.md`
  (Abschnitte 6/6.1/10/12) nachgezogen. Kein App-Versionsbump
  (`1.38.0+81` bleibt); **Pack-Release** (Manifest 1.9.0, synchron über alle
  Sprachen) offen – Commit/Push erfolgen zusammen mit den Grammatikdateien in
  einem separaten Arbeitsschritt. Issue #140 am 16.12.2026 **geschlossen**
  (Kommentar mit Befund und Kennzahlen).


- **#139 el-Datenfehler `past.examples[5]`** – geprüft und geschlossen am
  16.12.2026. Korrektur bereits im Packs-Repo: Commit `87f10a9` (14.12.2026)
  ergänzt in `packs_el/language_dict/el_verbs/el_verbs_a1/el_to_should.json`
  die zwei fehlenden Slots (`['Έπρεπε να μείνουν.', '', '']`), ohne
  inhaltliche Änderung. Befund: Validator 148.356 Prüfungen / 0 Fehler / 0
  Warnungen (el allein 18.787 / 0); `tools/id_baseline.json` unverändert;
  Anzeige unberührt, weil `vocab_manager.dart:247–261` je Person die Slot-Liste
  baut und `word_screen.dart:549–559` nur nicht-leere Einträge zeigt (Audio ist
  personenbezogen, `examples_audio.male/female` je 6 Einträge).
  **Offen bleibt nur die Auslieferung:** `87f10a9` liegt nach Tag `a1-v1.8.0`
  (`fa3a3ed`), im Release-Pack 1.8.0 ist der alte Stand. Kein Einzel-Release –
  die Korrektur geht mit dem nächsten regulären, sprachübergreifend synchronen
  Pack-Release mit (Konvention `learn_A_language_packs`-README, «Versioning /
  Releasing»). Kein App-Code, kein App-Versionsbump (`1.38.0+81` bleibt).
  Am 17.12.2026 ist `87f10a9` in `packs_el` 1.9.0 ausgeliefert (Ticket #141,
  Commit `8173845`).

- **#112 Schriftarten auf native Schriftarten** – im Code umgesetzt 16.12.2026
  (Version `1.38.0+81`, Commit `563afdf`): `assets/fonts/` (6 Dateien, 1,08 MB)
  gelöscht, `fonts:`-Block aus `pubspec.yaml` entfernt, alle 14 `fontFamily`-
  Zuweisungen aus 11 Dart-Dateien entfernt. Das Theme setzt keine `fontFamily`
  (Plattform-Standardschrift) und übergibt `fontFamilyFallback:
  AppTheme.fontFallback` (`app_theme.dart:94–103,127`: Noto Sans, Noto Sans CJK
  SC/JP, Noto Sans Arabic, PingFang SC, Segoe UI, Microsoft YaHei, Noto Color
  Emoji); Dialogtitel betonen mit `fontWeight: FontWeight.w700` (`:162`).
  Begründung: weltweite Sprachen (CJK, Arabisch) ohne Bundle-Wachstum und ohne
  Font-Lizenzfragen. Die Fallback-Kette ist **best-effort**: Fehlt auf dem Gerät
  eine passende Systemschrift (z. B. Linux ohne Noto CJK), bleiben Tofu-Lücken –
  ein Gerätetest steht aus. Nebenbefund: `cmunobx.ttf` enthält selbst den
  OFL-1.1-Hinweis (CMU Concrete Bold), die frühere Angabe „ohne Lizenzangabe“ in
  `LICENSES.md:124` war falsch; Boycott hatte tatsächlich keine Lizenzangabe und
  war im Code ungenutzt. `NOTICE` (Abschnitt 5), `LICENSES.md` (Abschnitt 7, Q7)
  und die acht READMEs sind angepasst. Validierung: `flutter analyze`
  „No issues found!“, Testsuite **518 Tests grün**.

- **#136 Deutsche Sprachausgabe für Cline** – erledigt 15.12.2026 (Issue
  geschlossen). Lösung liegt **ausserhalb** des App-Repos im Workspace:
  `Project_lAl/cline_voice/` mit `sag.py` (Kokoro-Deutsch, vorgerenderte
  WAVs), `config.json` (Stimme `victoria`, Meldungstexte) und
  `watch_sessions.py` (Wächter auf `~/.cline/data/sessions/*/*.json`).
  Befund: Cline 4.1.28 führt in diesem Setup **keine** Hooks aus (0 Läufe
  über zwei Sessions, Flags `rules/skills/workflows/plugins/hooks` aktiv,
  kein Fehler im Extension-Log; `~/Cline/Hooks` liegt nicht in der
  Suchliste) – deshalb Auslösung durch den Agenten bzw. den Wächter.
  Kein App-Code, kein Versionsbump (`1.37.1+79` bleibt).

- **#144 Manifest-Abfragen bei «Netz ohne Antwort»** – erledigt 16.12.2026
  (Version `1.37.2+80`, Commit `390fb49`, Issue geschlossen): `manifestTimeout`
  von 30 s auf 10 s (`defaultManifestTimeout`, `pack_manager.dart:411`, für
  Tests injizierbar); `_fetchAllManifests` (Z. 546) wartet nicht mehr auf die
  langsamste der 8 Abfragen – ein Timeout-/Socket-/Client-Fehler
  (`_ManifestNetworkError`, Z. 381) beendet das Warten sofort, bereits
  eingetroffene Manifeste werden weiterverwendet. HTTP-Fehler/ungültige
  Manifeste eines einzelnen Repos bleiben lokal (#108-Semantik). Tests: Gruppe
  „Netz ohne Antwort (Ticket #144)“ in `test/pack_manager_test.dart` (hängender
  Client, harter Netzfehler, 404 eines Repos).
- **#143 Offline-Start ohne 30-s-Wartezeit** – im Code umgesetzt 15.12.2026,
  abgeschlossen mit Commit `a14fd25` (Version `1.37.1+79`), Issue am 15.12.2026
  geschlossen. Neue Verbindungsprüfung `NetworkStatus`
  (`lib/services/network_status.dart`, nur `dart:io`, kein Connectivity-Paket;
  5-s-Obergrenze, Cache 60 s online / 10 s offline). `PackManagerImpl.loadManifest`
  prüft zuerst die Verbindung und wirft offline sofort `manifestUnavailable`
  (Update-Prüfung damit ausgesetzt, keine HTTP-Anfrage); parallele Aufrufe
  teilen sich EINE Abfrage (vorher bis 4 Läufe = 32 Anfragen pro Start).
  `WordScreen` zeigt während des Ladens einen Ladezustand statt „Keine Wörter
  verfügbar“ (`_loading`). Tests: `test/network_status_test.dart`,
  Gruppe „Netzprüfung vor der Manifest-Abfrage“ in `pack_manager_test.dart`,
  `test/word_screen_loading_test.dart` (Suite: 515 Tests grün). Die genaue
  Ursache der beobachteten Wartezeit (Vermutung: 32 hängende Verbindungen
  belegen den gemeinsamen I/O-Thread-Pool) ist statisch nicht bewiesen – die
  Wartezeit ist durch die Netzprüfung aber unabhängig davon beseitigt.
- **#124 Adjektiv-Beispielsatz-Audio** – im Code umgesetzt 15.12.2026 (Version
  `1.37.0+78`): `AudioService.hasAdjectiveExampleAudio` /
  `playAdjectiveExampleAudio` (Lemma-Lookup, Index = `examples`-Index),
  WordScreen-Buttons `Key('exampleAudio<i>')` auch für Adjektive; Tests
  `test/audio_service_adjective_example_test.dart` + WordScreen-Gruppe
  „Adjektiv-Beispielaudio (Ticket #124)“ (Suite: 504 Tests grün). Kein
  Pack-Release nötig (`min_app_version` bleibt `1.28.0`, Daten ab Pack 1.7.1).
  GitHub-Issue #124 am 15.12.2026 geschlossen (Kommentar mit Commit `6f4eb17`,
  Status Done).
- **#142 Projektgedächtnis aufgebaut** – erledigt 15.12.2026 (Basis-Doku-Commit
  `c76e534`, danach nur inhaltliche Korrekturen): `project_memory/` +
  `.clinerules/project_context.md`.
- **#135 Technische Dokumentation** – erledigt 15.12.2026: alle acht App-READMEs
  auf Code-Stand (`76a2c02`) und Packs-README korrigiert/ergänzt (`c700fcb8`).
  Daten, IDs, Audio-Referenzen, Manifeste und Releases geprüft (Validator
  148.356 Prüfungen, 0 Fehler/0 Warnungen).
- Flache `language_dict`-Ablage (#125), transaktionale Installation (#127),
  streamender Download (#133), Windows-Plattform (#129), Release-Signierung
  (#128), Lizenzinventar (#132), Dialoge & Lesetexte (#134),
  deterministische Kurswahl (#74) – Details in `DECISIONS.md`.

## 5. Pflege dieses Dokuments

Neue Erkenntnisse mit Dateipfad und Befund ergänzen; erledigte Punkte als
„erledigt (Datum/Commit)“ markieren statt löschen. Offene Arbeiten nur mit
Ticketnummer referenzieren.
