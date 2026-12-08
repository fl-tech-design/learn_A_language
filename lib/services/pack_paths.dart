/// Pfad-Konventionen der nachinstallierbaren Sprachpakete (Ticket #68) in der
/// Struktur aus Ticket #87.
///
/// Ein Sprachpaket hat genau EINEN Hauptordner pro Sprache
/// (`language_dict/<lang>/`). Darin liegen die Kategorie-Ordner, darin die
/// Level-Ordner:
///
/// ```
/// language_dict/de/de_verbs/de_verbs_a1/de_to_be.json
/// language_dict/de/de_adjectives/de_adjectives_a1/de_big.json
/// ```
///
/// Die Helfer sind kategorie- und level-agnostisch: `verbs`/`a1` sind nur
/// Parameter. Neue Kategorien (z. B. `sentences`) benötigen deshalb KEINEN
/// neuen Pfad-Code – nur einen passenden `category`-Parameter beim Aufruf.
library;

/// Wurzel aller Sprachdaten im App-Datenverzeichnis.
const String dictRoot = 'language_dict';

/// Hauptordner einer Sprache: `language_dict/<code>`.
String languageDir(String langCode) => '$dictRoot/$langCode';

/// Kategorie-Ordner einer Sprache: `language_dict/<code>/<code>_<category>`.
String categoryDir(String langCode, String category) =>
    '${languageDir(langCode)}/${langCode}_$category';

/// Level-Ordner einer Kategorie:
/// `language_dict/<code>/<code>_<category>/<code>_<category>_<level>`.
String levelDir(String langCode, String category, String level) =>
    '${categoryDir(langCode, category)}/${langCode}_${category}_$level';

/// Relativer Pfad einer einzelnen Wörterbuch-Datei
/// (`<code>_<entryKey>.json` im Level-Ordner).
String dictFile(String langCode, String category, String entryKey,
        {String level = 'a1'}) =>
    '${levelDir(langCode, category, level)}/${langCode}_$entryKey.json';

/// Datei-Präfix aller Wörterbuch-Dateien einer Sprache (`<code>_`).
String dictFilePrefix(String langCode) => '${langCode}_';

/// Level-Ordner-Präfix einer Kategorie (`<code>_<category>_`).
String levelDirPrefix(String langCode, String category) =>
    '${langCode}_${category}_';

/// Kategorie-Ordner-Präfix einer Sprache (`<code>_`).
String categoryDirPrefix(String langCode) => '${langCode}_';
