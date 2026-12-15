import 'dart:async';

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

/// [FakeUserManager], dessen [loadUserdata] erst nach [gate] antwortet –
/// simuliert ein (noch) laufendes Laden der Wortliste (Ticket #143).
class _GatedUserManager extends FakeUserManager {
  _GatedUserManager(this.gate);

  final Future<void> gate;

  @override
  Future<UserData?> loadUserdata(String username) async {
    await gate;
    return super.loadUserdata(username);
  }
}

UserData _userData(List<VocabEntry> words) => UserData(
      uName: 'alice',
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: {for (final w in words) w.key: w},
    );

/// Baut den WordScreen mit Fake-Providern auf; die Wortliste hängt an [gate].
Future<void> _pumpWordScreen(
  WidgetTester tester, {
  required Future<void> gate,
  List<VocabEntry> words = const [],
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

  final userManager = _GatedUserManager(gate);
  userManager.seed('alice', _userData(words));

  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider<DataState>.value(value: dataState),
      ChangeNotifierProvider<NavigationState>.value(
          value: NavigationState()..setWordMode('new')),
      ChangeNotifierProvider<UserState>.value(
          value:
              UserState(userManager: userManager, vocabManager: FakeVocabManager())),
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
  await tester.pump();
}

void main() {
  group('WordScreen-Ladezustand (Ticket #143)', () {
    testWidgets('während des Ladens steht NICHT "Keine Wörter verfügbar"',
        (tester) async {
      final gate = Completer<void>();
      await _pumpWordScreen(tester, gate: gate.future);

      expect(find.text('Keine Wörter verfügbar'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();

      // Leerer Wortschatz: JETZT ist der Leerzustand korrekt.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Keine Wörter verfügbar'), findsOneWidget);
    });

    testWidgets('nach dem Laden erscheinen die Wörter', (tester) async {
      final gate = Completer<void>();
      await _pumpWordScreen(
        tester,
        gate: gate.future,
        words: [
          VocabEntry(
            key: 'verb_gehen_present_1',
            word: 'gehen',
            translation: 'to go',
            examples: const [''],
            examplesNative: const [''],
          ),
        ],
      );

      expect(find.text('gehen'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Keine Wörter verfügbar'), findsNothing);
      expect(find.text('gehen'), findsOneWidget);
    });
  });
}
