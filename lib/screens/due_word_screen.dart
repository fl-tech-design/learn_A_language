import '../routes.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../managers/data_state.dart';
import '../managers/navigation_state.dart';
import '../managers/user_state.dart';
import '../managers/vocab_queries.dart';
import '../models/app_models.dart';
import '../models/vocab_key.dart';
import '../widgets/app_widgets.dart';
import '../l10n/app_localizations.dart';

/// Ticket #164: Je Karten-Key die Liste ALLER gültigen Antworten (Rohform, die
/// eigene zuerst). Als „dieselbe Frage“ gilt dieselbe Übersetzung innerhalb
/// derselben Kartenart; so bleiben z. B. Plural-Karten (`npl_…`) von den
/// Nomen-Karten (`noun_…`) getrennt. Karten ohne Übersetzung erhalten keine
/// Alternativen.
Map<String, List<String>> buildAcceptedAnswers(List<VocabEntry> all) {
  final groups = <String, List<VocabEntry>>{};
  final result = <String, List<String>>{};
  for (final w in all) {
    final question = w.translation.trim().toLowerCase();
    if (question.isEmpty) {
      result[w.key] = <String>[w.word];
      continue;
    }
    groups
        .putIfAbsent('${_answerKind(w.key)}|$question', () => <VocabEntry>[])
        .add(w);
  }
  groups.forEach((_, list) {
    for (final w in list) {
      final raw = <String>[w.word];
      for (final other in list) {
        if (other.key == w.key) continue;
        if (!raw.contains(other.word)) raw.add(other.word);
      }
      result[w.key] = raw;
    }
  });
  return result;
}

/// Kartenart aus dem Vocab-Key – nur Karten derselben Art teilen Lösungen.
String _answerKind(String key) {
  if (key.startsWith('npl_')) return 'npl';
  if (key.startsWith('noun_')) return 'noun';
  if (key.startsWith('adj_')) return 'adj';
  if (key.startsWith('func_')) return 'func';
  return 'verb';
}

/// Due word review screen – 1:1 from duewordpage.py/kv.
class DueWordScreen extends StatefulWidget {
  const DueWordScreen({super.key});
  @override
  State<DueWordScreen> createState() => _DueWordScreenState();
}

class _DueWordScreenState extends State<DueWordScreen> {
  List<VocabEntry> _words = [];
  int _index = 0;
  bool _checked = false;
  String _userInput = '';
  final _inputCtrl = TextEditingController();
  final _focusNode = FocusNode();
  final _scrollCtrl = ScrollController();
  String _feedback = '';
  Color _feedbackColor = AppTheme.green2;
  String _correctDisplay = '';
  String _lang = 'de';

  /// Ticket #164: Je Karten-Key alle gültigen Antworten (Rohform, die eigene
  /// zuerst). Grundlage sind alle Karten derselben Kurssprache: Karten mit
  /// gleicher Abfrage (Übersetzung) und gleicher Kartenart teilen sich ihre
  /// Lösungen – z. B. „I read“ → „ich lese“ und „ich las“.
  Map<String, List<String>> _acceptedAnswers = const {};

