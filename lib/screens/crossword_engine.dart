import 'dart:math';

import '../models/app_models.dart';
import '../models/vocab_key.dart';
import 'word_search_engine.dart' show deriveSearchWord;

/// Kreuzwortraetsel-Engine – pure Dart, OHNE Flutter-Imports.
///
/// Wiederverwendete Patterns (nicht neu erfunden):
/// - Wortdaten: [VocabEntry] aus `app_models.dart`.
/// - Infinitiv-Ableitung: `vocabVerbKey` (vocab_key.dart) fuer die
///   Verb-Gruppierung und `deriveSearchWord` (word_search_engine.dart, rein
///   pures Dart) fuer die Ableitung des gesuchten Infinitivs.
/// - Spielbare Woerter: ausschliesslich status 'seen' UND level >= 1;
///   Kategorie-0-Woerter (status 'new' / level 0) landen NIE im Raetsel.

/// Position einer Gitterzelle (Zeile/Spalte, 0-basiert).
class CrosswordPos {
  final int row;
  final int col;

  const CrosswordPos(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      other is CrosswordPos && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'CrosswordPos($row, $col)';
}

/// Eine Zelle des Kreuzwortraetsel-Gitters.
class Cell {
  /// Loesung (Grossbuchstabe A-Z) bzw. leer, wenn kein Wort die Zelle nutzt.
  final String letter;

  /// Vom Spieler bereits korrekt eingegeben.
  bool solved;

  /// Zelle liegt in mindestens einem waagrechten Wort.
  final bool crossedH;

  /// Zelle liegt in mindestens einem senkrechten Wort.
  final bool crossedV;

  Cell({
    required this.letter,
    this.solved = false,
    this.crossedH = false,
    this.crossedV = false,
  });

  /// Leeres Feld: kein Wort benutzt diese Zelle (dient in der UI als
  /// Hinweis-Button).
  bool get isEmpty => letter.isEmpty;
}

/// Ein zu loesendes Wort im Raetsel.
class CrosswordWord {
  /// Gesuchtes Wort (normalisierter Infinitiv, Grossbuchstaben A-Z).
  final String word;

  /// Hinweis fuer den Spieler (Uebersetzung des zugrunde liegenden Eintrags).
  final String translation;

  /// Zellen des platzierten Wortes in Leserichtung.
  final List<CrosswordPos> cells;

  /// 'h' = waagrecht, 'v' = senkrecht.
  final String direction;

  bool solved;

  CrosswordWord({
    required this.word,
    required this.translation,
    required this.cells,
    required this.direction,
    this.solved = false,
  });

  /// Erste Zelle des Wortes (Startzelle in Leserichtung).
  CrosswordPos get start => cells.first;
}
/// Ein erzeugtes Kreuzwortraetsel-Puzzle in seiner minimalen Begrenzungsbox.
class CrosswordPuzzle {
  final List<List<Cell>> grid;
  final List<CrosswordWord> words;

  CrosswordPuzzle({required this.grid, required this.words});

  int get rows => grid.length;

  int get cols => grid.isEmpty ? 0 : grid.first.length;

  /// Zelle an [pos] oder null, wenn ausserhalb des Gitters.
  Cell? cellAt(CrosswordPos pos) {
    if (pos.row < 0 || pos.row >= rows || pos.col < 0 || pos.col >= cols) {
      return null;
    }
    return grid[pos.row][pos.col];
  }
}

/// Aktive Zelle samt gewaehlter Leserichtung (Cursorkontext).
class ActiveCell {
  final CrosswordPos pos;
  final String direction;

  const ActiveCell(this.pos, this.direction);

  @override
  bool operator ==(Object other) =>
      other is ActiveCell && other.pos == pos && other.direction == direction;

  @override
  int get hashCode => Object.hash(pos, direction);

  @override
  String toString() => 'ActiveCell($pos, $direction)';
}

/// Ergebnis einer Buchstabeneingabe.
class CrosswordCheckResult {
  final bool correct;

  /// Naechste zu befuellende Zelle bzw. null, wenn das Raetsel geloest ist.
  final ActiveCell? nextActive;

  const CrosswordCheckResult({required this.correct, this.nextActive});
}

/// Interner Kandidat vor der Platzierung.
class _Candidate {
  final String word;
  final String translation;

