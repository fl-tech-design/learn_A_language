import 'language_registry.dart';
import 'vocab_key.dart';

/// Data model for a vocabulary entry as stored in user files.
class VocabEntry {
  final String key;
  final String word;
  final String translation;
  final List<String> examples;
  final List<String> examplesNative;
  final int level;
  final String status; // 'new' | 'seen'
  final String? lastReviewed; // ISO8601
  final String? reviewDue; // date string or null

  /// Vollständige Pluralform inklusive Artikel (nur Nomen, Ticket #99).
  /// `null` = kein Plural (z. B. „das Wasser").
  final String? plural;

  /// Hinweistext aus den Daten (z. B. „meist Singular", Ticket #99).
  final String? note;

  VocabEntry({
    required this.key,
    required this.word,
    required this.translation,
    required this.examples,
    required this.examplesNative,
    this.level = 0,
    this.status = 'new',
    this.lastReviewed,
    this.reviewDue,
    this.plural,
    this.note,
  });

  factory VocabEntry.fromJson(String key, Map<String, dynamic> json) {
    return VocabEntry(
      key: key,
      word: json['word']?.toString() ?? key.replaceAll('_', ' '),
      translation: json['translation']?.toString() ?? '',
      examples: _parseStringList(json['examples']),
      examplesNative: _parseStringList(json['examples_native']),
      level: json['level'] as int? ?? 0,
      status: json['status']?.toString() ?? 'new',
      lastReviewed: json['last_reviewed']?.toString(),
      reviewDue: json['review_due']?.toString(),
      plural: json['plural']?.toString(),
      note: json['note']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'translation': translation,
      'examples': examples,
      'examples_native': examplesNative,
      'level': level,
      'status': status,
      'last_reviewed': lastReviewed,
      'review_due': reviewDue,
      if (plural != null) 'plural': plural,
      if (note != null) 'note': note,
    };
  }

  VocabEntry copyWith({
    String? key,
    String? word,
    String? translation,
    List<String>? examples,
    List<String>? examplesNative,
    int? level,
    String? status,
    String? lastReviewed,
    String? reviewDue,
    String? plural,
    String? note,
    bool clearLastReviewed = false,
    bool clearReviewDue = false,
    bool clearPlural = false,
    bool clearNote = false,
  }) {
    return VocabEntry(
      key: key ?? this.key,
      word: word ?? this.word,
      translation: translation ?? this.translation,
      examples: examples ?? this.examples,
      examplesNative: examplesNative ?? this.examplesNative,
      level: level ?? this.level,
      status: status ?? this.status,
      lastReviewed:
          clearLastReviewed ? null : (lastReviewed ?? this.lastReviewed),
      reviewDue: clearReviewDue ? null : (reviewDue ?? this.reviewDue),
      plural: clearPlural ? null : (plural ?? this.plural),
      note: clearNote ? null : (note ?? this.note),
    );
  }
}

/// Liest ein `examples`-Feld tolerant in eine String-Liste.
///
/// `null` (Feld fehlt) wird zu `['']` – wie bisher, damit die UI nie auf einen
/// leeren Index zugreift.
List<String> _parseStringList(dynamic value) {
  if (value == null) return [''];
  if (value is List) return value.map((e) => e.toString()).toList();
  return [value.toString()];
}

/// Day streak tracking for a user.
class DayStreak {
  final int current;
  final int longest;
  final String lastDate; // YYYY-MM-DD

  const DayStreak({
    this.current = 0,
    this.longest = 0,
    this.lastDate = '',
  });

  factory DayStreak.fromJson(Map<String, dynamic> json) {
    return DayStreak(
      current: json['current'] as int? ?? 0,
      longest: json['longest'] as int? ?? 0,
      lastDate: json['last_date']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'current': current,
        'longest': longest,
        'last_date': lastDate,
      };
}

/// Aggregierte User-Statistiken, berechnet aus EINEM UserData-Load
/// (neue/faellige/gelesene/gelernte Woerter plus Tagesstreak).
class UserStats {
  final int newCount;
  final int dueCount;
  final int readCount;
  final int learnedCount;
  final DayStreak streak;