  /// Ticket #111: Position des falsch getippten Zeichens innerhalb der
  /// Antwort (Index in die bereinigte Antwort) oder -1, solange kein Fehler
  /// passiert ist. Das Zeichen selbst steht in `_userInput`.
  int _wrongPos = -1;

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _inputCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Die fälligen Wörter werden exakt EINMAL beim Öffnen des Screens
    // geladen. Ein erneutes Laden wäre gefährlich: Sobald sich MediaQuery
    // ändert (Bildschirmtastatur öffnen/schließen, Orientierungswechsel),
    // würde didChangeDependencies feuern und die Liste neu laden – das gerade
    // beantwortete Wort ist dann nicht mehr „fällig“ und das Feedback der
    // Lösung/des Fehlers sofort überschrieben (→ Screen springt weiter).
    _loadWords();
  }

  Future<void> _loadWords() async {
    final uname = context.read<DataState>().appData.loggedUName;
    if (uname.isEmpty) return;
    final vq = context.read<VocabQueries>();
    final navState = context.read<NavigationState>();
    final lang = navState.resolveActiveLang(context.read<UserState>().userData);
    _lang = lang;
    final cat = wordCategoryById(navState.selectedCategoryId);
    final words = cat != null
        ? await vq.getGroupDueWords(uname, cat, langCode: lang)
        : await vq.getDueWords(uname, langCode: lang);
    // Ticket #164: alle Karten derselben Kurssprache laden, damit mehrdeutige
    // Abfragen (gleiche Übersetzung, mehrere Lösungen) erkannt werden.
    final all = await vq.getAllWords(uname, langCode: lang);
    final accepted = buildAcceptedAnswers(all);
    if (mounted) {
      setState(() {
        _words = words;
        _acceptedAnswers = accepted;
        _index = 0;
        _checked = false;
        _userInput = '';
        _feedback = '';
        _correctDisplay = '';
        _wrongPos = -1;
        _inputCtrl.clear();
      });
    }
  }

  /// Akzeptierte Antworten (Rohform) der Karte; ohne Eintrag die eigene.
  List<String> _acceptedFor(VocabEntry word) =>
      _acceptedAnswers[word.key] ?? <String>[word.word];

  /// Ein Eingabe-Schritt gegen EINE bereinigte Kandidaten-Antwort.
  ///
  /// Rückgabe: die neue Eingabe und ob die Antwort damit vollständig ist;
  /// `null`, wenn [char] nicht passt. Leerstellen dürfen wie bisher direkt
  /// getippt oder durch den Folgebuchstaben automatisch ergänzt werden,
  /// `/`-Separatoren werden automatisch eingefügt.
  static ({String newInput, bool complete})? _stepFor(
      String answer, String userInput, String char) {
    final nextPos = userInput.length;
    if (nextPos >= answer.length) return null;
    final expectedChar = answer[nextPos];

    if (expectedChar == ' ') {
      if (char == ' ') {
        return (newInput: '$userInput ', complete: false);
      }
      if (nextPos + 1 < answer.length &&
          char.toLowerCase() == answer[nextPos + 1].toLowerCase()) {
        return (newInput: '$userInput $char', complete: false);
      }
      return null;
    }

    if (char.toLowerCase() != expectedChar.toLowerCase()) return null;

    // Correct letter at this position. Separatoren wie "/" (z. B. in
    // "he/she/it") werden von der App automatisch ergänzt, damit sie auf dem
    // Handy nicht extra eingegeben werden müssen.
    var newInput = userInput + expectedChar;
    while (newInput.length < answer.length && answer[newInput.length] == '/') {
      newInput += '/';
    }
    return (newInput: newInput, complete: newInput.length >= answer.length);
  }

  /// true, wenn [userInput] ein Präfix von [answer] ist (ohne Gross/Klein).
  static bool _isPrefixFor(String answer, String userInput) =>
      userInput.length <= answer.length &&
      answer.toLowerCase().startsWith(userInput.toLowerCase());

  /// Antwort, welche die Anzeige formatiert: bei mehrdeutigen Karten der erste
  /// Kandidat, der noch zur Eingabe passt; nach dem Erfolg die gelöste Form,
  /// nach einem Fehler die Kartenantwort (Fehlzeichen bleibt sichtbar).
  String _displayAnswer(VocabEntry word) {
    if (_checked) {
      return _wrongPos >= 0 ? _stripParenthetical(word.word) : word.word;
    }
    for (final raw in _acceptedFor(word)) {
      final clean = _stripParenthetical(raw);
      if (_isPrefixFor(clean, _userInput)) return clean;
    }
    return _stripParenthetical(word.word);
  }

  /// Baut die Antwort-Anzeige als RichText auf.
  ///
  /// [word] ist während des Tippens die bereinigte Antwort (ohne Klammerzusatz
  /// wie „(pl)"), nach korrekter Lösung das Original inkl. Klammerzusatz.
  /// Zeichen innerhalb eines Wortes werden mit geschütztem Leerzeichen (NBSP)
  /// verbunden, damit Zeilenumbrüche Wörter nicht auseinanderreißen; die
  /// nächste freie Position wird hervorgehoben.
  ///
  /// [revealAll] deckt das ganze Wort auf (nur nach korrekter Lösung). Nach
  /// einem Fehler bleibt das Wort verdeckt: Der getippte Präfix ist sichtbar,
  /// das falsche Zeichen rot, die restlichen Positionen bleiben gedämpfte
  /// Platzhalter (Ticket #111).
  ///
  /// [wordGap] ist der Zusatzabstand einer Leerstelle in Pixeln. Er wird so
  /// berechnet, dass die Wortlücke doppelt so breit ist wie die Lücke zwischen
  /// zwei Unterstrichen (Folgekorrektur zu Ticket #111).
  TextSpan _buildAnswerSpans(String word, String userInput,
      {required bool highlightNext,
      required bool revealAll,
      required double wordGap}) {
    final spans = <InlineSpan>[];
    final nextPos = highlightNext ? _nextInputPos(word, userInput) : -1;
    final spaceStyle = TextStyle(color: Colors.white, letterSpacing: wordGap);

    for (var i = 0; i < word.length; i++) {
      final ch = word[i];
      final isTyped = i < userInput.length;
      final isActive = i == nextPos;
      final showLetter = isTyped || revealAll;

      if (ch == ' ') {
        if (i == _wrongPos) {
          // Fehlzeichen an einer erwarteten Leerstelle: rot zeigen und den
          // Wortabstand beibehalten, damit die Platzhalter nicht ankleben.
          spans.add(TextSpan(
              text: userInput[i],
              style: const TextStyle(color: AppTheme.red2)));
          spans.add(TextSpan(text: ' ', style: spaceStyle));
          continue;
        }
        // Leerstellen sind kein Platzhalter: Sie werden als Wortabstand
        // dargestellt. Das zusätzliche letterSpacing (Breite einer Leerstelle)
        // verdoppelt die Wortlücke gegenüber der Lücke zwischen zwei
        // Unterstrichen. Gilt für getippte und ungetippte Leerstellen
        // gleichermaßen.
        spans.add(TextSpan(text: ' ', style: spaceStyle));
        continue;
      }

      String displayChar;
      Color color;
      if (isTyped && i == _wrongPos) {
        // Ticket #111: falsch getipptes Zeichen rot, statt es zu verschlucken.
        displayChar = userInput[i];
        color = AppTheme.red2;
      } else if (showLetter) {
        displayChar = ch;
        color = Colors.white;
      } else if (isActive) {
        displayChar = '_';
        color = AppTheme.colorPrimary;
      } else {
        displayChar = '_';
        color = AppTheme.grey4;
      }
      spans.add(TextSpan(text: displayChar, style: TextStyle(color: color)));

      // Innerhalb eines Wortes geschützte Leerzeichen (NBSP) statt normaler
      // Leerzeichen: Der Zeilenumbruch erfolgt nur zwischen echten Wörtern.
      //
      // Zwischen zwei bereits gelösten (als Buchstabe dargestellten)
      // Positionen wird KEIN Leerzeichen eingefügt, damit ein fertiges Wort
      // wie „Hallo" und nicht „H a l l o" erscheint (Ticket #86). In allen
      // anderen Fällen (ungelöste Slots bzw. Übergang Präfix → Slot) bleibt
      // genau ein Leerzeichen, damit die Anzahl fehlender Buchstaben sichtbar
      // bleibt.
      final thisIsLetter = showLetter || i == _wrongPos;
      final nextIsLetter = ((i + 1) < userInput.length) || revealAll;
      if (i < word.length - 1 &&
          word[i + 1] != ' ' &&
          !(thisIsLetter && nextIsLetter)) {
        spans.add(const TextSpan(text: '\u00A0'));
      }
    }
    return TextSpan(children: spans);
  }

  /// Liefert die nächste vom User einzugebende Position. Vom System
  /// automatisch ergänzte Separatoren („/") werden übersprungen. Muss als
  /// Nächstes eine Leerstelle getippt werden, liefert die Methode -1: Dann
  /// leuchtet keine Position blau – die Orientierung kommt aus dem sichtbaren
  /// Wortabstand. Sobald die Leerstelle eingegeben wurde, wird der
  /// darauffolgende Buchstabe hervorgehoben.
  int _nextInputPos(String word, String userInput) {
    for (var i = userInput.length; i < word.length; i++) {
      final ch = word[i];
      if (ch == '/') continue;
      if (ch == ' ') return -1;
      return i;
    }
    return word.length;
  }

  /// Strips parenthetical notes like (pl), (sg) for comparison.
  String _stripParenthetical(String s) {
    return s.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
  }

  /// Normalisiert Unicode-Leerzeichen auf ein normales Leerzeichen. Manche
  /// Tastaturen/IMEs senden statt U+0020 z. B. das geschützte Leerzeichen
  /// (U+00A0), schmales geschütztes Leerzeichen (U+202F), Leerzeichen mit
  /// Fixbreite (U+2007) oder ideografisches Leerzeichen (U+3000). Ohne
  /// Normalisierung würde die Space-Eingabe fälschlich als „Falsch!“ gewertet
  /// und keine Leerstelle ins Prüfwort eingefügt.
  static String _normalizeSpace(String c) {
    if (c == '\u00A0' || c == '\u202F' || c == '\u2007' || c == '\u3000') {
      return ' ';
    }
    return c;
  }

  Future<void> _onCharInput(String text) async {
    final l10n = AppLocalizations.of(context);
    if (text.isEmpty || _checked) return;
    final char = _normalizeSpace(text[text.length - 1]);
    if (_words.isEmpty || _index >= _words.length) return;

    final word = _words[_index];
    // Ticket #164: Es können mehrere Antworten gültig sein. Der Schritt wird
    // gegen alle Kandidaten geprüft; der erste passende bestimmt die Eingabe,
    // ein vollständig passender Kandidat löst die Karte.
    final candidates = _acceptedFor(word);
    // Kein Kandidat hat noch freie Positionen → Eingabe ignorieren (wie bisher).
    if (!candidates.any(
        (raw) => _userInput.length < _stripParenthetical(raw).length)) {
      return;
    }

    String? newInput;
    String? matchedRaw;
    for (final raw in candidates) {
      final step = _stepFor(_stripParenthetical(raw), _userInput, char);
      if (step == null) continue;
      newInput ??= step.newInput;
      if (step.complete) {
        matchedRaw = raw;
        break;
      }
    }

    if (newInput == null) {
      // Falsches Zeichen – Wort abbrechen, Fehler aber sichtbar lassen.
      unawaited(_failWord(word, char));
      _inputCtrl.clear();
      return;
    }

    final matched = matchedRaw;
    if (matched != null) {
      // All characters matched – word is correct!
      setState(() {
        _checked = true;
        _userInput = _stripParenthetical(matched);
        _feedback = l10n.feedbackCorrect;
        _feedbackColor = AppTheme.green2;
        _correctDisplay = matched;
      });
      final uname = context.read<DataState>().appData.loggedUName;
      await context
          .read<VocabQueries>()
          .checkWordAnswer(uname, word.key, word.translation, langCode: _lang);
    } else {
      setState(() => _userInput = newInput!);
    }

    _inputCtrl.clear();
  }

  /// Ticket #111: Der Fehler bleibt sichtbar. Das falsch getippte Zeichen wird
  /// an die bisherige Eingabe angehängt und rot markiert; das Wort wird NICHT
  /// mehr sofort aufgedeckt – die richtige Lösung steht darunter.
  Future<void> _failWord(VocabEntry word, String typedChar) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _checked = true;
      _feedback = l10n.feedbackWrong;
      _feedbackColor = AppTheme.red2;
      _wrongPos = _userInput.length;
      _userInput = '$_userInput$typedChar';
      final fb = l10n.feedbackCorrectWouldBe;
      _correctDisplay = '$fb ${word.word}';
    });
    final uname = context.read<DataState>().appData.loggedUName;
    await context
        .read<VocabQueries>()
        .checkWordAnswer(uname, word.key, '', langCode: _lang);
  }

  void _nextWord() {
    if (!_checked) return;
    setState(() {
      _index++;
      if (_index >= _words.length) {
        // Alle fälligen Wörter sind erledigt → End-Screen. `_checked` zurücksetzen,
        // damit der „Nächstes Wort“-Button dort nicht mehr erscheint.
        _checked = false;
        _feedback = '';
        _correctDisplay = '';
        _wrongPos = -1;
        _inputCtrl.clear();
      } else {
        _checked = false;
        _userInput = '';
        _feedback = '';
        _correctDisplay = '';
        _wrongPos = -1;
        _inputCtrl.clear();
        // Neues Wort: wieder ganz oben anzeigen und das versteckte Feld
        // fokussieren.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
          _focusNode.requestFocus();
        });
      }
    });
  }

  /// Breite von [text] in [style] (eine Zeile, kein Umbruch).
  static double _textWidth(String text, TextStyle style) {
    final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1)
      ..layout();
    return painter.width;
  }

  /// Ticket #111: Wählt die grösstmögliche Schriftgrösse, bei der das längste
  /// Einzelwort von [text] in [maxWidth] passt. Dadurch nutzt die Abfrage die
  /// verfügbare Breite aus, ohne ein einzelnes Wort umzubrechen; mehrteilige
  /// Texte dürfen an Leerzeichen umbrechen. Ergebnis liegt zwischen [minSize]
  /// und [maxSize].
  static double _fitFontSize(
      String text, double maxWidth, double maxSize, TextStyle style,
      {double minSize = 12.0}) {
    if (maxWidth <= 0) return minSize;
    final words = text.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return maxSize;

    double widestAt(double size) {
      var widest = 0.0;
      for (final w in words) {
        final width = _textWidth(w, style.copyWith(fontSize: size));
        if (width > widest) widest = width;
      }
      return widest;
    }

    final widest = widestAt(maxSize);
    if (widest <= maxWidth || widest == 0) return maxSize;
    // Textbreiten skalieren linear mit der Schriftgrösse. Der Sicherheits-
    // abschlag deckt die Rundung der Glyphenbreiten ab, damit auch sehr lange
    // Einzelwörter garantiert in einer Zeile bleiben.
    const safety = 0.96;
    final fitted = maxSize * (maxWidth * safety) / widest;
    return fitted.clamp(minSize, maxSize).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allDone = _words.isEmpty || _index >= _words.length;
    // Alle fälligen Wörter wurden tatsächlich erledigt (im Gegensatz zu „es gab
    // von Anfang an keine fälligen Wörter“).
    final finishedToday = _words.isNotEmpty && _index >= _words.length;
    final word = !allDone ? _words[_index] : null;
    final mq = MediaQuery.of(context);
    final keyboardOpen = mq.viewInsets.bottom > 0;

    // Handy im Querformat: sehr wenig vertikaler Platz, sobald die
    // Bildschirmtastatur offen ist. Dann die Abstände kompakter setzen,
    // damit Übersetzung (gesuchtes Wort) und Eingabe ohne Scrollen
    // gleichzeitig sichtbar sind. Portrait und große Screens bleiben gleich.
    final size = mq.size;
    final compact = size.width > size.height && size.height < 500;
    // Ticket #111: beidseitig mindestens 10 px Rand, damit die dynamisch
    // skalierte Schrift nicht bis an den Bildschirmrand läuft.
    final outerPadding = compact ? 10.0 : 20.0;
    final promptMinHeight = compact ? 40.0 : 80.0;
    // Obergrenzen der dynamischen Schriftskalierung (Variante C): das längste
    // Einzelwort füllt die verfügbare Breite, höchstens bis zu diesen Werten.
    final promptMaxFont = compact ? 28.0 : 56.0;
    final answerMaxFont = compact ? 28.0 : 48.0;
    final solutionMaxFont = compact ? 18.0 : 24.0;
    final labelFontSize = compact ? 14.0 : 18.0;
    final feedbackFontSize = compact ? 20.0 : 24.0;
    final gapSmall = compact ? 2.0 : 4.0;
    final gapMedium = compact ? 4.0 : 8.0;
    // Fehlerfall: Wort bleibt verdeckt, Fehlzeichen rot (Ticket #111).
    final failed = _wrongPos >= 0;

    return Scaffold(
      body: Column(children: [
        // Verstecktes Einzelzeichen-Eingabefeld – bewusst AUSSERHALB des
        // ScrollViews platziert. Läge es im scrollbaren Bereich, würde
        // EditableText bei Fokus/Tippen automatisch dorthin scrollen
        // („Caret on screen") und die Anzeige im Querformat aus dem oberen
        // Bereich kippen – dann müsste man ständig wieder nach oben scrollen.
        if (!allDone && !_checked)
          SizedBox(
              width: 1,
              height: 1,
              child: Opacity(
                opacity: 0,
                child: TextField(
                  focusNode: _focusNode,
                  controller: _inputCtrl,
                  autofocus: true,
                  showCursor: false,
                  maxLength: 1,
                  buildCounter: (_,
                          {int? currentLength,
                          int? maxLength,
                          bool? isFocused}) =>
                      const SizedBox.shrink(),
                  autocorrect: false,
                  enableSuggestions: false,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.done,
                  onChanged: _onCharInput,
                ),
              )),
        BoxTitle(title: l10n.titPageLearning),
        // Im Querformat mit offener Tastatur ist wenig Höhe: wie die BoxBottom
        // wird die NavBar dann ausgeblendet, damit kein RenderOverflow entsteht.
        if (!keyboardOpen) const AppNavBar(),
        Expanded(
            child: SingleChildScrollView(
                controller: _scrollCtrl,
                padding: EdgeInsets.all(outerPadding),
                child: LayoutBuilder(builder: (context, constraints) {
                  // Verfügbare Textbreite: der Aussenrand ist bereits abgezogen.
                  final textWidth = constraints.maxWidth;
                  final baseStyle = DefaultTextStyle.of(context).style;
                  final promptText = allDone
                      ? (finishedToday ? l10n.dueWordsDone : l10n.noDueWords)
                      : word!.translation;
                  final promptStyle = baseStyle.copyWith(
                      fontSize: _fitFontSize(promptText, textWidth,
                          allDone ? 32.0 : promptMaxFont, baseStyle,
                          minSize: compact ? 14.0 : 16.0));
                  final answerFont = _fitFontSize(
                      allDone ? '' : _displayAnswer(word!),
                      textWidth,
                      answerMaxFont,
                      baseStyle,
                      minSize: compact ? 14.0 : 16.0);
                  // Wortlücke = 2 × Lücke zwischen zwei Unterstrichen: der
                  // Zusatzabstand entspricht genau einer Leerstellen-Breite
                  // (Folgekorrektur zu Ticket #111).
                  final wordGap =
                      _textWidth(' ', baseStyle.copyWith(fontSize: answerFont));
                  final solutionFont = _fitFontSize(
                      _correctDisplay, textWidth, solutionMaxFont, baseStyle);
                  return Column(children: [
                    // Ticket #111: Level ganz oben, gleiches Format wie zuvor.
                    if (!allDone) ...[
                      Text(l10n.labLevel(word!.level),
                          key: const Key('due-level'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: labelFontSize, color: Colors.white60)),
                      SizedBox(height: gapMedium),
                    ],
                    // Abgefragtes Wort (Vorderseite) – dynamisch skaliert, damit
                    // die Anzeige die verfügbare Breite nutzt. Einzelwörter
                    // werden nie umgebrochen; mehrteilige Einträge dürfen an
                    // Leerzeichen umbrechen.
                    ConstrainedBox(
                        constraints: BoxConstraints(minHeight: promptMinHeight),
                        child: Center(
                            child: Text(promptText,
                                key: const Key('due-prompt'),
                                textAlign: TextAlign.center,
                                style: promptStyle))),
                    // Abfrage-/Feedback-Block nur bei aktiven Wörtern rendern.
                    // Auf dem End-Screen (allDone) bleibt nur der Abschluss-Satz
                    // und der Zurück-Button – kein „Übersetzung:“-Label, keine
                    // leeren Antwortanzeigen mehr.
                    if (!allDone) ...[
                      SizedBox(height: gapSmall),
                      // Ticket #102: Bei Plural-Karten ist das Lemma die
                      // Vorderseite – dann „Grundform" statt „Übersetzung".
                      Text(
                          isNounPluralKey(word!.key)
                              ? l10n.labBaseForm
                              : l10n.translationLabel,
                          style: TextStyle(
                              fontSize: labelFontSize, color: Colors.white60)),
                      SizedBox(height: gapSmall),
                      Text.rich(
                          _buildAnswerSpans(
                              _displayAnswer(word),
                              _userInput,
                              highlightNext: !_checked,
                              revealAll: _checked && !failed,
                              wordGap: wordGap),
                          key: const Key('due-answer'),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: answerFont)),
                      SizedBox(height: gapSmall),
                      if (_correctDisplay.isNotEmpty)
                        Text(_correctDisplay,
                            key: const Key('due-solution'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: solutionFont,
                                color: AppTheme.green2)),
                      if (_checked) ...[
                        SizedBox(height: gapMedium),
                        SizedBox(
                            height: 56,
                            width: double.infinity,
                            child: OutlinedButton(
                                onPressed: _nextWord,
                                child: Text(l10n.btnNext,
                                    style: const TextStyle(
                                        fontSize: AppTheme.btnFontSize)))),
                      ],
                      if (_feedback.isNotEmpty)
                        Text(_feedback,
                            key: const Key('due-feedback'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: feedbackFontSize,
                                color: _feedbackColor)),
                    ],
                    SizedBox(height: compact ? 4.0 : AppTheme.contentSpacing),
                  ]);
                }))),
        // Bodenleiste im Querformat ausblenden, solange die Bildschirmtastatur
        // sichtbar ist – so bleibt Platz für die Eingabe.
        if (!keyboardOpen)
          BoxBottom(
              onSettings: () =>
                  Navigator.of(context).pushNamed(AppRoutes.settings),
              onExit: AppTheme.closeApp),
      ]),
    );
  }
}
