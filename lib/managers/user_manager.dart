import 'dart:async' show Completer;
import 'dart:convert' show jsonDecode;
import 'dart:developer' show log;
import 'dart:io';

import '../models/app_models.dart';
import '../services/file_service.dart';
import '../services/storage_error_bus.dart';

/// Art eines Spielrekords (Ticket #167).
///
/// `crossword`/`fillIn` landen in `game_records`, `highscore` in der
/// Benutzerzeile (`game_highscore`).
enum GameRecordKind { crossword, fillIn, highscore }

/// Ergebnis von [UserManager.createUserFile] (Ticket #165).
///
/// Ersetzt den früheren Klartext-Rückgabewert. `UserState.registerUser` hatte
/// darin nach dem deutschen Wort `erfolgreich` gesucht – eine Logik, die an
/// einer Benutzer-Meldung hing und mit der Lokalisierung gebrochen wäre.
enum CreateUserOutcome {
  /// Benutzer wurde angelegt.
  created,

  /// Es existiert bereits eine Benutzerdatei mit diesem Namen.
  alreadyExists,

  /// Bestehende Daten des Namens sind beschädigt (nicht lesbar).
  existingDataCorrupt,
}

/// Ergebnis von [UserManager.deleteUser] (Ticket #165).
enum DeleteUserOutcome {
  /// Benutzer wurde aus der Liste entfernt und die Datei(en) gelöscht.
  deleted,

  /// Es wurde kein (getrimmter) Benutzername übergeben.
  noUsername,

  /// Name steht nicht in der Liste der registrierten Benutzer.
  notRegistered,

  /// `app_data.json` konnte nicht geschrieben werden.
  saveFailed,

  /// Benutzer entfernt, aber mindestens eine Datei blieb liegen.
  fileNotRemoved,
}

/// Pure user management logic — interface extracted from the former static
/// UserManager class (point2, Commit A).
abstract class UserManager {
  Future<CreateUserOutcome> createUserFile(
      String username, String mLang, Map<String, dynamic> languageDict);
  Future<UserData?> loadUserdata(String username);
  Future<void> saveUserdata(String username, UserData data);
  Future<void> addNewUserToList(String username);
  Future<DeleteUserOutcome> deleteUser(String username);
  Future<void> changeLoginState({required bool newState});
  Future<void> setLoggedUname(String loggedUname);

  /// Führt [action] in der gemeinsamen Schreib-Warteschlange für
  /// Benutzerdaten aus (Ticket #164).
  ///
  /// Alle Zugriffe, die Benutzerdaten lesen, ändern und zurückschreiben
  /// (`loadUserdata` → `copyWith` → `saveUserdata`), laufen hierüber. Die
  /// Blöcke werden in Aufruf-Reihenfolge nacheinander ausgeführt, damit sich
  /// parallele Schreiber (Antwort, Tagesstreak, Spielrekord, Settings …) nicht
  /// gegenseitig überschreiben. Ein Fehler in [action] wird an den Aufrufer
  /// weitergegeben, die Warteschlange läuft danach weiter.
  ///
  /// Blöcke dürfen NICHT verschachtelt werden: ein innerer Aufruf wartet auf
  /// den äusseren und blockiert die Warteschlange dauerhaft.
  Future<T> synchronized<T>(Future<T> Function() action);

  // ── Punktuelle Schreibpfade (Ticket #167, AC 1) ───────────────
  //
  // Diese vier Methoden ersetzen im Antwort-Pfad `saveUserdata`: es wird nur
  // der betroffene Datensatz geschrieben, nicht die gesamte Benutzerdatei.

  /// Schreibt NUR den Fortschritt eines Wortes der Kurssprache [langCode].
  ///
  /// `lastReviewed`/`reviewDue` werden mitgeschrieben; `null` bedeutet: Feld
  /// leeren (z. B. `review_due` bei „gelernt").
  Future<void> updateVocabEntry(
    String username,
    String langCode,
    String wordKey, {
    required int level,
    required String status,
    String? lastReviewed,
    String? reviewDue,
  });

  /// Schreibt NUR den Tagesstreak.
  Future<void> updateDayStreak(String username, DayStreak streak);

  /// Schreibt NUR einen Spielrekord (Bestzeit bzw. Highscore).
  Future<void> updateGameRecord(
      String username, GameRecordKind kind, String recordKey, int value);

