import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/data_state.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/managers/vocab_queries.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/screens/word_screen.dart';
import 'package:learn_a_language/services/audio_service.dart';

import 'helpers/fakes.dart';

VocabEntry _newWord(int nr) => VocabEntry(
      key: 'word_$nr',
      word: 'Wort $nr',
      translation: 'word $nr',
      examples: const [''],
      examplesNative: const [''],
    );

UserData _userData(List<VocabEntry> words) => UserData(
      uName: 'alice',
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: {for (final w in words) w.key: w},
    );

/// Baut den WordScreen (Modus „neue Wörter") mit Fake-Providern auf.
Future<void> _pumpWordScreen(
  WidgetTester tester, {
  required List<VocabEntry> words,
  required int wordsPerSession,
}) async {
  final fakeFile = FakeFileService(store: {
    'data_app/app_data.json': {
      'registered_user': ['alice'],
      'logged_u_name': 'alice',
      'user_logged_in': true,
      'stay_logged_in': true,
      'words_per_session': wordsPerSession,
    },
    'data_base/base_data.json': {'curr_lang': 'de'},
  });
  final dataState = DataState(fakeFile);
  await dataState.loadAppData();

  final userManager = FakeUserManager();
  userManager.seed('alice', _userData(words));

  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider<DataState>.value(value: dataState),
      ChangeNotifierProvider<NavigationState>.value(
          value: NavigationState()..setWordMode('new')),
      ChangeNotifierProvider<UserState>.value(
          value: UserState(
              userManager: userManager, vocabManager: FakeVocabManager())),
      Provider<VocabQueries>.value(value: VocabQueriesImpl(userManager)),
      Provider<AudioService?>.value(value: FakeAudioService()),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('de'),
      home: WordScreen(),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  group('Sitzung fortsetzen (Ticket #164)', () {
    testWidgets('„Weiter" überspringt keine Wörter', (tester) async {
      await _pumpWordScreen(
        tester,
        words: [for (var i = 1; i <= 5; i++) _newWord(i)],
        wordsPerSession: 3,
      );

      // Erste Sitzung: die Wörter 1–3 abhaken.
      for (var i = 1; i <= 3; i++) {
        expect(find.text('Wort $i'), findsOneWidget);
        await tester.tap(find.text('Gelesen'));
        await tester.pumpAndSettle();
      }

      // Sitzungs-Ende: Dialog mit „Weiter".
      expect(find.text('Weiter'), findsOneWidget);
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();

      // Es folgen die Wörter 4 und 5 – kein Sprung über sie hinweg und kein
      // vorzeitiges Ende der Sitzung.
      expect(find.text('Wort 4'), findsOneWidget);
      expect(find.text('Wort 5'), findsNothing);
    });

    testWidgets('„Weiter" endet nicht zu früh, wenn ≤ Limit übrig sind',
        (tester) async {
      await _pumpWordScreen(
        tester,
        words: [for (var i = 1; i <= 4; i++) _newWord(i)],
        wordsPerSession: 3,
      );

      for (var i = 1; i <= 3; i++) {
        await tester.tap(find.text('Gelesen'));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();

      // Das letzte Wort bleibt lernbar (der Screen wird nicht geschlossen).
      expect(find.text('Wort 4'), findsOneWidget);
    });
  });
}
