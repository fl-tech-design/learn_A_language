import 'dart:math';

import '../models/app_models.dart';
import '../models/grammar_models.dart';
import '../models/reading_models.dart';

/// Teile der Prüfung (Ticket #170, Teil B). Reihenfolge = Prüfungsreihenfolge.
enum ExamPart { reading, grammar, vocabulary }

/// Eine Prüfungsaufgabe. Zwei Ausprägungen: Multiple Choice
/// ([ExamChoiceTask]) und Freitext ([ExamTextTask]).
sealed class ExamTask {
  const ExamTask();

  /// Teil, zu dem die Aufgabe gehört (steuert die Auswertung).
  ExamPart get part;

  /// Anzeigetext der Aufgabe.
  String get question;
}

/// Multiple-Choice-Aufgabe (Leseverstehen).
class ExamChoiceTask extends ExamTask {
  @override
  final String question;

  final List<String> options;

  /// Index der richtigen Antwort in [options].
  final int answer;

  /// Lesetext, zu dem die Frage gehört (`''` = keiner).
  final String passage;

  const ExamChoiceTask({
    required this.question,
    required this.options,
    required this.answer,
    this.passage = '',
  });

  @override
  ExamPart get part => ExamPart.reading;

  String get solution =>
      answer >= 0 && answer < options.length ? options[answer] : '';

  bool isCorrect(int? selected) => selected == answer;
}

/// Freitext-Aufgabe (Grammatik, Wortschatz) mit toleranter Auswertung.
class ExamTextTask extends ExamTask {
  @override
  final String question;

  /// Angezeigte Lösung.
  final String solution;

  /// Weitere akzeptierte Schreibweisen aus den Daten (`quick_check.accepted`).
  final List<String> accepted;

  @override
  final ExamPart part;

  const ExamTextTask({
    required this.question,
    required this.solution,
    this.accepted = const [],
    this.part = ExamPart.grammar,
  });

  /// Tolerante Prüfung wie im Antwort-Pfad (`checkWordAnswer`):
  /// Gross-/Kleinschreibung und Leerzeichen zählen nicht.
  bool accepts(String input) {
    final given = _normalize(input);
    if (given.isEmpty) return false;
    if (_normalize(solution) == given) return true;
    return accepted.any((variant) => _normalize(variant) == given);
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(' ', '');
}

/// Fertig zusammengestellte Prüfung.
class ExamPaper {
  final List<ExamChoiceTask> reading;
  final List<ExamTextTask> grammar;
  final List<ExamTextTask> vocabulary;

  const ExamPaper({
    this.reading = const [],
    this.grammar = const [],
    this.vocabulary = const [],
  });

  /// Bestehensgrenze in Prozent (Ticket #170: 60 %).
  static const int passPercent = 60;

  int get totalPoints => reading.length + grammar.length + vocabulary.length;

  int get passPoints => (totalPoints * passPercent / 100).ceil();

  bool get isEmpty => totalPoints == 0;

  /// Punkte (Aufgaben) des Teils [part].
  int pointsFor(ExamPart part) => switch (part) {
        ExamPart.reading => reading.length,
        ExamPart.grammar => grammar.length,
        ExamPart.vocabulary => vocabulary.length,
      };
}

/// Stellt eine A1-Prüfung aus den installierten Pack-Daten zusammen.
///
/// Es werden **keine** neuen Datendateien benötigt:
/// - Leseverstehen: `reading_texts` (Texte mit Multiple-Choice-Fragen)
/// - Grammatik: `quick_check` der Grammatikblöcke (Lösung + Varianten)
/// - Wortschatz: der Wortschatz des Nutzers (Ziel- → Muttersprache)
///
/// [random] ist injizierbar, damit Tests deterministisch bleiben.
class ExamBuilder {
  /// Gewünschter Umfang (Ticket #170): 2 Texte à 3 Fragen, 8 Grammatik-,
  /// 16 Wortschatzaufgaben → 30 Punkte.
  static const int readingTexts = 2;
  static const int questionsPerText = 3;
  static const int grammarTasks = 8;
  static const int vocabularyTasks = 16;

  static ExamPaper build({
    ReadingDocument? reading,
    GrammarDocument? grammar,
    Map<String, VocabEntry>? vocab,
    String uiLang = 'de',
    Random? random,
  }) {
    final rng = random ?? Random();
    return ExamPaper(
      reading: _readingTasks(reading, rng),
      grammar: _grammarTasks(grammar, uiLang, rng),
      vocabulary: _vocabularyTasks(vocab, rng),
    );
  }

