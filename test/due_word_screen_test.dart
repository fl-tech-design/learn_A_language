import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/managers/data_state.dart';
import 'package:learn_a_language/managers/navigation_state.dart';
import 'package:learn_a_language/managers/user_state.dart';
import 'package:learn_a_language/managers/vocab_queries.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/screens/due_word_screen.dart';
import 'package:learn_a_language/theme/app_theme.dart';

import 'helpers/fakes.dart';

/// Fälliges Wort (status 'seen', Level > 0, Termin in der Vergangenheit).
VocabEntry _dueWord(String key, String word, String translation,
        {int level = 1}) =>
    VocabEntry(
      key: key,
      word: word,
      translation: translation,
      examples: const [],
      examplesNative: const [],
      level: level,
      status: 'seen',
      reviewDue: '2000-01-01',
    );

UserData _userData(String username, List<VocabEntry> words) => UserData(
      uName: username,
      mLang: 'de',
      progress: const {},
      learnedLanguages: const [],
      language: const {},
      vocab: {for (final w in words) w.key: w},
    );

/// Baut den DueWordScreen mit Fake-Providern auf.
Future<void> _pumpDueWordScreen(
  WidgetTester tester,
  List<VocabEntry> words,
) async {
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
  final vq = VocabQueriesImpl(userManager);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DataState>.value(value: dataState),
        ChangeNotifierProvider<NavigationState>.value(value: NavigationState()),
        // Gebraucht für die Sprachauflösung; der Screen pusht hier nichts.
        ChangeNotifierProvider<UserState>.value(
            value: UserState(
                userManager: userManager, vocabManager: FakeVocabManager())),
        Provider<VocabQueries>.value(value: vq),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('de'),
        home: DueWordScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Antwort-Anzeige (Text.rich) über den festen Key, da die Schriftgrösse
/// seit Ticket #111 dynamisch skaliert wird.
Text _answerWidget(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('due-answer')));

/// Liest den Klartext der Antwort-Anzeige und entfernt die geschützten
/// Leerzeichen (NBSP) der Wort-Verbindungen.
String _answerPlain(WidgetTester tester) {
  final text = _answerWidget(tester);
  return (text.textSpan?.toPlainText() ?? '').replaceAll('\u00A0', '');
}

/// True, sobald das Wort gelöst ist („Nächstes Wort"-Button sichtbar).
bool _isChecked(WidgetTester tester) =>
    find.text('Nächstes Wort').evaluate().isNotEmpty;

/// True, wenn aktuell ein Unterstrich in der Farbe [color] gerendert wird
/// (Positions-Hervorhebung der nächsten Eingabe).
bool _hasColoredUnderscore(WidgetTester tester, Color color) {
  final text = _answerWidget(tester);
  var found = false;
  text.textSpan?.visitChildren((span) {
    if (span is TextSpan && span.text == '_' && span.style?.color == color) {
      found = true;
    }
    return true;
  });
  return found;
}

Future<void> _typeLetters(WidgetTester tester, String letters) async {
  for (final c in letters.split('')) {
    await tester.enterText(find.byType(TextField), c);
    await tester.pump();
  }
}

