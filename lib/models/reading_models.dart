/// Typisierte Modelle der Lesetexte mit Verständnisfragen (Ticket #134).
///
/// Quelle: `language_dict/<lang>_reading_texts/<lang>_reading_texts_<level>.json`
/// (Sammeldatei im Kategorie-Ordner, Ticket #125) aus dem installierten
/// Kurs-Pack – geladen vom [ReadingService].
///
/// Schema (in allen acht Sprach-Packs identisch):
/// ```json
/// {
///   "pack": "lesetexte_es_a1", "language": "es", "level": "A1",
///   "type": "reading_texts", "version": "1.0",
///   "groups": [{
///     "id": "alltag_tagesablauf", "title": "Alltag & Tagesablauf",
///     "level": "A1",
///     "texts": [{
///       "id": "reading_01_01", "text": "…",
///       "questions": [{"q": "…", "options": ["…"], "answer": 0}]
///     }]
///   }]
/// }
/// ```
///
/// Alle Parser sind tolerant: fehlende oder falsch typisierte Felder werden zu
/// `''`/leeren Listen. Fragen ohne gültigen Antwort-Index (0 ≤ answer <
/// options.length) werden übersprungen – sie wären nicht auswertbar.
library;

/// Eine Multiple-Choice-Frage mit genau einer richtigen Antwort.
class ReadingQuestion {
  final String question;
  final List<String> options;

  /// Index der richtigen Antwort in [options].
  final int answer;

  const ReadingQuestion({
    this.question = '',
    this.options = const [],
    this.answer = -1,
  });

  /// `null`, wenn die Frage nicht auswertbar ist (fehlender/ungültiger Index
  /// oder keine Optionen).
  static ReadingQuestion? tryParse(dynamic json) {
    if (json is! Map) return null;
    final rawOptions = json['options'];
    final options = <String>[
      if (rawOptions is List)
        for (final option in rawOptions) _str(option),
    ];
    final rawAnswer = json['answer'];
    final answer = rawAnswer is int
        ? rawAnswer
        : int.tryParse(_str(rawAnswer)) ?? -1;
    if (options.isEmpty || answer < 0 || answer >= options.length) return null;
    return ReadingQuestion(
      question: _str(json['q']),
      options: options,
      answer: answer,
    );
  }

  String get correctOption => options[answer];
}

/// Ein Lesetext mit seinen Verständnisfragen.
class ReadingText {
  final String id;
  final String text;
  final List<ReadingQuestion> questions;

  const ReadingText({
    this.id = '',
    this.text = '',
    this.questions = const [],
  });

  factory ReadingText.fromJson(dynamic json) {
    if (json is! Map) return const ReadingText();
    final rawQuestions = json['questions'];
    return ReadingText(
      id: _str(json['id']),
      text: _str(json['text']),
      questions: [
        if (rawQuestions is List)
          for (final item in rawQuestions)
            if (ReadingQuestion.tryParse(item) case final question?) question,
      ],
    );
  }

  /// true, wenn der Text lesbar ist (Inhalt vorhanden).
  bool get hasText => text.trim().isNotEmpty;
}

/// Eine Gruppe von Lesetexten (z. B. „Alltag & Tagesablauf“).
///
/// Der Titel stammt aus den Daten und liegt in der Zielsprache vor.
class ReadingGroup {
  final String id;
  final String title;
  final String level;
  final List<ReadingText> texts;

  const ReadingGroup({
    this.id = '',
    this.title = '',
    this.level = '',
    this.texts = const [],
  });

  factory ReadingGroup.fromJson(dynamic json) {
    if (json is! Map) return const ReadingGroup();
    final rawTexts = json['texts'];
    return ReadingGroup(
      id: _str(json['id']),
      title: _str(json['title']),
      level: _str(json['level']),
      texts: [
        if (rawTexts is List)
          for (final item in rawTexts)
            if (ReadingText.fromJson(item) case final text when text.hasText)
              text,
      ],
    );
  }

  bool get isEmpty => texts.isEmpty;
}

/// Das komplette Lesetext-Dokument einer Sprache/Stufe.
class ReadingDocument {
  final String language;

  /// CEFR-Level aus den Daten (z. B. `A1`); `''` = unbekannt.
  final String level;

  final List<ReadingGroup> groups;

  const ReadingDocument({
    this.language = '',
    this.level = '',
    this.groups = const [],
  });

  factory ReadingDocument.fromJson(Map<String, dynamic> json) {
    final rawGroups = json['groups'];
    return ReadingDocument(
      language: _str(json['language']),
      level: _str(json['level']),
      groups: [
        if (rawGroups is List)
          for (final item in rawGroups)
            if (ReadingGroup.fromJson(item) case final group
                when !group.isEmpty)
              group,
      ],
    );
  }

  bool get isEmpty => groups.isEmpty;

  /// Level für die Anzeige (z. B. `A1`); `''` wenn unbekannt.
  String get levelLabel => level.isEmpty ? '' : level.toUpperCase();

  /// Anzahl aller Texte über alle Gruppen.
  int get textCount =>
      groups.fold<int>(0, (sum, group) => sum + group.texts.length);
}

String _str(dynamic value) {
  if (value is String) return value;
  if (value == null) return '';
  return value.toString();
}
