import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/data_state.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/user_manager.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/managers/vocab_queries.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/screens/word_search_lv_select_screen.dart';
import 'package:learn_a_language/screens/word_search_screen.dart';

import 'helpers/fakes.dart';

/// Bereits gelesenes Wort (status 'seen'), damit es im Wortsuche-Pool landet.
VocabEntry _seenWord(String key, String word, String translation) => VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: const [],
      examplesNative: const [],
      level: 1,
      status: 'seen',
      reviewDue: '2000-01-01',
    );

UserData _userData(String username, List<VocabEntry> words) => UserData(
      uName: username,
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: {for (final w in words) w.key: w},
    );

/// Baut den Wortsuche-Select-Screen mit Fake-Providern (de-Locale) auf.
Future<void> _pumpSelect(WidgetTester tester) async {
  final words = [
    _seenWord('to_can_present_3', 'wir können', 'we can'),
    _seenWord('to_want_present_3', 'wir wollen', 'we want'),
    _seenWord('to_must_present_3', 'wir müssen', 'we must'),
    _seenWord('to_read_present_3', 'wir lesen', 'we read'),
    _seenWord('to_work_present_3', 'wir arbeiten', 'we work'),
    _seenWord('to_learn_present_3', 'wir lernen', 'we learn'),
  ];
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
  final vq = VocabQueriesImpl(userManager);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DataState>.value(value: dataState),
        ChangeNotifierProvider<NavigationState>.value(value: NavigationState()),
        ChangeNotifierProvider<UserState>.value(
            value: UserState(
                userManager: userManager, vocabManager: FakeVocabManager())),
        Provider<UserManager>.value(value: userManager),
        Provider<VocabQueries>.value(value: vq),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('de'),
        home: WordSearchLvSelectScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Tippt auf einen Button, nachdem er in den sichtbaren Bereich gescrollt
/// wurde (der Select-Screen ist scrollbar).
Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'rendert Alle-Kategorien, Verb-Kategorien und 3 Schwierigkeiten',
      (tester) async {
    await _pumpSelect(tester);

    expect(find.text('Alle Kategorien'), findsOneWidget);
    expect(find.text('Erste Verben'), findsOneWidget);
    expect(find.text('Alltag & Bedürfnisse'), findsOneWidget);
    expect(find.text('Bewegung & Aufenthalt'), findsOneWidget);
    expect(find.text('Lernen & Kommunikation'), findsOneWidget);
    expect(find.text('Handeln & Arbeit'), findsOneWidget);
    expect(find.text('Genuss & Hilfe'), findsOneWidget);
    expect(find.text('Leicht (3 Wörter)'), findsOneWidget);
    expect(find.text('Mittel (6 Wörter)'), findsOneWidget);
    expect(find.text('Schwer (9 Wörter)'), findsOneWidget);
  });

  testWidgets('Leicht startet Wortsuche mit difficulty easy, alle Kategorien',
      (tester) async {
    await _pumpSelect(tester);

    await _tapText(tester, 'Leicht (3 Wörter)');

    final screen =
        tester.widget<WordSearchScreen>(find.byType(WordSearchScreen));
    expect(screen.difficulty, 'easy');
    expect(screen.category, isNull);
  });

  testWidgets('Kategorie + Schwer wird korrekt weitergereicht', (tester) async {
    await _pumpSelect(tester);

    await _tapText(tester, 'Erste Verben');
    await _tapText(tester, 'Schwer (9 Wörter)');

    final screen =
        tester.widget<WordSearchScreen>(find.byType(WordSearchScreen));
    expect(screen.difficulty, 'hard');
    expect(screen.category, 'erste_verben');
  });

  testWidgets('Kategorie zurück auf Alle Kategorien setzt Filter zurück',
      (tester) async {
    await _pumpSelect(tester);

    await _tapText(tester, 'Erste Verben');
    await _tapText(tester, 'Alle Kategorien');
    await _tapText(tester, 'Mittel (6 Wörter)');

    final screen =
        tester.widget<WordSearchScreen>(find.byType(WordSearchScreen));
    expect(screen.difficulty, 'medium');
    expect(screen.category, isNull);
  });
}
