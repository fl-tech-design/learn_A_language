import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/services/audio_service.dart';

import 'helpers/fakes.dart';

FakeFileService dicts() => FakeFileService(dictsByCategory: {
      'de/adjectives': {
        'groß': {
          'word': 'groß',
          'id': 'size_01',
          'examples': const ['Das Haus ist groß.', 'Mein Bruder ist sehr groß.'],
          'audio': {
            'male': 'audio/de/adjectives/de_audio_gross_m.mp3',
            'female': 'audio/de/adjectives/de_audio_gross_f.mp3',
          },
          'examples_audio': {
            'male': const [
              'audio/de/adjectives/de_audio_gross_ex1_m.mp3',
              'audio/de/adjectives/de_audio_gross_ex2_m.mp3',
            ],
            'female': const [
              'audio/de/adjectives/de_audio_gross_ex1_f.mp3',
              'audio/de/adjectives/de_audio_gross_ex2_f.mp3',
            ],
          },
        },
        // Nur die weibliche Stimme vorhanden -> Fallback auf f.
        'klein': {
          'word': 'klein',
          'id': 'size_02',
          'examples': const ['Die Katze ist klein.'],
          'audio': {
            'male': 'audio/de/adjectives/de_audio_klein_m.mp3',
            'female': 'audio/de/adjectives/de_audio_klein_f.mp3',
          },
          'examples_audio': {
            'male': const [''],
            'female': const ['audio/de/adjectives/de_audio_klein_ex1_f.mp3'],
          },
        },
        // Alt-Eintrag ohne Beispiel-Audio (vor Pack 1.7.1).
        'sauber': {
          'word': 'sauber',
          'id': 'quality_01',
          'examples': const ['Das Zimmer ist sauber.'],
          'audio': {
            'male': 'audio/de/adjectives/de_audio_sauber_m.mp3',
          },
        },
      },
    });

void main() {
  group('AudioService: Adjektiv-Beispielaudio (Ticket #124)', () {
    test('hasAdjectiveExampleAudio nutzt examples_audio.male/female[index]',
        () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: 'groß', index: 0),
          isTrue);
      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: 'groß', index: 1),
          isTrue);
    });

    test('Index ohne Eintrag liefert false (kein Button)', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: 'groß', index: 2),
          isFalse);
      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: 'groß', index: -1),
          isFalse);
    });

    test('leere männliche Stimme: weibliche Stimme gilt (Fallback)', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: 'klein', index: 0),
          isTrue);
    });

    test('Adjektiv ohne examples_audio liefert false', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: 'sauber', index: 0),
          isFalse);
    });

    test('unbekanntes Lemma / leeres Lemma liefert false', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: 'unbekannt', index: 0),
          isFalse);
      expect(
          await audio.hasAdjectiveExampleAudio(
              langCode: 'de', lemma: '', index: 0),
          isFalse);
    });

    test('playAdjectiveExampleAudio ohne Datei bleibt still (kein Fehler)',
        () async {
      final audio = AudioService(fileService: dicts());

      await audio.playAdjectiveExampleAudio(
          langCode: 'de', lemma: 'groß', index: 5);
      await audio.playAdjectiveExampleAudio(
          langCode: 'de', lemma: 'sauber', index: 0);
      await audio.playAdjectiveExampleAudio(
          langCode: 'de', lemma: '', index: 0);
    });
  });
}
