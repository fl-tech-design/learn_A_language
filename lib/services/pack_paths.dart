/// Pfad-Konventionen der nachinstallierbaren Sprachpakete (Ticket #68) in der
/// flachen Ablage aus Ticket #125.
///
/// Ein Kategorie-Ordner gehört genau EINER Sprache und EINER Kategorie und
/// liegt direkt unter `language_dict/`:
///
/// ```
/// language_dict/de_verbs/de_verbs_a1/de_to_be.json          // Einzeldatei
/// language_dict/de_adjectives/de_adjectives_a1.json         // Sammeldatei
/// ```
///
/// Der frühere redundante Sprachordner (`language_dict/<code>/<code>_<cat>/`)
/// existiert nicht mehr – er stammte aus der Zeit vor der Kurs-Pack-Struktur
/// und wurde in Ticket #125 entfernt. Die App kennt deshalb NUR diese flache
/// Form; alte Installationen werden beim Start invalidiert (siehe
/// `PackManager.ensureDictLayout`).
///
/// Die Helfer sind kategorie- und level-agnostisch: `verbs`/`a1` sind nur
/// Parameter. Neue Kategorien (z. B. `sentences`) benötigen deshalb KEINEN
/// neuen Pfad-Code – nur einen passenden `category`-Parameter beim Aufruf.
///
/// Die Ablage der Dateien innerhalb einer Kategorie ist NICHT festgelegt:
/// `FileService.loadLanguageDictFromDir` kennt mehrere Layouts (Einzeldateien
/// im Level-Ordner, Sammeldatei im Level-Ordner, Sammeldatei im
/// Kategorie-Ordner) und erkennt sie selbst – siehe `DictLayout` in
/// `file_service.dart`. Sprachdaten müssen daher NICHT umgebaut werden, wenn
/// sich ein Format ändert.
library;

/// Wurzel aller Sprachdaten im App-Datenverzeichnis.
const String dictRoot = 'language_dict';

/// Kategorie-Ordner einer Sprache: `language_dict/<code>_<category>`.
String categoryDir(String langCode, String category) =>
    '$dictRoot/${langCode}_$category';

/// Level-Ordner einer Kategorie:
/// `language_dict/<code>_<category>/<code>_<category>_<level>`.
String levelDir(String langCode, String category, String level) =>
    '${categoryDir(langCode, category)}/${langCode}_${category}_$level';

/// Relativer Pfad einer einzelnen Wörterbuch-Datei
/// (`<code>_<entryKey>.json` im Level-Ordner).
String dictFile(String langCode, String category, String entryKey,
        {String level = 'a1'}) =>
    '${levelDir(langCode, category, level)}/${langCode}_$entryKey.json';

/// Relative Pfad einer Sammeldatei direkt im Kategorie-Ordner
/// (`language_dict/<code>_<category>/<code>_<category>_<level>.json`).
///
/// Genau die Ablage, die [FileService.loadLanguageDictFromDir] als
/// `DictLayout.categoryFile` erkennt. Sie wird für Kategorien genutzt, deren
/// Dokument ein eigenes Schema hat (z. B. `dialogues` mit `entries[]` oder
/// `reading_texts` mit `groups[]`) und die deshalb level-genau gelesen werden,
/// statt sie als Wortschatz zu laden.
String collectionFile(String langCode, String category, {String level = 'a1'}) =>
    '${categoryDir(langCode, category)}/${langCode}_${category}_$level.json';

/// Datei-Präfix aller Wörterbuch-Dateien einer Sprache (`<code>_`).
String dictFilePrefix(String langCode) => '${langCode}_';

/// Level-Ordner-Präfix einer Kategorie (`<code>_<category>_`).
String levelDirPrefix(String langCode, String category) =>
    '${langCode}_${category}_';

