import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/managers/exam_builder.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/models/grammar_models.dart';
import 'package:learn_a_language/models/reading_models.dart';

ReadingDocument _reading() => ReadingDocument.fromJson({
      'language': 'de',
      'level': 'A1',
      'groups': [
        {
          'id': 'alltag',
          'title': 'Alltag',
          'level': 'A1',
          'texts': [
            {
              'id': 't1',
              'text': 'Text eins.',
              'questions': [
                {
                  'q': 'Frage 1?',
                  'options': ['a1', 'b1', 'c1'],
                  'answer': 1,
                },
                {
                  'q': 'Frage 2?',
                  'options': ['a2', 'b2', 'c2'],
                  'answer': 0,
                },
                {
                  'q': 'Frage 3?',
                  'options': ['a3', 'b3', 'c3'],
                  'answer': 2,
                },
                {
                  'q': 'Frage 4?',
                  'options': ['a4', 'b4', 'c4'],
                  'answer': 0,
                },
              ],
            },
            {
              'id': 't2',
              'text': 'Text zwei.',
              'questions': [
                {
                  'q': 'Frage A?',
                  'options': ['x', 'y', 'z'],
                  'answer': 2,
                },
                {
                  'q': 'Frage B?',
                  'options': ['p', 'q', 'r'],
                  'answer': 1,
                },
                {
                  'q': 'Frage C?',
                  'options': ['m', 'n', 'o'],
                  'answer': 0,
                },
              ],
            },
            {
              'id': 't3',
              'text': 'Text drei.',
              'questions': [
                {
                  'q': 'Frage X?',
                  'options': ['1', '2', '3'],
                  'answer': 0,
                },
                {
                  'q': 'Frage Y?',
                  'options': ['4', '5', '6'],
                  'answer': 2,
                },
                {
                  'q': 'Frage Z?',
                  'options': ['7', '8', '9'],
                  'answer': 1,
                },
              ],
            },
          ],
        },
      ],
    });

GrammarDocument _grammar() => GrammarDocument.fromJson({
      'blocks': [
        for (var i = 0; i < 12; i++)
          {
            'id': 'gr_$i',
            'level': 'A1',
            'category': 'verbs',
            'order': i,
            'title': {'de': 'Titel $i'},
            'summary': {'de': 'Kurz $i'},
            'explanation': {'de': 'Erklärung $i'},
            'quick_check': {
              'task': {'de': 'Aufgabe $i: Ich ___ müde.'},
              'solution': 'bin$i',
              'accepted': ['bin $i'],
            },
          },
      ],
    });

VocabEntry _card(String key, String word, String translation, {int level = 8}) =>
    VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: const [],
      examplesNative: const [],
      level: level,
      status: 'seen',
    );

Map<String, VocabEntry> _vocab() => {
      'to_be_present_0': _card('to_be_present_0', 'sein', 'to be'),
      'to_be_past_0': _card('to_be_past_0', 'sein', 'was'),
      'noun_home_01': _card('noun_home_01', 'die Wohnung', 'the flat'),
      'npl_home_01': _card('npl_home_01', 'die Wohnungen', 'the flats'),
      'adj_size_01': _card('adj_size_01', 'groß', 'big / large'),
    };

