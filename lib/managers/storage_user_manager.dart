import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;

import '../models/app_models.dart';
import '../services/app_database.dart';
import '../services/file_service.dart';
import '../services/storage_error_bus.dart';
import '../services/user_db_store.dart';
import 'user_manager.dart';

/// Gewählte Ablage der Benutzerdaten (Ticket #167).
///
/// Es gibt nur zwei Zustände: JSON-Dateien (Altverhalten/Notausgang) oder
/// SQLite (Standard seit `1.43.1`). Beim ersten Start nach dem Update werden
/// die JSON-Daten einmalig migriert und danach nicht mehr beschrieben.
enum StorageMode {
  /// Nur JSON-Dateien (Altverhalten, Notausgang).
  json,

  /// SQLite ist maßgeblich (Standard).
  db;

  static StorageMode parse(String? raw) => switch (raw) {
        'json' => StorageMode.json,
        // 'shadow' ist der Zwischenstand aus 1.43.0 und wird auf SQLite
        // abgebildet (der Schattenbetrieb existiert nicht mehr).
        'db' || 'shadow' => StorageMode.db,
        _ => StorageMode.db,
      };

  String get key => name;
}

/// Fehler beim Umschalten der Ablage (Ticket #165) – sprachneutral.
///
/// Die früheren Klartext-Meldungen (`'Die Datenbank ist nicht verfügbar.'`,
/// `'Übernahme fehlgeschlagen …'`) wurden in `lib/managers/` gebaut und direkt
/// angezeigt. Jetzt liefert der Manager diesen Wert, die Settings-Seite
/// übersetzt ihn über `AppLocalizations`.
enum StorageSwitchError {
  /// Keine Datenbankverbindung vorhanden – SQLite kann nicht maßgeblich werden.
  dbUnavailable,

  /// Der JSON-Stand eines Benutzers konnte nicht in die Datenbank übernommen
  /// werden (Details stehen im Log).
  takeoverFailed,
}

/// Benutzerdaten-Ablage mit zwei Modi (Ticket #167).
///
/// * [StorageMode.db]   – SQLite ist maßgeblich (Standard): Beim Start werden
///   fehlende Benutzer einmalig aus den JSON-Dateien migriert und feldweise
///   gegen die Quelle verifiziert; danach wird JSON nicht mehr beschrieben
///   (es bleibt als eingefrorene Sicherung liegen).
/// * [StorageMode.json] – Notausgang: alles wie bisher über [UserManagerImpl].
///
/// Die Schreib-Warteschlange ([synchronized]) bleibt die des JSON-Managers:
/// es gibt genau EINE Serialisierung für alle Schreiber.
///
/// DB-Fehler werden als [PersistenceException] an den Aufrufer gegeben (damit
/// die Screens ihre bestehenden Fehlerpfade behalten). Gelingt die Migration
/// nicht, bleibt die App bei den unveränderten JSON-Dateien.
class StorageUserManager implements UserManager {
  final FileService _fileService;
  final UserManagerImpl _json;

  /// Relativer Pfad der Datenbankdatei im App-Datenverzeichnis.
  static const _dbPath = 'data_app/user_data.sqlite';
  static const _appDataPath = 'data_app/app_data.json';

  AppDatabase? _db;
  UserDbStore? _store;

  StorageMode _requested = StorageMode.db;
  StorageMode _mode = StorageMode.json;
  String? _dbFailure;

  StorageUserManager(this._fileService, {bool enableDatabase = true})
      : _json = UserManagerImpl(_fileService),
        _databaseEnabled = enableDatabase;

  /// `false` = kein Datenbankzugriff (Widget-Tests ohne Dateisystem, oder
  /// bewusst nur JSON). Dann bleibt [initialize] folgenlos und der Modus ist
  /// [StorageMode.json].
  final bool _databaseEnabled;

  // ── Zustand für die UI ────────────────────────────────────────
  StorageMode get mode => _mode;
  StorageMode get requestedMode => _requested;
  bool get dbAvailable => _store != null;

  /// Klartext-Grund, warum die Datenbank nicht benutzt wird (`null` = ok).
  String? get dbFailure => _dbFailure;

