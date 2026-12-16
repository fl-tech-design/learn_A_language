import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/models/grammar_models.dart';
import 'package:learn_a_language/screens/grammar_detail_screen.dart';

import 'helpers/fakes.dart';

/// Start-Home, das nach Tipp auf „OPEN“ `/grammardetail` mit dem Block öffnet.
class _Launcher extends StatelessWidget {
  final GrammarBlock block;

  const _Launcher({required this.block});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context)
              .pushNamed('/grammardetail', arguments: block),
          child: const Text('OPEN'),
        ),
      ),
    );
  }
}

/// Schema-2.0.0-Block mit `ui_languages: [de, en]` und l1/l2-Beispielen.
GrammarBlock _bilingualBlock() => GrammarBlock.fromJson({
      'id': 'ss_1',
      'level': 'A1',
      'category': 'sentence_structure',
      'order': 1,
      'title': {'de': 'Satzbau', 'en': 'Sentence structure'},
      'summary': {'de': 'Zusammenfassung', 'en': 'Summary'},
      'explanation': {
        'de': 'Erklärung: Verb an zweiter Stelle.',
        'en': 'Explanation: verb in second position.',
      },
      'examples': [
        {
          'l1': 'Ich lerne jeden Tag Englisch.',
          'l2': 'I learn English every day.',
          'hint': {
            'de': 'Zeitangabe am Ende',
            'en': 'time expression at the end',
          },
        },
        {
          'l1': 'Ich mag Tee.',
          'l2': 'I like tea.',
        },
      ],
    });

/// Schema-2.0.0-Block wie `grammar_a1_de_es.json` (`ui_languages: [de]`).
GrammarBlock _deOnlyBlock() => GrammarBlock.fromJson({
      'id': 'se_1',
      'level': 'A1',
      'category': 'ser_estar_hay',
      'order': 1,
      'title': {'de': 'Ser, estar, hay'},
      'summary': {'de': 'Die drei Verben für «sein» und «es gibt».'},
      'explanation': {'de': 'Ser für Wesen, estar für Zustand, hay für Existenz.'},
      'examples': [
        {
          'l1': 'Es gibt einen Supermarkt in der Nähe.',
          'l2': 'Hay un supermercado cerca.',
          'hint': {'de': 'hay + unbestimmter Artikel'},
        },
      ],
    });

/// Baut den GrammarDetailScreen mit Fake-UserState auf ([mLang] = Muttersprache).
Future<void> _pumpDetail(
  WidgetTester tester,
  GrammarBlock block, {
  String mLang = 'de',
  String locale = 'de',
}) async {
  final userManager = FakeUserManager();
  userManager.seed(
    'alice',
    UserData(
      uName: 'alice',
      mLang: mLang,
      progress: const {},
      learnedLanguages: const [],
      language: const {},
    ),
  );
  final userState = UserState(
    userManager: userManager,
    vocabManager: FakeVocabManager(),
  );
  await userState.login('alice');

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<UserState>.value(value: userState),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(locale),
        routes: {
          '/grammardetail': (_) => const GrammarDetailScreen(),
          '/settings': (_) => const Scaffold(body: SizedBox.shrink()),
        },
        home: _Launcher(block: block),
      ),
    ),
  );

  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
}

/// Ticket #145: Grammatik-Details zeigen l1 und l2 (Schema 2.0.0), den Hint
/// in der UI-Sprache und fallen bei de-only-Dateien auf Deutsch zurück.
void main() {
  testWidgets('mLang=de: beide Sätze in einer Zeile, Hint darunter',
      (tester) async {
    await _pumpDetail(tester, _bilingualBlock());

    expect(find.text('Satzbau'), findsOneWidget);
    expect(find.text('Erklärung: Verb an zweiter Stelle.'), findsOneWidget);
    expect(
      find.text('Ich lerne jeden Tag Englisch.  →  I learn English every day.'),
      findsOneWidget,
    );
    expect(find.text('Zeitangabe am Ende'), findsOneWidget);
    // Zweites Beispiel ohne Hint: nur die Satzzeile, keine leere Hint-Zeile.
    expect(find.text('Ich mag Tee.  →  I like tea.'), findsOneWidget);
  });

  testWidgets('mLang=en: gleiche Anzeige mit englischem Hint', (tester) async {
    await _pumpDetail(tester, _bilingualBlock(), mLang: 'en', locale: 'en');

    expect(find.text('Sentence structure'), findsOneWidget);
    expect(find.text('Explanation: verb in second position.'), findsOneWidget);
    expect(
      find.text('Ich lerne jeden Tag Englisch.  →  I learn English every day.'),
      findsOneWidget,
    );
    expect(find.text('time expression at the end'), findsOneWidget);
    expect(find.text('Zeitangabe am Ende'), findsNothing);
  });

  testWidgets('mLang=en auf de-only-Datei: Fallback zeigt deutsche Inhalte',
      (tester) async {
    await _pumpDetail(tester, _deOnlyBlock(), mLang: 'en', locale: 'en');

    // Kein roher Block-Id-Titel, keine leeren Sektionen.
    expect(find.text('Ser, estar, hay'), findsOneWidget);
    expect(find.text('se_1'), findsOneWidget); // Info-Chip (wie bisher)
    expect(find.text('Ser für Wesen, estar für Zustand, hay für Existenz.'),
        findsOneWidget);
    expect(
      find.text(
          'Es gibt einen Supermarkt in der Nähe.  →  Hay un supermercado cerca.'),
      findsOneWidget,
    );
    expect(find.text('hay + unbestimmter Artikel'), findsOneWidget);
  });

  testWidgets('mLang=de auf de-only-Datei: alles normal', (tester) async {
    await _pumpDetail(tester, _deOnlyBlock());

    expect(find.text('Ser, estar, hay'), findsOneWidget);
    expect(find.text('Ser für Wesen, estar für Zustand, hay für Existenz.'),
        findsOneWidget);
    expect(find.text('hay + unbestimmter Artikel'), findsOneWidget);
  });
}
