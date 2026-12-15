import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/screens/dialogue_screen.dart';
import 'package:learn_a_language/services/audio_service.dart';
import 'package:learn_a_language/services/dialogue_service.dart';

import 'helpers/fakes.dart';

/// Start-Home, das nach Tipp auf „OPEN“ `/dialogue` öffnet.
class _Launcher extends StatelessWidget {
  final Object? arguments;

  const _Launcher({this.arguments});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context)
              .pushNamed('/dialogue', arguments: arguments),
          child: const Text('OPEN'),
        ),
      ),
    );
  }
}

Map<String, dynamic> _document() => {
      'language': 'de',
      'category': 'dialogues',
      'level': 'a1',
      'entries': [
        {
          'id': 'greet_01',
          'group': 'greetings',
          'title': 'Informelle Begrüßung',
          'turns': [
            {
              'speaker': 'A',
              'text': 'Hallo, wie geht\'s?',
              'audio': 'audio/de/dialogues/de_dialogue_greet_01_turn1_m.mp3',
            },
            {
              'speaker': 'B',
              'text': 'Gut, danke. Und dir?',
              'audio': 'audio/de/dialogues/de_dialogue_greet_01_turn2_f.mp3',
            },
          ],
          'note': 'du-Form unter Freunden.',
        },
        {
          'id': 'shop_01',
          'group': 'shopping',
          'title': 'Im Laden',
          'turns': [
            {'speaker': 'A', 'text': 'Was kostet das?', 'audio': ''},
          ],
        },
      ],
    };

/// Baut den DialogueScreen mit Fake-Providern auf.
Future<FakeAudioService> _pumpDialogue(
  WidgetTester tester, {
  Map<String, dynamic>? data,
  String? arguments,
}) async {
  final fakeFile = FakeFileService(store: {
    'language_dict/de_dialogues/de_dialogues_a1.json': data ?? _document(),
  });
  final nav = NavigationState()
    ..setActiveCourse(const LanguageCourse(
      id: 'de_verben_a1',
      languageCode: 'de',
      languageName: 'Deutsch',
      level: 'A1',
      category: 'Verben',
      flagAsset: 'assets/images/flag_germany.png',
    ));
  final audio = FakeAudioService();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<NavigationState>.value(value: nav),
        ChangeNotifierProvider<UserState>.value(
          value: UserState(
              userManager: FakeUserManager(), vocabManager: FakeVocabManager()),
        ),
        Provider<DialogueService>.value(
            value: DialogueServiceImpl(fakeFile)),
        Provider<AudioService>.value(value: audio),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        navigatorObservers: [routeObserver],
        routes: {
          '/dialogue': (_) => const DialogueScreen(),
          '/settings': (_) => const Scaffold(body: SizedBox.shrink()),
        },
        home: _Launcher(arguments: arguments),
      ),
    ),
  );

  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
  return audio;
}

/// Ticket #134 (Teil A): Dialog-Ansicht mit Fake-Providern.
void main() {
  testWidgets('Liste zeigt Dialog-Titel und CEFR-Stufe', (tester) async {
    await _pumpDialogue(tester, arguments: 'A1');

    expect(find.text('Informelle Begrüßung'), findsOneWidget);
    expect(find.text('Im Laden'), findsOneWidget);
    expect(find.text('A1'), findsNWidgets(2));
  });

  testWidgets('Detail zeigt Beiträge, Sprecher und Hinweis', (tester) async {
    await _pumpDialogue(tester, arguments: 'A1');

    await tester.tap(find.text('Informelle Begrüßung'));
    await tester.pumpAndSettle();

    expect(find.text('Hallo, wie geht\'s?'), findsOneWidget);
    expect(find.text('Gut, danke. Und dir?'), findsOneWidget);
    expect(find.text('du-Form unter Freunden.'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('Turn-Audio wird über den AudioService abgespielt',
      (tester) async {
    final audio = await _pumpDialogue(tester, arguments: 'A1');

    await tester.tap(find.text('Informelle Begrüßung'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.volume_up).first);
    await tester.pump();

    expect(audio.calls,
        contains('path:audio/de/dialogues/de_dialogue_greet_01_turn1_m.mp3:'
            '${AudioService.normalTempo}'));
  });

  testWidgets('Eintrag ohne Audio hat keinen Wiedergabe-Button',
      (tester) async {
    await _pumpDialogue(tester, arguments: 'A1');

    await tester.tap(find.text('Im Laden'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsNothing);
  });

  testWidgets('leeres Paket zeigt Hinweis statt Fehler', (tester) async {
    await _pumpDialogue(tester, data: const {}, arguments: 'A1');

    expect(
        find.text('Keine Dialoge vorhanden. Prüfe, ob das Sprachpaket '
            'installiert und aktuell ist.'),
        findsOneWidget);
  });
}