  _Candidate(this.word, this.translation);
}

/// Feste Gitteraußengröße des Kreuzworträtsels (Ticket #85).
///
/// Unabhängig von der Schwierigkeit; die Schwierigkeit steuert nur noch die
/// Wortanzahl. Der Inhalt wird in dieses feste Gitter zentriert und hat
/// mindestens 1 Feld Rand (siehe [_crosswordInner]).
const int crosswordGridSize = 12;

/// Nutzbare Innenbreite/-höhe: festes Gitter minus je 1 Randfeld (≥ 1 Rand).
const int _crosswordInner = crosswordGridSize - 2; // 10

/// Wortanzahl je Schwierigkeit (Ticket #85): easy 5, hard 8.
int _wordCountFor(String difficulty) => switch (difficulty) {
      'easy' => 5,
      'hard' => 8,
      _ => 5, // Default: leicht
    };

/// Erlaubt nur Eintraege, die spielbar sind: status 'seen' (Level egal).
///
/// Wird nach dem Laden zusaetzlich angewendet, damit NIE Woerter der
/// Kategorie 0 (status 'new') ins Raetsel gelangen. Seit Ticket #61 ist
/// der Filter identisch zum Turbo-Spiel: jedes gelesene Wort ist spielbar.
List<VocabEntry> _usableEntries(List<VocabEntry> entries) =>
    entries
        .where((e) => e.status == 'seen' && !isNonConjugationKey(e.key))
        .toList();

/// Baut die Kandidaten-Woerter fuer das Raetsel.
///
/// Gruppiert nach Verb ([vocabVerbKey]) und waehlt je Verb den besten
/// Infinitiv-Kandidaten (Ableitung ueber die BESTEHENDE Wortsuche-Logik
/// [deriveSearchWord] – nicht neu erfunden). Gleiche Infinitive (z. B.
/// "wir gehen" und "sie gehen") erscheinen nur einmal.
List<_Candidate> _buildCandidates(
    List<VocabEntry> entries, String langCode) {
  final byVerb = <String, List<VocabEntry>>{};
  for (final e in _usableEntries(entries)) {
    byVerb.putIfAbsent(vocabVerbKey(e.key), () => []).add(e);
  }

  final result = <_Candidate>[];
  for (final group in byVerb.values) {
    final best = _pickInfinitive(group, langCode);
    if (best != null) result.add(best);
  }

  // Deduplizierung identischer Infinitive ueber verschiedene Verben hinweg.
  final seen = <String>{};
  final unique = <_Candidate>[];
  for (final c in result) {
    if (seen.add(c.word)) unique.add(c);
  }
  return unique;
}
/// Waehlt fuer eine Verbgruppe den besten Infinitiv-Kandidaten.
///
/// Der Infinitiv ist die haeufigste Form: z. B. liefern die wir/sie-Formen
/// ("wir gehen", "sie gehen") denselben Kandidaten "GEHEN" und gewinnen so
/// gegen Einzelformen ("ich gehe" -> "GEHE"). Bei Gleichstand gewinnt die
/// laengere Form.
_Candidate? _pickInfinitive(List<VocabEntry> group, String langCode) {
  _Candidate? best;
  var bestCount = 0;
  for (final entry in group) {
    final word = deriveSearchWord(entry, langCode: langCode);
    if (word == null) continue;
    final count =
        group.where((o) => deriveSearchWord(o, langCode: langCode) == word)
            .length;
    final translation =
        entry.translation.isEmpty ? entry.word : entry.translation;
    if (best == null ||
        count > bestCount ||
        (count == bestCount && word.length > best.word.length)) {
      best = _Candidate(word, translation);
      bestCount = count;
    }
  }
  return best;
}

/// Liefert das Wort mit [direction], das [pos] enthaelt, oder null.
CrosswordWord? wordAt(
    CrosswordPuzzle puzzle, CrosswordPos pos, String direction) {
  for (final w in puzzle.words) {
    if (w.direction == direction && w.cells.contains(pos)) return w;
  }
  return null;
}

/// Prueft, ob die Platzierung von [word] auf [cells] gueltig ist.
///
/// - Bereits belegte Zellen muessen denselben Buchstaben tragen
///   (Ueberschneidung NUR bei Buchstabenuebereinstimmung).
/// - Ticket #85: Eine belegte Zelle darf nur als SENKRECHTE Kreuzung genutzt
///   werden; gehoert sie zu einem gleichachsigen Wort, entstuende eine
///   durchgehende Linie -> verwerfen.
/// - Ticket #85: Zwischen NICHT kreuzenden Woertern muss mindestens 1 leere
///   Zelle liegen (keine orthogonale Beruehrung). Kreuzende Woerter (Plus-
///   Kreuzung) duerfen benachbart sein; diagonale Eckberuehrung ist erlaubt.
/// - Fuer alle Woerter ausser dem ersten ist mindestens eine Ueberschneidung
///   (reuse) Pflicht.
bool _canPlace(Map<CrosswordPos, String> occupied, List<CrosswordWord> placed,
    List<CrosswordPos> cells, String word, String direction) {
  final newCells = cells.toSet();
  var reuse = 0;
  for (var i = 0; i < cells.length; i++) {
    final existing = occupied[cells[i]];
    if (existing == null) continue;
    if (existing != word[i]) return false;
    for (final w in placed) {
      if (w.direction == direction && w.cells.contains(cells[i])) return false;
    }
    reuse++;
  }
  if (reuse < 1) return false;

  // Keine orthogonale Beruehrung mit Woertern, die dieses NICHT kreuzen.
  final crossing = <CrosswordWord>{};
  for (final w in placed) {
    if (w.cells.any(newCells.contains)) crossing.add(w);
  }
  for (final w in placed) {
    if (crossing.contains(w)) continue;
    for (final a in cells) {
      for (final b in w.cells) {
        if ((a.row - b.row).abs() + (a.col - b.col).abs() == 1) return false;
      }
    }
  }
  return true;
}

/// Alle kreuzenden Platzierungs-Optionen fuer [word] gegen die gelegten Woerter.
List<(List<CrosswordPos>, String)> _crossOptions(
    List<CrosswordWord> placed, String word) {
  final options = <(List<CrosswordPos>, String)>[];
  for (final w in placed) {
    for (var j = 0; j < w.cells.length; j++) {
      for (var i = 0; i < word.length; i++) {
        if (w.word[j] != word[i]) continue;
        final crossing = w.cells[j];
        if (w.direction == 'h') {
          // Neues Wort senkrecht durch die Kreuzungszelle.
          final startRow = crossing.row - i;
          options.add((
            [
              for (var k = 0; k < word.length; k++)
                CrosswordPos(startRow + k, crossing.col)
            ],
            'v',
          ));
        } else {
          // Neues Wort waagrecht durch die Kreuzungszelle.
          final startCol = crossing.col - i;
          options.add((
            [
              for (var k = 0; k < word.length; k++)
                CrosswordPos(crossing.row, startCol + k)
            ],
            'h',
          ));
        }
      }
    }
  }
  return options;
}
/// Aktuelle Begrenzungsbox der platzierten Woerter (Ticket #85).
///
/// Wird genutzt, um den Inhalt auf die Innenflaeche [_crosswordInner] zu
/// begrenzen, damit das feste Gitter [crosswordGridSize] mit >= 1 Feld Rand
/// aufgeht.
class _Bounds {
  int minRow = 1 << 30;
  int maxRow = -(1 << 30);
  int minCol = 1 << 30;
  int maxCol = -(1 << 30);