void main() {
  group('ExamBuilder – Leseverstehen', () {
    test('2 Texte à 3 Fragen, Optionen gemischt, Lösung bleibt korrekt', () {
      final paper = ExamBuilder.build(
        reading: _reading(),
        random: Random(7),
      );

      expect(paper.reading.length, 6);
      for (final task in paper.reading) {
        expect(task.options.length, 3);
        expect(task.answer, inInclusiveRange(0, 2));
        expect(task.options[task.answer], task.solution);
        expect(task.solution, isNotEmpty);
        expect(task.passage, isNotEmpty);
        expect(task.part, ExamPart.reading);
      }
      // Jede Aufgabe trägt den Lesetext, zu dem sie gehört.
      expect(paper.reading.every((t) => t.passage.startsWith('Text ')), isTrue);
    });

    test('zu kurze/unbrauchbare Dokumente ergeben keine Aufgaben', () {
      expect(ExamBuilder.build().reading, isEmpty);
      expect(
          ExamBuilder.build(reading: const ReadingDocument()).reading, isEmpty);
    });
  });

  group('ExamBuilder – Grammatik', () {
    test('8 Quick-Checks mit Aufgabenstellung in der UI-Sprache', () {
      final paper = ExamBuilder.build(
        grammar: _grammar(),
        random: Random(3),
      );

      expect(paper.grammar.length, ExamBuilder.grammarTasks);
      for (final task in paper.grammar) {
        expect(task.question, contains('Ich ___ müde.'));
        expect(task.part, ExamPart.grammar);
        expect(task.accepts(task.solution), isTrue);
        expect(task.accepts('  ${task.solution.toUpperCase()} '), isTrue);
        expect(task.accepts('falsch'), isFalse);
        expect(task.accepts(''), isFalse);
      }
    });

    test('englische UI-Sprache nutzt deutsche Aufgaben als Fallback', () {
      // Die Testdaten haben nur `de` – LocalizedText.pick fällt darauf zurück.
      final paper = ExamBuilder.build(grammar: _grammar(), uiLang: 'en');
      expect(paper.grammar, isNotEmpty);
      expect(paper.grammar.first.question, contains('Aufgabe'));
    });
  });

  group('ExamBuilder – Wortschatz', () {
    test('dedupliziert Wörter, akzeptiert Alternativen mit " / "', () {
      final paper = ExamBuilder.build(vocab: _vocab(), random: Random(1));

      expect(paper.vocabulary.length, 4);
      final words = paper.vocabulary.map((t) => t.question).toList();
      expect(words.toSet().length, words.length, reason: 'keine Doppelten');
      expect(words.contains('sein'), isTrue);

      final gross = paper.vocabulary.firstWhere((t) => t.question == 'groß');
      expect(gross.accepts('big'), isTrue);
      expect(gross.accepts('large'), isTrue);
      expect(gross.accepts(' BIG '), isTrue);
      expect(gross.accepts('small'), isFalse);
      expect(gross.part, ExamPart.vocabulary);
    });

    test('ohne Wortschatz bleibt der Teil leer', () {
      expect(ExamBuilder.build().vocabulary, isEmpty);
      expect(ExamBuilder.build(vocab: const {}).vocabulary, isEmpty);
    });
  });

  group('ExamPaper – Grenzen', () {
    test('30 Aufgaben ⇒ 18 Punkte zum Bestehen, leeres Paper nicht bestehbar', () {
      final full = ExamPaper(
        grammar: [
          for (var i = 0; i < 30; i++)
            ExamTextTask(question: 'q$i', solution: 's$i'),
        ],
      );
      expect(full.totalPoints, 30);
      expect(full.passPoints, 18);
      expect(full.isEmpty, isFalse);

      expect(const ExamPaper().isEmpty, isTrue);
      expect(const ExamPaper().passPoints, 0);
    });
  });

  group('ExamResult – Auswertung', () {
    ExamResult result() {
      const choice = ExamChoiceTask(
          question: 'Frage?', options: ['a', 'b', 'c'], answer: 1);
      const text =
          ExamTextTask(question: 'Übersetze: sein', solution: 'to be');
      final items = <ExamTask>[choice, choice, text];
      const paper = ExamPaper(
        reading: [choice, choice],
        grammar: [text],
      );
      return ExamResult(
        paper: paper,
        items: items,
        choices: const {0: 1, 1: 0}, // erste richtig, zweite falsch
        answers: const {2: 'To Be'}, // tolerant richtig
      );
    }

    test('Punkte, Prozent, bestanden, Teile und falsche Aufgaben', () {
      final exam = result();

      expect(exam.total, 3);
      expect(exam.points, 2);
      expect(exam.percent, 67);
      // 60 % von 3 = 1,8 ⇒ 2 Punkte zum Bestehen
      expect(exam.paper.passPoints, 2);
      expect(exam.passed, isTrue);

      expect(exam.pointsIn(ExamPart.reading), 1);
      expect(exam.pointsIn(ExamPart.grammar), 1);
      expect(exam.pointsIn(ExamPart.vocabulary), 0);

      expect(exam.wrongIndexes, [1]);
      expect(exam.solutionOf(1), 'b');
      expect(exam.solutionOf(2), 'to be');
    });

    test('leere Prüfung ist nicht bestanden', () {
      const empty = ExamResult(paper: ExamPaper(), items: []);
      expect(empty.points, 0);
      expect(empty.percent, 0);
      expect(empty.passed, isFalse);
      expect(empty.wrongIndexes, isEmpty);
    });

    test('fehlende Antworten gelten als falsch', () {
      const text =
          ExamTextTask(question: 'Übersetze: sein', solution: 'to be');
      const exam = ExamResult(
        paper: ExamPaper(grammar: [text]),
        items: [text],
      );
      expect(exam.isCorrect(0), isFalse);
      expect(exam.points, 0);
      expect(exam.passed, isFalse);
    });
  });
}