  // ── Start ─────────────────────────────────────────────────────
  /// Öffnet die Datenbank, migriert fehlende Benutzer und setzt den Modus.
  ///
  /// Wird vom Startbildschirm **vor** dem Auto-Login aufgerufen. Wirft nie:
  /// jeder Fehler führt in den JSON-Modus (Rückfallpfad).
  Future<void> initialize() async {
    if (!_databaseEnabled) {
      _mode = StorageMode.json;
      return;
    }
    final appData = await _readAppData();
    _requested = StorageMode.parse(appData.storageBackend);
    if (_requested == StorageMode.json) {
      _mode = StorageMode.json;
      return;
    }

    try {
      final dir = await _fileService.appDir;
      final file = File('$dir/$_dbPath');
      await file.parent.create(recursive: true);
      final db = AppDatabase.openFile(file);
      if (!await db.integrityOk()) {
        await db.close();
        throw StateError('integrity_check lieferte nicht "ok"');
      }
      _db = db;
      _store = UserDbStore(db);
    } catch (e) {
      log('storage: Datenbank nicht verfügbar – Rückfall auf JSON ($e)');
      _dbFailure = e.toString();
      _mode = StorageMode.json;
      StorageErrorBus.instance.report(StorageErrorKind.dbUnavailable);
      return;
    }

    // Migration: fehlende Benutzer einmalig aus den JSON-Dateien übernehmen –
    // in EINER Transaktion je Benutzer, danach sofortige Feldverifikation.
    // Nur wenn ALLE verlustfrei übernommen wurden, wird SQLite maßgeblich;
    // sonst bleibt es bei den (unveränderten) JSON-Dateien.
    final migrationOk = await _migrateMissingUsers(appData.registeredUser);
    if (!migrationOk) {
      log('storage: Migration nicht fehlerfrei – JSON bleibt maßgeblich');
      _mode = StorageMode.json;
      StorageErrorBus.instance.report(StorageErrorKind.dbShadowFailed);
      return;
    }

    _mode = _requested;
    // Ziel dauerhaft festhalten (Altbestände kennen den Schlüssel noch nicht).
    if (appData.storageBackend != _requested.key) {
      await _writeBackend(_requested);
    }
  }

  Future<AppData> _readAppData() async {
    try {
      return AppData.fromJson(await _fileService.loadJson(_appDataPath));
    } on PersistenceException catch (e) {
      log('storage: app_data nicht lesbar – shadow als Wunsch ($e)');
      return AppData();
    }
  }

  /// Schreibt alle registrierten Benutzer, die in der DB noch fehlen, aus der
  /// JSON-Quelle hinein und verifiziert sie sofort.
  /// Schreibt alle registrierten Benutzer, die in der DB noch fehlen, aus der
  /// JSON-Quelle hinein und prüft sie sofort feldweise gegen die Quelle.
  ///
  /// Rückgabe `true`, wenn jeder Benutzer verlustfrei übernommen wurde. Bei
  /// einer Abweichung oder einem Fehler wird der DB-Datensatz des betroffenen
  /// Benutzers wieder entfernt (damit der nächste Start sauber migriert) und
  /// `false` geliefert – der Aufrufer bleibt dann bei den JSON-Dateien.
  Future<bool> _migrateMissingUsers(List<String> users) async {
    final store = _store;
    if (store == null) return false;
    var ok = true;
    for (final username in users) {
      try {
        if (await store.exists(username)) continue;
        final data = await _json.loadUserdata(username);
        if (data == null) continue;
        await store.save(username, data);
        await store.markMigrated(
          username,
          sha256.convert(utf8.encode(jsonEncode(data.toJson()))).toString(),
          DateTime.now(),
        );
        final diff = await store.diff(username, data);
        if (diff.isNotEmpty) {
          log('storage: Migration $username weicht ab (${diff.length}): '
              '${diff.take(5).join('; ')}');
          ok = false;
          await _dropMigrated(username);
        }
      } catch (e) {
        log('storage: Migration von $username fehlgeschlagen ($e)');
        ok = false;
        await _dropMigrated(username);
      }
    }
    return ok;
  }