  const UserStats({
    this.newCount = 0,
    this.dueCount = 0,
    this.readCount = 0,
    this.learnedCount = 0,
    this.streak = const DayStreak(),
  });
}

/// Sprachneutrales Ergebnis einer Antwortprüfung (Ticket #165).
///
/// Die Benutzer-Meldung entsteht erst in der UI aus diesem Wert und den
/// Übersetzungen (`lib/l10n/app_*.arb`). Vorher trug [AnswerCheckResult] einen
/// fest deutsch codierten `message`-String, der direkt angezeigt wurde.
enum AnswerOutcome {
  /// Antwort richtig, Wort noch nicht auf der höchsten Stufe.
  correct,

  /// Antwort richtig und Wort damit gelernt (`VocabManager.maxLevel`).
  correctMastered,

  /// Antwort falsch; die richtige Übersetzung steht in `correctWord`.
  wrong,

  /// Wort/Schlüssel ist im Wortschatz des Benutzers nicht vorhanden.
  wordNotFound,

  /// Unerwarteter Fehler im Antwort-Pfad (letzte Verteidigung).
  internalError,

  /// Antwort ausgewertet, Fortschritt aber NICHT gespeichert.
  notSaved,
}

/// Result of a word-answer check.
class AnswerCheckResult {
  final bool correct;
  final String? correctWord;
  final int? newLevel;

  /// Ergebnis-Kategorie für die lokalisierte Anzeige (Ticket #165).
  final AnswerOutcome outcome;

  final bool statusChanged;

  /// Kennzeichnet, dass die Antwort zwar ausgewertet, der daraus folgende
  /// Fortschritt aber NICHT persistiert werden konnte (Fehler transparent
  /// machen, ohne das Spiel abzubrechen).
  final bool persistenceFailed;

  const AnswerCheckResult({
    required this.correct,
    this.correctWord,
    this.newLevel,
    this.outcome = AnswerOutcome.correct,
    this.statusChanged = false,
    this.persistenceFailed = false,
  });
}

/// A word extracted from a language dictionary JSON file.
///
/// Bildet Verben, Adjektive, Nomen und Funktionswörter ab. Die Felder
/// `plural` und `note` sind optional (Ticket #98): Adjektive/Verben führen sie
/// nicht, Nomen dürfen `"plural": null` haben – beides ist gültig.
class LangDictWord {
  final String key;
  final String word;
  final String translation;
  final List<String> examples;

  /// Vollständige Pluralform inklusive Artikel (nur Nomen, z. B.
  /// „die Wohnungen"). `null` = kein Plural (z. B. „das Wasser").
  final String? plural;

  /// Hinweistext aus den Daten (z. B. „meist Singular", „no article").
  final String? note;

  const LangDictWord({
    required this.key,
    required this.word,
    required this.translation,
    this.examples = const [],
    this.plural,
    this.note,
  });

  /// Baut einen Eintrag aus einem Wörterbuch-JSON (Ticket #98).
  ///
  /// Fehlende oder `null`-Felder sind der Normalfall (Adjektive/Verben ohne
  /// `plural`/`note`) und liefern `null` statt eines Fehlers.
  factory LangDictWord.fromJson(String key, Map<String, dynamic> json) {
    return LangDictWord(
      key: key,
      word: json['word']?.toString() ?? '',
      translation: json['translation']?.toString() ?? '',
      examples: _parseStringList(json['examples']),
      plural: json['plural']?.toString(),
      note: json['note']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'word': word,
        'translation': translation,
        'examples': examples,
        if (plural != null) 'plural': plural,
        if (note != null) 'note': note,
      };
}

/// Data model for user data stored in data_{username}.json.
class UserData {
  final String uName;

  /// Muttersprache des Benutzers. Steuert die Übersetzungsrichtung
  /// (Felder `translation`/`examplesNative`) sowie die Grammatik-Anzeige –
  /// NICHT mehr, welche Kursdaten geladen werden.
  final String mLang;
  final Map<String, int> progress;
  final List<String> learnedLanguages;
  final Map<String, dynamic> language;

  /// Wortschatz getrennt je Zielsprache (Kurssprache), z. B. `'en'`, `'de'`,
  /// `'fr'`. Der Fortschritt (Level/Status/Dates) jedes Eintrags wird pro
  /// Sprache unabhängig geführt, damit mehrere Lernsprachen parallel möglich
  /// sind und der gewählte Kurs die passenden Daten liefert.
  final Map<String, Map<String, VocabEntry>> vocabByLang;
  final DayStreak? dayStreak;
  final int gameHighscore;
  final Map<String, int> crosswordBestTimes;
  final Map<String, int> fillInBestTimes;
  final List<String> selectedCourses;