  bool get isEmpty => minRow > maxRow;

  /// True, wenn [cells] die Begrenzungsbox nicht ueber die Innenflaeche treiben.
  bool fits(List<CrosswordPos> cells) {
    var rMin = minRow, rMax = maxRow, cMin = minCol, cMax = maxCol;
    for (final p in cells) {
      if (p.row < rMin) rMin = p.row;
      if (p.row > rMax) rMax = p.row;
      if (p.col < cMin) cMin = p.col;
      if (p.col > cMax) cMax = p.col;
    }
    if (rMin > rMax || cMin > cMax) return true;
    return (rMax - rMin + 1) <= _crosswordInner &&
        (cMax - cMin + 1) <= _crosswordInner;
  }

  /// Nimmt [cells] in die Begrenzungsbox auf.
  void add(List<CrosswordPos> cells) {
    for (final p in cells) {
      if (p.row < minRow) minRow = p.row;
      if (p.row > maxRow) maxRow = p.row;
      if (p.col < minCol) minCol = p.col;
      if (p.col > maxCol) maxCol = p.col;
    }
  }
}

/// Versucht, [word] im aktuellen Gitter zu platzieren.
///
/// Das erste Wort liegt waagrecht an Position (0, 0); alle weiteren Woerter
/// muessen ein bereits platziertes Wort kreuzen (Buchstabe identisch). Liefert
/// (Zellen, Richtung) oder null, wenn kein gueltiger Platz existiert – dann
/// wird das Wort weggelassen. Platzierungen, die die Innenflaeche [_Bounds]
/// sprengen wuerden (kein Rand mehr), werden verworfen.
(List<CrosswordPos>, String)? _tryPlace(Map<CrosswordPos, String> occupied,
    List<CrosswordWord> placed, String word, Random rng, _Bounds bounds) {
  if (placed.isEmpty) {
    // Erstes Wort waagrecht an (0, 0).
    return ([
      for (var i = 0; i < word.length; i++) CrosswordPos(0, i),
    ], 'h');
  }

  final options = _crossOptions(placed, word)..shuffle(rng);
  for (final option in options) {
    final (cells, direction) = option;
    if (!_canPlace(occupied, placed, cells, word, direction)) continue;
    if (!bounds.fits(cells)) continue;
    return option;
  }
  return null;
}

/// Maximale Mehrfach-Versuche, um die Ziel-Wortanzahl zuverlaessig zu
/// erreichen (Ticket #85). Der simple Greedy-Platzierer trifft die Zielzahl
/// nicht in jedem Lauf; daher wird mehrfach neu gewuerfelt und das beste
/// Ergebnis behalten (Abbruch, sobald die Zielzahl erreicht ist).
const int _maxPlacementAttempts = 80;

/// Ein Platzierungs-Versuch: (platzierte Woerter, belegte Zellen, bbox).
typedef _Attempt = (
  List<CrosswordWord>,
  Map<CrosswordPos, String>,
  _Bounds,
);

/// Ein einzelner Platzierungs-Versuch mit frisch gewuerfelter Reihenfolge.
_Attempt _attemptPlacement(
    List<_Candidate> candidates, int target, Random rng) {
  final placed = <CrosswordWord>[];
  final occupied = <CrosswordPos, String>{};
  final bounds = _Bounds();
  final order = List<_Candidate>.from(candidates)..shuffle(rng);
  for (final candidate in order) {
    if (placed.length >= target) break;
    final result = _tryPlace(occupied, placed, candidate.word, rng, bounds);
    if (result == null) continue; // Platzierung nicht moeglich: Wort weglassen
    final (cells, direction) = result;
    for (var i = 0; i < cells.length; i++) {
      occupied[cells[i]] = candidate.word[i];
    }
    bounds.add(cells);
    placed.add(CrosswordWord(
      word: candidate.word,
      translation: candidate.translation,
      cells: cells,
      direction: direction,
    ));
  }
  return (placed, occupied, bounds);
}

/// Erzeugt ein Kreuzwortraetsel-Puzzle aus den Vokabel-Eintraegen (Ticket #85).
///
/// - Festes Gitter [crosswordGridSize] x [crosswordGridSize]; der Inhalt wird
///   zentriert und hat mindestens 1 Feld Rand (Innenflaeche [_crosswordInner]).
/// - easy: 5 Woerter, hard: 8 Woerter (siehe [_wordCountFor]).
/// - Kandidaten laenger als die Innenflaeche werden verworfen.
/// - Es werden NUR Eintraege mit status 'seen' verwendet (siehe
///   [_usableEntries]); Infinitive sind dedupliziert.
/// - Kreuzungen nur senkrecht an gleichen Buchstaben; keine gleichachsigen
///   durchgehenden Linien (siehe [_canPlace]).
CrosswordPuzzle generatePuzzle(List<VocabEntry> entries, String difficulty,
    {String langCode = 'de'}) {
  final target = _wordCountFor(difficulty);
  final rng = Random();

  final candidates = _buildCandidates(entries, langCode)
      .where((c) => c.word.length <= _crosswordInner)
      .toList();

  // Mehrfach-Versuche mit frischer Reihenfolge: bestes Ergebnis behalten,
  // Abbruch sobald die Zielwortzahl (oder alle Kandidaten) erreicht ist.
  var best = _attemptPlacement(candidates, target, rng);
  for (var i = 1; i < _maxPlacementAttempts; i++) {
    if (best.$1.length >= target || best.$1.length >= candidates.length) break;
    final attempt = _attemptPlacement(candidates, target, rng);
    if (attempt.$1.length > best.$1.length) best = attempt;
  }

  final placed = best.$1;
  final occupied = best.$2;
  final bounds = best.$3;

  // Inhalt zentriert in das feste Gitter einbetten (>= 1 Feld Rand).
  final contentRows = bounds.isEmpty ? 0 : bounds.maxRow - bounds.minRow + 1;
  final contentCols = bounds.isEmpty ? 0 : bounds.maxCol - bounds.minCol + 1;
  final offsetRow = (crosswordGridSize - contentRows) ~/ 2;
  final offsetCol = (crosswordGridSize - contentCols) ~/ 2;

  CrosswordPos toGrid(CrosswordPos p) => CrosswordPos(
      p.row - bounds.minRow + offsetRow, p.col - bounds.minCol + offsetCol);
  CrosswordPos toAbstract(int r, int c) => CrosswordPos(
      r - offsetRow + bounds.minRow, c - offsetCol + bounds.minCol);

  final hCells = <CrosswordPos>{};
  final vCells = <CrosswordPos>{};
  for (final w in placed) {
    final bucket = w.direction == 'h' ? hCells : vCells;
    for (final p in w.cells) {
      bucket.add(toGrid(p));
    }
  }

  final grid = [
    for (var r = 0; r < crosswordGridSize; r++)
      [
        for (var c = 0; c < crosswordGridSize; c++)
          Cell(
            letter: occupied[toAbstract(r, c)] ?? '',
            crossedH: hCells.contains(CrosswordPos(r, c)),
            crossedV: vCells.contains(CrosswordPos(r, c)),
          ),
      ],
  ];

  final words = [
    for (final w in placed)
      CrosswordWord(
        word: w.word,
        translation: w.translation,
        cells: [for (final p in w.cells) toGrid(p)],
        direction: w.direction,
      ),
  ];

  return CrosswordPuzzle(grid: grid, words: words);
}
/// Prueft einen Buchstaben an der [active] Zelle.
///
/// Bei richtigem Buchstaben wird die Zelle eingetragen (solved), der
/// Loesungs-Status der betroffenen Woerter (waagrecht UND senkrecht)
/// aktualisiert und direkt die naechste aktive Zelle gepfadet (naechste leere
/// Zelle in Leserichtung; am Wortende das naechste offene Wort). Bei falschem
/// Buchstaben passiert nichts: die Zelle bleibt leer.
CrosswordCheckResult checkLetter(
    CrosswordPuzzle puzzle, ActiveCell active, String guessedLetter) {
  final cell = puzzle.cellAt(active.pos);
  final letter = guessedLetter.trim().toUpperCase();
  if (cell == null || cell.isEmpty || cell.solved || letter.length != 1) {
    return const CrosswordCheckResult(correct: false);
  }
  if (letter != cell.letter) {
    return const CrosswordCheckResult(correct: false);
  }

  cell.solved = true;

  // solved-Status der betroffenen Woerter aktualisieren.
  for (final w in puzzle.words) {
    if (!w.solved && w.cells.contains(active.pos)) {
      w.solved = w.cells.every((p) => puzzle.cellAt(p)?.solved ?? true);
    }
  }

  return CrosswordCheckResult(
      correct: true, nextActive: _nextActive(puzzle, active));
}

/// Liefert die aktive Zelle des aktiven Wortes von [active].
CrosswordWord? _activeWord(CrosswordPuzzle puzzle, ActiveCell active) =>
    wordAt(puzzle, active.pos, active.direction);

/// Pfadet den Cursor nach einer korrekten Eingabe weiter.
///
/// 1. Naechste ungeloeste Zelle im aktiven Wort (Leserichtung),
/// 2. sonst das naechste offene Wort (dessen erste ungeloeste Zelle),
/// 3. null, wenn alles geloest ist.
ActiveCell? _nextActive(CrosswordPuzzle puzzle, ActiveCell active) {
  final word = _activeWord(puzzle, active);
  if (word != null && !word.solved) {
    final index = word.cells.indexOf(active.pos);
    for (var i = index + 1; i < word.cells.length; i++) {
      final c = puzzle.cellAt(word.cells[i]);
      if (c != null && !c.solved) {
        return ActiveCell(word.cells[i], word.direction);
      }
    }
  }

  // Wortende erreicht (oder Richtung ohne Wort): naechstes offenes Wort.
  final words = puzzle.words;
  if (words.isEmpty) return null;
  final start = word == null ? 0 : words.indexOf(word) + 1;
  for (var i = 0; i < words.length; i++) {
    final w = words[(start + i) % words.length];
    if (w.solved) continue;
    for (final p in w.cells) {
      final c = puzzle.cellAt(p);
      if (c != null && !c.solved) {
        return ActiveCell(p, w.direction);
      }
    }
  }
  return null; // alles geloest
}

/// True, sobald ALLE Woerter des Raetsels geloest sind.
bool isPuzzleSolved(CrosswordPuzzle puzzle) =>
    puzzle.words.isNotEmpty && puzzle.words.every((w) => w.solved);