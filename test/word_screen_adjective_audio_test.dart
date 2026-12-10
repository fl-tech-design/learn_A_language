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

/// Zeichnet Audio-Aufrufe auf, ohne das audioplayers-Plugin zu berühren.
///
/// Umgesetzt werden nur die öffentlichen Methoden von [AudioService]; die
/// privaten Felder (Cache/Player) gehören nicht zur Schnittstelle ausserhalb
/// der Bibliothek.
class FakeAudioService implements AudioService {
  final List<String> calls = [];
  bool hasAdjective = true;
  bool hasVerb = true;

  @override
  Future<void> playAdjective(
      {required String langCode,
      required String lemma,
      double tempo = AudioService.normalTempo}) async {
    calls.add('adj:$langCode:$lemma:$tempo');
  }

  @override
  Future<bool> hasAdjectiveAudio(
      {required String langCode, required String lemma}) async {
    calls.add('hasAdj:$langCode:$lemma');
    return hasAdjective;
  }

  @override
  Future<void> play(
      {required String langCode,
      required String verbKey,
      required String tense,
      required int person,
      double tempo = AudioService.normalTempo}) async {
    calls.add('verb:$langCode:$verbKey:$tense:$person:$tempo');
  }

  @override
  Future<bool> hasAudio(
      {required String langCode,
      required String verbKey,
      required String tense,
      required int person}) async {
    calls.add('hasVerb:$langCode:$verbKey:$tense:$person');
    return hasVerb;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

VocabEntry _entry(String key, String word, String translation) => VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: const ['Beispiel.'],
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
}