  UserData({
    required this.uName,
    required this.mLang,
    required this.progress,
    required this.learnedLanguages,
    required this.language,
    Map<String, Map<String, VocabEntry>>? vocabByLang,
    /// Komfort-Parameter für einzelsprachige Anlage (Tests, createUserFile):
    /// platziert den Wortschatz in den `'de'`-Bucket.
    Map<String, VocabEntry> vocab = const {},
    this.dayStreak,
    this.gameHighscore = 0,
    this.crosswordBestTimes = const {},
    this.fillInBestTimes = const {},
    this.selectedCourses = const [],
  }) : vocabByLang = vocabByLang ??
            (vocab.isEmpty ? const {} : {'de': vocab});

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      uName: json['u_name']?.toString() ?? '',
      mLang: json['m_lang']?.toString() ?? 'de',
      progress: _parseProgress(json['progress']),
      learnedLanguages: List<String>.from(json['learned_languages'] ?? []),
      language: json['language'] as Map<String, dynamic>? ?? {},
      vocabByLang: _parseVocabByLang(json),
      dayStreak: json['day_streak'] is Map
          ? DayStreak.fromJson(json['day_streak'])
          : null,
      gameHighscore: json['game_highscore'] as int? ?? 0,
      crosswordBestTimes: _parseIntMap(json['crossword_best_times']),
      fillInBestTimes: _parseIntMap(json['fill_in_best_times']),
      selectedCourses: List<String>.from(json['selected_courses'] ?? []),
    );
  }

  /// Liest `vocab_by_lang`. Fallback: Altdaten mit einzelsprachigem `vocab`
  /// migrieren in die aus der Muttersprache abgeleitete Zielsprache des
  /// früheren Zweisprachen-Modells (`mLang 'de'` => Inhalt war englisch).
  static Map<String, Map<String, VocabEntry>> _parseVocabByLang(
      Map<String, dynamic> json) {
    final byLangRaw = json['vocab_by_lang'] as Map<String, dynamic>? ?? {};
    if (byLangRaw.isNotEmpty) {
      final result = <String, Map<String, VocabEntry>>{};
      byLangRaw.forEach((lang, value) {
        final entries = <String, VocabEntry>{};
        if (value is Map<String, dynamic>) {
          value.forEach((key, entry) {
            if (entry is Map<String, dynamic>) {
              entries[key] = VocabEntry.fromJson(key, entry);
            }
          });
        }
        if (entries.isNotEmpty) result[lang.toString()] = entries;
      });
      return result;
    }

    final legacy = json['vocab'] as Map<String, dynamic>? ?? {};
    if (legacy.isNotEmpty) {
      final mLang = json['m_lang']?.toString() ?? 'de';
      final legacyLang = mLang == 'de' ? 'en' : 'de';
      final entries = <String, VocabEntry>{};
      legacy.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          entries[key] = VocabEntry.fromJson(key, value);
        }
      });
      return entries.isEmpty ? const {} : {legacyLang: entries};
    }
    return const {};
  }

  Map<String, dynamic> toJson() {
    return {
      'u_name': uName,
      'm_lang': mLang,
      'progress': progress,
      'learned_languages': learnedLanguages,
      'language': language,
      'vocab_by_lang': vocabByLang.map((lang, entries) => MapEntry(
          lang, entries.map((key, value) => MapEntry(key, value.toJson())))),
      if (dayStreak != null) 'day_streak': dayStreak!.toJson(),
      if (gameHighscore > 0) 'game_highscore': gameHighscore,
      if (crosswordBestTimes.isNotEmpty)
        'crossword_best_times': crosswordBestTimes,
      if (fillInBestTimes.isNotEmpty) 'fill_in_best_times': fillInBestTimes,
      'selected_courses': selectedCourses,
    };
  }

  UserData copyWith({
    String? uName,
    String? mLang,
    Map<String, int>? progress,
    List<String>? learnedLanguages,
    Map<String, dynamic>? language,
    Map<String, Map<String, VocabEntry>>? vocabByLang,
    DayStreak? dayStreak,
    bool clearDayStreak = false,
    int? gameHighscore,
    Map<String, int>? crosswordBestTimes,
    Map<String, int>? fillInBestTimes,
    List<String>? selectedCourses,
  }) {
    return UserData(
      uName: uName ?? this.uName,
      mLang: mLang ?? this.mLang,
      progress: progress ?? this.progress,
      learnedLanguages: learnedLanguages ?? this.learnedLanguages,
      language: language ?? this.language,
      vocabByLang: vocabByLang ?? this.vocabByLang,
      dayStreak:
          clearDayStreak ? null : (dayStreak ?? this.dayStreak),
      gameHighscore: gameHighscore ?? this.gameHighscore,
      crosswordBestTimes: crosswordBestTimes ?? this.crosswordBestTimes,
      fillInBestTimes: fillInBestTimes ?? this.fillInBestTimes,
      selectedCourses: selectedCourses ?? this.selectedCourses,
    );
  }

  static Map<String, int> _parseProgress(dynamic p) {
    if (p is Map<String, dynamic>) {
      return p.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0));
    }
    return {'A1': 0, 'A2': 0, 'B1': 0, 'B2': 0, 'C1': 0, 'C2': 0};
  }

  static Map<String, int> _parseIntMap(dynamic p) {
    if (p is! Map) return const {};
    final result = <String, int>{};
    p.forEach((k, v) {
      final n = v is num ? v.toInt() : int.tryParse(v.toString());
      if (n != null) result[k.toString()] = n;
    });
    return result;
  }
}