void main() {
  testWidgets('Plural-Karte: Lemma als Vorderseite, Label "Grundform"',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('npl_home_01', 'die Wohnungen', 'die Wohnung'),
    ]);

    // Vorderseite/Hinweis ist das Lemma; die Übersetzung ist der Plural.
    expect(find.text('die Wohnung'), findsOneWidget);
    expect(find.text('Grundform'), findsOneWidget);
    expect(find.text('Übersetzung'), findsNothing);

    // Rueckseite = Plural (Buchstaben-Eingabe).
    await _typeLetters(tester, 'die Wohnungen');
    expect(_isChecked(tester), isTrue);
    expect(_answerPlain(tester).trim(), 'die Wohnungen');
  });

  testWidgets('Niveau wird in der Abfrage angezeigt', (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_3', 'he/she/it can', 'er/sie/es kann', level: 2),
    ]);

    expect(find.text('Level: 2'), findsOneWidget);
  });

  testWidgets('"/" wird automatisch ergänzt (he/she/it can)', (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_3', 'he/she/it can', 'er/sie/es kann', level: 2),
    ]);

    // Schon nach zwei Buchstaben ist der Schrägstrich automatisch da.
    await _typeLetters(tester, 'he');
    expect(_answerPlain(tester), startsWith('he/'));

    // Ohne je ein "/" einzutippen wird das ganze Wort gelöst.
    await _typeLetters(tester, 'sheit can');
    expect(_isChecked(tester), isTrue);
    expect(_answerPlain(tester).trim(), 'he/she/it can');
  });

  testWidgets('"(pl)" wird nicht abgefragt, nach Lösung aber angezeigt',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_4', 'you can (pl)', 'ihr könnt', level: 3),
    ]);

    // Beim Tippen: keine Klammern/Unterstriche für "(pl)".
    expect(_answerPlain(tester), isNot(contains('(')));
    expect(_answerPlain(tester), isNot(contains(')')));

    // Korrekt lösen, ohne "(pl)" einzutippen.
    await _typeLetters(tester, 'you can');
    expect(_isChecked(tester), isTrue);
    expect(find.text('Richtig!'), findsOneWidget);

    // Nach der Lösung ist das Original mit "(pl)" wieder sichtbar.
    expect(_answerPlain(tester).trim(), 'you can (pl)');
  });

  testWidgets('aktive Position wird farblich hervorgehoben', (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_1', 'you can', 'du kannst'),
    ]);

    final textSpan = _answerWidget(tester).textSpan!;

    bool foundActive = false;
    bool foundGrey = false;
    textSpan.visitChildren((span) {
      if (span is TextSpan && (span.text == '_')) {
        if (span.style?.color == AppTheme.colorPrimary) foundActive = true;
        if (span.style?.color == AppTheme.grey4) foundGrey = true;
      }
      return true;
    });
    expect(foundActive, isTrue, reason: 'nächste Position muss auffallen');
    expect(foundGrey, isTrue, reason: 'übrige Lücken müssen gedämpft sein');
  });

  testWidgets(
      'Leerstellen: Wortabstand statt Punkt-Platzhalter – Hervorhebung erst nach Space',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_1', 'can do', 'kann machen'),
    ]);

    // Kein "·"-Platzhalter – die Wortlücke ist von Anfang an als Abstand da.
    expect(_answerPlain(tester), isNot(contains('·')));
    expect(_answerPlain(tester).trim(), contains(' '));

    // Während die Leerstelle erwartet wird, leuchtet KEINE Position blau.
    await _typeLetters(tester, 'can');
    expect(_answerPlain(tester), isNot(contains('·')));
    expect(_hasColoredUnderscore(tester, AppTheme.colorPrimary), isFalse,
        reason: 'bei erwarteter Leerstelle keine blaue Positions-Hervorhebung');
    expect(_hasColoredUnderscore(tester, AppTheme.grey4), isTrue);

    // Nach der Leertaste ist der nächste Buchstabe (d) blau aktiv.
    await _typeLetters(tester, ' ');
    expect(_hasColoredUnderscore(tester, AppTheme.colorPrimary), isTrue,
        reason: 'nach Space muss der folgende Buchstabe hervorgehoben sein');

    // Rest tippen → Wort ist gelöst.
    await _typeLetters(tester, 'do');
    expect(_isChecked(tester), isTrue);
    expect(find.text('Richtig!'), findsOneWidget);
    expect(_answerPlain(tester).trim(), 'can do');
  });

  testWidgets('Querformat: Bodenleiste verschwindet bei offener Tastatur',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_3', 'he/she/it can', 'er/sie/es kann', level: 2),
    ]);

    // Ohne Tastatur: Bodenleiste sichtbar.
    expect(find.byIcon(Icons.settings), findsOneWidget);

    // Mit simulierter Tastatur: Bodenleiste ausgeblendet, Eingabe sichtbar.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.settings), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Feedback bleibt nach Lösung stehen (kein Reload bei Tastatur-Änderung)',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_1', 'you can', 'du kannst'),
      _dueWord('can_present_2', 'we can', 'wir können'),
    ]);

    // Bildschirmtastatur öffnen (via viewInsets simulieren).
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    // Wort korrekt lösen – Feedback + „Nächstes Wort“ erscheinen.
    await _typeLetters(tester, 'you can');
    expect(_isChecked(tester), isTrue);
    expect(find.text('Richtig!'), findsOneWidget);

    // Tastatur schließen → MediaQuery/viewInsets ändern sich. Das darf NICHT
    // zu einem Neu-Laden der Wortliste führen, sonst verschwindet das
    // Feedback, bevor der User es lesen konnte (Ticket #6 Bug 1).
    tester.view.viewInsets = const FakeViewPadding();
    await tester.pumpAndSettle();

    expect(_isChecked(tester), isTrue,
        reason: 'Screen darf nach Lösung nicht automatisch weiterwechseln');
    expect(find.text('Richtig!'), findsOneWidget);
    expect(find.text('Nächstes Wort'), findsOneWidget);
    expect(find.text('du kannst'), findsOneWidget);
  });

  testWidgets(
      'End-Screen nach letztem Wort: kein „Nächstes Wort“, Abschluss-Satz',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_1', 'you can', 'du kannst'),
      _dueWord('can_present_2', 'we can', 'wir können'),
    ]);

    // Erstes Wort lösen → „Nächstes Wort“ sichtbar.
    await _typeLetters(tester, 'you can');
    expect(_isChecked(tester), isTrue);
    expect(find.text('Nächstes Wort'), findsOneWidget);

    // Auf „Nächstes Wort“ tippen → zweites Wort.
    await tester.tap(find.text('Nächstes Wort'));
    await tester.pumpAndSettle();
    expect(find.text('wir können'), findsOneWidget);

    // Zweites (letztes) Wort lösen → „Nächstes Wort“ zuerst noch sichtbar.
    await _typeLetters(tester, 'we can');
    expect(_isChecked(tester), isTrue);

    // Auf „Nächstes Wort“ tippen → End-Screen: Button weg, Abschluss-Satz da.
    await tester.tap(find.text('Nächstes Wort'));
    await tester.pumpAndSettle();

    expect(find.text('Nächstes Wort'), findsNothing,
        reason: 'Button muss nach Abschluss aller Wörter verschwinden');
    expect(find.text('Super! Du hast es für heute geschafft.'), findsOneWidget,
        reason: 'End-Screen zeigt den Abschluss-Satz');
    expect(find.text('Keine fälligen Wörter!'), findsNothing);
    // Der End-Screen ist wirklich leer: kein „Übersetzung:“-Label, kein
    // Level-Text, kein Feedback – nur Abschluss-Satz und Zurück-Button.
    expect(find.text('Übersetzung:'), findsNothing,
        reason: 'End-Screen darf kein Antwort-Label mehr zeigen');
    expect(find.textContaining('Level:'), findsNothing,
        reason: 'End-Screen darf kein Level mehr zeigen');
    expect(find.text('Richtig!'), findsNothing);
    expect(find.text('Falsch!'), findsNothing);
    // Zurück ist über die AppNavBar (Icon, nicht mehr Text-Button) erreichbar.
    expect(find.byIcon(Icons.arrow_back), findsOneWidget,
        reason: 'End-Screen hält den Zurück-Icon in der AppNavBar');
  });

  testWidgets('geschütztes Leerzeichen (NBSP) zählt als Leerstelle',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_1', 'can do', 'kann machen'),
    ]);

    await _typeLetters(tester, 'can');
    // NBSP statt normaler Leertaste: Leerstelle einfügen, kein „Falsch!“.
    await _typeLetters(tester, '\u00A0');
    expect(find.text('Falsch!'), findsNothing);
    expect(_answerPlain(tester), isNot(contains('·')));
    expect(_answerPlain(tester).trim(), contains(' '));

    await _typeLetters(tester, 'do');
    expect(_isChecked(tester), isTrue);
    expect(find.text('Richtig!'), findsOneWidget);
    expect(_answerPlain(tester).trim(), 'can do');
  });

  testWidgets('Leerstelle wird ohne Space-Taste automatisch ergänzt',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_3', 'you can', 'du kannst'),
    ]);

    // Fließend getippt (ohne Space-Taste): Die App ergänzt die Leerstelle,
    // damit das Prüfwort nicht „an einem Stück“ geschrieben wird.
    await _typeLetters(tester, 'youcan');
    expect(_isChecked(tester), isTrue);
    expect(find.text('Richtig!'), findsOneWidget);
    expect(_answerPlain(tester).trim(), 'you can');
  });

  testWidgets(
      'Querformat (Phone): kompakte Abstände – Übersetzung und Eingabe sichtbar',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_3', 'he/she/it can', 'er/sie/es kann', level: 2),
    ]);

    expect(tester.takeException(), isNull);

    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;

    // Gesuchtes Wort (Übersetzung) und Eingabefeld liegen im selben Viewport
    // und müssen ohne Scrollen beide sichtbar sein.
    final translation = tester.getRect(find.text('er/sie/es kann'));
    final input = tester.getRect(find.byType(TextField));
    expect(translation.top, greaterThanOrEqualTo(0));
    expect(translation.bottom, lessThan(screenHeight));
    expect(input.top, greaterThanOrEqualTo(0));
    expect(input.bottom, lessThan(screenHeight));
  });
  testWidgets(
      'Querformat: Fokus/Tippen verschiebt die Ansicht nicht (oben fixiert)',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // Bildschirmtastatur offen simulieren.
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    addTearDown(tester.view.resetViewInsets);

    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_3', 'he/she/it can', 'er/sie/es kann', level: 2),
    ]);
    await tester.pumpAndSettle();

    final before = tester.getRect(find.text('er/sie/es kann'));
    // Erster Buchstabe: Das versteckte Eingabefeld erhält Fokus – der
    // ScrollView darf dadurch NICHT nach unten springen.
    await _typeLetters(tester, 'h');
    await tester.pumpAndSettle();
    final after = tester.getRect(find.text('er/sie/es kann'));

    expect(after.top, greaterThanOrEqualTo(0),
        reason: 'Übersetzung muss nach dem Tippen sichtbar bleiben');
    expect((after.top - before.top).abs(), lessThan(1.0),
        reason: 'Ansicht darf beim Tippen nicht verrutschen');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'kein Leerzeichen zwischen gelösten Buchstaben – fertiges Wort „an einem Stück" (Ticket #86)',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('hallo_1', 'hallo', 'hallo-de'),
    ]);

    // Wort vollständig lösen.
    await _typeLetters(tester, 'hallo');
    expect(_isChecked(tester), isTrue);

    // Plaintext OHNE NBSP-Entfernung: Gelöste Buchstaben dürfen nicht durch
    // geschützte Leerzeichen getrennt sein (kein „h a l l o").
    final plain = _answerWidget(tester).textSpan?.toPlainText() ?? '';
    expect(plain, 'hallo',
        reason: 'zwischen gelösten Buchstaben darf kein Leerzeichen stehen');
  });

  testWidgets(
      'falscher Buchstabe: getipptes Fehlzeichen rot, Lösung darunter (Ticket #111)',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_1', 'you can', 'du kannst'),
    ]);

    // Bis kurz vor den Fehler tippen („you c"), dann falsches „x" statt „a".
    await _typeLetters(tester, 'you c');
    await _typeLetters(tester, 'x');
    await tester.pumpAndSettle();

    // Das Wort wird NICHT mehr automatisch aufgedeckt: Der getippte Präfix
    // und das falsche Zeichen bleiben stehen, der Rest sind Platzhalter.
    expect(_answerPlain(tester).trim(), 'you cx_');
    expect(_answerPlain(tester), isNot(contains('you can')),
        reason: 'das Lösungswort darf nicht im Antwortfeld erscheinen');

    // Das falsche Zeichen ist rot markiert.
    var redChar = false;
    _answerWidget(tester).textSpan?.visitChildren((span) {
      if (span is TextSpan &&
          span.text == 'x' &&
          span.style?.color == AppTheme.red2) {
        redChar = true;
      }
      return true;
    });
    expect(redChar, isTrue, reason: 'Fehlzeichen muss rot sein');

    // Darunter: Standard-Feedback und die richtige Lösung.
    expect(find.text('Falsch!'), findsOneWidget);
    expect(find.text('Richtig wäre: you can'), findsOneWidget);
    expect(find.text('Nächstes Wort'), findsOneWidget);
  });

  testWidgets(
      'Level steht ganz oben, Wort-Schrift nutzt die Breite (Ticket #111)',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_3', 'he/she/it can', 'er/sie/es kann', level: 2),
    ]);

    final level = tester.getRect(find.byKey(const Key('due-level')));
    final prompt = tester.getRect(find.byKey(const Key('due-prompt')));
    expect(level.bottom, lessThanOrEqualTo(prompt.top),
        reason: 'Level muss über dem abgefragten Wort stehen');

    // Kurzes Wort: die Schrift wird über die alte Grösse (32) hinaus skaliert,
    // bleibt aber unter der Obergrenze (56).
    final promptText = tester.widget<Text>(find.byKey(const Key('due-prompt')));
    final size = promptText.style?.fontSize ?? 0;
    expect(size, greaterThan(32.0));
    expect(size, lessThanOrEqualTo(56.0));
  });

  testWidgets('langes Einzelwort wird nicht umgebrochen (Ticket #111)',
      (tester) async {
    const longWord = 'Donaudampfschifffahrtsgesellschaft';
    await _pumpDueWordScreen(tester, [
      _dueWord('long_1', 'short', longWord),
    ]);

    final rect = tester.getRect(find.byKey(const Key('due-prompt')));
    final promptText = tester.widget<Text>(find.byKey(const Key('due-prompt')));
    final size = promptText.style?.fontSize ?? 0;

    // Ein einzelnes langes Wort bleibt in einer Zeile und innerhalb des
    // Aussenrands (20 px beidseitig bei 800 px Testbreite).
    expect(rect.height, lessThan(size * 1.6),
        reason: 'Einzelwort darf nicht auf zwei Zeilen rutschen');
    expect(rect.width, lessThanOrEqualTo(760.0));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Wortlücke doppelt so breit wie die Lücke zwischen Unterstrichen (Ticket #111)',
      (tester) async {
    await _pumpDueWordScreen(tester, [
      _dueWord('can_present_1', 'can do', 'kann machen'),
    ]);

    final answer = _answerWidget(tester);
    final style = answer.style!;

    // Lücke zwischen zwei Unterstrichen = Breite des NBSP-Glyphs.
    double advance(String ch) {
      final painter = TextPainter(
          text: TextSpan(text: ch, style: style.copyWith(letterSpacing: 0)),
          textDirection: TextDirection.ltr)
        ..layout();
      return painter.width;
    }

    final letterGap = advance('\u00A0');
    var wordGap = -1.0;
    answer.textSpan?.visitChildren((span) {
      if (span is TextSpan &&
          span.text == ' ' &&
          (span.style?.letterSpacing ?? 0) > 0) {
        wordGap = advance(' ') + (span.style?.letterSpacing ?? 0);
      }
      return true;
    });

    expect(letterGap, greaterThan(0));
    expect(wordGap, closeTo(letterGap * 2, letterGap * 0.1),
        reason: 'Wortlücke muss doppelt so breit sein wie die Buchstabenlücke');
  });

  group('Mehrdeutige Karten (Ticket #164)', () {
    test('buildAcceptedAnswers gruppiert nach Abfrage und Kartenart', () {
      VocabEntry w(String key, String word, String translation) => VocabEntry(
            key: key,
            word: word,
            translation: translation,
            examples: const [],
            examplesNative: const [],
          );

      final map = buildAcceptedAnswers([
        w('to_read_present_0', 'ich lese', 'I read'),
        w('to_read_past_0', 'ich las', 'I read'),
        w('func_prep_02', 'an', 'on'),
        w('func_prep_03', 'auf', 'on'),
        // Plural-Karte mit derselben Übersetzung wie eine Nomen-Karte bleibt
        // getrennt (eigene Kartenart).
        w('noun_people_01', 'die Wohnung', 'die Wohnung'),
        w('npl_home_01', 'die Wohnungen', 'die Wohnung'),
        // Leere Übersetzung → keine Alternativen.
        w('noun_people_02', 'das Haus', ''),
      ]);

      expect(map['to_read_present_0'], ['ich lese', 'ich las']);
      expect(map['to_read_past_0'], ['ich las', 'ich lese']);
      expect(map['func_prep_02'], ['an', 'auf']);
      expect(map['noun_people_01'], ['die Wohnung']);
      expect(map['npl_home_01'], ['die Wohnungen']);
      expect(map['noun_people_02'], ['das Haus']);
    });

    testWidgets('alternative Lösung wird akzeptiert und die Anzeige folgt',
        (tester) async {
      final due = _dueWord('to_read_present_0', 'ich lese', 'I read');
      final other = VocabEntry(
        key: 'to_read_past_0',
        word: 'ich las',
        translation: 'I read',
        examples: const [],
        examplesNative: const [],
        level: 2,
        status: 'seen',
        reviewDue: '2999-01-01',
      );
      await _pumpDueWordScreen(tester, [due, other]);

      // Abgefragt wird „I read“; beide Lösungen sind gültig.
      expect(find.text('I read'), findsOneWidget);

      // Nach „ich l“ passen beide Kandidaten → Anzeige nutzt den ersten
      // („ich lese“, 8 Zeichen).
      await _typeLetters(tester, 'ich l');
      expect(_answerPlain(tester).trim(), 'ich l___');

      // Mit „a“ passt nur noch „ich las“ → die Anzeige wechselt auf 7 Zeichen.
      await _typeLetters(tester, 'a');
      expect(_answerPlain(tester).trim(), 'ich la_');

      // Der Rest der alternativen Lösung löst die Karte.
      await _typeLetters(tester, 's');
      await tester.pumpAndSettle();
      expect(_isChecked(tester), isTrue);
      expect(find.text('Richtig!'), findsOneWidget);
      expect(find.text('Falsch!'), findsNothing);
    });

    testWidgets('keine der Lösungen → weiterhin falsch', (tester) async {
      final due = _dueWord('to_read_present_0', 'ich lese', 'I read');
      final other = VocabEntry(
        key: 'to_read_past_0',
        word: 'ich las',
        translation: 'I read',
        examples: const [],
        examplesNative: const [],
        level: 2,
        status: 'seen',
        reviewDue: '2999-01-01',
      );
      await _pumpDueWordScreen(tester, [due, other]);

      await _typeLetters(tester, 'ich lx');
      await tester.pumpAndSettle();

      expect(_isChecked(tester), isTrue);
      expect(find.text('Falsch!'), findsOneWidget);
    });
  });
}