  /// Entfernt einen unvollständig migrierten Datensatz, damit der nächste Start
  /// erneut migriert (kein „halb migriert"-Zustand bleibt bestehen).
  Future<void> _dropMigrated(String username) async {
    try {
      await _store?.delete(username);
    } catch (e) {
      log('storage: Teil-Migration von $username nicht entfernbar ($e)');
    }
  }

  // ── UserManager-Interface ─────────────────────────────────────
  @override
  Future<T> synchronized<T>(Future<T> Function() action) =>
      _json.synchronized(action);

  @override
  Future<CreateUserOutcome> createUserFile(
      String username, String mLang, Map<String, dynamic> languageDict) async {
    final store = _store;
    if (_mode == StorageMode.db && store != null) {
      // Im DB-Modus entsteht der Benutzer direkt in SQLite – es wird KEINE
      // neue JSON-Datei angelegt. Die Namensprüfung bleibt an der zentralen
      // Stelle `UserManagerImpl.safeUsername` (Whitelist).
      final normalized = _json.safeUsername(username);
      if (normalized == null) {
        throw PathRejectedException('data_app/files_user/data_$username.json',
            StateError('Ungültiger Benutzername "$username"'));
      }
      if (await store.exists(normalized)) {
        return CreateUserOutcome.alreadyExists;
      }
      await store.save(
          normalized,
          UserData(
            uName: normalized,
            mLang: mLang,
            progress: const {'A1': 0, 'A2': 0, 'B1': 0, 'B2': 0, 'C1': 0, 'C2': 0},
            learnedLanguages: const [],
            language: languageDict,
          ));
      return CreateUserOutcome.created;
    }

    final outcome = await _json.createUserFile(username, mLang, languageDict);
    if (store != null) {
      try {
        final data = await _json.loadUserdata(username);
        if (data != null) await store.save(username, data);
      } catch (e) {
        log('storage: DB-Übernahme für neuen Benutzer $username '
            'fehlgeschlagen ($e)');
      }
    }
    return outcome;
  }

  @override
  Future<UserData?> loadUserdata(String username) async {
    final store = _store;
    if (_mode == StorageMode.db && store != null) {
      try {
        return await store.load(username);
      } catch (e) {
        // DB ist maßgeblich: ein Lesefehler wird gemeldet, nicht verschluckt.
        StorageErrorBus.instance.report(StorageErrorKind.userDataUnloadable);
        throw PersistenceException('db:$username', e);
      }
    }
    return _json.loadUserdata(username);
  }

  @override
  Future<void> saveUserdata(String username, UserData data) async {
    final store = _store;
    if (_mode == StorageMode.db && store != null) {
      try {
        await store.save(username, data);
      } catch (e) {
        StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
        throw PersistenceException('db:$username', e);
      }
      return;
    }

    // Notausgang: JSON ist maßgeblich (kein Parallelschreiben).
    await _json.saveUserdata(username, data);
  }

  // ── Punktuelle Schreibpfade (Ticket #167, AC 1) ───────────────
  //
  // Im DB-Modus wird genau eine Zeile geschrieben. Im JSON-Notausgang werden
  // dieselben Aufrufe über [UserManagerImpl] nachgebildet (dort Komplett-Write).

  @override
  Future<void> updateVocabEntry(
    String username,
    String langCode,
    String wordKey, {
    required int level,
    required String status,
    String? lastReviewed,
    String? reviewDue,
  }) async {
    final store = _store;
    if (_mode == StorageMode.db && store != null) {
      try {
        final updated = await store.updateVocabEntry(
          username,
          langCode,
          wordKey,
          level: level,
          status: status,
          lastReviewed: lastReviewed,
          reviewDue: reviewDue,
        );
        if (!updated) {
          // Wort ist in der DB nicht vorhanden (z. B. Kurs noch nicht
          // importiert) – nicht stillschweigend verschlucken.
          log('storage: Wort $wordKey/$langCode fehlt in der DB');
          StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
        }
      } catch (e) {
        StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
        throw PersistenceException('db:$username', e);
      }
      return;
    }
    return _json.updateVocabEntry(username, langCode, wordKey,
        level: level,
        status: status,
        lastReviewed: lastReviewed,
        reviewDue: reviewDue);
  }