  /// Fügt Wörter hinzu, die noch nicht vorhanden sind; bestehende Einträge
  /// (inkl. Fortschritt) bleiben unangetastet.
  Future<void> insertVocabEntries(
      String username, String langCode, List<VocabEntry> entries);
}

/// Concrete implementation backed by [FileService].
class UserManagerImpl implements UserManager {
  final FileService _fileService;

  UserManagerImpl(this._fileService);

  static const _appDataPath = 'data_app/app_data.json';

  /// Warteschlange für Schreibzugriffe auf Benutzerdaten (Ticket #164).
  /// Jeder Block läuft erst, wenn der vorherige abgeschlossen ist.
  Future<void> _writeQueue = Future.value();

  @override
  Future<T> synchronized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _writeQueue = _writeQueue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        // Fehler an den Aufrufer geben, die Kette selbst bleibt intakt.
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  /// Erlaubte Zeichen für Benutzernamen: Buchstaben, Ziffern, `_`, `-`.
  /// Benutzernamen gehen direkt in Dateipfade ein – deshalb die Whitelist.
  static final RegExp _userNamePattern = RegExp(r'^[A-Za-z0-9_-]+$');

  /// ZENTRALE Username-Validierung: Alle Pfad-relevanten Operationen laufen
  /// über diese eine Stelle. Geliefert wird der getrimmte Name, wenn er der
  /// Whitelist entspricht, sonst `null`. Damit kann ein Benutzername niemals
  /// `..`, `/`, `\`, Laufwerksbuchstaben oder andere Pfadprimitive enthalten.
  String? safeUsername(String username) {
    final trimmed = username.trim();
    if (trimmed.isEmpty || !_userNamePattern.hasMatch(trimmed)) return null;
    return trimmed;
  }

  @override
  Future<CreateUserOutcome> createUserFile(
      String username, String mLang, Map<String, dynamic> languageDict) async {
    final normalized = safeUsername(username);
    if (normalized == null) {
      // Einheitlicher Validierungs-Fehlerkanal: Derselbe Fall (unsicherer
      // Benutzername) wird in saveUserdata/addNewUserToList/setLoggedUname
      // ebenfalls als PathRejectedException gemeldet (Befund A4).
      throw PathRejectedException('data_app/files_user/data_$username.json',
          StateError('Ungültiger Benutzername "$username"'));
    }

    final filePath = 'data_app/files_user/data_$normalized.json';
    Map<String, dynamic> existing;
    try {
      existing = await _fileService.loadJson(filePath);
    } on PersistenceException catch (e) {
      log('createUserFile: Bestandsdaten für $normalized korrupt ($e)');
      return CreateUserOutcome.existingDataCorrupt;
    }
    if (existing.isNotEmpty) {
      return CreateUserOutcome.alreadyExists;
    }

    final userData = UserData(
      uName: normalized,
      mLang: mLang,
      progress: const {'A1': 0, 'A2': 0, 'B1': 0, 'B2': 0, 'C1': 0, 'C2': 0},
      learnedLanguages: const [],
      language: languageDict,
    );

    await _fileService.saveJson(filePath, userData.toJson());
    return CreateUserOutcome.created;
  }

  @override
  Future<UserData?> loadUserdata(String username) async {
    final name = safeUsername(username);
    if (name == null) {
      log('loadUserdata: ungültiger Benutzername "$username" – kein Dateizugriff');
      return null;
    }
    final raw =
        await _fileService.loadJson('data_app/files_user/data_$name.json');
    if (raw.isEmpty) return null;
    return UserData.fromJson(raw);
  }

  @override
  Future<void> saveUserdata(String username, UserData data) async {
    final name = safeUsername(username);
    if (name == null) {
      throw PathRejectedException('data_app/files_user/data_$username.json',
          StateError('Ungültiger Benutzername "$username"'));
    }
    await _fileService.saveJson(
        'data_app/files_user/data_$name.json', data.toJson());
  }

  // ── Punktuelle Schreibpfade (JSON-Notausgang, Ticket #167) ────
  //
  // Im JSON-Modus bleibt es technisch ein Komplett-Write; die API ist aber
  // dieselbe wie im DB-Modus, damit alle Aufrufer identisch bleiben.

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
    final ud = await loadUserdata(username);
    if (ud == null) return;
    final vocab = ud.vocabByLang[langCode];
    final entry = vocab?[wordKey];
    if (vocab == null || entry == null) return;

