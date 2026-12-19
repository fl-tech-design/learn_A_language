import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'app_database.g.dart';

/// SQLite-Schema der Benutzerdaten (Ticket #167, Schattenbetrieb ab `1.43.0`).
///
/// Die Tabellen bilden `UserData` (`lib/models/app_models.dart`) 1:1 ab:
/// * [Users]        – Stammdaten, Fortschritt, Kurse, Tagesstreak, Highscore
/// * [VocabEntries] – je Sprache ein Datensatz pro Wort (Fortschritt + Texte)
/// * [GameRecords]  – `crossword_best_times` / `fill_in_best_times`
/// * [DbMeta]       – Schlüssel/Wert-Ablage für Migrations- und Abgleichzustand
///
/// Bewusst KEINE Logik in den Tabellen: alle Zugriffe laufen über generierte,
/// typisierte Queries in `UserManagerDbImpl` (`lib/managers/user_manager_db.dart`).
/// Rohe SQL-Strings mit eingesetzten Werten (`customSelect`/`customStatement`
/// mit Interpolation) sind unzulässig – Werte werden ausschließlich als
/// [Variable] gebunden (Schutz vor SQL-Injection).
///
/// Die kleinen Maps/Listen (`progress`, `learned_languages`,
/// `selected_courses`, `language`) liegen als JSON-Text in einer Spalte. Das
/// hält die Migration verlustfrei und den Vergleich mit der JSON-Quelle
/// eindeutig; sie werden nie einzeln abgefragt.
@DataClassName('UserRow')
class Users extends Table {
  TextColumn get uName => text()();

  TextColumn get mLang => text().withDefault(const Constant('de'))();

  /// `progress` als JSON-Objekt `{"A1":0,...}`.
  TextColumn get progressJson => text().withDefault(const Constant('{}'))();

  /// `learned_languages` als JSON-Liste.
  TextColumn get learnedLanguagesJson =>
      text().withDefault(const Constant('[]'))();

  /// `selected_courses` als JSON-Liste.
  TextColumn get selectedCoursesJson =>
      text().withDefault(const Constant('[]'))();

  /// Altes, eingebettetes `language`-Feld (Altbestände) – unverändert
  /// übernommen, damit die Verifikation Zeichen für Zeichen vergleichen kann.
  TextColumn get legacyLanguageJson =>
      text().withDefault(const Constant('{}'))();

  IntColumn get gameHighscore => integer().withDefault(const Constant(0))();

  IntColumn get dayStreakCurrent => integer().withDefault(const Constant(0))();

  IntColumn get dayStreakLongest => integer().withDefault(const Constant(0))();

  /// `null` = kein Tagesstreak vorhanden (`DayStreak` war `null`).
  TextColumn get dayStreakLastDate => text().nullable()();

  /// SHA-256 der JSON-Quelldatei, aus der migriert wurde.
  TextColumn get sourceSha256 => text().nullable()();

  /// Zeitpunkt der Migration (ISO-8601).
  TextColumn get migratedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {uName};
}

/// Ein Datensatz pro Wort und Sprache (`vocab_by_lang`).
///
/// Fortschritt (`level`, `status`, `last_reviewed`, `review_due`) und Texte
/// (`word`, `translation`, `examples`, `examples_native`, `plural`, `note`)
/// liegen zusammen, damit `loadUserdata` ein `UserData` vollständig
/// rekonstruieren kann, ohne die Pack-Dicts zu lesen.
@DataClassName('VocabRow')
class VocabEntries extends Table {
  TextColumn get uName => text()();

  TextColumn get lang => text()();

  TextColumn get wordKey => text()();

  TextColumn get word => text()();

  TextColumn get translation => text()();

  /// `examples` als JSON-Liste.
  TextColumn get examplesJson => text().withDefault(const Constant('[]'))();

  /// `examples_native` als JSON-Liste.
  TextColumn get examplesNativeJson =>
      text().withDefault(const Constant('[]'))();

  IntColumn get level => integer().withDefault(const Constant(0))();

  TextColumn get status => text().withDefault(const Constant('new'))();

  TextColumn get lastReviewed => text().nullable()();

  TextColumn get reviewDue => text().nullable()();

  TextColumn get plural => text().nullable()();

  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {uName, lang, wordKey};
}

/// Spielrekorde (`crossword_best_times`, `fill_in_best_times`).
///
/// [game] ist `crossword` oder `fillIn`; [recordKey] ist der Schlüssel der
/// jeweiligen Map im JSON (z. B. Level oder Kategorie).
@DataClassName('GameRecordRow')
class GameRecords extends Table {
  TextColumn get uName => text()();

  TextColumn get game => text()();

  TextColumn get recordKey => text()();

  IntColumn get value => integer()();

  @override
  Set<Column> get primaryKey => {uName, game, recordKey};
}

/// Interner Zustand der Datenbank (Migrationsmarker, Abgleich-Ergebnis).
@DataClassName('MetaRow')
class DbMeta extends Table {
  TextColumn get metaKey => text()();

  TextColumn get metaValue => text().nullable()();

  @override
  Set<Column> get primaryKey => {metaKey};
}

/// Schlüssel in [DbMeta].
abstract final class DbMetaKeys {
  /// Zeitpunkt, an dem die JSON-Daten eines Benutzers in die DB geschrieben
  /// wurden (ISO-8601).
  static const migratedAt = 'migrated_at';

  /// Ergebnis des letzten Abgleichs JSON ↔ DB (`ok` oder Diff-Text).
  static const lastCheck = 'last_check';

  /// Zeitpunkt des letzten Abgleichs (ISO-8601).
  static const lastCheckAt = 'last_check_at';
}

/// Drift-Datenbank der Benutzerdaten (Ticket #167).
///
/// `schemaVersion` wird bei jeder Schemaänderung erhöht; der passende Schritt
/// gehört dann in [migration] (Drift führt ihn in einer Transaktion aus).
@DriftDatabase(tables: [Users, VocabEntries, GameRecords, DbMeta])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Öffnet die Datenbank als Datei im App-Datenverzeichnis.
  ///
  /// `createInBackground` legt die Arbeit in einen eigenen Isolate – der
  /// UI-Thread bleibt frei (wichtig im Antwort-Pfad).
  AppDatabase.openFile(File file)
      : super(NativeDatabase.createInBackground(file));

  /// In-Memory-Variante für Tests (kein Dateisystem nötig).
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          // WAL: Schreibvorgänge blockieren keine Leser und sind nach einem
          // Absturz wiederherstellbar (Ersatz für die frühere `.bak`-Rettung
          // der Benutzerdatei).
          await customStatement('PRAGMA journal_mode=WAL');
        },
      );

  /// Prüft die Integrität der Datenbankdatei (`PRAGMA integrity_check`).
  ///
  /// `true`, wenn SQLite `ok` meldet. Wird beim Start ausgewertet: bei `false`
  /// bleibt die App im JSON-Modus (Rückfallpfad).
  Future<bool> integrityOk() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    if (rows.isEmpty) return false;
    final value = rows.first.data.values.first;
    return value?.toString().toLowerCase() == 'ok';
  }
}


