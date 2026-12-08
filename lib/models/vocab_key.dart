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
