// Key-Hilfsfunktionen für Vocab-Keys.
//
// Vocab-Keys haben das Format '<verb>_<zeitform>_<person>' (z. B.
// 'to_be_present_0' oder 'to_be_allowed_to_present_0'). Die folgenden
// Funktionen extrahieren die einzelnen Segmente robust, auch wenn der
// Verb-Schlüssel Unterstriche enthält.

/// Liefert den Verb-Schlüssel (z. B. 'to_be_allowed_to') eines Vocab-Keys.
String vocabVerbKey(String entryKey) {
  final parts = entryKey.split('_');
  return parts.length <= 2
      ? entryKey
      : parts.sublist(0, parts.length - 2).join('_');
}

/// Liefert das Zeitform-Segment ('past' | 'present' | 'future').
String vocabTenseKey(String entryKey) {
  final parts = entryKey.split('_');
  return parts.length >= 2 ? parts[parts.length - 2] : '';
}

/// Liefert den Personen-Index (letztes Segment) eines Vocab-Keys.
int vocabPersonIndex(String entryKey) =>
    int.tryParse(entryKey.split('_').last) ?? 0;

/// Sortierreihenfolge der Zeitformen (past -> present -> future).
int vocabTenseOrder(String tense) =>
    switch (tense) { 'past' => 0, 'present' => 1, _ => 2 };

// ── Adjektive (Ticket #90) ────────────────────────────────────────────
//
// Adjektive haben – anders als Verben – KEINE Zeitform und KEINE Person.
// Ihr Key besteht deshalb nur aus Präfix + Lemma (z. B. 'adj_groß').
//
// Das Präfix hält die Namensräume getrennt: Verben beginnen mit 'to_',
// Adjektive mit 'adj_' – eine Kollision ist ausgeschlossen.
//
// Zentrale Stelle: Wird das Schema später geändert (z. B. sprachübergreifende
// IDs, damit Übersetzungen zuordenbar werden), ändert sich NUR diese Datei.

/// Präfix aller Adjektiv-Vocab-Keys.
const String adjectiveKeyPrefix = 'adj_';

/// Vocab-Key eines Adjektivs: `<prefix><lemma>` (z. B. `adj_groß`).
String adjVocabKey(String lemma) => '$adjectiveKeyPrefix$lemma';

/// true, wenn [entryKey] ein Adjektiv-Key (`adj_<lemma>`) ist.
bool isAdjectiveKey(String entryKey) =>
    entryKey.startsWith(adjectiveKeyPrefix);

/// Lemma eines Adjektiv-Keys ohne Präfix; `null` für Nicht-Adjektiv-Keys.
String? adjLemma(String entryKey) => isAdjectiveKey(entryKey)
    ? entryKey.substring(adjectiveKeyPrefix.length)
    : null;

// ── Adjektiv-IDs (Ticket #91) ─────────────────────────────────────────
//
// Adjektive werden über eine SPRACHUNABHÄNGIGE ID adressiert, nicht über das
// Lemma: `adj_<group>_<nr>` (z. B. `adj_size_01`). Kurs- und Muttersprach-
// Datei enthalten damit denselben Key, und `initVocabForUser` kann die
// Übersetzung zuordnen (vorher blieb `translation` leer, weil `adj_groß`
// und `adj_big` nie zusammenfanden).
//
// Alt-Keys im Lemma-Schema (`adj_<lemma>`, Ticket #90) bleiben lesbar; sie
// werden in `VocabManager.migrateVocabForUser` auf die ID umgezogen.

/// Vocab-Key eines Adjektivs aus seiner sprachunabhängigen ID,
/// z. B. `adjVocabKeyById('size_01')` -> `adj_size_01`.
String adjVocabKeyById(String id) => '$adjectiveKeyPrefix$id';

/// Gruppe eines Adjektiv-Keys (`size`, `quality`, `state`, `senses`,
/// `feelings`) – `null` für Nicht-Adjektive und für Alt-Keys im
/// Lemma-Schema ohne Gruppen-ID.
String? adjGroupOf(String entryKey) {
  final lemma = adjLemma(entryKey);
  if (lemma == null) return null;
  final parts = lemma.split('_');
  if (parts.length < 2) return null;
  return parts.sublist(0, parts.length - 1).join('_');
}

/// Laufende Nummer eines Adjektiv-Keys `adj_<group>_<nr>` (0, wenn keine –
/// z. B. bei Alt-Keys). Dient der stabilen Sortierung innerhalb der Gruppe.
int adjNumber(String entryKey) => int.tryParse(entryKey.split('_').last) ?? 0;

// ── Nomen (Ticket #98) ────────────────────────────────────────────────
//
// Nomen nutzen wie Adjektive eine SPRACHUNABHÄNGIGE ID aus den Daten
// (`people_01`, `home_01`, …). Kurs- und Muttersprach-Datei enthalten denselben
// Key, damit `initVocabForUser` die Übersetzung zuordnen kann. Die ID-Präfixe
// der Nomen entsprechen genau den Gruppennamen (`people_01` -> `people`), die
// Gruppe ist deshalb – wie bei `adjGroupOf` – aus dem Key ableitbar.

/// Präfix aller Nomen-Vocab-Keys.
const String nounKeyPrefix = 'noun_';