/// App-level data (app_data.json).
class AppData {
  final List<String> registeredUser;
  final String loggedUName;
  final bool userLoggedIn;
  final bool stayLoggedIn;
  final int wordsPerSession;

  /// Gewählte Ablage der Benutzerdaten (Ticket #167).
  ///
  /// * `json`   – nur `data_app/files_user/data_<user>.json` (Altverhalten)
  /// * `shadow` – JSON ist maßgeblich, SQLite wird als Spiegel mitgeführt
  /// * `db`     – SQLite ist maßgeblich (Standard seit `1.43.1`)
  ///
  /// Fehlt der Schlüssel in einer bestehenden Datei, gilt [db]: Die
  /// JSON-Daten werden beim ersten Start einmalig migriert, danach nicht mehr
  /// beschrieben (sie bleiben als eingefrorene Sicherung liegen). Ist die
  /// Datenbank nicht verfügbar, fällt `StorageUserManager` auf [json] zurück.
  final String storageBackend;

  AppData({
    this.registeredUser = const [],
    this.loggedUName = '',
    this.userLoggedIn = false,
    this.stayLoggedIn = true,
    this.wordsPerSession = 3,
    this.storageBackend = 'db',
  });

  factory AppData.fromJson(Map<String, dynamic> json) {
    return AppData(
      registeredUser: List<String>.from(json['registered_user'] ?? []),
      loggedUName: json['logged_u_name']?.toString() ?? '',
      userLoggedIn: json['user_logged_in'] == true,
      stayLoggedIn: json['stay_logged_in'] ?? true,
      wordsPerSession: json['words_per_session'] as int? ?? 3,
      storageBackend: json['storage_backend']?.toString() ?? 'shadow',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registered_user': registeredUser,
      'logged_u_name': loggedUName,
      'user_logged_in': userLoggedIn,
      'stay_logged_in': stayLoggedIn,
      'words_per_session': wordsPerSession,
      'storage_backend': storageBackend,
    };
  }

  AppData copyWith({
    List<String>? registeredUser,
    String? loggedUName,
    bool? userLoggedIn,
    bool? stayLoggedIn,
    int? wordsPerSession,
    String? storageBackend,
  }) {
    return AppData(
      registeredUser: registeredUser ?? this.registeredUser,
      loggedUName: loggedUName ?? this.loggedUName,
      userLoggedIn: userLoggedIn ?? this.userLoggedIn,
      stayLoggedIn: stayLoggedIn ?? this.stayLoggedIn,
      wordsPerSession: wordsPerSession ?? this.wordsPerSession,
      storageBackend: storageBackend ?? this.storageBackend,
    );
  }
}

/// Model for a language course (language + level + category).
class LanguageCourse {
  final String id;
  final String languageCode;
  final String languageName;
  final String level;
  final String category;
  final String flagAsset;