  /// Leseverstehen: zufällige Texte mit je bis zu [questionsPerText] Fragen.
  /// Die Optionen werden gemischt, damit die richtige Antwort nicht immer an
  /// derselben Stelle steht.
  static List<ExamChoiceTask> _readingTasks(
      ReadingDocument? document, Random rng) {
    if (document == null) return const [];
    final texts = <ReadingText>[];
    for (final group in document.groups) {
      for (final text in group.texts) {
        if (text.hasText && text.questions.isNotEmpty) texts.add(text);
      }
    }
    if (texts.isEmpty) return const [];
    texts.shuffle(rng);

    final tasks = <ExamChoiceTask>[];
    for (final text in texts.take(readingTexts)) {
      final questions = List<ReadingQuestion>.of(text.questions)..shuffle(rng);
      for (final question in questions.take(questionsPerText)) {
        final indexed = <(String, bool)>[
          for (var i = 0; i < question.options.length; i++)
            (question.options[i], i == question.answer),
        ]..shuffle(rng);
        final options = indexed.map((entry) => entry.$1).toList();
        final answer = indexed.indexWhere((entry) => entry.$2);
        tasks.add(ExamChoiceTask(
          question: question.question,
          options: options,
          answer: answer,
          passage: text.text,
        ));
      }
    }
    return tasks;
  }

  /// Grammatik: `quick_check`-Aufgaben der Grammatikblöcke.
  static List<ExamTextTask> _grammarTasks(
      GrammarDocument? document, String uiLang, Random rng) {
    if (document == null) return const [];
    final blocks = document.blocks.where((block) {
      final check = block.quickCheck;
      return check != null &&
          check.solution.trim().isNotEmpty &&
          (check.task.pick(uiLang) ?? '').trim().isNotEmpty;
    }).toList();
    if (blocks.isEmpty) return const [];
    blocks.shuffle(rng);

    return [
      for (final block in blocks.take(grammarTasks))
        ExamTextTask(
          question: block.quickCheck!.task.pick(uiLang) ?? '',
          solution: block.quickCheck!.solution,
          accepted: block.quickCheck!.accepted,
        ),
    ];
  }

  /// Wortschatz: Übersetzung Ziel- → Muttersprache aus dem Nutzer-Wortschatz.
  ///
  /// Doppelte Wörter (z. B. „to read" in mehreren Zeitformen) werden nur einmal
  /// gestellt; Alternativen aus `translation` (`a / b`) gelten als richtig.
  static List<ExamTextTask> _vocabularyTasks(
      Map<String, VocabEntry>? vocab, Random rng) {
    if (vocab == null || vocab.isEmpty) return const [];
    final byWord = <String, VocabEntry>{};
    for (final entry in vocab.values) {
      if (entry.word.trim().isEmpty || entry.translation.trim().isEmpty) {
        continue;
      }
      byWord.putIfAbsent(entry.word.trim(), () => entry);
    }
    if (byWord.isEmpty) return const [];
    final entries = byWord.values.toList()..shuffle(rng);

    return [
      for (final entry in entries.take(vocabularyTasks))
        ExamTextTask(
          question: entry.word,
          solution: entry.translation,
          accepted: _alternatives(entry.translation),
          part: ExamPart.vocabulary,
        ),
    ];
  }

  /// Zerlegt `a / b` in Einzellösungen (Konvention aus Ticket #164).
  static List<String> _alternatives(String translation) {
    final parts = translation
        .split(' / ')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.length > 1 ? parts : const [];
  }
}

/// Auswertung einer abgeschlossenen Prüfung (Flutter-frei, damit testbar).
///
/// [items] ist die gestellte Reihenfolge der Aufgaben, [choices] die gewählte
/// Option je Multiple-Choice-Aufgabe und [answers] die Freitexteingabe – beide
/// mit dem Index aus [items] als Schlüssel.
class ExamResult {
  final ExamPaper paper;
  final List<ExamTask> items;
  final Map<int, int> choices;
  final Map<int, String> answers;

  const ExamResult({
    required this.paper,
    required this.items,
    this.choices = const {},
    this.answers = const {},
  });

  int get total => items.length;

  int get points {
    var correct = 0;
    for (var i = 0; i < items.length; i++) {
      if (isCorrect(i)) correct++;
    }
    return correct;
  }

  int get percent => total == 0 ? 0 : (points * 100 / total).round();

  bool get passed => total > 0 && points >= paper.passPoints;

  /// true, wenn die Aufgabe an [index] richtig beantwortet wurde. Leere
  /// Eingaben und nicht gewählte Optionen gelten als falsch.
  bool isCorrect(int index) {
    final task = items[index];
    return switch (task) {
      ExamChoiceTask() => task.isCorrect(choices[index]),
      ExamTextTask() => task.accepts(answers[index] ?? ''),
    };
  }

  /// Punkte im Teil [part] (richtige Aufgaben).
  int pointsIn(ExamPart part) {
    var correct = 0;
    for (var i = 0; i < items.length; i++) {
      if (items[i].part == part && isCorrect(i)) correct++;
    }
    return correct;
  }

  /// Anzahl der falsch beantworteten Aufgaben.
  List<int> get wrongIndexes => [
        for (var i = 0; i < items.length; i++)
          if (!isCorrect(i)) i,
      ];

  /// Angezeigte Lösung der Aufgabe an [index].
  String solutionOf(int index) => switch (items[index]) {
        ExamChoiceTask() => (items[index] as ExamChoiceTask).solution,
        ExamTextTask() => (items[index] as ExamTextTask).solution,
      };
}
