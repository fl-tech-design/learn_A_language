import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/services/audio_service.dart';

import 'helpers/fakes.dart';

/// Wörterbuch mit einem Nomen, das auf Audiodateien verweist – so wie es ein
/// Text-Pack ohne installiertes Audio-Pack liefert (Ticket #168).
FakeFileService nounDict({required Set<String>? existingFiles}) =>
    FakeFileService(
      dictsByCategory: {
        'de/nouns': {
          'entries': [
            {
              'id': 'people_01',
              'audio': {
                'male': 'audio/de/nouns/de_audio_people_01_m.mp3',
                'female': 'audio/de/nouns/de_audio_people_01_f.mp3',
              },
            },
          ],
        },
      },
      existingFiles: existingFiles,
    );

void main() {
  group('AudioService ohne Audio-Paket (Ticket #168)', () {
    test('hasNounAudio ist false, wenn keine Audiodatei existiert', () async {
      final audio = AudioService(
          fileService: nounDict(existingFiles: const <String>{}));

      expect(await audio.hasNounAudio(langCode: 'de', id: 'people_01'),
          isFalse);
    });

    test('playNoun bleibt still, wenn keine Audiodatei existiert', () async {
      final audio = AudioService(
          fileService: nounDict(existingFiles: const <String>{}));

      // Kein Player, kein Fehler – Wiedergabe wird still übersprungen.
      await audio.playNoun(langCode: 'de', id: 'people_01');
    });

    test('hasNounAudio ist true, sobald die Datei vorhanden ist', () async {
      final audio = AudioService(
        fileService: nounDict(existingFiles: const {
          'audio/de/nouns/de_audio_people_01_f.mp3',
        }),
      );

      expect(
          await audio.hasNounAudio(langCode: 'de', id: 'people_01'), isTrue);
    });
  });
}