  @override
  Future<void> updateDayStreak(String username, DayStreak streak) async {
    final store = _store;
    if (_mode == StorageMode.db && store != null) {
      try {
        await store.updateDayStreak(username, streak);
      } catch (e) {
        StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
        throw PersistenceException('db:$username', e);
      }
      return;
    }
    return _json.updateDayStreak(username, streak);
  }

  @override
  Future<void> updateGameRecord(
      String username, GameRecordKind kind, String recordKey, int value) async {
    final store = _store;
    if (_mode == StorageMode.db && store != null) {
      try {
        switch (kind) {
          case GameRecordKind.highscore:
            await store.updateHighscore(username, value);
          case GameRecordKind.crossword:
            await store.updateBestTime(username, 'crossword', recordKey, value);
          case GameRecordKind.fillIn:
            await store.updateBestTime(username, 'fillIn', recordKey, value);
        }
      } catch (e) {
        StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
        throw PersistenceException('db:$username', e);
      }
      return;
    }
    return _json.updateGameRecord(username, kind, recordKey, value);
  }

  @override
  Future<void> insertVocabEntries(
      String username, String langCode, List<VocabEntry> entries) async {
    final store = _store;
    if (_mode == StorageMode.db && store != null) {
      try {
        await store.insertVocabIfMissing(username, langCode, entries);
      } catch (e) {
        StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
        throw PersistenceException('db:$username', e);
      }
      return;
    }
    return _json.insertVocabEntries(username, langCode, entries);
  }

  @override
  Future<void> addNewUserToList(String username) =>
      _json.addNewUserToList(username);

  @override
  Future<DeleteUserOutcome> deleteUser(String username) async {
    final outcome = await _json.deleteUser(username);
    final store = _store;
    if (store != null) {
      try {
        await store.delete(username.trim());
      } catch (e) {
        log('storage: DB-Löschung für $username fehlgeschlagen ($e)');
      }
    }
    return outcome;
  }

  @override
  Future<void> changeLoginState({required bool newState}) =>
      _json.changeLoginState(newState: newState);

  @override
  Future<void> setLoggedUname(String loggedUname) =>
      _json.setLoggedUname(loggedUname);

  // ── Umschaltung (Notausgänge) ─────────────────────────────────

  /// Macht SQLite (wieder) zur maßgeblichen Ablage.
  ///
  /// Übernimmt den aktuellen JSON-Stand ALLER registrierten Benutzer in die
  /// Datenbank und setzt das Flag. Rückgabe `null` bei Erfolg, sonst ein
  /// sprachneutraler [StorageSwitchError] für die UI (Ticket #165).
  Future<StorageSwitchError?> useDb() async {
    final store = _store;
    if (store == null) return StorageSwitchError.dbUnavailable;

    for (final username in (await _readAppData()).registeredUser) {
      try {
        final data = await _json.loadUserdata(username);
        if (data == null) continue;
        await store.save(username, data);
        await store.markMigrated(
          username,
          sha256.convert(utf8.encode(jsonEncode(data.toJson()))).toString(),
          DateTime.now(),
        );
      } catch (e) {
        log('storage: Übernahme von $username in die DB fehlgeschlagen ($e)');
        return StorageSwitchError.takeoverFailed;
      }
    }

    await _writeBackend(StorageMode.db);
    _requested = StorageMode.db;
    _mode = StorageMode.db;
    return null;
  }

  /// Zurück auf JSON als maßgebliche Ablage (Rückfall, jederzeit möglich).
  Future<StorageSwitchError?> revertToJson() async {
    await _writeBackend(StorageMode.json);
    _requested = StorageMode.json;
    _mode = StorageMode.json;
    return null;
  }

  Future<void> _writeBackend(StorageMode mode) async {
    try {
      await _fileService.updateJsonKey(
          _appDataPath, 'storage_backend', mode.key);
    } on PersistenceException catch (e) {
      log('storage: Modus konnte nicht gespeichert werden ($e)');
      StorageErrorBus.instance.report(StorageErrorKind.saveFailed);
    }
  }

  /// Schließt die Datenbankdatei (Tests, App-Ende).
  Future<void> close() async {
    final db = _db;
    _db = null;
    _store = null;
    await db?.close();
  }
}