/// Vocab-Key eines Nomens aus seiner sprachunabhängigen ID,
/// z. B. `nounVocabKeyById('home_01')` -> `noun_home_01`.
String nounVocabKeyById(String id) => '$nounKeyPrefix$id';

/// true, wenn [entryKey] ein Nomen-Key (`noun_<id>`) ist.
bool isNounKey(String entryKey) => entryKey.startsWith(nounKeyPrefix);

/// ID eines Nomen-Keys ohne Präfix; `null` für Nicht-Nomen-Keys.
String? nounId(String entryKey) => isNounKey(entryKey)
    ? entryKey.substring(nounKeyPrefix.length)
    : null;

/// Gruppe eines Nomen-Keys (`people`, `home`, `food`, `work`, `leisure`) –
/// `null` für Nicht-Nomen und für IDs ohne Gruppensegment.
String? nounGroupOf(String entryKey) {
  final id = nounId(entryKey);
  if (id == null) return null;
  final parts = id.split('_');
  if (parts.length < 2) return null;
  return parts.sublist(0, parts.length - 1).join('_');
}

// ── Plural-Karten (Ticket #102) ───────────────────────────────────────
//
// Die Plural-Karte ist KEIN eigenes Vokabel, sondern ein SRS-Kartentyp zum
// Nomen: Vorderseite = Lemma (`noun_<id>`), Rückseite = Plural. Sie hat einen
// eigenen Key-Namensraum (`npl_<id>`), damit der Basis-Key unverändert bleibt
// und beide Karten koexistieren.

/// Präfix aller Plural-Karten-Keys.
const String nounPluralKeyPrefix = 'npl_';

/// Key der Plural-Karte zu einer Nomen-ID, z. B. `npl_home_01`.
String nounPluralKeyById(String id) => '$nounPluralKeyPrefix$id';

/// true, wenn [entryKey] eine Plural-Karte (`npl_<id>`) ist.
bool isNounPluralKey(String entryKey) =>
    entryKey.startsWith(nounPluralKeyPrefix);

/// ID einer Plural-Karte ohne Präfix; `null` für andere Keys.
String? nounPluralId(String entryKey) => isNounPluralKey(entryKey)
    ? entryKey.substring(nounPluralKeyPrefix.length)
    : null;

/// Basis-Nomen-Key (`noun_<id>`) einer Plural-Karte; `null` sonst.
String? nounPluralBaseKey(String entryKey) {
  final id = nounPluralId(entryKey);
  return id == null ? null : nounVocabKeyById(id);
}

// ── Funktionswörter (Ticket #98) ──────────────────────────────────────
//
// Funktionswörter (`numbers`, `time`, `days`, `months`, `seasons`, `colors`,
// `prepositions`, `question_words`, `possessives`) nutzen ebenfalls eine
// sprachunabhängige ID (`num_01`, `weekday_01`, …). Anders als bei Nomen weicht
// das ID-Präfix hier vom Gruppennamen ab (`color_01` -> `colors`,
// `weekday_01` -> `days`, `qword_01` -> `question_words`). Die Zuordnung steht
// deshalb explizit in [functionIdPrefixToGroup] – abgeleitet aus den Daten.

/// Präfix aller Funktionswort-Vocab-Keys.
const String functionKeyPrefix = 'func_';

/// ID-Präfix der Daten -> Gruppenname (`group`-Feld) der Funktionswörter.
const Map<String, String> functionIdPrefixToGroup = {
  'num': 'numbers',
  'time': 'time',
  'weekday': 'days',
  'month': 'months',
  'season': 'seasons',
  'color': 'colors',
  'prep': 'prepositions',
  'qword': 'question_words',
  'poss': 'possessives',
};

/// Vocab-Key eines Funktionsworts aus seiner sprachunabhängigen ID,
/// z. B. `funcVocabKeyById('num_02')` -> `func_num_02`.
String funcVocabKeyById(String id) => '$functionKeyPrefix$id';

/// true, wenn [entryKey] ein Funktionswort-Key (`func_<id>`) ist.
bool isFunctionKey(String entryKey) => entryKey.startsWith(functionKeyPrefix);

/// ID eines Funktionswort-Keys ohne Präfix; `null` für andere Keys.
String? funcId(String entryKey) => isFunctionKey(entryKey)
    ? entryKey.substring(functionKeyPrefix.length)
    : null;

/// Gruppe eines Funktionswort-Keys (`numbers`, `days`, …) – `null` für andere
/// Keys und für unbekannte ID-Präfixe.
String? funcGroupOf(String entryKey) {
  final id = funcId(entryKey);
  if (id == null || id.isEmpty) return null;
  return functionIdPrefixToGroup[id.split('_').first];
}

/// true für Keys ohne Verb-Konjugation (Adjektive, Nomen, Funktionswörter).
///
/// Die Spiele (Lückentext, Hangman, Kreuzwort, Wortsuche) gruppieren ihre
/// Wörter nach Verb ([vocabVerbKey]) und leiten die Lösung aus einer
/// Verbform ab. Nicht-Konjugations-Einträge würden dabei alle in einer
/// Gruppe landen (`noun`, `func`, …) und die Runden verfälschen – sie werden
/// deshalb wie Adjektive ausgeschlossen (Ticket #90/#98).
bool isNonConjugationKey(String entryKey) =>
    isAdjectiveKey(entryKey) ||
    isNounKey(entryKey) ||
    isFunctionKey(entryKey) ||
    isNounPluralKey(entryKey);
