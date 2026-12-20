import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/managers/vocab_manager.dart';
import 'package:learn_a_language/managers/vocab_queries.dart';

import 'helpers/fakes.dart';

void main() {
  group('Level-System (Ticket #51)', () {
    test('maxLevel definiert die Gelernt-Grenze', () {
      expect(VocabManager.maxLevel, 8);
    });

    test('intervalDaysFor: 1..8 linear, ab 9 verdoppelt, Deckel 256 (Ticket #170)',
        () {
      expect(VocabManager.intervalDaysFor(0), isNull);
      expect(VocabManager.intervalDaysFor(-1), isNull);
      // Level 1–8 unverändert (Level 8 = grüner Haken).
      for (var l = 1; l <= VocabManager.maxLevel; l++) {
        expect(VocabManager.intervalDaysFor(l), l);
      }
      // Ab Level 9: 16, 32, 64, 128, 256 – danach bleibt es bei 256.
      expect(VocabManager.intervalDaysFor(9), 16);
      expect(VocabManager.intervalDaysFor(10), 32);
      expect(VocabManager.intervalDaysFor(11), 64);
      expect(VocabManager.intervalDaysFor(12), 128);
      expect(VocabManager.intervalDaysFor(13), 256);
      expect(VocabManager.intervalDaysFor(14), 256);
      expect(VocabManager.intervalDaysFor(60), VocabManager.maxIntervalDays);
    });

    test('Prädikate: neu (0), in Arbeit (1..7), gelernt (>=8) inkl. Level 9',
        () {
      expect(VocabManager.isNew(0), isTrue);
      expect(VocabManager.isNew(9), isFalse);
      expect(VocabManager.isInProgress(1), isTrue);
      expect(VocabManager.isInProgress(7), isTrue);
      expect(VocabManager.isInProgress(8), isFalse);
      expect(VocabManager.isMastered(7), isFalse);
      expect(VocabManager.isMastered(8), isTrue);
      expect(VocabManager.isMastered(9), isTrue);
    });
  });

  test('fmt schreibt Datumsangaben als YYYY-MM-DD', () {
    expect(fmt(DateTime(2026, 11, 11, 22, 51)), '2026-11-11');
    expect(fmt(DateTime(2026, 1, 5)), '2026-01-05');
  });

  group('Adjektive (Ticket #90)', () {
    late VocabManagerImpl vm;

    setUp(() {
      vm = VocabManagerImpl(
        FakeUserManager(),
        FakeFileService(dictsByCategory: {
          'de/adjectives': {
            'groß': {
              'word': 'groß',
              'group': 'size',
              'examples': ['Das Haus ist groß.', 'Mein Bruder ist sehr groß.'],
              'opposite': 'klein',
              'comparative': 'größer',
              'superlative': 'am größten',
            },
          },
        }),
      );
    });

    test('Adjektiv ohne id: Lemma-Fallback als Key, Kurssprach-Form als Uebersetzung',
        () async {
      final dict =
          await vm.loadLanguageDictFromDir('de', category: 'adjectives');
      final words = vm.extractAllWordsFromLanguageDict(dict);

      expect(words, hasLength(1));
      // Ticket #91: ohne `id` bleibt das Lemma der Key (abwärtskompatibel zu #90).
      expect(words.single.key, 'adj_groß');
      expect(words.single.word, 'groß');
      // Ticket #91: `translation` ist die Kurssprach-Form – vorher '' (leere
      // Karten, und '' == '' galt als richtige Antwort).
      expect(words.single.translation, 'groß');
      expect(words.single.examples, hasLength(2));
    });

    test('Adjektiv mit id: sprachunabhaengiger Key adj_<group>_<nr>', () async {
      final vm2 = VocabManagerImpl(
        FakeUserManager(),
        FakeFileService(dictsByCategory: {
          'de/adjectives': {
            'groß': {
              'word': 'groß',
              'id': 'size_01',
              'group': 'size',
              'examples': ['Das Haus ist groß.'],
            },
          },
        }),
      );
      final dict =
          await vm2.loadLanguageDictFromDir('de', category: 'adjectives');
      final words = vm2.extractAllWordsFromLanguageDict(dict);

      expect(words, hasLength(1));
      expect(words.single.key, 'adj_size_01');
      expect(words.single.word, 'groß');
      expect(words.single.translation, 'groß');
    });

    test('Verb-Schema bleibt unveraendert (keine adj_-Keys)', () {
      final dict = {
        'to_be': {
          'infinitive': 'sein',
          'present': {
            'translations': ['ich bin', 'du bist'],
            'examples': [
              ['Ich bin müde.', '', ''],
              ['Du bist freundlich.', '', ''],
            ],
          },
        },
      };

      final words = vm.extractAllWordsFromLanguageDict(dict);

      expect(words.map((w) => w.key), ['to_be_present_0', 'to_be_present_1']);
      expect(words.first.word, 'sein');
      expect(words.first.translation, 'ich bin');
    });
  });
}
