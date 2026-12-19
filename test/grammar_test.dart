import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/managers/grammar_manager.dart';
import 'package:learn_a_language/models/grammar_models.dart';

import 'helpers/fakes.dart';

// Seit der Sprachpaket-Auslagerung (Ticket #68) sind die echten Grammar-JSONs
// NICHT mehr Teil des App-Bundles, sondern kommen als nachinstallierbare
// Sprachpakete (PackManager). Diese Gruppe prüft deshalb die Model-/Schema-Logik
// anhand repräsentativer Inline-Fixtures (Schema 2.0.0, Ticket #145) statt
// eines entfernten Bundle-Assets.
GrammarDocument _fixtureDoc() {
  Map<String, Object?> lr(String de, String en) => {'de': de, 'en': en};

  Map<String, Object?> block(String id, String category, int order,
          {bool pitfall = false, bool quickCheck = false}) =>
      {
        'id': id,
        'level': 'A1',
        'category': category,
        'order': order,
        'title': lr('Titel $id', 'Title $id'),
        'summary': lr('Zusammenfassung $id', 'Summary $id'),
        'explanation': lr('Erklärung $id', 'Explanation $id'),
        'examples': [
          {
            'l1': 'Ich lerne jeden Tag Englisch.',
            'l2': 'I learn English every day.',
            'hint': lr('Zeitangabe am Ende', 'time expression at the end'),
          },
          {
            'l1': 'Ich mag Tee.',
            'l2': 'I like tea.',
          },
        ],
        if (pitfall)
          'pitfall': {
            'wrong': 'falsch',
            'correct': 'richtig',
            'why': lr('Weil…', 'Because…'),
          },
        if (quickCheck)
          'quick_check': {
            'task': lr('Aufgabe?', 'Task?'),
            'solution': 'lösung',
            'accepted': ['alternative'],
          },
      };

  return GrammarDocument.fromJson({
    'schema_version': '2.0.0',
    'content_version': '1',
    'framework': 'CEFR',
    'levels': ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'],
    'direction': {'l1': 'de', 'l2': 'en'},
    'ui_languages': ['de', 'en'],
    'levels_info': [
      for (final l in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'])
        {
          'level': l,
          'title': lr('$l Titel', '$l title'),
          'can_do': lr('$l kann …', '$l can …'),
        },
    ],
    'categories': [
      {
        'id': 'sentence_structure',
        'order': 1,
        'title': lr('Satzbau', 'Sentence structure'),
        'levels': ['A1'],
      },
      {
        'id': 'verbs_tenses',
        'order': 2,
        'title': lr('Verben & Zeiten', 'Verbs & tenses'),
        'levels': ['A1'],
      },
      {
        'id': 'questions_negation',
        'order': 3,
        'title': lr('Fragen & Verneinung', 'Questions & negation'),
        'levels': ['A1'],
      },
    ],
    'blocks': [
      block('ss_1', 'sentence_structure', 1, pitfall: true),
      block('ss_2', 'sentence_structure', 2, quickCheck: true),
      block('vt_1', 'verbs_tenses', 1),
      block('qn_1', 'questions_negation', 1),
    ],
  });
}

/// Spanisch-Dokument wie `grammar_a1_de_es.json`: `ui_languages` nur `de`,
/// Schema 2.0.0 mit den ES-Kategorien `ser_estar_hay` und `gustar_verbs`.
GrammarDocument _spanishDoc() {
  Map<String, Object?> de(String text) => {'de': text};

  return GrammarDocument.fromJson({
    'schema_version': '2.0.0',
    'content_version': '0.2.0',
    'framework': 'CEFR',
    'levels': ['A1'],
    'direction': {'l1': 'de', 'l2': 'es'},
    'ui_languages': ['de'],
    'categories': [
      {
        'id': 'ser_estar_hay',
        'order': 1,
        'title': de('ser, estar und hay'),
        'levels': ['A1'],
      },
      {
        'id': 'gustar_verbs',
        'order': 2,
        'title': de('Verben wie gustar'),
        'levels': ['A1'],
      },
    ],
    'blocks': [
      {
        'id': 'se_1',
        'level': 'A1',
        'category': 'ser_estar_hay',
        'order': 1,
        'title': de('Ser, estar, hay'),
        'summary': de('Die drei Verben für «sein» und «es gibt».'),
        'explanation': de('Ser für Wesen, estar für Zustand, hay für Existenz.'),
        'contrast': de('Deutsch kennt nur ein «sein».'),
        'examples': [
          {
            'l1': 'Es gibt einen Supermarkt in der Nähe.',
            'l2': 'Hay un supermercado cerca.',
            'hint': de('hay + unbestimmter Artikel'),
          },
        ],
        'pitfall': {
          'wrong': 'Soy enfermo.',
          'correct': 'Estoy enfermo.',
          'why': de('Zustand verlangt estar.'),
        },
        'quick_check': {
          'task': de('Wie sagt man «es gibt»?'),
          'solution': 'hay',
          'accepted': ['Hay'],
        },
        'exam_focus': de('DELE A1'),
      },
      {
        'id': 'gu_1',
        'level': 'A1',
        'category': 'gustar_verbs',
        'order': 1,
        'title': de('Gustar'),
        'summary': de('Gefallen mit Dativpronomen.'),
        'explanation': de('Das Subjekt ist die Sache, nicht die Person.'),
        'examples': [
          {
            'l1': 'Ich mag Fussball.',
            'l2': 'Me gusta el fútbol.',
          },
        ],
      },
    ],
  });
}

void main() {
  group('GrammarDocument – repräsentative Fixture', () {
    test('lädt Schema-Informationen und Dokument-Struktur korrekt', () {
      final doc = _fixtureDoc();
      expect(doc.schemaVersion, '2.0.0');
      expect(doc.framework, 'CEFR');
      expect(doc.levels, ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']);
      expect(doc.direction['l1'], 'de');
      expect(doc.direction['l2'], 'en');
      expect(doc.uiLanguages, contains('de'));
      expect(doc.uiLanguages, contains('en'));
      expect(doc.levelsInfo.length, 6);
      expect(doc.categories.length, greaterThan(0));
      expect(doc.blocks.length, greaterThan(0));
    });

    test('jede Kategorie hat mindestens einen Block', () {
      final doc = _fixtureDoc();
      for (final category in doc.sortedCategories) {
        expect(doc.blocksOfCategory(category.id), isNotEmpty,
            reason: 'Kategorie ${category.id} ohne Blöcke');
      }
    });

    test('sortedCategories sortiert nach order-Feld', () {
      final doc = _fixtureDoc();
      final sorted = doc.sortedCategories;
      expect(sorted.map((c) => c.id).take(3).toList(),
          ['sentence_structure', 'verbs_tenses', 'questions_negation']);
    });

    test('blocksOfCategory filtert und sortiert nach order', () {
      final doc = _fixtureDoc();
      final blocks = doc.blocksOfCategory('sentence_structure');
      expect(blocks, isNotEmpty);
      expect(blocks.every((b) => b.category == 'sentence_structure'), isTrue);
      for (var i = 1; i < blocks.length; i++) {
        expect(blocks[i].order, greaterThanOrEqualTo(blocks[i - 1].order));
      }
    });

    test('Blöcke erfüllen das Schema (Pflichtfelder gefüllt)', () {
      final doc = _fixtureDoc();
      for (final b in doc.blocks) {
        expect(b.id, isNotEmpty);
        expect(b.level, isNotEmpty);
        expect(b.category, isNotEmpty);
        expect(b.title.pick('de'), isNotNull);
        expect(b.summary.pick('de'), isNotNull);
        expect(b.explanation.pick('de'), isNotNull);
      }
      expect(doc.blocks.any((b) => b.pitfall != null), isTrue);
      expect(doc.blocks.any((b) => b.quickCheck != null), isTrue);
      for (final b in doc.blocks) {
        expect(b.examples, isNotEmpty);
        for (final e in b.examples) {
          expect(e.l1, isNotEmpty);
          expect(e.l2, isNotEmpty);
        }
      }
    });
  });

  group('LocalizedText.pick', () {
    test('liefert die gewünschte Sprache oder den ersten Fallback', () {
      const text = LocalizedText({'de': 'Hallo', 'en': 'Hello'});
      expect(text.pick('de'), 'Hallo');
      expect(text.pick('en'), 'Hello');
      expect(text.pick('fr'), 'Hallo');
      expect(const LocalizedText({}).pick('de'), isNull);
    });

    test('de-only Text liefert bei en den deutschen Inhalt (Fallback)', () {
      const text = LocalizedText({'de': 'Nur Deutsch'});
      expect(text.pick('en'), 'Nur Deutsch');
    });
  });

  group('GrammarExample (Schema 2.0.0)', () {
    test('liest l1, l2 und Hint aus dem JSON', () {
      final ex = GrammarExample.fromJson({
        'l1': 'Ich lerne jeden Tag Englisch.',
        'l2': 'I learn English every day.',
        'hint': {'de': 'Zeitangabe am Ende', 'en': 'time expression at the end'},
      });
      expect(ex.l1, 'Ich lerne jeden Tag Englisch.');
      expect(ex.l2, 'I learn English every day.');
      expect(ex.hint?.pick('de'), 'Zeitangabe am Ende');
      expect(ex.hint?.pick('en'), 'time expression at the end');
    });

    test('Hint ist optional', () {
      final ex = GrammarExample.fromJson({
        'l1': 'Ich mag Tee.',
        'l2': 'I like tea.',
      });
      expect(ex.l1, 'Ich mag Tee.');
      expect(ex.l2, 'I like tea.');
      expect(ex.hint, isNull);
    });

    test('fromJson mit kaputten Daten → leere Werte', () {
      final ex = GrammarExample.fromJson('kaputt');
      expect(ex.l1, '');
      expect(ex.l2, '');
      expect(ex.hint, isNull);
    });

    test('alte Keys de/en werden nicht mehr gelesen', () {
      final ex = GrammarExample.fromJson({'de': 'Hallo', 'en': 'Hello'});
      expect(ex.l1, '');
      expect(ex.l2, '');
    });
  });

  group('Spanisch-Dokument (nur ui_languages de) – Fallback', () {
    test('ES-Kategorien erscheinen in der Liste und liefern Blöcke', () {
      final doc = _spanishDoc();
      expect(doc.sortedCategories.map((c) => c.id).toList(),
          ['ser_estar_hay', 'gustar_verbs']);
      expect(doc.blocksOfCategory('ser_estar_hay').single.id, 'se_1');
      expect(doc.blocksOfCategory('gustar_verbs').single.id, 'gu_1');
    });

    test('mLang=en fällt auf die deutschen Inhalte zurück', () {
      final doc = _spanishDoc();
      final block = doc.blocksOfCategory('ser_estar_hay').single;
      expect(block.title.pick('en'), 'Ser, estar, hay');
      expect(block.summary.pick('en'),
          'Die drei Verben für «sein» und «es gibt».');
      expect(block.explanation.pick('en'),
          'Ser für Wesen, estar für Zustand, hay für Existenz.');
      expect(block.contrast?.pick('en'), 'Deutsch kennt nur ein «sein».');
      expect(block.pitfall?.why.pick('en'), 'Zustand verlangt estar.');
      expect(block.quickCheck?.task.pick('en'), 'Wie sagt man «es gibt»?');
      expect(block.examFocus?.pick('en'), 'DELE A1');
      final title = doc.sortedCategories.first.title.pick('en') ?? '';
      expect(title, 'ser, estar und hay');
    });

    test('Beispiele zeigen l1 (deutsch) und l2 (spanisch)', () {
      final block = _spanishDoc().blocksOfCategory('ser_estar_hay').single;
      final example = block.examples.single;
      expect(example.l1, 'Es gibt einen Supermarkt in der Nähe.');
      expect(example.l2, 'Hay un supermercado cerca.');
      expect(example.hint?.pick('de'), 'hay + unbestimmter Artikel');
      expect(example.hint?.pick('en'), 'hay + unbestimmter Artikel');
    });
  });

  group('GrammarManagerImpl', () {
    test('pathFor bildet den Schema-2.0.0-Pfad', () {
      expect(GrammarManagerImpl.pathFor('A1', 'en'),
          'grammar/grammar_de/grammar_de_a1/grammar_a1_de_en.json');
      expect(GrammarManagerImpl.pathFor('a1', 'ES'),
          'grammar/grammar_de/grammar_de_a1/grammar_a1_de_es.json');
    });

    test('pathFor bildet den Pfad mit Muttersprache (L1), Ticket #161', () {
      expect(GrammarManagerImpl.pathFor('A1', 'de', nativeLanguage: 'fr'),
          'grammar/grammar_fr/grammar_fr_a1/grammar_a1_fr_de.json');
      expect(GrammarManagerImpl.pathFor('a1', 'EN', nativeLanguage: 'EL'),
          'grammar/grammar_el/grammar_el_a1/grammar_a1_el_en.json');
    });

    test('lädt den L1-Satz, wenn vorhanden (Ticket #161)', () async {
      final fs = FakeFileService(store: {
        GrammarManagerImpl.pathFor('A1', 'de', nativeLanguage: 'fr'): {
          'schema_version': '2.0.0',
          'direction': {'l1': 'fr', 'l2': 'de'},
        },
      });
      final mgr = GrammarManagerImpl(fs);

      final doc =
          await mgr.load(level: 'A1', language: 'de', nativeLanguage: 'fr');
      expect(doc.direction['l1'], 'fr');
      expect(mgr.lastNativeLanguage, 'fr');
    });

    test('fehlt der L1-Satz, fällt der Loader auf de zurück (Ticket #161)',
        () async {
      final fs = FakeFileService(store: {
        GrammarManagerImpl.pathFor('A1', 'de'): {
          'schema_version': '2.0.0',
          'direction': {'l1': 'de', 'l2': 'de'},
        },
      });
      final mgr = GrammarManagerImpl(fs);

      final doc =
          await mgr.load(level: 'A1', language: 'de', nativeLanguage: 'ru');
      expect(doc.direction['l1'], 'de');
      expect(mgr.lastNativeLanguage, 'de');
    });

    test('lädt und cached das Dokument (Level + Kurssprache)', () async {
      final fs = FakeFileService(store: {
        GrammarManagerImpl.pathFor('A1', 'en'): {
          'schema_version': '9.9.9',
          'content_version': '123',
          'framework': 'CEFR',
          'levels': ['A1'],
          'direction': {'l1': 'de', 'l2': 'en'},
          'ui_languages': ['de'],
          'levels_info': const [],
          'categories': const [],
          'blocks': const [],
        },
      });
      final mgr = GrammarManagerImpl(fs);

      final first = await mgr.load(level: 'A1', language: 'en');
      final second = await mgr.load(level: 'a1', language: 'EN');

      expect(first.schemaVersion, '9.9.9');
      expect(first.direction['l2'], 'en');
      expect(identical(first, second), isTrue);
    });

    test('lädt die Datei passend zur Kurssprache (de_es)', () async {
      final fs = FakeFileService(store: {
        GrammarManagerImpl.pathFor('A1', 'en'): {
          'schema_version': '2.0.0',
          'direction': {'l1': 'de', 'l2': 'en'},
        },
        GrammarManagerImpl.pathFor('A1', 'es'): {
          'schema_version': '2.0.0',
          'direction': {'l1': 'de', 'l2': 'es'},
        },
      });
      final mgr = GrammarManagerImpl(fs);

      final es = await mgr.load(level: 'A1', language: 'es');
      expect(es.direction['l2'], 'es');
      final en = await mgr.load(level: 'A1', language: 'en');
      expect(en.direction['l2'], 'en');
    });

    test('ohne Level oder Kurssprache kommt ein leeres Dokument', () async {
      final fs = FakeFileService(store: {
        GrammarManagerImpl.pathFor('A1', 'en'): {
          'schema_version': '2.0.0',
          'direction': {'l1': 'de', 'l2': 'en'},
        },
      });
      final mgr = GrammarManagerImpl(fs);

      expect((await mgr.load()).blocks, isEmpty);
      expect((await mgr.load(level: 'A1')).blocks, isEmpty);
      expect((await mgr.load(language: 'en')).blocks, isEmpty);
      expect((await mgr.load(level: 'B1', language: 'en')).blocks, isEmpty);
    });
  });
}
