import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/models/dialogue_models.dart';

/// Ticket #134 (Teil A): Schema-/Toleranz-Logik der Dialog-Modelle.
///
/// Die Fixtures entsprechen dem realen Pack-Schema
/// (`language_dict/<lang>_dialogues/<lang>_dialogues_a1.json`).
void main() {
  Map<String, Object?> turn(String speaker, String text, String audio) =>
      {'speaker': speaker, 'text': text, 'audio': audio};

  Map<String, Object?> entry(
    String id,
    String group,
    String title,
    List<Map<String, Object?>> turns, {
    String? note,
  }) =>
      {
        'id': id,
        'group': group,
        'title': title,
        'turns': turns,
        if (note != null) 'note': note,
      };

  group('DialogueDocument.fromJson', () {
    test('liest Einträge, Beiträge und Metadaten', () {
      final doc = DialogueDocument.fromJson({
        'language': 'de',
        'category': 'dialogues',
        'level': 'a1',
        'entries': [
          entry('greet_01', 'greetings', 'Informelle Begrüßung', [
            turn('A', 'Hallo, wie geht\'s?',
                'audio/de/dialogues/de_dialogue_greet_01_turn1_m.mp3'),
            turn('B', 'Gut, danke. Und dir?',
                'audio/de/dialogues/de_dialogue_greet_01_turn2_f.mp3'),
          ], note: 'du-Form unter Freunden.'),
          entry('greet_02', 'greetings', 'Formelle Begrüßung', [
            turn('A', 'Guten Tag.', ''),
          ]),
        ],
      });

      expect(doc.language, 'de');
      expect(doc.level, 'a1');
      expect(doc.levelLabel, 'A1');
      expect(doc.isEmpty, isFalse);
      expect(doc.entries, hasLength(2));

      final first = doc.entries.first;
      expect(first.id, 'greet_01');
      expect(first.title, 'Informelle Begrüßung');
      expect(first.note, 'du-Form unter Freunden.');
      expect(first.turns, hasLength(2));
      expect(first.turns.first.speaker, 'A');
      expect(first.turns.first.hasAudio, isTrue);
      expect(first.turns.last.speaker, 'B');
      expect(first.hasAudio, isTrue);

      // Eintrag ohne Audio: darstellbar, aber nicht abspielbar.
      expect(doc.entries.last.turns.single.hasAudio, isFalse);
      expect(doc.entries.last.hasAudio, isFalse);
    });

    test('überspringt Einträge ohne Beiträge', () {
      final doc = DialogueDocument.fromJson({
        'entries': [
          entry('leer', 'greetings', 'Ohne Beiträge', []),
          entry('ok', 'greetings', 'Mit Beitrag', [turn('A', 'Hi', '')]),
        ],
      });

      expect(doc.entries, hasLength(1));
      expect(doc.entries.single.id, 'ok');
    });

    test('toleriert fehlende/falsch typisierte Felder', () {
      final doc = DialogueDocument.fromJson({
        'language': 7,
        'entries': [
          {
            'id': null,
            'group': null,
            'title': null,
            'note': 12,
            'turns': [
              {'speaker': 1, 'text': null, 'audio': true},
              'kein-objekt',
            ],
          },
        ],
      });

      expect(doc.language, '7');
      expect(doc.level, '');
      expect(doc.levelLabel, '');
      final entry0 = doc.entries.single;
      expect(entry0.id, '');
      expect(entry0.group, '');
      expect(entry0.title, '');
      expect(entry0.note, '12');
      expect(entry0.turns, hasLength(2));
      expect(entry0.turns.first.speaker, '1');
      expect(entry0.turns.first.text, '');
      expect(entry0.turns.first.audio, 'true');
      expect(entry0.turns.last.text, '');
    });

    test('leeres Dokument bei fehlenden entries', () {
      expect(DialogueDocument.fromJson(const {}).isEmpty, isTrue);
      expect(DialogueDocument.fromJson(const {'entries': 5}).isEmpty, isTrue);
    });
  });

  group('DialogueDocument.groups', () {
    test('gruppiert in Reihenfolge des ersten Auftretens', () {
      final doc = DialogueDocument.fromJson({
        'entries': [
          entry('a1', 'greetings', 'A1', [turn('A', 'x', '')]),
          entry('b1', 'shopping', 'B1', [turn('A', 'y', '')]),
          entry('a2', 'greetings', 'A2', [turn('A', 'z', '')]),
        ],
      });

      final groups = doc.groups;
      expect(groups.map((g) => g.id), ['greetings', 'shopping']);
      expect(groups.first.entries.map((e) => e.id), ['a1', 'a2']);
      expect(groups.last.entries.map((e) => e.id), ['b1']);
    });
  });
}
