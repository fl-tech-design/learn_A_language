import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/models/reading_models.dart';

/// Ticket #134 (Teil B): Schema-/Toleranz-Logik der Lesetext-Modelle.
///
/// Die Fixtures entsprechen dem realen Pack-Schema
/// (`language_dict/<lang>_reading_texts/<lang>_reading_texts_a1.json`).
void main() {
  Map<String, Object?> question(String q, List<String> options, Object? answer) =>
      {'q': q, 'options': options, 'answer': answer};

  test('parst Gruppen, Texte und Fragen', () {
    final doc = ReadingDocument.fromJson({
      'pack': 'lesetexte_de_a1',
      'language': 'de',
      'level': 'A1',
      'type': 'reading_texts',
      'version': '1.0',
      'groups': [
        {
          'id': 'alltag_tagesablauf',
          'title': 'Alltag & Tagesablauf',
          'level': 'A1',
          'texts': [
            {
              'id': 'reading_01_01',
              'text': 'Anna steht um sechs Uhr auf.',
              'questions': [
                question('Wann steht Anna auf?',
                    ['Um sechs', 'Um sieben', 'Um acht'], 0),
                question('Wie fährt sie zur Arbeit?',
                    ['Mit dem Auto', 'Mit dem Bus'], 1),
              ],
            },
          ],
        },
        {
          'id': 'familie_freunde',
          'title': 'Familie & Freunde',
          'level': 'A1',
          'texts': [
            {'id': 'reading_02_01', 'text': 'Meine Familie ist klein.', 'questions': []},
          ],
        },
      ],
    });

    expect(doc.language, 'de');
    expect(doc.levelLabel, 'A1');
    expect(doc.isEmpty, isFalse);
    expect(doc.textCount, 2);
    expect(doc.groups, hasLength(2));
    expect(doc.groups.first.title, 'Alltag & Tagesablauf');
    expect(doc.groups.first.level, 'A1');

    final text = doc.groups.first.texts.single;
    expect(text.id, 'reading_01_01');
    expect(text.questions, hasLength(2));
    expect(text.questions.first.correctOption, 'Um sechs');
    expect(text.questions.last.correctOption, 'Mit dem Bus');
  });

  test('überspringt Fragen ohne gültigen Antwort-Index', () {
    final text = ReadingText.fromJson({
      'text': 'Ein Text.',
      'questions': [
        question('ok', ['a', 'b'], 1),
        question('Index zu gross', ['a', 'b'], 2),
        question('negativ', ['a'], -1),
        question('keine Optionen', [], 0),
        question('Antwort als String', ['a', 'b'], '1'),
        'kein-objekt',
      ],
    });

    expect(text.questions, hasLength(2));
    expect(text.questions.first.correctOption, 'b');
    expect(text.questions.last.correctOption, 'b');
  });

  test('überspringt leere Texte und leere Gruppen', () {
    final doc = ReadingDocument.fromJson({
      'groups': [
        {
          'id': 'leer',
          'title': 'Ohne Texte',
          'texts': [],
        },
        {
          'id': 'mixed',
          'title': 'Gemischt',
          'texts': [
            {'id': 'ohne_inhalt', 'text': '   '},
            {'id': 'ok', 'text': 'Inhalt'},
          ],
        },
      ],
    });

    expect(doc.groups, hasLength(1));
    expect(doc.groups.single.id, 'mixed');
    expect(doc.groups.single.texts, hasLength(1));
    expect(doc.groups.single.texts.single.id, 'ok');
  });

  test('toleriert fehlende Felder', () {
    expect(ReadingDocument.fromJson(const {}).isEmpty, isTrue);
    expect(ReadingDocument.fromJson(const {'groups': 5}).isEmpty, isTrue);

    final doc = ReadingDocument.fromJson({
      'language': 7,
      'groups': [
        {
          'id': null,
          'title': null,
          'level': null,
          'texts': [
            {'id': 3, 'text': 'x', 'questions': 'keine-liste'},
          ],
        },
      ],
    });

    expect(doc.language, '7');
    expect(doc.levelLabel, '');
    expect(doc.groups.single.title, '');
    expect(doc.groups.single.texts.single.id, '3');
    expect(doc.groups.single.texts.single.questions, isEmpty);
  });
}
