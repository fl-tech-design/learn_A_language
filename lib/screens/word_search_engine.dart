import 'dart:math';

import '../models/alphabet.dart';
import '../models/app_models.dart';
import '../models/vocab_key.dart';

/// Punkt im Wortsuch-Gitter (Zeile/Spalte, 0-basiert).
///
/// Eigene Klasse (statt `dart:math.Point`), damit row/col sprechend sind und
/// die Engine ohne Flutter-Importe auskommt (pure Dart).
class Point {
  final int row;
  final int col;

  const Point(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      other is Point && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Point($row, $col)';
}

/// Ein zu suchendes Wort im Puzzle.
class WordSearchWord {
  final String word;

  /// Hinweis für den Spieler (Übersetzung des zugrunde liegenden Eintrags).
  final String translation;

  /// Zellen des platzierten Wortes im Gitter (Leserichtung).
  final List<Point> cells;

  bool found;

  WordSearchWord({
    required this.word,
    required this.translation,
    required this.cells,
    this.found = false,
  });
}

/// Ein erzeugtes Wortsuch-Puzzle.
class WordSearchPuzzle {
  final List<List<String>> grid;
  final List<WordSearchWord> words;

  WordSearchPuzzle({required this.grid, required this.words});

  /// Kantenlänge des quadratischen Gitters.
  int get size => grid.length;

  /// Buchstabe an der Zelle (immer ein Großbuchstabe A-Z).
  String letterAt(Point p) => grid[p.row][p.col];
}

/// Einheitliche Feldgroesse der Wortsuche (Ticket #76).
///
/// Unabhaengig von der Schwierigkeit; die Schwierigkeit steuert nur noch die
/// Anzahl der versteckten Woerter. Kandidaten, die nicht in das Feld passen,
/// werden verworfen.
const int wordSearchGridSize = 15;

/// Wortanzahl je Schwierigkeit: easy 3, medium 6, hard 9.
int _wordCountFor(String difficulty) => switch (difficulty) {
      'easy' => 3,
      'hard' => 9,
      _ => 6, // medium Default
    };

/// Einheitliche Schrittrichtung für Linien (eine der 4 orthogonalen
/// Richtungen).
class _DirStep {
  final int dr;
  final int dc;

