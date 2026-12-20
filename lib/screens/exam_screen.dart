import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dialogs/info_dialog.dart';
import '../l10n/app_localizations.dart';
import '../managers/exam_builder.dart';
import '../managers/exam_progress.dart';
import '../managers/grammar_manager.dart';
import '../managers/navigation_state.dart';
import '../managers/user_state.dart';
import '../models/app_models.dart';
import '../services/reading_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'exam_result_view.dart';

/// Prüfung des aktiven Kurses (Ticket #170, Teil B).
///
/// Drei Zustände: Intro (Erklärung + Start), Lauf (eine Aufgabe pro Seite) und
/// Ergebnis. Alle Aufgaben stammen aus dem installierten Sprachpaket bzw. dem
/// Wortschatz des Nutzers – es werden keine neuen Datendateien benötigt.
///
/// Wird die Route ohne Freischaltung geöffnet (Long-Press im Kursmenü), läuft
/// die Prüfung als **Testlauf**: es wird kein Freischalt-Latch gesetzt.
class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  bool _loading = true;
  bool _noData = false;
  String _level = 'A1';
  ExamProgress _progress = ExamProgress.empty;
  bool _unlocked = false;

  ExamPaper? _paper;
  List<ExamTask> _items = const [];
  int _index = 0;
  int? _selectedOption;
  final TextEditingController _input = TextEditingController();
  final Map<int, int> _choices = {};
  final Map<int, String> _answers = {};
  ExamResult? _result;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final nav = context.read<NavigationState>();
    final userState = context.read<UserState>();
    final readingService = context.read<ReadingService>();
    final grammarManager = context.read<GrammarManager>();

    final course = availableCourses[nav.activeCourseId];
    final langCode = course?.languageCode ?? nav.activeLangCode ?? '';
    final level = course?.level ?? 'A1';
    final userData = userState.userData;
    final nativeLang = userData?.mLang ?? 'de';
    final vocab = userData?.vocabByLang[langCode];

    final progress = ExamProgress.of(vocab);
    final unlocked = ExamProgress.isUnlocked(userData, langCode, level);

    final reading = await readingService.load(langCode: langCode, level: level);
    final grammar = await grammarManager.load(
        level: level, language: langCode, nativeLanguage: nativeLang);
    final paper = ExamBuilder.build(
      reading: reading,
      grammar: grammar,
      vocab: vocab,
      uiLang: grammarManager.lastNativeLanguage ?? nativeLang,
    );
    if (!mounted) return;
    setState(() {
      _level = level;
      _progress = progress;
      _unlocked = unlocked;
      _paper = paper;
      _noData = paper.isEmpty;
      _loading = false;
      _items = const [];
      _result = null;
      _index = 0;
      _selectedOption = null;
      _choices.clear();
      _answers.clear();
      _input.clear();
    });
  }

  ExamTask get _current => _items[_index];

  bool get _lastItem => _index >= _items.length - 1;

  bool get _canContinue {
    final task = _current;
    return switch (task) {
      ExamChoiceTask() => _selectedOption != null,
      ExamTextTask() => _input.text.trim().isNotEmpty,
    };
  }

  void _remember() {
    final task = _current;
    switch (task) {
      case ExamChoiceTask():
        final selected = _selectedOption;
        if (selected != null) _choices[_index] = selected;
      case ExamTextTask():
        _answers[_index] = _input.text;
    }
  }

  void _next() {
    _remember();
    if (_lastItem) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _selectedOption = null;
      _input.clear();
    });
  }

  void _finish() {
    _remember();
    final paper = _paper;
    if (paper == null) return;
    setState(() {
      _result = ExamResult(
        paper: paper,
        items: _items,
        choices: _choices,
        answers: _answers,
      );
    });
  }

  /// Startet die Prüfung mit den zuletzt gebauten Aufgaben.
  void _start() {
    final paper = _paper;
    if (paper == null) return;
    // Bei erreichter Prüfungsreife den Latch setzen (Ticket #170): einmal
    // freigeschaltet bleibt frei, auch wenn ein Paket-Update neue Wörter
    // (Level 0) ergänzt. Der Testlauf setzt bewusst keinen Latch.
    if (_progress.isComplete) {
      final nav = context.read<NavigationState>();
      final course = availableCourses[nav.activeCourseId];
      if (course != null) {
        context
            .read<UserState>()
            .markExamUnlocked(course.languageCode, course.level);
      }
    }
    setState(() {
      _items = <ExamTask>[
        ...paper.reading,
        ...paper.grammar,
        ...paper.vocabulary,
      ];
      _index = 0;
      _selectedOption = null;
      _choices.clear();
      _answers.clear();
      _input.clear();
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(children: [
        BoxTitle(
            title: l10n.titPageExam,
            onInfo: () =>
                showInfoDialog(context, l10n.infExam, l10n.information)),
        const AppNavBar(),
        Expanded(child: _body(l10n)),
      ]),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading) {
      return Center(
        child: Text(l10n.examPreparing,
            style: const TextStyle(
                fontSize: AppTheme.infFontSize, color: AppTheme.grey4)),
      );
    }
    if (_noData || _paper == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.contentPadding),
          child: Text(l10n.examNoData,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: AppTheme.infFontSize, color: AppTheme.grey4)),
        ),
      );
    }
    final result = _result;
    if (result != null) {
      return ExamResultView(
        result: result,
        level: _level,
        onRetry: _load,
        onDone: () => Navigator.of(context).pop(),
      );
    }
    if (_items.isEmpty) return _intro(l10n);
    return _running(l10n);
  }

  /// Erklärseite vor dem Start („Prüfungs-Screen").
  Widget _intro(AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(AppTheme.contentPadding),
      children: [
        Text(l10n.btnExam(_level),
            style: const TextStyle(
                fontSize: AppTheme.lblFontSize, color: AppTheme.colorPrimary)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: AppTheme.grey3),
              borderRadius: BorderRadius.circular(6)),
          child: Text(l10n.examIntroText,
              style: const TextStyle(
                  fontSize: AppTheme.infFontSize, color: Colors.white)),
        ),
        const SizedBox(height: 8),
        Text(l10n.examIntroFacts(ExamPaper.passPercent),
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
        // Ohne Freischaltung ist der Start ein Testlauf (Ticket #170).
        if (!_unlocked) ...[
          const SizedBox(height: 10),
          Text(l10n.examTestStartQuestion,
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: AppTheme.orange1)),
          const SizedBox(height: 2),
          Text(l10n.examProgressShort(_progress.green, _progress.total),
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _start,
            child: Text(l10n.examStart,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
        const SizedBox(height: AppTheme.contentSpacing),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.examCancel,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
      ],
    );
  }

  /// Eine Aufgabe pro Seite – ohne Sofort-Feedback (Prüfungssituation).
  Widget _running(AppLocalizations l10n) {
    final task = _current;
    return ListView(
      padding: const EdgeInsets.all(AppTheme.contentPadding),
      children: [
        Row(children: [
          Expanded(
            child: Text(l10n.examCounter(_index + 1, _items.length),
                style: const TextStyle(
                    fontSize: AppTheme.smallFontSize,
                    color: AppTheme.colorPrimary)),
          ),
          Text(_partLabel(l10n, task.part),
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
        ]),
        const SizedBox(height: 8),
        ...switch (task) {
          ExamChoiceTask() => _choiceBody(task),
          ExamTextTask() => _textBody(l10n, task),
        },
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _canContinue ? _next : null,
            child: Text(_lastItem ? l10n.examEvaluate : l10n.examNext,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
      ],
    );
  }

  /// Lesetext (falls vorhanden), Frage und Auswahlmöglichkeiten.
  List<Widget> _choiceBody(ExamChoiceTask task) {
    return [
      if (task.passage.isNotEmpty)
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: AppTheme.grey3),
              borderRadius: BorderRadius.circular(6)),
          child: Text(task.passage,
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: Colors.white)),
        ),
      if (task.passage.isNotEmpty) const SizedBox(height: 10),
      Text(task.question,
          style: const TextStyle(
              fontSize: AppTheme.infFontSize, color: Colors.white)),
      const SizedBox(height: 8),
      for (var i = 0; i < task.options.length; i++)
        InkWell(
          onTap: () => setState(() => _selectedOption = i),
          borderRadius: BorderRadius.circular(4),
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
                border: Border.all(
                    color: _selectedOption == i
                        ? AppTheme.colorPrimary
                        : AppTheme.grey3),
                borderRadius: BorderRadius.circular(4)),
            child: Row(children: [
              Icon(
                  _selectedOption == i
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 16,
                  color: _selectedOption == i
                      ? AppTheme.colorPrimary
                      : AppTheme.grey4),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(task.options[i],
                      style: const TextStyle(
                          fontSize: AppTheme.infFontSize,
                          color: Colors.white))),
            ]),
          ),
        ),
    ];
  }

  /// Freitextaufgabe: Aufgabenstellung und Eingabefeld.
  List<Widget> _textBody(AppLocalizations l10n, ExamTextTask task) {
    // Wortschatzaufgaben zeigen nur das Wort – die Richtung ergibt sich aus
    // der Muttersprache des Nutzers.
    final prompt = task.part == ExamPart.vocabulary
        ? l10n.examTranslate(task.question)
        : task.question;
    return [
      Text(prompt,
          style: const TextStyle(
              fontSize: AppTheme.infFontSize, color: Colors.white)),
      const SizedBox(height: 10),
      TextField(
        controller: _input,
        onChanged: (_) => setState(() {}),
        autocorrect: false,
        enableSuggestions: false,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: l10n.examAnswerHint,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) {
          if (_canContinue) _next();
        },
      ),
    ];
  }

  String _partLabel(AppLocalizations l10n, ExamPart part) => switch (part) {
        ExamPart.reading => l10n.examPartReading,
        ExamPart.grammar => l10n.examPartGrammar,
        ExamPart.vocabulary => l10n.examPartVocabulary,
      };
}
