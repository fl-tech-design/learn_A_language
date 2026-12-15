import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/screens/reading_screen.dart';
import 'package:learn_a_language/services/reading_service.dart';

import 'helpers/fakes.dart';

/// Start-Home, das nach Tipp auf „OPEN“ `/reading` öffnet.
class _Launcher extends StatelessWidget {
  final Object? arguments;

  const _Launcher({this.arguments});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () =>
              Navigator.of(context).pushNamed('/reading', arguments: arguments),
          child: const Text('OPEN'),
        ),
      ),
    );
  }
}

Map<String, dynamic> _document() => {
      'language': 'de',
      'level': 'A1',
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
                {
                  'q': 'Wann steht Anna auf?',
                  'options': ['Um sechs', 'Um sieben'],
                  'answer': 0,
                },
                {
                  'q': 'Wie fährt Anna zur Arbeit?',
                  'options': ['Mit dem Auto', 'Mit dem Bus'],
                  'answer': 1,
                },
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
    };

Future<void> _pumpReading(WidgetTester tester,
    {Map<String, dynamic>? data, String? arguments}) async {
  final fakeFile = FakeFileService(store: {
    'language_dict/de_reading_texts/de_reading_texts_a1.json':
        data ?? _document(),
  });

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<NavigationState>.value(
          value: NavigationState()
            ..setActiveCourse(const LanguageCourse(
              id: 'de_verben_a1',
              languageCode: 'de',
              languageName: 'Deutsch',
              level: 'A1',
              category: 'Verben',
              flagAsset: 'assets/images/flag_germany.png',
            )),
        ),
        ChangeNotifierProvider<UserState>.value(
          value: UserState(
              userManager: FakeUserManager(), vocabManager: FakeVocabManager()),
        ),
        Provider<ReadingService>.value(value: ReadingServiceImpl(fakeFile)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        navigatorObservers: [routeObserver],
        routes: {
          '/reading': (_) => const ReadingScreen(),
          '/settings': (_) => const Scaffold(body: SizedBox.shrink()),
        },
        home: _Launcher(arguments: arguments),
      ),
    ),
  );

  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Gruppen-Übersicht zeigt Titel und Stufe', (tester) async {
    await _pumpReading(tester, arguments: 'A1');

    expect(find.text('Alltag & Tagesablauf'), findsOneWidget);
    expect(find.text('Familie & Freunde'), findsOneWidget);
    expect(find.text('A1'), findsNWidgets(2));
  });

  testWidgets('Gruppe öffnet Textliste mit Vorschau', (tester) async {
    await _pumpReading(tester, arguments: 'A1');

    await tester.tap(find.text('Alltag & Tagesablauf'));
    await tester.pumpAndSettle();

    expect(find.text('Anna steht um sechs Uhr auf.'), findsOneWidget);
  });

  testWidgets('falsche Antwort wird sofort ausgewertet', (tester) async {
    await _pumpReading(tester, arguments: 'A1');
    await tester.tap(find.text('Alltag & Tagesablauf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna steht um sechs Uhr auf.'));
    await tester.pumpAndSettle();

    expect(find.text('Wann steht Anna auf?'), findsOneWidget);
    expect(find.text('0 / 2 richtig'), findsOneWidget);

    await tester.tap(find.text('Um sieben'));
    await tester.pumpAndSettle();

    expect(find.text('Nicht richtig – richtig ist: Um sechs'), findsOneWidget);
    expect(find.text('0 / 2 richtig'), findsOneWidget);

    // Frage ist gesperrt: die richtige Option lässt sich nicht mehr anklicken.
    await tester.tap(find.text('Um sechs'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 2 richtig'), findsOneWidget);
  });

  testWidgets('richtige Antwort erhöht den Zähler', (tester) async {
    await _pumpReading(tester, arguments: 'A1');
    await tester.tap(find.text('Alltag & Tagesablauf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anna steht um sechs Uhr auf.'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Um sechs'));
    await tester.pumpAndSettle();

    expect(find.text('Richtig'), findsOneWidget);
    expect(find.text('1 / 2 richtig'), findsOneWidget);
  });

  testWidgets('leeres Paket zeigt Hinweis statt Fehler', (tester) async {
    await _pumpReading(tester, data: const {}, arguments: 'A1');

    expect(
        find.text('Keine Lesetexte vorhanden. Prüfe, ob das Sprachpaket '
            'installiert und aktuell ist.'),
        findsOneWidget);
  });
}
