import 'dart:convert';
import 'dart:developer' show log;

import 'package:drift/drift.dart';

import '../models/app_models.dart';
import 'app_database.dart';

/// Datenzugriff auf die SQLite-Benutzerdaten (Ticket #167).
///
/// Diese Schicht kennt NUR Tabellen und `UserData` – keine Modus-Logik
/// (JSON/Schatten/DB) und keine Fehlerübersetzung; das macht
/// `StorageUserManager` (`lib/managers/storage_user_manager.dart`).
///
/// Zwei Grundsätze:
/// 1. **Ein Parser**: Die Rekonstruktion baut ein JSON-Objekt im Format der
///    früheren Benutzerdatei und übergibt es an [UserData.fromJson]. Dadurch
///    gibt es keinen zweiten, abweichenden Lesepfad.
/// 2. **Kein SQL-String mit Werten**: alle Werte laufen über Drift-Ausdrücke
///    (gebundene Variablen). `customSelect`/`customStatement` werden nur mit
///    konstanten Statements ohne Werteinsetzung benutzt (PRAGMA).
class UserDbStore {
  final AppDatabase db;

  UserDbStore(this.db);

  /// Werte der Spalte `game_records.game`.
  static const _gameCrossword = 'crossword';
  static const _gameFillIn = 'fillIn';

