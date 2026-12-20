import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/managers/exam_progress.dart';
import 'package:learn_a_language/models/app_models.dart';

VocabEntry _card(String key, int level) => VocabEntry(
      key: key,
      word: key,
      translation: key,
      examples: const [],
      examplesNative: const [],
      level: level,
      status: level == 0 ? 'new' : 'seen',
    );

UserData _user(Map<String, VocabEntry> vocab, {Map<String, int> progress = const {}}) =>
    UserData(
      uName: 'alice',
      mLang: 'de',
      progress: progress,
      learnedLanguages: const [],
      language: const {},
      vocab: vocab,
    );

void main() {
  group('ExamProgress (Ticket #170, Teil B)', () {
    test('zählt alle Karten inklusive Plural-Karten', () {
      final progress = ExamProgress.of({
        'noun_home_01': _card('noun_home_01', 8),
        'npl_home_01': _card('npl_home_01', 9),
        'to_be_present_0': _card('to_be_present_0', 7),
        'to_be_present_1': _card('to_be_present_1', 0),
      });

      expect(progress.total, 4);
      expect(progress.green, 2);
      expect(progress.isComplete, isFalse);
      expect(progress.percent, 50);
    });

    test('leerer oder fehlender Wortschatz ist nicht prüfungsreif', () {
      expect(ExamProgress.of(null).total, 0);
      expect(ExamProgress.of(const {}).isComplete, isFalse);
      expect(ExamProgress.empty.percent, 0);
    });

    test('alle grün ⇒ prüfungsreif (Grenzfall)', () {
      final progress = ExamProgress.of({
        'a': _card('a', 8),
        'b': _card('b', 13),
      });
      expect(progress.green, 2);
      expect(progress.isComplete, isTrue);
      expect(progress.percent, 100);
    });

    test('Latch-Key und Freischaltung über Latch bleiben bestehen', () {
      expect(ExamProgress.latchKey('de', 'A1'), 'exam_de_a1');
      expect(ExamProgress.latchKey('en', 'b2'), 'exam_en_b2');

      // Nach einem Paket-Update: neue Wörter (Level 0) senken den Fortschritt,
      // der Latch hält die Prüfung aber offen (AK 9).
      final user = _user(
        {'a': _card('a', 8), 'neu': _card('neu', 0)},
        progress: {'exam_de_a1': 1},
      );
      expect(ExamProgress.of(user.vocabByLang['de']).isComplete, isFalse);
      expect(ExamProgress.hasLatch(user, 'de', 'A1'), isTrue);
      expect(ExamProgress.isUnlocked(user, 'de', 'A1'), isTrue);
      // Andere Sprache bleibt gesperrt.
      expect(ExamProgress.isUnlocked(user, 'en', 'A1'), isFalse);
    });

    test('ohne Latch entscheidet der Fortschritt', () {
      final open = _user({'a': _card('a', 8)});
      expect(ExamProgress.isUnlocked(open, 'de', 'A1'), isTrue);

      final locked = _user({'a': _card('a', 7)});
      expect(ExamProgress.hasLatch(locked, 'de', 'A1'), isFalse);
      expect(ExamProgress.isUnlocked(locked, 'de', 'A1'), isFalse);
      expect(ExamProgress.isUnlocked(null, 'de', 'A1'), isFalse);
    });
  });
}
