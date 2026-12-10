import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/managers/vocab_manager.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/models/vocab_key.dart';

import 'helpers/fakes.dart';

/// Sammeldatei-Struktur der Nomen-Packs (`<lang>_nouns_a1.json`).
Map<String, dynamic> nounPack(List<Map<String, dynamic>> entries) => {
      'language': 'de',
      'category': 'nouns',
      'level': 'a1',
      'entries': entries,
    };

/// Sammeldatei-Struktur der Funktionswort-Packs (`<lang>_functions_a1.json`).
Map<String, dynamic> functionPack(List<Map<String, dynamic>> entries) => {
      'language': 'de',
      'category': 'functions',
      'level': 'a1',
      'entries': entries,
    };

void main() {
  final mgr = VocabManagerImpl(FakeUserManager(), FakeFileService());

  group('Nomen (Ticket #98)', () {
    test('plural gesetzt: Key noun_<id>, plural + word uebernommen', () {
      final dict = nounPack([
        {
          'id': 'home_01',
          'group': 'home',
          'word': 'die Wohnung',
          'plural': 'die Wohnungen',
          'examples': ['Die Wohnung ist klein.', 'Ich suche eine Wohnung.'],
        },
      ]);

      final word = mgr.extractAllWordsFromLanguageDict(dict).single;

      expect(word.key, 'noun_home_01');
      expect(word.word, 'die Wohnung');
      // Kurssprach-Form wie bei Adjektiven (#91); Uebersetzung kommt aus der
      // Muttersprach-Datei mit demselben Key.
      expect(word.translation, 'die Wohnung');
      expect(word.plural, 'die Wohnungen');
      expect(word.note, isNull);
      expect(word.examples, hasLength(2));
      expect(nounGroupOf(word.key), 'home');
      // Nomen fuehren ebenfalls `word` + `group` und duerfen NICHT als
      // Adjektiv einsortiert werden.
      expect(isAdjectiveKey(word.key), isFalse);
    });

    test('plural: null + note: beides nullable, kein Crash', () {
      final dict = nounPack([
        {
          'id': 'food_05',
          'group': 'food',
          'word': 'das Wasser',
          'plural': null,
          'note': 'meist Singular',
          'examples': ['Das Wasser ist kalt.'],
        },
      ]);

      final word = mgr.extractAllWordsFromLanguageDict(dict).single;

      expect(word.key, 'noun_food_05');
      expect(word.plural, isNull);
      expect(word.note, 'meist Singular');
    });

    test('Fallback ohne Kategorie-Metadaten: plural-Feld erkennt Nomen', () {
      final dict = {
        'home_02': {
          'id': 'home_02',
          'group': 'home',
          'word': 'das Haus',
          'plural': 'die Häuser',
          'examples': <String>[],
        },
      };

      final word = mgr.extractAllWordsFromLanguageDict(dict).single;

      expect(word.key, 'noun_home_02');
      expect(word.plural, 'die Häuser');
    });
  });

  group('Funktionswörter (Ticket #98)', () {
    test('Key func_<id>, note uebernommen, Gruppe aus ID-Praefix', () {
      final dict = functionPack([
        {
          'id': 'num_02',
          'group': 'numbers',
          'word': 'eins',
          'note': 'vor Nomen: ein/eine',
          'examples': ['Eins, zwei, drei!'],
        },
      ]);

      final word = mgr.extractAllWordsFromLanguageDict(dict).single;

      expect(word.key, 'func_num_02');
      expect(word.note, 'vor Nomen: ein/eine');
      expect(word.plural, isNull);
      expect(funcGroupOf(word.key), 'numbers');
      expect(isFunctionKey(word.key), isTrue);
    });

    test('Fallback ohne Kategorie-Metadaten: ID-Praefix erkennt Funktionswort',
        () {
      final dict = {
        'weekday_01': {
          'id': 'weekday_01',
          'group': 'days',
          'word': 'Montag',
          'examples': <String>[],
        },
      };

      final word = mgr.extractAllWordsFromLanguageDict(dict).single;

      expect(word.key, 'func_weekday_01');
      expect(funcGroupOf(word.key), 'days');
    });

    test('Gruppen-Mapping: weekday -> days, qword -> question_words', () {
      expect(funcGroupOf('func_weekday_01'), 'days');
      expect(funcGroupOf('func_qword_03'), 'question_words');
      expect(funcGroupOf('func_unbekannt_01'), isNull);
      expect(funcGroupOf('noun_home_01'), isNull);
    });
  });

  group('Adjektive bleiben unveraendert (Regression #90/#91)', () {
    test('Adjektiv-JSON ohne plural/note parst sauber, beide null', () {
      final dict = {
        'groß': {
          'word': 'groß',
          'group': 'size',
          'examples': ['Das Haus ist groß.'],
          'opposite': 'klein',
          'comparative': 'größer',
          'superlative': 'am größten',
        },
      };

      final word = mgr.extractAllWordsFromLanguageDict(dict).single;

      expect(word.key, 'adj_groß');
      expect(word.plural, isNull);
      expect(word.note, isNull);
      expect(word.examples, ['Das Haus ist groß.']);
    });

    test('Adjektiv mit note (z. B. el-Pack) behaelt den Hinweis', () {
      final dict = {
        'δυνατός': {
          'word': 'δυνατός',
          'group': 'quality',
          'note': 'δυνατός heißt auch stark',
          'examples': <String>[],
        },
      };

      final word = mgr.extractAllWordsFromLanguageDict(dict).single;

      expect(word.key, 'adj_δυνατός');
      expect(word.note, 'δυνατός heißt auch stark');
    });
  });

  group('LangDictWord fromJson/toJson (Ticket #98)', () {
    test('Roundtrip mit plural und note', () {
      final json = <String, dynamic>{
        'word': 'die Wohnung',
        'translation': 'the flat',
        'examples': ['Die Wohnung ist klein.'],
        'plural': 'die Wohnungen',
        'note': 'meist Singular',
      };

      final word = LangDictWord.fromJson('noun_home_01', json);
      final again = LangDictWord.fromJson(word.key, word.toJson());

      expect(again.key, word.key);
      expect(again.word, word.word);
      expect(again.translation, word.translation);
      expect(again.examples, word.examples);
      expect(again.plural, 'die Wohnungen');
      expect(again.note, 'meist Singular');
    });

    test('Roundtrip ohne optionale Felder: null bleibt null', () {
      final word = LangDictWord.fromJson(
          'adj_groß', <String, dynamic>{'word': 'groß', 'translation': 'groß'});

      expect(word.plural, isNull);
      expect(word.note, isNull);
      expect(word.toJson().containsKey('plural'), isFalse);
      expect(word.toJson().containsKey('note'), isFalse);
    });
  });
}
