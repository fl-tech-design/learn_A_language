import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/services/audio_service.dart';

import 'helpers/fakes.dart';

FakeFileService dicts() => FakeFileService(dictsByCategory: {
      'de/verbs': {
        'to_be': {
          'infinitive': 'sein',
          'present': {
            'translations': const [
              'ich bin', 'du bist', 'er ist', 'wir sind', 'ihr seid', 'sie sind',
            ],
            'examples_audio': {
              'male': const [
                'audio/de/verbs/de_audio_to_be/ex_ich_bin_muede_m.mp3',
                '',
                '',
                '',
                '',
                '',
              ],
              'female': const [
                'audio/de/verbs/de_audio_to_be/ex_ich_bin_muede_f.mp3',
                '',
                '',
                '',
                '',
                '',
              ],
            },
          },
          'past': {
            // Nur die weibliche Stimme vorhanden -> Fallback auf f.
            'examples_audio': {
              'male': const ['', '', '', '', '', ''],
              'female': const [
                'audio/de/verbs/de_audio_to_be/ex_ich_war_im_park_f.mp3',
                '',
                '',
                '',
                '',
                '',
              ],
            },
          },
        },
        'to_go': {
          'infinitive': 'gehen',
          'present': {
            'translations': const ['ich gehe'],
          },
        },
      },
    });

void main() {
  group('AudioService: Verb-Beispielaudio (Ticket #115)', () {
    test('hasVerbExampleAudio nutzt examples_audio.male/female[person]',
        () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasVerbExampleAudio(
              langCode: 'de', verbKey: 'to_be', tense: 'present', person: 0),
          isTrue);
    });

    test('Person ohne Eintrag liefert false (kein Button)', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasVerbExampleAudio(
              langCode: 'de', verbKey: 'to_be', tense: 'present', person: 3),
          isFalse);
    });

    test('leere männliche Stimme: weibliche Stimme gilt (Fallback)', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasVerbExampleAudio(
              langCode: 'de', verbKey: 'to_be', tense: 'past', person: 0),
          isTrue);
    });

    test('Verb ohne examples_audio liefert false', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasVerbExampleAudio(
              langCode: 'de', verbKey: 'to_go', tense: 'present', person: 0),
          isFalse);
    });

    test('unbekannter Verb-Key / leere Zeitform liefert false', () async {
      final audio = AudioService(fileService: dicts());

      expect(
          await audio.hasVerbExampleAudio(
              langCode: 'de', verbKey: 'to_unknown', tense: 'present', person: 0),
          isFalse);
      expect(
          await audio.hasVerbExampleAudio(
              langCode: 'de', verbKey: 'to_be', tense: '', person: 0),
          isFalse);
    });
  });
}
