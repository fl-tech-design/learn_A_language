import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/models/app_models.dart';

/// Struktur der Dach-Kategorien (Ticket #91) – übernommen aus dem mit
/// Ticket #93 entfernten `progress_screen_test.dart`.
void main() {
  test('courseTopCategories-Struktur: zwei Dach-Gruppen (#91)', () {
    final tops = courseTopCategories.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    expect(tops, hasLength(2));

    final verbs = tops.first;
    expect(verbs.id, 'verbs');
    expect(verbs.titleKey, 'catVerbs');
    expect(verbs.collectionIds, ['erste_verben', 'weitere_verben']);
    expect(verbs.collections.map((c) => c.id).toList(),
        ['erste_verben', 'weitere_verben']);

    final adjectives = tops.last;
    expect(adjectives.id, 'adjectives');
    expect(adjectives.titleKey, 'catAdjectives');
    expect(adjectives.collectionIds, ['adjectives']);
    final collection = adjectives.collections.single;
    expect(collection.titleKey, 'catAdjectives');
    expect(collection.categories.map((c) => c.adjectiveGroup).toList(),
        ['size', 'quality', 'state', 'senses', 'feelings']);
  });
}
