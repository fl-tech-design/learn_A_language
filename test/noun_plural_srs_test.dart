import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/managers/vocab_manager.dart';
import 'package:learn_a_language/managers/vocab_queries.dart';
import 'package:learn_a_language/models/app_models.dart';

import 'helpers/fakes.dart';

Map<String, dynamic> _nounPack(List<Map<String, dynamic>> entries) => {
      'language': 'de',
      'category': 'nouns',
      'level': 'a1',
      'entries': entries,
    };

Map<String, dynamic> _home() => {
      'id': 'home_01',
      'group': 'home',
      'word': 'die Wohnung',
      'plural': 'die Wohnungen',
      'examples': ['Die Wohnung ist klein.'],
    };

VocabEntry _entry(String key, {int level = 1}) => VocabEntry(
      key: key,
      word: 'die Wohnung',
      translation: 'the flat',
      examples: const [],
      examplesNative: const [],
      level: level,
      status: level == 0 ? 'new' : 'seen',
    );

UserData _userData(Map<String, VocabEntry> vocab) => UserData(
      uName: 'alice',
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: vocab,
    );

/// Startet die Migration mit einer Nomen-Datei und liefert den resultierenden
/// Wortschatz der Zielsprache.
Future<(Map<String, VocabEntry>, FakeUserManager)> _migrate(
  Map<String, VocabEntry> vocab,
  List<Map<String, dynamic>> entries,
) async {
  final file = FakeFileService(dictsByCategory: {
    'de/nouns': _nounPack(entries),
  });
  final um = FakeUserManager();
  um.seed('alice', _userData(vocab));
  await VocabManagerImpl(um, file).migrateVocabForUser('alice', 'de', 'de');
  final ud = await um.loadUserdata('alice');
  return (ud!.vocabByLang['de']!, um);
}

void main() {
  group('Plural-Karten (Ticket #102)', () {
    test('gelesenes Nomen mit Plural erzeugt eine npl_-Karte', () async {
      final (vocab, _) = await _migrate(
        {'noun_home_01': _entry('noun_home_01')},
        [_home()],
      );

      final card = vocab['npl_home_01'];
      expect(card, isNotNull);
      expect(card!.word, 'die Wohnungen'); // SRS-Lösung
      expect(card.translation, 'die Wohnung'); // Vorderseite
      expect(card.level, 1);
      expect(card.status, 'seen');
      expect(card.reviewDue, isNotNull); // Pass 2 setzt das Intervall
      // Basis-Karte bleibt unverändert vorhanden.
      expect(vocab['noun_home_01'], isNotNull);
    });

    test('neues Nomen (level 0) erzeugt keine Plural-Karte', () async {
      final (vocab, _) = await _migrate(
        {'noun_home_01': _entry('noun_home_01', level: 0)},
        [_home()],
      );

      expect(vocab.containsKey('npl_home_01'), isFalse);
    });

    test('Nomen ohne Plural erzeugt keine Plural-Karte', () async {
      final (vocab, _) = await _migrate(
        {'noun_food_05': _entry('noun_food_05')},
        [
          {
            'id': 'food_05',
            'group': 'food',
            'word': 'das Wasser',
            'plural': null,
            'examples': ['Das Wasser ist kalt.'],
          },
        ],
      );

      expect(vocab.containsKey('npl_food_05'), isFalse);
    });

    test('zweiter Lauf legt keine doppelte Karte an', () async {
      final file = FakeFileService(dictsByCategory: {
        'de/nouns': _nounPack([_home()]),
      });
      final um = FakeUserManager();
      um.seed('alice', _userData({'noun_home_01': _entry('noun_home_01')}));
      final vm = VocabManagerImpl(um, file);
      await vm.migrateVocabForUser('alice', 'de', 'de');
      final first = (await um.loadUserdata('alice'))!.vocabByLang['de']!;
      final level = first['npl_home_01']!.level;

      await vm.migrateVocabForUser('alice', 'de', 'de');
      final second = (await um.loadUserdata('alice'))!.vocabByLang['de']!;

      expect(second.keys.where((k) => k == 'npl_home_01').length, 1);
      expect(second['npl_home_01']!.level, level);
    });

    test('Pass 2 setzt reviewDue auch für Level ≥ 8 (Ticket #170)', () async {
      final last = DateTime.now().subtract(const Duration(days: 20));
      final (vocab, _) = await _migrate(
        {
          'noun_home_01': VocabEntry(
            key: 'noun_home_01',
            word: 'die Wohnung',
            translation: 'the flat',
            examples: const [],
            examplesNative: const [],
            level: 9,
            status: 'seen',
            lastReviewed: last.toIso8601String(),
          ),
        },
        [_home()],
      );

      final card = vocab['noun_home_01']!;
      // Gelernt bleibt gelernt, das Level steigt weiter (kein Clamp).
      expect(card.level, 9);
      // Level 9 wartet 16 Tage ab der letzten Wiederholung – ohne Pass 2 wäre
      // die Karte dauerhaft sofort fällig.
      expect(card.reviewDue, fmt(last.add(const Duration(days: 16))));
    });

    test('Plural-Karte zählt nicht in der Kategorie-Zählung', () async {
      final (_, um) = await _migrate(
        {'noun_home_01': _entry('noun_home_01')},
        [_home()],
      );

      final counts = await VocabQueriesImpl(um).getCategoryCounts('alice');
      // Nur das Basis-Nomen zählt, die Plural-Karte nicht.
      expect(counts['noun_home']!.total, 1);
    });
  });
}
