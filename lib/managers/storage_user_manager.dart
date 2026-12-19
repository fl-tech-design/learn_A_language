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
enum StorageMode {
  /// Nur JSON-Dateien (Altverhalten).
  json,

  /// JSON ist maßgeblich, SQLite wird als Spiegel mitgeführt.
  shadow,

  /// SQLite ist maßgeblich (nach Bestätigung durch den Nutzer).
  db;

  static StorageMode parse(String? raw) => switch (raw) {
        'db' => StorageMode.db,
        'json' => StorageMode.json,
        _ => StorageMode.shadow,
      };

  String get key => name;
}

/// Benutzerdaten-Ablage mit drei Modi (Ticket #167).
///
/// * [StorageMode.json]   – alles wie bisher über [UserManagerImpl].
/// * [StorageMode.shadow] – JSON bleibt maßgeblich; jede Speicherung wird
///   zusätzlich in SQLite gespiegelt und beim Start abgeglichen.
/// * [StorageMode.db]     – SQLite ist maßgeblich (nach `adoptDb()`).
///
/// Die Schreib-Warteschlange ([synchronized]) bleibt die des JSON-Managers:
/// es gibt weiterhin genau EINE Serialisierung für alle Schreiber, unabhängig
/// vom Modus.
///
/// Fehler der Datenbank dürfen die JSON-Daten NIE beschädigen: im
/// Schattenbetrieb wird ein DB-Fehler nur protokolliert, im DB-Modus als
/// [PersistenceException] an den Aufrufer gegeben (damit die Screens ihre
/// bestehenden Fehlerpfade behalten).
class StorageUserManager implements UserManager {
  final FileService _fileService;
  final UserManagerImpl _json;

  /// Relativer Pfad der Datenbankdatei im App-Datenverzeichnis.
  static const _dbPath = 'data_app/user_data.sqlite';
  static const _appDataPath = 'data_app/app_data.json';

  /// Obergrenze der Abweichungen, die im Bericht angezeigt werden.
  static const _maxReportLines = 20;

  AppDatabase? _db;
  UserDbStore? _store;

  StorageMode _requested = StorageMode.shadow;
  StorageMode _mode = StorageMode.json;
  String? _dbFailure;
  List<String> _lastCheck = const [];
  String? _lastCheckAt;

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

  /// Abweichungen des letzten Abgleichs (leer = JSON und DB stimmen überein).
  List<String> get lastCheck => _lastCheck;
  String? get lastCheckAt => _lastCheckAt;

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

    await _migrateMissingUsers(appData.registeredUser);

