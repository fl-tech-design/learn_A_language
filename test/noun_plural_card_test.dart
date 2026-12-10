import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/data_state.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/managers/vocab_manager.dart';
import 'package:learn_a_language/managers/vocab_queries.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/screens/word_screen.dart';
import 'package:learn_a_language/services/audio_service.dart';

import 'helpers/fakes.dart';

/// Lernkarten-Eintrag (Ticket #99).
VocabEntry _entry(String key, String word, String translation,
        {String? plural, String? note, int level = 0}) =>
    VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: const ['Beispiel.'],
      examplesNative: const ['Example.'],
      level: level,
      status: level == 0 ? 'new' : 'seen',
      plural: plural,
      note: note,
    );

UserData _userData(String username, List<VocabEntry> words) => UserData(
      uName: username,
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: {for (final w in words) w.key: w},
    );

/// Baut den WordScreen mit Fake-Providern und genau einer Kategorie auf.
Future<void> _pumpWordScreen(
  WidgetTester tester, {
  required List<VocabEntry> words,
  required String categoryId,
}) async {
  final fakeFile = FakeFileService(store: {
    'data_app/app_data.json': {
      'registered_user': ['alice'],
      'logged_u_name': 'alice',
      'user_logged_in': true,
      'stay_logged_in': true,
      'words_per_session': 10,
    },
    'data_base/base_data.json': {'curr_lang': 'de'},
  });
  final dataState = DataState(fakeFile);
  await dataState.loadAppData();

  final userManager = FakeUserManager();
  userManager.seed('alice', _userData('alice', words));
  final navState = NavigationState()
    ..setWordMode('new')
    ..setSelectedCategoryId(categoryId);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DataState>.value(value: dataState),
        ChangeNotifierProvider<NavigationState>.value(value: navState),
        ChangeNotifierProvider<UserState>.value(
            value: UserState(
                userManager: userManager, vocabManager: FakeVocabManager())),
        Provider<VocabQueries>.value(value: VocabQueriesImpl(userManager)),
        // Kein Audio im Test (die Nomen-Packs führen noch keine Audio-Pfade).
        Provider<AudioService?>.value(value: null),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('de'),
        home: WordScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('VocabEntry-Persistenz (Ticket #99)', () {
    test('plural und note überleben toJson/fromJson', () {
      final e = _entry('noun_home_01', 'die Wohnung', 'the flat',
          plural: 'die Wohnungen', note: 'meist Singular');

      final again = VocabEntry.fromJson(e.key, e.toJson());

      expect(again.plural, 'die Wohnungen');
      expect(again.note, 'meist Singular');
    });

    test('null-Felder werden nicht geschrieben; fromJson liefert null', () {
      final e = _entry('adj_size_01', 'groß', 'big');

      expect(e.toJson().containsKey('plural'), isFalse);
      expect(e.toJson().containsKey('note'), isFalse);
      final again = VocabEntry.fromJson(e.key, e.toJson());
      expect(again.plural, isNull);
      expect(again.note, isNull);
    });

    test('copyWith: clearPlural/clearNote entfernen Werte', () {
      final e = _entry('noun_food_05', 'das Wasser', 'water',
          plural: 'die Wasser', note: 'x');

      final cleared = e.copyWith(clearPlural: true, clearNote: true);
      expect(cleared.plural, isNull);
      expect(cleared.note, isNull);
      expect(cleared.copyWith(plural: 'die Wasser').plural, 'die Wasser');
    });
  });

  group('initVocabForUser übernimmt plural/note (Ticket #99)', () {
    test('Nomen mit und ohne Plural', () async {
      final file = FakeFileService(dictsByCategory: {
        'de/nouns': {
          'language': 'de',
          'category': 'nouns',
          'level': 'a1',
          'entries': [
            {
              'id': 'home_01',
              'group': 'home',
              'word': 'die Wohnung',
              'plural': 'die Wohnungen',
              'examples': ['Die Wohnung ist klein.'],
            },
            {
              'id': 'food_05',
              'group': 'food',
              'word': 'das Wasser',
              'plural': null,
              'note': 'meist Singular',
              'examples': ['Das Wasser ist kalt.'],
            },
          ],
        },
      });
      final userManager = FakeUserManager();
      userManager.seed('alice', _userData('alice', const []));

      await VocabManagerImpl(userManager, file)
          .initVocabForUser('alice', 'de', 'de');

      final ud = await userManager.loadUserdata('alice');
      final vocab = ud!.vocabByLang['de']!;
      expect(vocab['noun_home_01']!.plural, 'die Wohnungen');
      expect(vocab['noun_home_01']!.note, isNull);
      expect(vocab['noun_food_05']!.plural, isNull);
      expect(vocab['noun_food_05']!.note, 'meist Singular');
    });
  });

  group('WordScreen Nomen-Karte (Ticket #99)', () {
    testWidgets('Nomen mit Plural zeigt die Pluralzeile', (tester) async {
      await _pumpWordScreen(tester, words: [
        _entry('noun_home_01', 'die Wohnung', 'the flat',
            plural: 'die Wohnungen'),
      ], categoryId: 'noun_home');

      expect(find.text('die Wohnung'), findsOneWidget);
      expect(find.text('Plural: die Wohnungen'), findsOneWidget);
    });

    testWidgets('Nomen ohne Plural zeigt „—" und die note', (tester) async {
      await _pumpWordScreen(tester, words: [
        _entry('noun_food_05', 'das Wasser', 'water', note: 'meist Singular'),
      ], categoryId: 'noun_food');

      expect(find.text('Plural: —'), findsOneWidget);
      expect(find.text('meist Singular'), findsOneWidget);
    });

    testWidgets('Adjektiv zeigt weder Pluralzeile noch note', (tester) async {
      await _pumpWordScreen(tester, words: [
        _entry('adj_size_01', 'groß', 'big'),
      ], categoryId: 'adj_size');

      expect(find.textContaining('Plural'), findsNothing);
      expect(find.text('meist Singular'), findsNothing);
    });
  });
}