  const LanguageCourse({
    required this.id,
    required this.languageCode,
    required this.languageName,
    required this.level,
    required this.category,
    required this.flagAsset,
  });
}

/// Levels, für die aktuell Kurs-Inhalte (Wörter/Grammatik) verfügbar sind.
/// Die Grammatik ist pro Level aufgeteilt (grammar_a1_de_en.json …), daher
/// sind alle CEFR-Level aktiv.
const Set<String> activeCourseLevels = {'A1', 'A2', 'B1', 'B2', 'C1', 'C2'};

/// All available courses in the app (derived from the language registry).
/// Startet mit den Seed-Sprachen (de/en/fr); nach dem Entdecken tatsächlich
/// vorhandener Wörterbücher ([refreshAvailableCourses]) kommen weitere Sprachen
/// automatisch hinzu. Öffentliche API (Typ `Map<String, LanguageCourse>`) bleibt
/// gleich, nur das Set wächst dynamisch.
Map<String, LanguageCourse> availableCourses = buildAvailableCourses();

/// Erweitert den Kurs-Katalog um die [sprachen], deren Wörterbücher gefunden
/// wurden. Aufruf nach dem Discovery in `initialize`.
void refreshAvailableCourses(Set<String> sprachen) => availableCourses =
    buildAvailableCourses(sprachen);

/// A category that groups vocabulary verb files into learnable units.
///
/// Categories are stored as data (not hardcoded in screens) so the grouping
/// of the 30 verbs can be adjusted easily without touching the UI. Each
/// category references its verb dict keys (file stem after the language
/// prefix, e.g. 'to_be', 'to_be_allowed_to').
class WordCategory {
  final String id;
  final int order;

  /// l10n key for the localized category title.
  final String titleKey;

  /// Verb dict keys belonging to this category.
  ///
  /// Leer bei Adjektiv-Kategorien (dort greift [adjectiveGroup], Ticket #91).
  final List<String> verbKeys;

  /// Gruppe der Adjektive (`size`, `quality`, `state`, `senses`, `feelings`,
  /// Ticket #91). `null` = Verb-Kategorie.
  ///
  /// Adjektive haben weder Zeitform noch Person; die Zugehörigkeit wird
  /// deshalb über die Gruppen-ID im Vocab-Key (`adj_<group>_<nr>`) bestimmt.
  final String? adjectiveGroup;

  /// Gruppe der Nomen (`people`, `home`, `food`, `work`, `leisure`,
  /// Ticket #98). `null` = andere Kategorie. Matching über `noun_<id>`.
  final String? nounGroup;

  /// Gruppe der Funktionswörter (`numbers`, `time`, `days`, `months`,
  /// `seasons`, `colors`, `prepositions`, `question_words`, `possessives`,
  /// Ticket #98). `null` = andere Kategorie. Matching über `func_<id>`.
  final String? functionGroup;

  const WordCategory({
    required this.id,
    required this.order,
    required this.titleKey,
    this.verbKeys = const [],
    this.adjectiveGroup,
    this.nounGroup,
    this.functionGroup,
  });

  /// true für Adjektiv-Kategorien (ohne Zeitformen/Personen, Ticket #91).
  bool get isAdjectiveCategory => adjectiveGroup != null;

  /// true für Nomen-Kategorien (Ticket #98).
  bool get isNounCategory => nounGroup != null;

  /// true für Funktionswort-Kategorien (Ticket #98).
  bool get isFunctionCategory => functionGroup != null;

  /// true für Kategorien ohne Zeitformen/Personen (Adjektive, Nomen,
  /// Funktionswörter). Solche Kategorien werden als flache Liste angezeigt.
  bool get isFlatCategory =>
      isAdjectiveCategory || isNounCategory || isFunctionCategory;