    final updated = Map<String, VocabEntry>.from(vocab)
      ..[wordKey] = entry.copyWith(
        level: level,
        status: status,
        lastReviewed: lastReviewed,
        reviewDue: reviewDue,
        clearLastReviewed: lastReviewed == null,
        clearReviewDue: reviewDue == null,
      );
    await saveUserdata(username,
        ud.copyWith(vocabByLang: {...ud.vocabByLang, langCode: updated}));
  }

  @override
  Future<void> updateDayStreak(String username, DayStreak streak) async {
    final ud = await loadUserdata(username);
    if (ud == null) return;
    await saveUserdata(username, ud.copyWith(dayStreak: streak));
  }

  @override
  Future<void> updateGameRecord(
      String username, GameRecordKind kind, String recordKey, int value) async {
    final ud = await loadUserdata(username);
    if (ud == null) return;
    switch (kind) {
      case GameRecordKind.highscore:
        await saveUserdata(username, ud.copyWith(gameHighscore: value));
      case GameRecordKind.crossword:
        final times = Map<String, int>.from(ud.crosswordBestTimes)
          ..[recordKey] = value;
        await saveUserdata(username, ud.copyWith(crosswordBestTimes: times));
      case GameRecordKind.fillIn:
        final times = Map<String, int>.from(ud.fillInBestTimes)
          ..[recordKey] = value;
        await saveUserdata(username, ud.copyWith(fillInBestTimes: times));
    }
  }

  @override
  Future<void> insertVocabEntries(
      String username, String langCode, List<VocabEntry> entries) async {
    if (entries.isEmpty) return;
    final ud = await loadUserdata(username);
    if (ud == null) return;

    final vocab =
        Map<String, VocabEntry>.from(ud.vocabByLang[langCode] ?? const {});
    var changed = false;
    for (final entry in entries) {
      if (vocab.containsKey(entry.key)) continue;
      vocab[entry.key] = entry;
      changed = true;
    }
    if (!changed) return;
    await saveUserdata(username,
        ud.copyWith(vocabByLang: {...ud.vocabByLang, langCode: vocab}));
  }

  @override
  Future<void> addNewUserToList(String username) async {
    final name = safeUsername(username);
    if (name == null) {
      throw PathRejectedException('data_app/app_data.json',
          StateError('Ungültiger Benutzername "$username"'));
    }
    final appData = await _readAppData();
    final users = List<String>.from(appData.registeredUser);
    if (!users.contains(name)) {
      users.add(name);
    }
    await _saveAppDataSilently(
        appData.copyWith(registeredUser: users).toJson(), 'addNewUserToList');
  }

  @override
  Future<DeleteUserOutcome> deleteUser(String username) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty) {
      return DeleteUserOutcome.noUsername;
    }

    final appData = await _readAppData();
    final users = List<String>.from(appData.registeredUser);

    if (!users.contains(trimmed)) {
      return DeleteUserOutcome.notRegistered;
    }

    users.remove(trimmed);

    var loggedUName = appData.loggedUName;
    var userLoggedIn = appData.userLoggedIn;
    if (loggedUName == trimmed) {
      loggedUName = '';
      userLoggedIn = false;
    }

    final saveFailed = await _saveAppDataSilently(
        appData
            .copyWith(
                registeredUser: users,
                loggedUName: loggedUName,
                userLoggedIn: userLoggedIn)
            .toJson(),
        'deleteUser');
    if (saveFailed) {
      return DeleteUserOutcome.saveFailed;
    }

    // Datei(en) über den FileService löschen: Die zentrale Containment-Prüfung
    // gilt auch fürs Löschen. So bleiben Legacy-Profile (Namen ausserhalb der
    // Whitelist, z. B. Umlaute/Leerzeichen) sicher entfernbar, während
    // manipulierte Namen (Traversal) NIE Dateien ausserhalb des files_user-
    // Ordners löschen können. Ablehnungen werden gemeldet, nie verschwiegen.
    var fileLeft = false;
    for (final suffix in const ['.json', '.json.bak']) {
      final rel = 'data_app/files_user/data_$trimmed$suffix';
      try {
        await _fileService.deleteFile(rel);
      } on PathRejectedException catch (e) {
        log('deleteUser: $rel sicher nicht löschbar ($e)');
        fileLeft = true;
      } on PersistenceException catch (e) {
        log('deleteUser: $rel konnte nicht gelöscht werden ($e)');
        fileLeft = true;
      }
    }
    if (fileLeft) {
      return DeleteUserOutcome.fileNotRemoved;
    }
    return DeleteUserOutcome.deleted;
  }

  @override
  Future<void> changeLoginState({required bool newState}) async {
    final appData = await _readAppData();
    await _saveAppDataSilently(
        appData.copyWith(userLoggedIn: newState).toJson(), 'changeLoginState');
  }

  @override
  Future<void> setLoggedUname(String loggedUname) async {
    final name = safeUsername(loggedUname);
    if (name == null) {
      throw PathRejectedException('data_app/app_data.json',
          StateError('Ungültiger Benutzername "$loggedUname"'));
    }
    final appData = await _readAppData();
    await _saveAppDataSilently(
        appData.copyWith(loggedUName: name).toJson(), 'setLoggedUname');
  }

  /// Liest `app_data.json` robust: Ist die Datei beschädigt (auch `.bak`),
  /// wird die Benutzerliste aus den vorhandenen `data_*.json`-Dateien
  /// rekonstruiert – es wird NIE ein Default-`AppData` zurückgegeben, das
  /// beim nächsten Write registrierte Profile verschwinden ließe.
  Future<AppData> _readAppData() async {
    try {
      final raw = await _fileService.loadJson(_appDataPath);
      return AppData.fromJson(raw);
    } on PersistenceException catch (e) {
      log('user_manager: app_data unlesbar – rekonstruiere Benutzerliste ($e)');
      try {
        final recovered = await recoverAppData(_fileService);
        StorageErrorBus.instance.report(StorageErrorKind.appDataRecovered);
        return recovered;
      } catch (e2) {
        // Extremfall: auch das Verzeichnis ist nicht lesbar. Dann schlagen
        // Writes ohnehin fehl – eine Default-AppData wird nicht geschrieben.
        log('user_manager: Rekonstruktion fehlgeschlagen ($e2)');
        StorageErrorBus.instance.report(StorageErrorKind.saveFailed);
        return AppData();
      }
    }
  }

  /// Speichert `app_data` und schluckt Fehler NICHT: sie werden geloggt und
  /// über den [StorageErrorBus] sichtbar gemacht; zurückgegeben wird, ob der
  /// Write fehlschlug (Aufrufer können dann abbrechen statt blind weiterzumachen).
  Future<bool> _saveAppDataSilently(Map<String, dynamic> json, String from) async {
    try {
      await _fileService.saveJson(_appDataPath, json);
      return false;
    } on PersistenceException catch (e) {
      log('user_manager: app_data-Save aus $from fehlgeschlagen ($e)');
      StorageErrorBus.instance.report(StorageErrorKind.saveFailed);
      return true;
    }
  }
}

