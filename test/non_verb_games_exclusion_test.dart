import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/screens/crossword_engine.dart' as cw;
import 'package:learn_a_language/screens/fill_in_engine.dart' as fi;
import 'package:learn_a_language/screens/hangman_engine.dart' as hm;
import 'package:learn_a_language/screens/word_search_engine.dart' as ws;

/// Gelesener (spielbarer) Eintrag.
VocabEntry _seen(String key, String word, String translation) => VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: const ['Beispiel.'],
      examplesNative: const ['Example.'],
      level: 1,
      status: 'seen',
    );

/// Nicht-Konjugations-Einträge: Adjektiv, Nomen, Funktionswort (Ticket #98).
List<VocabEntry> _nonVerbs() => [
      _seen('adj_size_01', 'groß', 'big'),
      _seen('noun_home_01', 'die Wohnung', 'the flat'),
      _seen('func_num_01', 'null', 'zero'),
    ];

List<VocabEntry> _verbs() => [
      _seen('to_go_present_3', 'wir gehen', 'we go'),
      _seen('to_be_present_3', 'wir sind', 'we are'),
      _seen('to_read_present_3', 'wir lesen', 'we read'),
      _seen('to_work_present_3', 'wir arbeiten', 'we work'),
      _seen('to_find_present_3', 'wir finden', 'we find'),
    ];

void main() {
  group('Spiele schließen Nicht-Konjugationen aus (Ticket #98)', () {
    // Die Engines gruppieren nach `vocabVerbKey` – Nomen/Funktionswörter
    // würden alle in einer Gruppe (`noun`/`func`) landen und die Runden
    // verfälschen. Sie müssen daher wie Adjektive ausgeschlossen sein.
    test('Lückentext: nur Nicht-Verben → leere Runde', () {
      final round = fi.createRound(_nonVerbs(), 'hard');
      expect(round.items, isEmpty);

      final mixed = fi.createRound([..._verbs(), ..._nonVerbs()], 'hard');
      final solutions = mixed.items.map((i) => i.solution).toList();
      expect(solutions, isNot(contains('die Wohnung')));
      expect(solutions, isNot(contains('groß')));
      expect(solutions, isNot(contains('null')));
    });

    test('Hangman: nur Nicht-Verben → leere Runde', () {
      expect(hm.createRound(_nonVerbs(), 'hard').entries,
          isEmpty);
    });

    test('Kreuzwort: nur Nicht-Verben → leeres Puzzle', () {
      final puzzle = cw.generatePuzzle(_nonVerbs(), 'easy');
      expect(puzzle.words, isEmpty);
    });

    test('Wortsuche: nur Nicht-Verben -> leeres Puzzle', () {
      final puzzle = ws.generatePuzzle(_nonVerbs(), 'easy');
      expect(puzzle.words, isEmpty);
    });

    test('Gegenprobe: Verben bleiben in allen vier Spielen spielbar', () {
      expect(fi.createRound(_verbs(), 'hard').items, isNotEmpty);
      expect(hm.createRound(_verbs(), 'hard').entries,
          isNotEmpty);
      expect(cw.generatePuzzle(_verbs(), 'easy').words,
          isNotEmpty);
      expect(ws.generatePuzzle(_verbs(), 'easy').words,
          isNotEmpty);
    });
  });
}