  /// Whether a vocab entry key (e.g. 'to_be_present_0') belongs to this
  /// category.
  ///
  /// Exakte Verb-Key-Zuordnung statt Prefix-Match: Treffer nur wenn
  /// [entryKey] exakt einem [verbKeys]-Element entspricht oder der per
  /// [vocabVerbKey] extrahierte Verb-Schlüssel exakt einem Element von
  /// [verbKeys] gleicht. Dadurch fällt z. B. 'to_be_allowed_to_present_0'
  /// nicht mehr fälschlich unter 'to_be'.
  ///
  /// Adjektiv-Kategorien (Ticket #91) matchen stattdessen über die Gruppe im
  /// Key (`adj_size_01` -> `size`).
  bool containsEntryKey(String entryKey) {
    final adj = adjectiveGroup;
    if (adj != null) return adjGroupOf(entryKey) == adj;
    final noun = nounGroup;
    if (noun != null) return nounGroupOf(entryKey) == noun;
    final func = functionGroup;
    if (func != null) return funcGroupOf(entryKey) == func;
    return verbKeys.any((vk) => entryKey == vk || vocabVerbKey(entryKey) == vk);
  }
}

/// Liefert die [WordCategory] zur Id oder null.
WordCategory? wordCategoryById(String? id) {
  if (id == null) return null;
  for (final c in courseWordCategories) {
    if (c.id == id) return c;
  }
  return null;
}

/// Eine Sammlung (Überkategorie) von Word-Kategorien, z. B. "Verben".
///
/// Ermöglicht Hierarchien wie "Erste Verben" (eine direkt lernbare Kategorie)
/// und "Weitere Verben" (mit 5 Unterkategorien). Später kommen weitere
/// Sammlungen wie "Nomen" oder "Sätze" dazu.
class WordCollection {
  final String id;
  final int order;

  /// l10n key for the localized collection title.
  final String titleKey;

  /// Ids der enthaltenen [WordCategory]s.
  final List<String> categoryIds;

  const WordCollection({
    required this.id,
    required this.order,
    required this.titleKey,
    required this.categoryIds,
  });

  /// Die enthaltenen Word-Kategorien (in [categoryIds]-Reihenfolge).
  List<WordCategory> get categories {
    final result = <WordCategory>[];
    for (final id in categoryIds) {
      final c = wordCategoryById(id);
      if (c != null) result.add(c);
    }
    return result;
  }
}

/// Liefert die [WordCollection] zur Id oder null.
WordCollection? wordCollectionById(String? id) {
  if (id == null) return null;
  for (final c in courseWordCollections) {
    if (c.id == id) return c;
  }
  return null;
}

/// Navigations-Argumente für den Sammlungs-Screen ([CollectionScreen]).
class CollectionScreenArgs {
  final String collectionId;

  const CollectionScreenArgs({required this.collectionId});
}

/// Navigations-Argumente für die Zwischenliste „Sammlungen“ einer
/// Dach-Kategorie ([TopCategoryScreen], Ticket #91).
class TopCategoryScreenArgs {
  final String topCategoryId;

  const TopCategoryScreenArgs({required this.topCategoryId});
}

