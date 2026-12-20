import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/services/pack_paths.dart';

/// Pack-IDs für getrennte Text- und Audio-Pakete (Ticket #168).
void main() {
  group('Pack-IDs Text/Audio (Ticket #168)', () {
    test('audioPackId hängt _audio an die Kurs-ID', () {
      expect(audioPackId('de', 'a1'), 'de_a1_audio');
      expect(audioPackId('de', 'A1'), 'de_a1_audio');
      expect(audioPackId('ru', 'a2'), 'ru_a2_audio');
    });

    test('parsePackId erkennt Text- und Audio-Pack', () {
      final text = parsePackId('de_a1')!;
      expect(text.lang, 'de');
      expect(text.level, 'a1');
      expect(text.audio, isFalse);

      final audio = parsePackId('de_a1_audio')!;
      expect(audio.lang, 'de');
      expect(audio.level, 'a1');
      expect(audio.audio, isTrue);
    });

    test('parseCoursePackId liefert für Audio-Packs null', () {
      expect(parseCoursePackId('de_a1'), isNotNull);
      expect(parseCoursePackId('de_a1_audio'), isNull);
    });

    test('unbekannte Level und Suffixe werden abgelehnt', () {
      expect(parsePackId('de_x9'), isNull);
      expect(parsePackId('de_a1_video'), isNull);
      expect(parsePackId('de_a1_audio_extra'), isNull);
      expect(parsePackId('_a1'), isNull);
      expect(parsePackId(''), isNull);
    });
  });
}