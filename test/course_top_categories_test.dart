import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/models/app_models.dart';

/// Struktur der Dach-Kategorien (Tickets #91/#98) – übernommen aus dem mit
/// Ticket #93 entfernten `progress_screen_test.dart`.
void main() {
  test('courseTopCategories-Struktur: Verben, Adjektive, Nomen, Functions',
      () {
    final tops = courseTopCategories.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    expect(tops, hasLength(4));

    final verbs = tops[0];
    expect(verbs.id, 'verbs');
    expect(verbs.titleKey, 'catVerbs');
    expect(verbs.collectionIds, ['erste_verben', 'weitere_verben']);
    expect(verbs.collections.map((c) => c.id).toList(),
        ['erste_verben', 'weitere_verben']);

    final adjectives = tops[1];
    expect(adjectives.id, 'adjectives');
    expect(adjectives.titleKey, 'catAdjectives');
    expect(adjectives.collectionIds, ['adjectives']);
    final adjCollection = adjectives.collections.single;
    expect(adjCollection.titleKey, 'catAdjectives');
    expect(adjCollection.categories.map((c) => c.adjectiveGroup).toList(),
        ['size', 'quality', 'state', 'senses', 'feelings']);

    // Ticket #98: Nomen mit fünf Gruppen in Datenreihenfolge.
    final nouns = tops[2];
    expect(nouns.id, 'nouns');
    expect(nouns.titleKey, 'catNouns');
    expect(nouns.collectionIds, ['nouns']);
    final nounCollection = nouns.collections.single;
    expect(nounCollection.categories.map((c) => c.nounGroup).toList(),
        ['people', 'home', 'food', 'work', 'leisure']);
    expect(nounCollection.categories.every((c) => c.isNounCategory), isTrue);
    expect(nounCollection.categories.every((c) => c.isFlatCategory), isTrue);

    // Ticket #98: Funktionswörter mit neun Gruppen in Datenreihenfolge.
    final functions = tops[3];
    expect(functions.id, 'functions');
    expect(functions.titleKey, 'catFunctions');
    expect(functions.collectionIds, ['functions']);
    final funcCollection = functions.collections.single;
    expect(funcCollection.categories.map((c) => c.functionGroup).toList(), [
      'numbers',
      'time',
      'days',
      'months',
      'seasons',
      'colors',
      'prepositions',
      'question_words',
      'possessives',
    ]);
    expect(funcCollection.categories.every((c) => c.isFunctionCategory),
        isTrue);
  });

  test('Nomen-/Funktions-Kategorien matchen ihre Vocab-Keys (Ticket #98)', () {
    final noun = wordCategoryById('noun_people')!;
    expect(noun.containsEntryKey('noun_people_01'), isTrue);
    expect(noun.containsEntryKey('noun_home_01'), isFalse);
    expect(noun.containsEntryKey('adj_size_01'), isFalse);

    final func = wordCategoryById('func_question_words')!;
    expect(func.containsEntryKey('func_qword_01'), isTrue);
    expect(func.containsEntryKey('func_num_01'), isFalse);
  });
}