/// The six vocabulary categories covering all 30 A1 verbs.
///
/// "Erste Verben" enthält die 5 Modalverben (können, wollen, sollen, dürfen,
/// müssen); die übrigen 25 Verben sind in 5 Gruppen à 5 Verben unter
/// "Weitere Verben" gesammelt.
///
/// Ticket #91: Dazu kommen fünf Adjektiv-Kategorien – je eine pro Gruppe aus
/// dem Datenfeld `group` der Adjektivdateien (`size`, `quality`, `state`,
/// `senses`, `feelings`, Reihenfolge = Datenreihenfolge). Sie haben weder
/// Zeitformen noch Personen und matchen über [WordCategory.adjectiveGroup].
const List<WordCategory> courseWordCategories = [
  WordCategory(
    id: 'erste_verben',
    order: 1,
    titleKey: 'catFirstVerbs',
    verbKeys: ['to_can', 'to_want', 'to_should', 'to_be_allowed_to', 'to_must'],
  ),
  WordCategory(
    id: 'grp_alltag',
    order: 2,
    titleKey: 'catGrpAlltag',
    verbKeys: ['to_be', 'to_have', 'to_need', 'to_like', 'to_see'],
  ),
  WordCategory(
    id: 'grp_bewegung',
    order: 3,
    titleKey: 'catGrpMovement',
    verbKeys: ['to_go', 'to_come', 'to_live', 'to_work', 'to_find'],
  ),
  WordCategory(
    id: 'grp_lernen',
    order: 4,
    titleKey: 'catGrpLearning',
    verbKeys: ['to_read', 'to_write', 'to_speak', 'to_understand', 'to_learn'],
  ),
  WordCategory(
    id: 'grp_arbeit',
    order: 5,
    titleKey: 'catGrpWork',
    verbKeys: ['to_buy', 'to_sell', 'to_make', 'to_begin', 'to_end'],
  ),
  WordCategory(
    id: 'grp_genuss',
    order: 6,
    titleKey: 'catGrpEnjoy',
    verbKeys: ['to_open', 'to_close', 'to_eat', 'to_drink', 'to_help'],
  ),
  // ── Adjektive (Ticket #91) – Reihenfolge = Reihenfolge in den Daten ──
  WordCategory(
    id: 'adj_size',
    order: 7,
    titleKey: 'catGrpSize',
    adjectiveGroup: 'size',
  ),
  WordCategory(
    id: 'adj_quality',
    order: 8,
    titleKey: 'catGrpQuality',
    adjectiveGroup: 'quality',
  ),
  WordCategory(
    id: 'adj_state',
    order: 9,
    titleKey: 'catGrpState',
    adjectiveGroup: 'state',
  ),
  WordCategory(
    id: 'adj_senses',
    order: 10,
    titleKey: 'catGrpSenses',
    adjectiveGroup: 'senses',
  ),
  WordCategory(
    id: 'adj_feelings',
    order: 11,
    titleKey: 'catGrpFeelings',
    adjectiveGroup: 'feelings',
  ),
  // ── Nomen (Ticket #98) – Reihenfolge = Reihenfolge in den Daten ──────
  WordCategory(
    id: 'noun_people',
    order: 12,
    titleKey: 'catGrpNounPeople',
    nounGroup: 'people',
  ),
  WordCategory(
    id: 'noun_home',
    order: 13,
    titleKey: 'catGrpNounHome',
    nounGroup: 'home',
  ),
  WordCategory(
    id: 'noun_food',
    order: 14,
    titleKey: 'catGrpNounFood',
    nounGroup: 'food',
  ),
  WordCategory(
    id: 'noun_work',
    order: 15,
    titleKey: 'catGrpNounWork',
    nounGroup: 'work',
  ),
  WordCategory(
    id: 'noun_leisure',
    order: 16,
    titleKey: 'catGrpNounLeisure',
    nounGroup: 'leisure',
  ),
  // ── Funktionswörter (Ticket #98) – Reihenfolge = Reihenfolge in den Daten ──
  WordCategory(
    id: 'func_numbers',
    order: 17,
    titleKey: 'catGrpFuncNumbers',
    functionGroup: 'numbers',
  ),
  WordCategory(
    id: 'func_time',
    order: 18,
    titleKey: 'catGrpFuncTime',
    functionGroup: 'time',
  ),
  WordCategory(
    id: 'func_days',
    order: 19,
    titleKey: 'catGrpFuncDays',
    functionGroup: 'days',
  ),
  WordCategory(
    id: 'func_months',
    order: 20,
    titleKey: 'catGrpFuncMonths',
    functionGroup: 'months',
  ),
  WordCategory(
    id: 'func_seasons',
    order: 21,
    titleKey: 'catGrpFuncSeasons',
    functionGroup: 'seasons',
  ),
  WordCategory(
    id: 'func_colors',
    order: 22,
    titleKey: 'catGrpFuncColors',
    functionGroup: 'colors',
  ),
  WordCategory(
    id: 'func_prepositions',
    order: 23,
    titleKey: 'catGrpFuncPrepositions',
    functionGroup: 'prepositions',
  ),
  WordCategory(
    id: 'func_question_words',
    order: 24,
    titleKey: 'catGrpFuncQuestionWords',
    functionGroup: 'question_words',
  ),
  WordCategory(
    id: 'func_possessives',
    order: 25,
    titleKey: 'catGrpFuncPossessives',
    functionGroup: 'possessives',
  ),
];