/// Zerlegt den Namen eines Kategorie-Ordners (`de_verbs`,
/// `es_reading_texts`) in Sprache und Kategorie.
///
/// Der Sprachcode ist der Teil vor dem ERSTEN `_` und muss aus 2–3
/// Kleinbuchstaben bestehen; Kategorien dürfen selbst `_` enthalten
/// (`reading_texts`). Liefert `null` für Namen, die dieser Konvention nicht
/// entsprechen – z. B. den Altordner `de` aus der früheren Doppelstruktur.
({String lang, String category})? parseCategoryDirName(String name) {
  final separator = name.indexOf('_');
  if (separator <= 0) return null;
  final lang = name.substring(0, separator);
  if (!RegExp(r'^[a-z]{2,3}$').hasMatch(lang)) return null;
  final category = name.substring(separator + 1);
  if (category.isEmpty) return null;
  return (lang: lang, category: category);
}

/// Level-Token, die im Dateinamen einer Sammeldatei vorkommen können
/// (`<code>_<category>_<level>.json`, z. B. `de_adjectives_a1.json`).
///
/// Dient der Format-Erkennung: Eine `.json`-Datei direkt im Kategorie-Ordner
/// gilt nur dann als Sammeldatei, wenn ihr Stem mit einem dieser Token endet.
const List<String> dictLevelTokens = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

/// Kategorien, aus denen der Wortschatz einer Sprache aufgebaut wird.
///
/// Reihenfolge = Ladereihenfolge. Fehlende Kategorien (z. B. Packs ohne
/// Adjektivdatei) sind der Normalfall und liefern keine Wörter.
///
/// Nomen und Funktionswörter (Ticket #98) liegen in denselben Pack-Strukturen
/// (`language_dict/<lang>_nouns/<lang>_nouns_a1.json` bzw.
/// `…_functions_a1.json`) und werden dadurch automatisch mitgeladen.
const List<String> dictCategories = [
  'verbs',
  'adjectives',
  'nouns',
  'functions',
];

/// Pack-ID einer Sprache/Level-Kombination (Ticket #108).
///
/// Ein ZIP pro Kurs: `pack_<lang>_<level>.zip` mit der ID `<lang>_<level>`
/// (z. B. `de_a1`). Dieselbe ID steht in `pack.json`, im Manifest und im
/// Installations-Marker.
///
/// Seit Ticket #168 ist das **Text-Pack** (Wörterbücher + Grammatik) dieses
/// Paket; das Audio liegt im eigenen [audioPackId]-Paket.
String coursePackId(String langCode, String level) =>
    '${langCode}_${level.toLowerCase()}';

/// Suffix des Audio-Pakets (Ticket #168).
const String audioPackSuffix = '_audio';

/// Pack-ID des Audio-Pakets einer Sprache/Level-Kombination (Ticket #168):
/// `<lang>_<level>_audio` (z. B. `de_a1_audio`).
///
/// Es enthält ausschliesslich `audio/<lang>/…` – die Wörterbücher verweisen
/// weiterhin auf diese Pfade, die Dateien fehlen ohne Audio-Paket einfach.
String audioPackId(String langCode, String level) =>
    '${coursePackId(langCode, level)}$audioPackSuffix';

/// Zerlegt eine Kurs-Pack-ID (`de_a1` → Sprache `de`, Level `a1`).
///
/// Liefert `null`, wenn das Format nicht passt (kein Sprachcode oder ein Level
/// ausserhalb von [dictLevelTokens]). **Audio-Pakete** (`de_a1_audio`) liefern
/// ebenfalls `null` – für beide Formen siehe [parsePackId].
({String lang, String level})? parseCoursePackId(String packId) {
  final parsed = parsePackId(packId);
  if (parsed == null || parsed.audio) return null;
  return (lang: parsed.lang, level: parsed.level);
}

/// Zerlegt eine Pack-ID in Sprache, Level und Rolle (Ticket #168).
///
/// Akzeptiert das Text-/Kurs-Pack (`de_a1`, `audio: false`) und das Audio-Pack
/// (`de_a1_audio`, `audio: true`). Liefert `null`, wenn das Format nicht passt.
({String lang, String level, bool audio})? parsePackId(String packId) {
  final parts = packId.split('_');
  final audio = parts.length == 3 && parts[2] == 'audio';
  if (parts.length != 2 && !audio) return null;
  final lang = parts[0];
  final level = parts[1];
  if (lang.isEmpty || !dictLevelTokens.contains(level)) return null;
  return (lang: lang, level: level, audio: audio);
}