  const _DirStep(this.dr, this.dc);
}

/// Nur orthogonale Richtungen: waagerecht und senkrecht, jeweils vor- und
/// rückwärts (Ticket #83). Diagonale Platzierung entfällt, weil die
/// Auswahl-Logik keine diagonalen Züge liefert.
const List<_DirStep> _orthogonalDirections = [
  _DirStep(1, 0),
  _DirStep(-1, 0),
  _DirStep(0, 1),
  _DirStep(0, -1),
];

/// Richtungen, in denen Wörter platziert werden: ausschließlich die vier
/// orthogonalen Richtungen (Ticket #83). Für alle Schwierigkeiten gleich; die
/// Schwierigkeit steuert nur noch die Wortanzahl.
List<_DirStep> _placementDirections() => _orthogonalDirections;

/// Versuche pro Wort und Platzierungsrunde, bevor der nächste Kandidat bzw.
/// die nächste Runde greift.
const int _placementAttempts = 200;

/// Maximale Anzahl begrenzter Platzierungsrunden. Durch die reduzierte
/// Richtungsanzahl (Ticket #83) können Wörter im ersten Anlauf scheitern;
/// mehrere Runden erhöhen die Trefferquote ohne Endlos-Loop.
const int _placementRounds = 5;

/// Erlaubt nur Einträge, die spielbar sind: status 'seen' (Level egal).
///
/// Wird nach dem Laden zusätzlich zu den Datenbank-Filtern angewendet, damit
/// NIE Wörter der Kategorie 0 (status 'new') ins Puzzle gelangen. Seit
/// Ticket #61 ist der Filter identisch zum Turbo-Spiel: jedes gelesene Wort
/// ist spielbar.
List<VocabEntry> _usableEntries(List<VocabEntry> entries) =>
    entries
        .where((e) => e.status == 'seen' && !isNonConjugationKey(e.key))
        .toList();

List<String> _tokens(String word) =>
    word.trim().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

/// Normalisiert einen Roh-Grid-Begriff auf Großbuchstaben A-Z:
/// ä/ö/ü/ß werden zu AE/OE/UE/SS, alles andere außer a-z wird entfernt.
///
/// Lateinische Kompatibilitätsfunktion; sprachbewusst ist [normalizeForGrid].
String normalizeGridWord(String raw) => normalizeForGrid(raw, 'de');

/// Bekannte Pronomen von 2-Token-Konjugationen.
const Set<String> _pronouns = {
  'ich', 'du', 'er/sie/es', 'wir', 'ihr', 'sie',
  'i', 'you', 'he/she/it', 'we', 'they', 'he', 'she', 'it',
};

/// Hilfsverben des Futurs: danach folgt im 3-Token-Fall der Infinitiv
/// ("ich werde gehen", "I will go").
const Set<String> _futureHelpers = {
  'werde', 'wirst', 'wird', 'werden', 'werdet', 'will', 'shall',
};

/// Leitet den Such-Begriff (Infinitiv-Form) aus einem einzelnen Eintrag ab.
///
/// Grundregeln:
/// - Ein-Wort-Einträge (spätere Nomen/Adjektive) werden direkt verwendet.
/// - Konjugationen mit Pronomen liefern das letzte Token ("wir gehen" ->
///   "gehen", "ich werde gehen" -> "gehen").
/// - Normalisierung auf das Alphabet der Kurssprache [langCode]
///   (siehe [normalizeForGrid]); Latein bleibt wie bisher (Umlaut-/ß-Regeln).
///
/// Liefert null, wenn aus dem Eintrag kein spielbares Wort (>= 3 Buchstaben)
/// ableitbar ist.
String? deriveSearchWord(VocabEntry entry, {String langCode = 'de'}) {
  final tokens = _tokens(entry.word);
  if (tokens.isEmpty) return null;
  // Rückwärts das letzte Token mit >= 3 Zeichen nehmen; Pronomen werden
  // übersprungen. Das überspringt Partikel am Wortende (z. B. griechisch
  // "πρέπει να" -> "πρέπει") und verhindert, dass bei abgeschnittenen Formen
  // (z. B. "wir m") das Pronomen als Lösungswort dient. Bei lateinischen
  // Konjugationen ist das Verb ohnehin das letzte Token.
  for (var i = tokens.length - 1; i >= 0; i--) {
    if (_pronouns.contains(tokens[i].toLowerCase())) continue;
    final gridWord = normalizeForGrid(tokens[i], langCode);
    if (gridWord.length >= 3) return gridWord;
  }
  return null;
}

/// Punktwert, wie nah der abgeleitete Begriff am echten Infinitiv liegt.
///
/// Bevorzugt die wir/sie-Präsens-Form (entspricht dem Infinitiv), das letzte
/// Token des Futurs sowie Infinitive auf -en/-n. Höher = besser.
int _candidateScore(VocabEntry entry, String gridWord) {
  final tokens = _tokens(entry.word);
  final tense = vocabTenseKey(entry.key);
  final person = vocabPersonIndex(entry.key);
  var score = 0;

  if (gridWord.endsWith('EN')) {
    score += 3; // typische Infinitiv-Endung
  } else if (gridWord.length > 3 && gridWord.endsWith('N')) {
    score += 2; // z. B. sein, können
  }
  if (tokens.length >= 3 &&
      _futureHelpers.contains(tokens[tokens.length - 2])) {
    score += 2; // "ich werde gehen" -> letztes Token ist der Infinitiv
  }
  if (tokens.length == 2 &&
      _pronouns.contains(tokens.first) &&
      tense == 'present' &&
      (person == 3 || person == 5)) {
    score += 2; // wir/sie-Form ("wir gehen") entspricht dem Infinitiv
  }
  if (tokens.length == 1) {
    score += 1; // Ein-Wort-Eintrag: direkt verwenden (Fallback)
  }
  return score;
}

/// Baut die Kandidaten-Wörter für das Puzzle.
///
/// Gruppiert nach Verb ([vocabVerbKey]) und wählt je Verb den besten
/// Infinitiv-Kandidaten. Gleiche Infinitive (z. B. "wir gehen" und
/// "sie gehen") erscheinen nur einmal – mit der ersten gefundenen
/// Übersetzung.
List<WordSearchWord> _buildCandidates(
    List<VocabEntry> entries, String langCode) {
  final byVerb = <String, List<VocabEntry>>{};
  for (final e in _usableEntries(entries)) {
    byVerb.putIfAbsent(vocabVerbKey(e.key), () => []).add(e);
  }

  final result = <WordSearchWord>[];
  for (final group in byVerb.values) {
    WordSearchWord? best;
    var bestScore = -1;
    for (final entry in group) {
      final gridWord = deriveSearchWord(entry, langCode: langCode);
      if (gridWord == null) continue;
      var score = _candidateScore(entry, gridWord);
      // Häufigkeits-Bonus: Formen, die denselben Kandidaten mehrfach liefern,
      // gewinnen bei Gleichstand.
      final frequency = group
          .where((o) => deriveSearchWord(o, langCode: langCode) == gridWord)
          .length;
      if (frequency >= 2) score += 1;
      if (best != null && score <= bestScore) continue;
      best = WordSearchWord(
        word: gridWord,
        translation: entry.translation,
        cells: const <Point>[],
      );
      bestScore = score;
    }
    if (best != null) result.add(best);
  }
  return result;
}

/// Legt [word] ins Gitter oder gibt nach [_placementAttempts] Fehlversuchen
/// null zurück.
///
/// Wörter dürfen sich kreuzen, wenn der getroffene Buchstabe übereinstimmt;
/// belegte Zellen mit anderem Buchstaben führen zum Verwerfen des Versuchs.
List<Point>? _tryPlaceWord(
    List<List<String?>> grid, String word, List<_DirStep> dirs, Random rng) {
  final size = grid.length;
  for (var attempt = 0; attempt < _placementAttempts; attempt++) {
    final dir = dirs[rng.nextInt(dirs.length)];
    final row = rng.nextInt(size);
    final col = rng.nextInt(size);
    var ok = true;
    final cells = <Point>[];
    for (var i = 0; i < word.length; i++) {
      final r = row + dir.dr * i;
      final c = col + dir.dc * i;
      if (r < 0 || r >= size || c < 0 || c >= size) {
        ok = false;
        break;
      }
      final existing = grid[r][c];
      if (existing != null && existing != word[i]) {
        ok = false;
        break;
      }
      cells.add(Point(r, c));
    }
    if (ok) {
      for (var i = 0; i < cells.length; i++) {
        grid[cells[i].row][cells[i].col] = word[i];
      }
      return cells;
    }
  }
  return null;
}

/// Erzeugt ein Wortsuch-Puzzle aus den Vokabel-Einträgen.
///
/// - Feldgröße: immer 15x15 ([wordSearchGridSize]).
/// - Wortanzahl je Schwierigkeit: easy 3, medium 6, hard 9.
/// - Ausschließlich orthogonale Richtungen (waagerecht/senkrecht, jeweils vor-
///   und rückwärts) – siehe [_placementDirections] (Ticket #83).
/// - Kandidaten mit mehr als 15 Buchstaben werden verworfen (Ticket #76).
///
/// Es werden NUR Einträge mit status 'seen' verwendet
/// (siehe [_usableEntries]).
WordSearchPuzzle generatePuzzle(List<VocabEntry> entries, String difficulty,
    {String langCode = 'de'}) {
  final wordCount = _wordCountFor(difficulty);
  final rng = Random();

  // Einheitliche Feldgröße: Wörter, die nicht hineinpassen, werden
  // übersprungen. Reale Kandidaten (de/el/ru) bleiben deutlich unter 15.
  final candidates = _buildCandidates(entries, langCode)
      .where((w) => w.word.length <= wordSearchGridSize)
      .toList();
  final grid = List.generate(wordSearchGridSize,
      (_) => List<String?>.filled(wordSearchGridSize, null));

  candidates.shuffle(rng);
  final dirs = _placementDirections();
  final placed = <WordSearchWord>[];
  var pending = List<WordSearchWord>.from(candidates);

  // Begrenzte Runden: gescheiterte Kandidaten werden erneut versucht, damit
  // die reduzierte Richtungsanzahl (Ticket #83) die Soll-Wortanzahl nicht
  // still unterschreitet. Nach [_placementRounds] endet die Schleife.
  for (var round = 0; round < _placementRounds; round++) {
    if (placed.length >= wordCount || pending.isEmpty) break;
    pending.shuffle(rng);
    final failed = <WordSearchWord>[];
    for (final candidate in pending) {
      if (placed.length >= wordCount) break;
      final cells = _tryPlaceWord(grid, candidate.word, dirs, rng);
      if (cells == null) {
        failed.add(candidate);
        continue;
      }
      placed.add(WordSearchWord(
        word: candidate.word,
        translation: candidate.translation,
        cells: cells,
      ));
    }
    pending = failed;
  }

  // Rest-Füllung mit zufälligen Buchstaben des Sprach-Alphabets.
  final letters = alphabetFor(langCode);
  final filled = grid
      .map((row) => row
          .map((c) => c ?? letters[rng.nextInt(letters.length)])
          .toList())
      .toList();

  return WordSearchPuzzle(grid: filled, words: placed);
}

/// Prüft, ob [path] als gerade Linie eine der 4 orthogonalen Richtungen ist
/// (auch rückwärts) und genau ein noch nicht gefundenes Wort ergibt.
///
/// Diagonale Pfade sind seit Ticket #83 nicht mehr Teil des Spiels und werden
/// abgelehnt. Liefert das getroffene [WordSearchWord] oder null.
WordSearchWord? validatePath(List<Point> path, WordSearchPuzzle puzzle) {
  if (path.length < 2) return null;
  final first = path.first;
  final last = path.last;
  final dr = (last.row - first.row).sign;
  final dc = (last.col - first.col).sign;
  if (dr == 0 && dc == 0) return null;
  if (dr != 0 && dc != 0) return null; // diagonal: nicht Teil des Spiels

  for (var i = 0; i < path.length; i++) {
    final p = path[i];
    if (p.row != first.row + dr * i || p.col != first.col + dc * i) {
      return null; // Knick oder Sprung im Pfad
    }
    if (p.row < 0 || p.row >= puzzle.size ||
        p.col < 0 || p.col >= puzzle.size) {
      return null; // außerhalb des Gitters
    }
  }

  final buffer = StringBuffer();
  for (final p in path) {
    buffer.write(puzzle.letterAt(p));
  }
  final found = buffer.toString();

  for (final word in puzzle.words) {
    if (word.found) continue;
    if (word.word == found || word.word == found.split('').reversed.join()) {
      return word;
    }
  }
  return null;
}