    _mode = _requested;
    if (_mode == StorageMode.shadow) await checkAll();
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
  Future<void> _migrateMissingUsers(List<String> users) async {
    final store = _store;
    if (store == null) return;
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
          log('storage: Migration $username weicht ab: $diff');
          StorageErrorBus.instance.report(StorageErrorKind.dbShadowFailed);
        }
      } catch (e) {
        log('storage: Migration von $username fehlgeschlagen ($e)');
        StorageErrorBus.instance.report(StorageErrorKind.dbShadowFailed);
      }
    }
  }

  // ── UserManager-Interface ─────────────────────────────────────
  @override
  Future<T> synchronized<T>(Future<T> Function() action) =>
      _json.synchronized(action);

  @override
  Future<String> createUserFile(
      String username, String mLang, Map<String, dynamic> languageDict) async {
    final message = await _json.createUserFile(username, mLang, languageDict);
    // Neuen Benutzer direkt in den Spiegel übernehmen (Delta-Save ist
    // idempotent, ein bereits vorhandener Benutzer wird nur aktualisiert).
    final store = _store;
    if (store != null) {
      try {
        final data = await _json.loadUserdata(username);
        if (data != null) await store.save(username, data);
      } catch (e) {
        log('storage: Spiegel für neuen Benutzer $username fehlgeschlagen ($e)');
      }
    }
    return message;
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

    // JSON ist maßgeblich (Modus json oder shadow).
    await _json.saveUserdata(username, data);

    if (_mode == StorageMode.shadow && store != null) {
      try {
        await store.save(username, data);
      } catch (e) {
        // Spiegel darf die maßgebliche JSON-Ablage niemals stören.
        log('storage: Spiegel-Speichern für $username fehlgeschlagen ($e)');
        StorageErrorBus.instance.report(StorageErrorKind.dbShadowFailed);
      }
    }
  }

  @override
  Future<void> addNewUserToList(String username) =>
      _json.addNewUserToList(username);

  @override
  Future<String> deleteUser(String username) async {
    final message = await _json.deleteUser(username);
    final store = _store;
    if (store != null) {
      try {
        await store.delete(username.trim());
      } catch (e) {
        log('storage: DB-Löschung für $username fehlgeschlagen ($e)');
      }
    }
    return message;
  }

  @override
  Future<void> changeLoginState({required bool newState}) =>
      _json.changeLoginState(newState: newState);

  @override
  Future<void> setLoggedUname(String loggedUname) =>
      _json.setLoggedUname(loggedUname);

  // ── Abgleich und Umschaltung ──────────────────────────────────
  /// Vergleicht für ALLE registrierten Benutzer den JSON-Stand mit der DB.
  ///
  /// Rückgabe: die Abweichungen (max. [_maxReportLines] Zeilen). Leer = alles
  /// identisch. Das Ergebnis ist zusätzlich über [lastCheck] abrufbar.
  Future<List<String>> checkAll() async {
    final store = _store;
    if (store == null) return const [];
    final users = (await _readAppData()).registeredUser;

    final problems = <String>[];
    for (final username in users) {
      if (problems.length >= _maxReportLines) break;
      try {
        final jsonData = await _json.loadUserdata(username);
        if (jsonData == null) continue;
        final diffs = await store.diff(username, jsonData);
        for (final line in diffs) {
          if (problems.length >= _maxReportLines) break;
          problems.add('$username: $line');
        }
      } catch (e) {
        problems.add('$username: Abgleich fehlgeschlagen ($e)');
      }
    }

    _lastCheck = problems;
    _lastCheckAt = DateTime.now().toIso8601String();
    try {
      await store.setMeta(DbMetaKeys.lastCheck,
          problems.isEmpty ? 'ok' : '${problems.length} Abweichung(en)');
      await store.setMeta(DbMetaKeys.lastCheckAt, _lastCheckAt);
    } catch (e) {
      log('storage: Abgleich-Ergebnis nicht speicherbar ($e)');
    }
    return problems;
  }

  /// Macht SQLite zur maßgeblichen Ablage – nur wenn der Abgleich fehlerfrei
  /// ist. Rückgabe `null` bei Erfolg, sonst ein Klartext-Fehler für die UI.
  Future<String?> adoptDb() async {
    final store = _store;
    if (store == null) {
      return 'Die Datenbank ist nicht verfügbar.';
    }
    final problems = await checkAll();
    if (problems.isNotEmpty) {
      return 'Der Abgleich ist nicht fehlerfrei '
          '(${problems.length} Abweichung(en)). Übernahme abgebrochen.';
    }
    await _writeBackend(StorageMode.db);
    _requested = StorageMode.db;
    _mode = StorageMode.db;
    return null;
  }

  /// Zurück auf JSON als maßgebliche Ablage (Rückfall, jederzeit möglich).
  Future<String?> revertToJson() async {
    await _writeBackend(StorageMode.json);
    _requested = StorageMode.json;
    _mode = StorageMode.json;
    return null;
  }

  /// Setzt den Schattenbetrieb wieder aktiv (JSON maßgeblich, DB Spiegel).
  Future<String?> useShadow() async {
    if (_store == null) return 'Die Datenbank ist nicht verfügbar.';
    await _writeBackend(StorageMode.shadow);
    _requested = StorageMode.shadow;
    _mode = StorageMode.shadow;
    await checkAll();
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