/// Die Lern-Sammlungen des "Lernen"-Screens: "Erste Verben" (direkt lernbar)
/// und "Weitere Verben" (Sammlung mit 5 Unterkategorien).
const List<WordCollection> courseWordCollections = [
  WordCollection(
    id: 'erste_verben',
    order: 1,
    titleKey: 'catFirstVerbs',
    categoryIds: ['erste_verben'],
  ),
  WordCollection(
    id: 'weitere_verben',
    order: 2,
    titleKey: 'catMoreVerbs',
    categoryIds: [
      'grp_alltag',
      'grp_bewegung',
      'grp_lernen',
      'grp_arbeit',
      'grp_genuss',
    ],
  ),
  // Ticket #91: die Adjektiv-Gruppen als eine Sammlung unter der
  // Dach-Kategorie „Adjektive“.
  WordCollection(
    id: 'adjectives',
    order: 3,
    titleKey: 'catAdjectives',
    categoryIds: [
      'adj_size',
      'adj_quality',
      'adj_state',
      'adj_senses',
      'adj_feelings',
    ],
  ),
  // Ticket #98: Nomen und Funktionswörter als je eine Sammlung unter ihrer
  // Dach-Kategorie (Gruppen = Datenreihenfolge).
  WordCollection(
    id: 'nouns',
    order: 4,
    titleKey: 'catNouns',
    categoryIds: [
      'noun_people',
      'noun_home',
      'noun_food',
      'noun_work',
      'noun_leisure',
    ],
  ),
  WordCollection(
    id: 'functions',
    order: 5,
    titleKey: 'catFunctions',
    categoryIds: [
      'func_numbers',
      'func_time',
      'func_days',
      'func_months',
      'func_seasons',
      'func_colors',
      'func_prepositions',
      'func_question_words',
      'func_possessives',
    ],
  ),
];

/// Eine Ueberkategorie (Dach-Ebene) ueber mehreren [WordCollection]s, z. B.
/// „Verben\". Ermoeglicht spaeter weitere Ueberkategorien (z. B. „Adjektive\")
/// auf gleicher Ebene, ohne die bestehende Sammlungs-Struktur umzubauen.
class CourseTopCategory {
  final String id;
  final int order;

  /// l10n key fuer den lokalisierten Titel der Ueberkategorie.
  final String titleKey;

  /// Ids der enthaltenen Sammlungen ([WordCollection]s).
  final List<String> collectionIds;

  const CourseTopCategory({
    required this.id,
    required this.order,
    required this.titleKey,
    required this.collectionIds,
  });

  /// Die enthaltenen Sammlungen (in [collectionIds]-Reihenfolge).
  List<WordCollection> get collections {
    final result = <WordCollection>[];
    for (final id in collectionIds) {
      final c = wordCollectionById(id);
      if (c != null) result.add(c);
    }
    return result;
  }
}

/// Die Ueberkategorien des Kurses: „Verben“ (zwei Sammlungen) und
/// „Adjektive“ (eine Sammlung mit fünf Gruppen, Ticket #91).
const List<CourseTopCategory> courseTopCategories = [
  CourseTopCategory(
    id: 'verbs',
    order: 1,
    titleKey: 'catVerbs',
    collectionIds: ['erste_verben', 'weitere_verben'],
  ),
  CourseTopCategory(
    id: 'adjectives',
    order: 2,
    titleKey: 'catAdjectives',
    collectionIds: ['adjectives'],
  ),
  // Ticket #98: Nomen und Funktionswörter als eigene Dach-Kategorien.
  CourseTopCategory(
    id: 'nouns',
    order: 3,
    titleKey: 'catNouns',
    collectionIds: ['nouns'],
  ),
  CourseTopCategory(
    id: 'functions',
    order: 4,
    titleKey: 'catFunctions',
    collectionIds: ['functions'],
  ),
];

/// Liefert die [CourseTopCategory] zur Id oder null.
CourseTopCategory? topCategoryById(String? id) {
  if (id == null) return null;
  for (final t in courseTopCategories) {
    if (t.id == id) return t;
  }
  return null;
}

/// Aggregierte Fortschritts-Zahlen einer Word-Kategorie.
class CategoryCounts {
  final int total;
  final int newCount;
  final int dueCount;
  final int readCount;
  final int learnedCount;

  const CategoryCounts({
    this.total = 0,
    this.newCount = 0,
    this.dueCount = 0,
    this.readCount = 0,
    this.learnedCount = 0,
  });

  bool get hasWords => total > 0;
}

/// Model for a question in the Turbo quiz.
class QuizQuestion {
  final String key;
  final String word;
  final String translation;
  final List<String> options; // 4 shuffled options incl. correct

  QuizQuestion({
    required this.key,
    required this.word,
    required this.translation,
    required this.options,
  });
}
