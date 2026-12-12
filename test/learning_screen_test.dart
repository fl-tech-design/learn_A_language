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
import 'package:learn_a_language/screens/learning_screen.dart';
import 'package:learn_a_language/screens/top_category_screen.dart';

import 'helpers/fakes.dart';

/// Marker-Route für Kategorie-/Settings-Ziele.
class _DummyPage extends StatelessWidget {
  const _DummyPage();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('DUMMY')));
}

/// Start-Home, das den Lernen-Screen öffnet.
class _Launcher extends StatelessWidget {
  const _Launcher();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.learning),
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

VocabEntry _word(String key) => VocabEntry(
      key: key,
      word: 'beispiel',
      translation: 'translation',
      examples: const [],
      examplesNative: const [],
    );

/// Baut den [LearningScreen] mit Fake-Providern auf und öffnet ihn.
///
/// Je ein Wort pro Dach-Kategorie, damit alle vier Top-Buttons sichtbar sind.
Future<void> _pumpLearning(WidgetTester tester) async {
  final fakeFile = FakeFileService(store: {
    'data_app/app_data.json': {
      'registered_user': ['alice'],
      'logged_u_name': 'alice',
      'user_logged_in': true,
      'stay_logged_in': true,
    },
    'data_base/base_data.json': {'curr_lang': 'de'},
  });
  final dataState = DataState(fakeFile);
  await dataState.loadAppData();

  final userManager = FakeUserManager();
  userManager.seed(
      'alice',
      _userData('alice', [
        _word('to_be_present_0'),
        _word('adj_size_01'),
        _word('noun_people_01'),
        _word('func_num_01'),
      ]));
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
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routes: {
          AppRoutes.learning: (context) => const LearningScreen(),
          AppRoutes.topCategory: (context) => const TopCategoryScreen(),
          AppRoutes.collection: (context) => const CollectionScreen(),
          AppRoutes.category: (context) => const _DummyPage(),
          AppRoutes.settings: (context) => const _DummyPage(),
        },
        home: const _Launcher(),
      ),
    ),
  );

  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
}

void main() {
  group('LearningScreen – Dach-Kategorien (#107)', () {
    testWidgets('Nomen: ein Tipp öffnet direkt die fünf Gruppen',
        (tester) async {
      await _pumpLearning(tester);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Nomen'));
      await tester.pumpAndSettle();

      expect(find.byType(CollectionScreen), findsOneWidget);
      expect(find.byType(TopCategoryScreen), findsNothing);
      // Nur der Titel trägt „Nomen“ – kein doppelter Auswahl-Screen mehr.
      expect(find.text('Nomen'), findsOneWidget);
      for (final label in [
        'Menschen',
        'Zuhause',
        'Essen',
        'Arbeit',
        'Freizeit',
      ]) {
        expect(find.widgetWithText(OutlinedButton, label), findsOneWidget);
      }
    });

    testWidgets('Adjektive: ein Tipp öffnet direkt die fünf Gruppen',
        (tester) async {
      await _pumpLearning(tester);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Adjektive'));
      await tester.pumpAndSettle();

      expect(find.byType(CollectionScreen), findsOneWidget);
      expect(find.byType(TopCategoryScreen), findsNothing);
      for (final label in [
        'Grösse',
        'Qualität',
        'Zustand',
        'Sinne',
        'Gefühle',
      ]) {
        expect(find.widgetWithText(OutlinedButton, label), findsOneWidget);
      }
    });

    testWidgets('Funktionswörter: ein Tipp öffnet direkt die neun Gruppen',
        (tester) async {
      await _pumpLearning(tester);

      await tester
          .tap(find.widgetWithText(OutlinedButton, 'Funktionswörter'));
      await tester.pumpAndSettle();

      expect(find.byType(CollectionScreen), findsOneWidget);
      expect(find.byType(TopCategoryScreen), findsNothing);
      for (final label in [
        'Zahlen',
        'Zeit',
        'Wochentage',
        'Monate',
        'Jahreszeiten',
        'Farben',
        'Präpositionen',
        'Fragewörter',
        'Possessivbegleiter',
      ]) {
        expect(find.widgetWithText(OutlinedButton, label), findsOneWidget);
      }
    });

    testWidgets('Verben: Zwischenliste bleibt (Ticket #91)', (tester) async {
      await _pumpLearning(tester);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Verben'));
      await tester.pumpAndSettle();

      expect(find.byType(TopCategoryScreen), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Erste Verben'),
          findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Weitere Verben'),
          findsOneWidget);
    });
  });
}
