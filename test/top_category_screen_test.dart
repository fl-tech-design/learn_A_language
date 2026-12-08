import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/data_state.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/managers/vocab_queries.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/routes.dart';
import 'package:learn_a_language/screens/collection_screen.dart';
import 'package:learn_a_language/screens/top_category_screen.dart';

import 'helpers/fakes.dart';

/// Marker-Route: zeigt „DUMMY“ und erlaubt die Zuordnung der Navigation.
class _DummyPage extends StatelessWidget {
  const _DummyPage();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('DUMMY')));
}

/// Start-Home, das [TopCategoryScreen] mit [args] öffnet.
class _Launcher extends StatelessWidget {
  final TopCategoryScreenArgs args;

  const _Launcher({required this.args});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context)
              .pushNamed(AppRoutes.topCategory, arguments: args),
          child: const Text('OPEN'),
        ),
      ),
    );
  }
}

UserData _userData(String username, List<VocabEntry> words) => UserData(
      uName: username,
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocabByLang: {
        'de': {for (final w in words) w.key: w},
      },
    );

VocabEntry _adj(String id, {int level = 0}) => VocabEntry(
      key: 'adj_$id',
      word: 'adjektiv',
      translation: 'adjective',
      examples: const [],
      examplesNative: const [],
      level: level,
      status: level == 0 ? 'new' : 'seen',
      reviewDue: level == 0 ? null : '2020-01-01',
    );


/// Baut den [TopCategoryScreen] mit Fake-Providern auf und öffnet ihn.
Future<void> _pumpTopCategory(
  WidgetTester tester,
  String topCategoryId,
  String mode, {
  Locale locale = const Locale('de'),
}) async {
  final fakeFile = FakeFileService(store: {
    'data_app/app_data.json': {
      'registered_user': ['alice'],
      'logged_u_name': 'alice',
      'user_logged_in': true,
      'stay_logged_in': true,
    },
    'data_base/base_data.json': {'curr_lang': locale.languageCode},
  });
  final dataState = DataState(fakeFile);
  await dataState.loadAppData();

  final userManager = FakeUserManager();
  userManager.seed(
      'alice', _userData('alice', [_adj('size_01'), _adj('quality_03')]));
  final vq = VocabQueriesImpl(userManager);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DataState>.value(value: dataState),
        ChangeNotifierProvider<NavigationState>.value(value: NavigationState()),
        ChangeNotifierProvider<UserState>.value(
          value: UserState(
            userManager: userManager,
            vocabManager: FakeVocabManager(),
          ),
        ),
        Provider<VocabQueries>.value(value: vq),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routes: {
          AppRoutes.topCategory: (context) => const TopCategoryScreen(),
          AppRoutes.collection: (context) => const CollectionScreen(),
          AppRoutes.category: (context) => const _DummyPage(),
          AppRoutes.progressGroup: (context) => const _DummyPage(),
          AppRoutes.settings: (context) => const _DummyPage(),
        },
        home: _Launcher(
            args:
                TopCategoryScreenArgs(topCategoryId: topCategoryId, mode: mode)),
      ),
    ),
  );

  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
}

void main() {
  group('TopCategoryScreen – Zwischenliste „Sammlungen“ (#91)', () {
    testWidgets('learn/verbs: Titel „Verben“ + beide Verb-Sammlungen',
        (tester) async {
      await _pumpTopCategory(tester, 'verbs', 'learn');

      expect(find.text('Verben'), findsOneWidget);
      expect(
          find.widgetWithText(OutlinedButton, 'Erste Verben'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Weitere Verben'),
          findsOneWidget);
    });

    testWidgets('learn/adjectives: Sammlung führt zu den fünf Gruppen',
        (tester) async {
      await _pumpTopCategory(tester, 'adjectives', 'learn');

      // Titel der Dach-Kategorie und Sammlungs-Button tragen beide den Text.
      expect(find.text('Adjektive'), findsNWidgets(2));

      await tester.tap(find.widgetWithText(OutlinedButton, 'Adjektive'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(OutlinedButton, 'Grösse'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Qualität'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Zustand'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Sinne'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Gefühle'), findsOneWidget);
    });

    testWidgets('en: „Adjectives“ + Gruppe „Size“ (App-Locale)',
        (tester) async {
      await _pumpTopCategory(tester, 'adjectives', 'learn',
          locale: const Locale('en'));

      await tester.tap(find.widgetWithText(OutlinedButton, 'Adjectives'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(OutlinedButton, 'Size'), findsOneWidget);
    });

    testWidgets('learn/verbs: „Erste Verben“ (1 Kategorie) springt direkt',
        (tester) async {
      await _pumpTopCategory(tester, 'verbs', 'learn');

      await tester.tap(find.widgetWithText(OutlinedButton, 'Erste Verben'));
      await tester.pumpAndSettle();

      expect(find.text('DUMMY'), findsOneWidget);
    });

    testWidgets('progress/verbs: „Weitere Verben“ öffnet die Gruppenliste',
        (tester) async {
      await _pumpTopCategory(tester, 'verbs', 'progress');

      await tester.tap(find.widgetWithText(OutlinedButton, 'Weitere Verben'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(OutlinedButton, 'Alltag & Bedürfnisse'),
          findsOneWidget);
    });

    testWidgets('progress/adjectives: Gruppe springt in die Fortschritts-Gruppe',
        (tester) async {
      await _pumpTopCategory(tester, 'adjectives', 'progress');

      await tester.tap(find.widgetWithText(OutlinedButton, 'Adjektive'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Grösse'));
      await tester.pumpAndSettle();

      expect(find.text('DUMMY'), findsOneWidget);
    });
  });
}