  /// `true`, wenn für [uName] ein Datensatz existiert.
  Future<bool> exists(String uName) async {
    final row = await (db.select(db.users)
          ..where((t) => t.uName.equals(uName))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  // ── Laden ─────────────────────────────────────────────────────
  /// Liest einen Benutzer vollständig (Stammdaten, alle Sprachen, Rekorde).
  ///
  /// `null`, wenn kein Datensatz existiert.
  Future<UserData?> load(String uName) async {
    final userRows = await (db.select(db.users)
          ..where((t) => t.uName.equals(uName)))
        .get();
    if (userRows.isEmpty) return null;
    final user = userRows.first;

    final vocabRows = await (db.select(db.vocabEntries)
          ..where((t) => t.uName.equals(uName)))
        .get();
    final recordRows = await (db.select(db.gameRecords)
          ..where((t) => t.uName.equals(uName)))
        .get();

    return _toUserData(user, vocabRows, recordRows);
  }

  /// Baut das JSON-Format der früheren `data_<user>.json` und parst es mit
  /// [UserData.fromJson] (gleiche Semantik für Defaults und Typen).
  UserData _toUserData(UserRow user, List<VocabRow> vocabRows,
      List<GameRecordRow> recordRows) {
    final vocabByLang = <String, Map<String, dynamic>>{};
    for (final row in vocabRows) {
      vocabByLang.putIfAbsent(row.lang, () => {})[row.wordKey] =
          _entryJson(row);
    }

    final crossword = <String, int>{};
    final fillIn = <String, int>{};
    for (final row in recordRows) {
      if (row.game == _gameCrossword) {
        crossword[row.recordKey] = row.value;
      } else if (row.game == _gameFillIn) {
        fillIn[row.recordKey] = row.value;
      }
    }

    final map = <String, dynamic>{
      'u_name': user.uName,
      'm_lang': user.mLang,
      'progress': _decode(user.progressJson, const <String, dynamic>{}),
      'learned_languages':
          _decode(user.learnedLanguagesJson, const <dynamic>[]),
      'language': _decode(user.legacyLanguageJson, const <String, dynamic>{}),
      'vocab_by_lang': vocabByLang,
      'game_highscore': user.gameHighscore,
      'crossword_best_times': crossword,
      'fill_in_best_times': fillIn,
      'selected_courses':
          _decode(user.selectedCoursesJson, const <dynamic>[]),
      if (user.dayStreakLastDate != null)
        'day_streak': {
          'current': user.dayStreakCurrent,
          'longest': user.dayStreakLongest,
          'last_date': user.dayStreakLastDate,
        },
    };
    return UserData.fromJson(map);
  }

  /// JSON eines Wortdatensatzes – exakt die Schlüssel, die
  /// `VocabEntry.fromJson` erwartet.
  Map<String, dynamic> _entryJson(VocabRow row) => {
        'word': row.word,
        'translation': row.translation,
        'examples': _decode(row.examplesJson, const <dynamic>[]),
        'examples_native':
            _decode(row.examplesNativeJson, const <dynamic>[]),
        'level': row.level,
        'status': row.status,
        'last_reviewed': row.lastReviewed,
        'review_due': row.reviewDue,
        if (row.plural != null) 'plural': row.plural,
        if (row.note != null) 'note': row.note,
      };

  /// `jsonDecode` mit Rückfall auf [fallback] – eine unlesbare Einzelspalte
  /// darf nicht die gesamte Benutzerdatei unbrauchbar machen.
  dynamic _decode(String raw, Object fallback) {
    if (raw.isEmpty) return fallback;
    try {
      return jsonDecode(raw);
    } catch (e) {
      log('user_db_store: Spalteninhalt nicht lesbar ($e) – Rückfall');
      return fallback;
    }
  }

  // ── Schreiben ─────────────────────────────────────────────────
  /// Schreibt [data] vollständig in die Datenbank – in EINER Transaktion
  /// (alles oder nichts) und als **Delta**: unveränderte Wörter werden weder
  /// gelöscht noch neu geschrieben.
  ///
  /// Wird im Schattenbetrieb (Spiegel) und im DB-Modus benutzt.
  Future<void> save(String uName, UserData data) async {
    await db.transaction(() async {
      await db.into(db.users).insertOnConflictUpdate(
            UsersCompanion.insert(
              uName: uName,
              mLang: Value(data.mLang),
              progressJson: Value(jsonEncode(data.progress)),
              learnedLanguagesJson: Value(jsonEncode(data.learnedLanguages)),
              selectedCoursesJson: Value(jsonEncode(data.selectedCourses)),
              legacyLanguageJson: Value(jsonEncode(data.language)),
              gameHighscore: Value(data.gameHighscore),
              dayStreakCurrent: Value(data.dayStreak?.current ?? 0),
              dayStreakLongest: Value(data.dayStreak?.longest ?? 0),
              dayStreakLastDate: Value(data.dayStreak?.lastDate),
              // `migratedAt`/`sourceSha256` bleiben bei einem Update erhalten
              // (nicht gesetzte Felder fasst Drift nicht an).
            ),
          );

      await _saveVocab(uName, data);
      await _saveRecords(uName, data);
    });
  }

  /// Wort-Delta: nur geänderte/neue Zeilen schreiben, verschwundene löschen.
  Future<void> _saveVocab(String uName, UserData data) async {
    final existingRows = await (db.select(db.vocabEntries)
          ..where((t) => t.uName.equals(uName)))
        .get();
    final existing = <String, VocabRow>{
      for (final row in existingRows) _vocabKey(row.lang, row.wordKey): row,
    };

    final upserts = <VocabEntriesCompanion>[];
    final seen = <String>{};
    for (final langEntry in data.vocabByLang.entries) {
      final lang = langEntry.key;
      for (final entry in langEntry.value.entries) {
        final key = _vocabKey(lang, entry.key);
        seen.add(key);
        final row = existing[key];
        if (row != null && _sameEntry(row, entry.value)) continue;
        upserts.add(_vocabCompanion(uName, lang, entry.value));
      }
    }

    for (final stale in existing.entries) {
      if (seen.contains(stale.key)) continue;
      final row = stale.value;
      await (db.delete(db.vocabEntries)
            ..where((t) =>
                t.uName.equals(uName) &
                t.lang.equals(row.lang) &
                t.wordKey.equals(row.wordKey)))
          .go();
    }

    if (upserts.isNotEmpty) {
      await db.batch((b) => b.insertAllOnConflictUpdate(
            db.vocabEntries,
            upserts,
          ));
    }
  }

  /// Rekorde sind klein (wenige Zeilen) – hier lohnt kein Delta.
  Future<void> _saveRecords(String uName, UserData data) async {
    await (db.delete(db.gameRecords)..where((t) => t.uName.equals(uName)))
        .go();
    final rows = <GameRecordsCompanion>[
      for (final e in data.crosswordBestTimes.entries)
        GameRecordsCompanion.insert(
            uName: uName,
            game: _gameCrossword,
            recordKey: e.key,
            value: e.value),
      for (final e in data.fillInBestTimes.entries)
        GameRecordsCompanion.insert(
            uName: uName, game: _gameFillIn, recordKey: e.key, value: e.value),
    ];
    if (rows.isEmpty) return;
    await db.batch((b) => b.insertAll(db.gameRecords, rows));
  }

  VocabEntriesCompanion _vocabCompanion(
          String uName, String lang, VocabEntry entry) =>
      VocabEntriesCompanion.insert(
        uName: uName,
        lang: lang,
        wordKey: entry.key,
        word: entry.word,
        translation: entry.translation,
        examplesJson: Value(jsonEncode(entry.examples)),
        examplesNativeJson: Value(jsonEncode(entry.examplesNative)),
        level: Value(entry.level),
        status: Value(entry.status),
        lastReviewed: Value(entry.lastReviewed),
        reviewDue: Value(entry.reviewDue),
        plural: Value(entry.plural),
        note: Value(entry.note),
      );

  /// Feldvergleich über das JSON-Format – nutzt denselben Serialisierer wie
  /// `UserData.toJson()`, damit keine Spalte „vergessen" werden kann.
  bool _sameEntry(VocabRow row, VocabEntry entry) =>
      deepEquals(_entryJson(row), entry.toJson());

  // ── Punktuelle Updates (Ticket #167, AC 1) ────────────────────
  //
  // Eine Antwort/ein Streak/ein Rekord schreibt genau eine Zeile – unabhängig
  // davon, wie viele Sprachen und Wörter der Benutzer hat.

  /// Aktualisiert NUR den Fortschritt eines Wortes.
  ///
  /// Rückgabe `false`, wenn das Wort (noch) nicht in der Datenbank steht –
  /// der Aufrufer kann dann `save` als Rückfall nutzen.
  Future<bool> updateVocabEntry(
    String uName,
    String lang,
    String wordKey, {
    required int level,
    required String status,
    String? lastReviewed,
    String? reviewDue,
  }) async {
    final rows = await (db.update(db.vocabEntries)
          ..where((t) =>
              t.uName.equals(uName) &
              t.lang.equals(lang) &
              t.wordKey.equals(wordKey)))
        .write(VocabEntriesCompanion(
      level: Value(level),
      status: Value(status),
      lastReviewed: Value(lastReviewed),
      reviewDue: Value(reviewDue),
    ));
    return rows > 0;
  }

  /// Aktualisiert NUR den Tagesstreak.
  Future<void> updateDayStreak(String uName, DayStreak streak) =>
      (db.update(db.users)..where((t) => t.uName.equals(uName))).write(
        UsersCompanion(
          dayStreakCurrent: Value(streak.current),
          dayStreakLongest: Value(streak.longest),
          dayStreakLastDate: Value(streak.lastDate),
        ),
      );

  /// Aktualisiert NUR den Highscore.
  Future<void> updateHighscore(String uName, int value) =>
      (db.update(db.users)..where((t) => t.uName.equals(uName)))
          .write(UsersCompanion(gameHighscore: Value(value)));

  /// Schreibt NUR einen Bestzeit-Eintrag ([game] = `crossword`/`fillIn`).
  Future<void> updateBestTime(
          String uName, String game, String recordKey, int value) =>
      db.into(db.gameRecords).insertOnConflictUpdate(GameRecordsCompanion.insert(
          uName: uName, game: game, recordKey: recordKey, value: value));

  /// Fügt fehlende Wörter hinzu; vorhandene Zeilen bleiben unverändert
  /// (der Fortschritt wird nie überschrieben).
  Future<void> insertVocabIfMissing(
      String uName, String lang, List<VocabEntry> entries) async {
    if (entries.isEmpty) return;
    final companions = [
      for (final entry in entries) _vocabCompanion(uName, lang, entry),
    ];
    await db.batch((b) => b.insertAll(db.vocabEntries, companions,
        mode: InsertMode.insertOrIgnore));
  }

  static String _vocabKey(String lang, String wordKey) =>
      '$lang\u0000$wordKey';

  /// Entfernt alle Daten von [uName] (Benutzer löschen).
  Future<void> delete(String uName) async {
    await db.transaction(() async {
      await (db.delete(db.vocabEntries)..where((t) => t.uName.equals(uName)))
          .go();
      await (db.delete(db.gameRecords)..where((t) => t.uName.equals(uName)))
          .go();
      await (db.delete(db.users)..where((t) => t.uName.equals(uName))).go();
    });
  }

  // ── Abgleich (Schattenbetrieb) ────────────────────────────────
  /// Vergleicht den JSON-Stand [expected] mit dem DB-Stand.
  ///
  /// Rückgabe: leere Liste = identisch; sonst eine Zeile je Abweichung
  /// (Pfad + beide Werte), damit der Bericht in den Einstellungen lesbar ist.
  Future<List<String>> diff(String uName, UserData expected) async {
    final actual = await load(uName);
    if (actual == null) return ['$uName: fehlt in der Datenbank'];
    return diffJsonDeep(expected.toJson(), actual.toJson());
  }

  Future<void> setMeta(String key, String? value) =>
      db.into(db.dbMeta).insertOnConflictUpdate(
            DbMetaCompanion.insert(metaKey: key, metaValue: Value(value)),
          );

  /// Vermerkt Herkunft und Zeitpunkt der Migration eines Benutzers.
  Future<void> markMigrated(
      String uName, String sourceSha256, DateTime at) async {
    await (db.update(db.users)..where((t) => t.uName.equals(uName))).write(
      UsersCompanion(
        sourceSha256: Value(sourceSha256),
        migratedAt: Value(at.toIso8601String()),
      ),
    );
  }

  Future<String?> getMeta(String key) async {
    final row = await (db.select(db.dbMeta)
          ..where((t) => t.metaKey.equals(key)))
        .getSingleOrNull();
    return row?.metaValue;
  }
}

/// Tiefer Vergleich zweier JSON-artiger Werte (Maps, Listen, Skalare).
///
/// Maps werden schlüsselbasiert verglichen (Reihenfolge egal), Listen
/// elementweise (Reihenfolge zählt) – genau die Semantik, die
/// `UserData.toJson()`/`VocabEntry.toJson()` erzeugen.
bool deepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !deepEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

/// Liefert die Abweichungen zwischen [a] (JSON-Quelle) und [b] (Datenbank)
/// als lesbare Zeilen. Leere Liste = identisch.
List<String> diffJsonDeep(Object? a, Object? b, {String path = ''}) {
  final out = <String>[];
  if (a is Map && b is Map) {
    final keys = <Object?>{...a.keys, ...b.keys};
    for (final key in keys) {
      final p = path.isEmpty ? '$key' : '$path.$key';
      if (!a.containsKey(key)) {
        out.add('$p: fehlt in JSON (DB=${_short(b[key])})');
        continue;
      }
      if (!b.containsKey(key)) {
        out.add('$p: fehlt in DB (JSON=${_short(a[key])})');
        continue;
      }
      out.addAll(diffJsonDeep(a[key], b[key], path: p));
    }
    return out;
  }
  if (a is List && b is List) {
    if (a.length != b.length) {
      out.add('$path: Anzahl ${a.length} ≠ ${b.length}');
    }
    final n = a.length < b.length ? a.length : b.length;
    for (var i = 0; i < n; i++) {
      out.addAll(diffJsonDeep(a[i], b[i], path: '$path[$i]'));
    }
    return out;
  }
  if (!deepEquals(a, b)) out.add('$path: ${_short(a)} ≠ ${_short(b)}');
  return out;
}

/// Kürzt Werte für den Bericht (lange Beispielsätze sonst unlesbar).
String _short(Object? value) {
  final text = value?.toString() ?? 'null';
  return text.length <= 60 ? text : '${text.substring(0, 57)}…';
}
