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
import 'package:learn_a_language/widgets/app_widgets.dart';

import 'helpers/fakes.dart';

VocabEntry _entry(String key, String word, String translation,
        {List<String> examples = const ['Beispiel.']}) =>
    VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: examples,
      examplesNative: const ['Example.'],
    );

UserData _userData(String username, List<VocabEntry> words) => UserData(
      uName: username,
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: {for (final w in words) w.key: w},
    );

/// Baut den WordScreen mit Fake-Providern auf (analog zum Nomen-Audio-Test).
Future<void> _pumpWordScreen(
  WidgetTester tester, {
  required List<VocabEntry> words,
  required AudioService audio,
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
    ..setSelectedCategoryId(null);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DataState>.value(value: dataState),
        ChangeNotifierProvider<NavigationState>.value(value: navState),
        ChangeNotifierProvider<UserState>.value(
            value: UserState(
                userManager: userManager, vocabManager: FakeVocabManager())),
        Provider<VocabQueries>.value(value: VocabQueriesImpl(userManager)),
        Provider<AudioService?>.value(value: audio),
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
  group('Verb-Beispielaudio (Ticket #115)', () {
    testWidgets('Button spielt Person und Zeitform aus dem Vocab-Key',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('to_be_present_0', 'sein', 'to be',
            examples: ['Ich bin müde.']),
      ], audio: audio);

      expect(find.byType(PlaybackButtons), findsOneWidget);
      expect(find.byKey(const Key('exampleAudio0')), findsOneWidget);
      expect(find.byKey(const Key('pluralAudio')), findsNothing);
      expect(audio.calls, contains('hasVerbExample:de:to_be:present:0'));

      audio.calls.clear();
      await tester.tap(find.byKey(const Key('exampleAudio0')));
      await tester.pump();
      expect(
          audio.calls,
          contains(
              'verbExample:de:to_be:present:0:${AudioService.normalTempo}'));
      // Kein Nomen-/Funktionswort-Pfad für Verben.
      expect(audio.calls.any((c) => c.startsWith('example:')), isFalse);
    });

    testWidgets('Person wird aus dem Key abgeleitet (Index 3)', (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('to_work_past_3', 'arbeiten', 'to work',
            examples: ['Wir arbeiteten gestern.']),
      ], audio: audio);

      expect(audio.calls, contains('hasVerbExample:de:to_work:past:3'));

      audio.calls.clear();
      await tester.tap(find.byKey(const Key('exampleAudio0')));
      await tester.pump();
      expect(
          audio.calls,
          contains(
              'verbExample:de:to_work:past:3:${AudioService.normalTempo}'));
    });

    testWidgets('Ohne examples_audio erscheint kein Button', (tester) async {
      final audio = FakeAudioService()..hasVerbExample = false;
      await _pumpWordScreen(tester, words: [
        _entry('to_be_present_0', 'sein', 'to be',
            examples: ['Ich bin müde.']),
      ], audio: audio);

      expect(find.byType(PlaybackButtons), findsOneWidget);
      expect(find.byKey(const Key('exampleAudio0')), findsNothing);
    });

    testWidgets('Auto-Play nutzt weiterhin die Wortform des Verbs',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('to_be_present_0', 'sein', 'to be',
            examples: ['Ich bin müde.']),
      ], audio: audio);

      await tester.pump(const Duration(milliseconds: 500));

      expect(audio.calls, contains('hasVerb:de:to_be:present:0'));
      expect(
          audio.calls,
          contains('verb:de:to_be:present:0:${AudioService.normalTempo}'));
      expect(audio.calls, contains('hasVerbExample:de:to_be:present:0'));
    });
  });
}
