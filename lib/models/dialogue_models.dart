/// Typisierte Modelle der Dialog-Inhalte (Ticket #134).
///
/// Quelle: `language_dict/<lang>_dialogues/<lang>_dialogues_<level>.json`
/// (Sammeldatei direkt im Kategorie-Ordner, Ticket #125) aus dem
/// installierten Kurs-Pack – geladen vom [DialogueService].
///
/// Schema (in allen acht Sprach-Packs identisch):
/// ```json
/// {
///   "language": "de", "category": "dialogues", "level": "a1",
///   "entries": [{
///     "id": "greet_01", "group": "greetings",
///     "title": "Informelle Begrüßung",
///     "turns": [{"speaker": "A", "text": "Hallo …",
///                "audio": "audio/de/dialogues/…mp3"}],
///     "note": "du-Form unter Freunden."
///   }]
/// }
/// ```
///
/// Alle Parser sind tolerant: fehlende oder falsch typisierte Felder werden zu
/// `''` bzw. leeren Listen. Unvollständige/alte Sprachpakete führen dadurch zu
/// einer leeren Ansicht statt zu einem Fehler (Akzeptanzkriterium von #134).
library;

/// Ein einzelner Gesprächsbeitrag.
class DialogueTurn {
  /// Sprecher-Kennung aus den Daten – die Packs liefern ausschliesslich
  /// `'A'`/`'B'`; Sprechernamen sind in den Sprachdaten nicht enthalten.
  final String speaker;

  final String text;

  /// App-relativer Pfad zur Audiodatei (`audio/<lang>/dialogues/…mp3`);
  /// `''` = keine Datei vorhanden.
  final String audio;

  const DialogueTurn({this.speaker = '', this.text = '', this.audio = ''});

  factory DialogueTurn.fromJson(dynamic json) {
    if (json is! Map) return const DialogueTurn();
    return DialogueTurn(
      speaker: _str(json['speaker']),
      text: _str(json['text']),
      audio: _str(json['audio']),
    );
  }

  bool get hasAudio => audio.isNotEmpty;
}

/// Ein Dialog (ein Eintrag der `entries`-Liste).
class DialogueEntry {
  final String id;

  /// Gruppe aus den Daten (z. B. `greetings`). Dient der Gruppierung und der
  /// Reihenfolge – die Packs enthalten KEINE Gruppentitel.
  final String group;

  final String title;

  /// Gesprächsbeiträge in Datenreihenfolge (= chronologische Reihenfolge).
  final List<DialogueTurn> turns;

  /// Didaktischer Hinweis aus den Daten; `''` = keiner.
  final String note;

  const DialogueEntry({
    this.id = '',
    this.group = '',
    this.title = '',
    this.turns = const [],
    this.note = '',
  });

  factory DialogueEntry.fromJson(dynamic json) {
    if (json is! Map) return const DialogueEntry();
    final rawTurns = json['turns'];
    return DialogueEntry(
      id: _str(json['id']),
      group: _str(json['group']),
      title: _str(json['title']),
      note: _str(json['note']),
      turns: [
        if (rawTurns is List)
          for (final turn in rawTurns) DialogueTurn.fromJson(turn),
      ],
    );
  }

  bool get hasAudio => turns.any((t) => t.hasAudio);
}

/// Zusammenfassung aller Einträge einer `group` – in Reihenfolge des ersten
/// Auftretens.
class DialogueGroup {
  final String id;
  final List<DialogueEntry> entries;

  const DialogueGroup({required this.id, required this.entries});
}

/// Das komplette Dialog-Dokument einer Sprache/Stufe.
class DialogueDocument {
  final String language;

  /// CEFR-Level aus den Daten (klein geschrieben, z. B. `a1`); `''` = unbekannt.
  final String level;

  final List<DialogueEntry> entries;

  const DialogueDocument({
    this.language = '',
    this.level = '',
    this.entries = const [],
  });

  /// Parst das Dokument. Einträge ohne Gesprächsbeiträge werden übersprungen –
  /// sie wären nicht darstellbar. Alles andere ist best-effort.
  factory DialogueDocument.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'];
    final entries = <DialogueEntry>[];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        final entry = DialogueEntry.fromJson(item);
        if (entry.turns.isEmpty) continue;
        entries.add(entry);
      }
    }
    return DialogueDocument(
      language: _str(json['language']),
      level: _str(json['level']),
      entries: entries,
    );
  }

  bool get isEmpty => entries.isEmpty;

  /// Level für die Anzeige (z. B. `A1`); `''` wenn unbekannt.
  String get levelLabel => level.isEmpty ? '' : level.toUpperCase();

  /// Einträge nach `group` zusammengefasst, Reihenfolge = erstes Auftreten.
  List<DialogueGroup> get groups {
    final order = <String>[];
    final byGroup = <String, List<DialogueEntry>>{};
    for (final entry in entries) {
      final list = byGroup[entry.group];
      if (list == null) {
        order.add(entry.group);
        byGroup[entry.group] = [entry];
      } else {
        list.add(entry);
      }
    }
    return [
      for (final id in order) DialogueGroup(id: id, entries: byGroup[id]!),
    ];
  }
}

String _str(dynamic value) {
  if (value is String) return value;
  if (value == null) return '';
  return value.toString();
}
