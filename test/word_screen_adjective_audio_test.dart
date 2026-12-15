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

/// Baut den WordScreen mit Fake-Providern und genau einer Kategorie auf.
Future<void> _pumpWordScreen(
  WidgetTester tester, {
  required List<VocabEntry> words,
  required String? categoryId,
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
  group('Adjektiv-Audio (Ticket #105)', () {
    testWidgets('Auto-Play nutzt das Lemma aus VocabEntry.word', (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester,
          words: [_entry('adj_size_01', 'groß', 'big')],
          categoryId: 'adj_size',
          audio: audio);

      // Auto-Play läuft nach 400 ms.
      await tester.pump(const Duration(milliseconds: 500));

      expect(audio.calls, contains('hasAdj:de:groß'));
      expect(audio.calls, contains('adj:de:groß:${AudioService.normalTempo}'));
      expect(audio.calls.any((c) => c.startsWith('verb:')), isFalse);
    });

    testWidgets('Play- und Slow-Button nutzen 0.98 bzw. 0.65', (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester,
          words: [_entry('adj_quality_10', 'schön', 'beautiful')],
          categoryId: 'adj_quality',
          audio: audio);

      expect(find.byType(PlaybackButtons), findsOneWidget);

      audio.calls.clear();
      await tester.tap(find.byIcon(Icons.volume_up).first);
      await tester.pump();
      expect(audio.calls, contains('adj:de:schön:${AudioService.normalTempo}'));

      audio.calls.clear();
      await tester.tap(find.text('0.65×'));
      await tester.pump();
      expect(audio.calls, contains('adj:de:schön:${AudioService.slowTempo}'));
    });

    testWidgets('Verben laufen unverändert über play(Zeitform/Person)',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester,
          words: [_entry('to_be_present_0', 'ich bin', 'I am')],
          categoryId: 'grp_alltag',
          audio: audio);

      await tester.pump(const Duration(milliseconds: 500));

      expect(audio.calls, contains('hasVerb:de:to_be:present:0'));
      expect(audio.calls,
          contains('verb:de:to_be:present:0:${AudioService.normalTempo}'));
      expect(audio.calls.any((c) => c.startsWith('adj:')), isFalse);
    });

    test('hasAdjectiveAudio liest den Lemma-Eintrag der Kategorie '
        '`adjectives`', () async {
      final fake = FakeFileService(dictsByCategory: {
        'de/adjectives': {
          'groß': {
            'word': 'groß',
            'id': 'size_01',
            'audio': {
              'male': 'audio/de/adjectives/de_audio_gross_m.mp3',
              'female': 'audio/de/adjectives/de_audio_gross_f.mp3',
            },
          },
        },
      });
      final audio = AudioService(fileService: fake);

      expect(await audio.hasAdjectiveAudio(langCode: 'de', lemma: 'groß'),
          isTrue);
      // Unbekanntes Lemma bzw. unbekannte Sprache -> kein Audio.
      expect(
          await audio.hasAdjectiveAudio(langCode: 'de', lemma: 'klein'), isFalse);
      expect(
          await audio.hasAdjectiveAudio(langCode: 'en', lemma: 'groß'), isFalse);
    });
  });

  group('Adjektiv-Beispielaudio (Ticket #124)', () {
    testWidgets('Je Beispielsatz ein Button, Abspielen über das Lemma',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester,
          words: [
            _entry('adj_size_01', 'groß', 'big',
                examples: ['Das Haus ist groß.', 'Mein Bruder ist sehr groß.']),
          ],
          categoryId: 'adj_size',
          audio: audio);

      expect(audio.calls, contains('hasAdjExample:de:groß:0'));
      expect(audio.calls, contains('hasAdjExample:de:groß:1'));
      expect(find.byKey(const Key('exampleAudio0')), findsOneWidget);
      expect(find.byKey(const Key('exampleAudio1')), findsOneWidget);

      audio.calls.clear();
      await tester.tap(find.byKey(const Key('exampleAudio1')));
      await tester.pump();
      expect(
          audio.calls,
          contains(
              'adjExample:de:groß:1:${AudioService.normalTempo}'));
      // Kein Nomen-/Funktionswort- oder Verb-Pfad für Adjektive.
      expect(audio.calls.any((c) => c.startsWith('example:')), isFalse);
      expect(audio.calls.any((c) => c.startsWith('verbExample:')), isFalse);
    });

    testWidgets('Ohne examples_audio erscheint kein Button', (tester) async {
      final audio = FakeAudioService()..hasAdjectiveExample = false;
      await _pumpWordScreen(tester,
          words: [_entry('adj_size_01', 'groß', 'big')],
          categoryId: 'adj_size',
          audio: audio);

      expect(audio.calls, contains('hasAdjExample:de:groß:0'));
      expect(find.byType(PlaybackButtons), findsOneWidget);
      expect(find.byKey(const Key('exampleAudio0')), findsNothing);
    });

    testWidgets('Auto-Play spielt kein Beispiel-Audio', (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester,
          words: [_entry('adj_size_01', 'groß', 'big')],
          categoryId: 'adj_size',
          audio: audio);

      await tester.pump(const Duration(milliseconds: 500));

      expect(audio.calls, contains('adj:de:groß:${AudioService.normalTempo}'));
      expect(audio.calls.any((c) => c.startsWith('adjExample:')), isFalse);
    });
  });
}