/// Rekonstruiert die registrierte Benutzerliste aus den vorhandenen
/// User-Dateien (`data_app/files_user/data_*.json`).
///
/// Es werden nur echte User-Dateien berücksichtigt – `.bak`/`.tmp`-Artefakte
/// und Dateien ohne gültiges `u_name`-Feld werden ignoriert.
Future<AppData> recoverAppData(FileService fs) async {
  final dir = await fs.appDir;
  final filesDir = Directory('$dir/data_app/files_user');
  final users = <String>[];
  if (await filesDir.exists()) {
    await for (final entity in filesDir.list()) {
      if (entity is! File) continue;
      final fname = entity.uri.pathSegments.last;
      if (!fname.startsWith('data_') || !fname.endsWith('.json')) continue;
      if (fname.endsWith('.json.bak') || fname.endsWith('.tmp')) continue;
      try {
        final decoded = jsonDecode(await entity.readAsString());
        if (decoded is Map<String, dynamic>) {
          final uname = decoded['u_name']?.toString().trim() ?? '';
          if (uname.isNotEmpty && !users.contains(uname)) {
            users.add(uname);
          }
        }
      } catch (e) {
        log('recoverAppData: $fname übersprungen ($e)');
      }
    }
  }
  users.sort();
  return AppData(registeredUser: users);
}