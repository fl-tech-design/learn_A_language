import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/models/vocab_key.dart';

void main() {
  group('Adjektiv-Keys (Ticket #90)', () {
    test('adjVocabKey bildet <praefix><lemma>', () {
      expect(adjVocabKey('groß'), 'adj_groß');
      expect(adjVocabKey('big'), 'adj_big');
    });

    test('isAdjectiveKey trennt die Namensraeume von Verben', () {
      expect(isAdjectiveKey('adj_groß'), isTrue);
      expect(isAdjectiveKey('to_be_present_0'), isFalse);
      expect(isAdjectiveKey(''), isFalse);
    });

    test('adjLemma liefert das Lemma ohne Praefix', () {
      expect(adjLemma('adj_groß'), 'groß');
      expect(adjLemma('to_be_present_0'), isNull);
    });

    test('Verb-Key-Helfer bleiben fuer Verb-Keys unveraendert', () {
      expect(vocabVerbKey('to_be_allowed_to_present_0'), 'to_be_allowed_to');
      expect(vocabTenseKey('to_be_present_0'), 'present');
      expect(vocabPersonIndex('to_be_present_0'), 0);
    });
  });
}