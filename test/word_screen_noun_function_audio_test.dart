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

VocabEntry _entry(
  String key,
  String word,
  String translation, {
  String? plural,
  List<String> examples = const ['Beispiel.'],
}) =>
    VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: examples,
      examplesNative: const ['Example.'],
      plural: plural,
    );

UserData _userData(String username, List<VocabEntry> words) => UserData(
      uName: username,
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: {for (final w in words) w.key: w},
    );

/// Baut den WordScreen mit Fake-Providern auf (analog zum Adjektiv-Audio-Test).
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
  group('Nomen-Audio (Ticket #106)', () {
    testWidgets('Auto-Play nutzt die sprachunabhängige Nomen-ID',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('noun_people_01', 'der Mann', 'the man', plural: 'die Männer'),
      ], audio: audio);

      await tester.pump(const Duration(milliseconds: 500));

      expect(audio.calls, contains('hasNoun:de:people_01'));
      expect(audio.calls,
          contains('noun:de:people_01:${AudioService.normalTempo}'));
      expect(audio.calls.any((c) => c.startsWith('verb:')), isFalse);
      expect(audio.calls.any((c) => c.startsWith('adj:')), isFalse);
    });

    testWidgets('Plural- und Beispiel-Buttons spielen die passenden Felder ab',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('noun_people_01', 'der Mann', 'the man',
            plural: 'die Männer',
            examples: ['Der Mann ist groß.', 'Ich kenne den Mann.']),
      ], audio: audio);

      expect(find.byType(PlaybackButtons), findsOneWidget);
      expect(find.byKey(const Key('pluralAudio')), findsOneWidget);
      expect(find.byKey(const Key('exampleAudio0')), findsOneWidget);
      expect(find.byKey(const Key('exampleAudio1')), findsOneWidget);

      audio.calls.clear();
      await tester.tap(find.byKey(const Key('pluralAudio')));
      await tester.pump();
      expect(audio.calls,
          contains('nounPlural:de:people_01:${AudioService.normalTempo}'));

      audio.calls.clear();
      await tester.tap(find.byKey(const Key('exampleAudio1')));
      await tester.pump();
      expect(audio.calls,
          contains('example:de:nouns:people_01:1:${AudioService.normalTempo}'));
    });

    testWidgets('Ohne Zusatz-Audio erscheinen keine Zusatz-Buttons',
        (tester) async {
      final audio = FakeAudioService()
        ..hasNounPlural = false
        ..hasExample = false;
      await _pumpWordScreen(tester, words: [
        _entry('noun_people_01', 'der Mann', 'the man', plural: 'die Männer'),
      ], audio: audio);

      expect(find.byType(PlaybackButtons), findsOneWidget);
      expect(find.byKey(const Key('pluralAudio')), findsNothing);
      expect(find.byKey(const Key('exampleAudio0')), findsNothing);
    });

    testWidgets('Plural-Karten (npl_) nutzen das Lemma-Audio der ID',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('npl_people_01', 'der Mann', 'the man', plural: 'die Männer'),
      ], audio: audio);

      await tester.pump(const Duration(milliseconds: 500));

      expect(audio.calls, contains('hasNoun:de:people_01'));
      expect(audio.calls,
          contains('noun:de:people_01:${AudioService.normalTempo}'));
    });
  });

  group('Funktionswort-Audio (Ticket #106)', () {
    testWidgets('Auto-Play nutzt die sprachunabhängige Funktionswort-ID',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('func_num_01', 'null', 'zero'),
      ], audio: audio);

      await tester.pump(const Duration(milliseconds: 500));

      expect(audio.calls, contains('hasFunc:de:num_01'));
      expect(audio.calls,
          contains('func:de:num_01:${AudioService.normalTempo}'));
      expect(audio.calls.any((c) => c.startsWith('verb:')), isFalse);
    });

    testWidgets('Beispiel-Buttons nutzen die Kategorie `functions`',
        (tester) async {
      final audio = FakeAudioService();
      await _pumpWordScreen(tester, words: [
        _entry('func_num_01', 'null', 'zero',
            examples: ['Ich habe null Fehler.']),
      ], audio: audio);

      expect(find.byKey(const Key('pluralAudio')), findsNothing);
      expect(find.byKey(const Key('exampleAudio0')), findsOneWidget);

      audio.calls.clear();
      await tester.tap(find.byKey(const Key('exampleAudio0')));
      await tester.pump();
      expect(
          audio.calls,
          contains(
              'example:de:functions:num_01:0:${AudioService.normalTempo}'));
    });
  });


  group('AudioService: Nomen-/Funktionswort-Lookup (Ticket #106)', () {
    FakeFileService dicts() => FakeFileService(dictsByCategory: {
          'de/nouns': {
            'language': 'de',
            'category': 'nouns',
            'level': 'a1',
            'entries': [
              {
                'id': 'people_01',
                'word': 'der Mann',
                'plural': 'die Männer',
                'audio': {
                  'male': 'audio/de/nouns/de_noun_der_mann_m.mp3',
                  'female': 'audio/de/nouns/de_noun_der_mann_f.mp3',
                },
                'plural_audio': {
                  'male': 'audio/de/nouns/de_noun_die_maenner_m.mp3',
                  'female': 'audio/de/nouns/de_noun_die_maenner_f.mp3',
                },
                'examples_audio': {
                  'male': [
                    'audio/de/nouns/de_noun_der_mann_ex1_m.mp3',
                    'audio/de/nouns/de_noun_der_mann_ex2_m.mp3',
                  ],
                  'female': [
                    'audio/de/nouns/de_noun_der_mann_ex1_f.mp3',
                    'audio/de/nouns/de_noun_der_mann_ex2_f.mp3',
                  ],
                },
              },
              {
                'id': 'people_02',
                'word': 'die Frau',
                'plural': 'die Frauen',
              },
            ],
          },
          'de/functions': {
            'language': 'de',
            'category': 'functions',
            'level': 'a1',
            'entries': [
              {
                'id': 'num_01',
                'word': 'null',
                'audio': {
                  'male': 'audio/de/functions/de_func_null_m.mp3',
                  'female': 'audio/de/functions/de_func_null_f.mp3',
                },
              },
            ],
          },
        });

    test('hasNounAudio / hasNounPluralAudio / hasExampleAudio', () async {
      final audio = AudioService(fileService: dicts());

      expect(await audio.hasNounAudio(langCode: 'de', id: 'people_01'),
          isTrue);
      expect(await audio.hasNounAudio(langCode: 'de', id: 'people_02'),
          isFalse);
      expect(await audio.hasNounAudio(langCode: 'de', id: 'unbekannt'),
          isFalse);
      expect(await audio.hasNounPluralAudio(langCode: 'de', id: 'people_01'),
          isTrue);
      expect(await audio.hasNounPluralAudio(langCode: 'de', id: 'people_02'),
          isFalse);
      expect(
          await audio.hasExampleAudio(
              langCode: 'de', category: 'nouns', id: 'people_01', index: 0),
          isTrue);
      expect(
          await audio.hasExampleAudio(
              langCode: 'de', category: 'nouns', id: 'people_01', index: 1),
          isTrue);
      // Index ausserhalb der Liste -> kein Audio.
      expect(
          await audio.hasExampleAudio(
              langCode: 'de', category: 'nouns', id: 'people_01', index: 2),
          isFalse);
    });

    test('hasFunctionAudio liest die Kategorie `functions`', () async {
      final audio = AudioService(fileService: dicts());

      expect(await audio.hasFunctionAudio(langCode: 'de', id: 'num_01'),
          isTrue);
      expect(await audio.hasFunctionAudio(langCode: 'de', id: 'num_02'),
          isFalse);
      // Nomen-ID in der Funktionswort-Kategorie -> kein Treffer.
      expect(await audio.hasFunctionAudio(langCode: 'de', id: 'people_01'),
          isFalse);
      // Unbekannte Sprache -> kein Audio.
      expect(await audio.hasFunctionAudio(langCode: 'en', id: 'num_01'),
          isFalse);
    });
  });
}

