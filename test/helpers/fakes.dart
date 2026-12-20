import 'dart:async' show Completer;
import 'dart:io';

import 'package:learn_a_language/managers/user_manager.dart';
import 'package:learn_a_language/managers/vocab_manager.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/services/audio_service.dart';
import 'package:learn_a_language/services/file_service.dart';
import 'package:learn_a_language/services/network_status.dart';
import 'package:learn_a_language/services/pack_manager.dart';
import 'package:learn_a_language/services/pack_paths.dart';
import 'package:learn_a_language/services/storage_error_bus.dart';

/// In-Memory [FileService]-Fake.
///
/// Konfigurierbar über:
/// - [store]: JSON-Daten pro relativem Pfad (wird von saveJson befüllt)
/// - [languageDicts]: Rückgaben für [loadLanguageDictFromDir]
/// - [bundled]: Rückgabe für [loadBundledJson]
/// - [appDirValue] / [appDirThrows]: Verhalten von [appDir]
class FakeFileService implements FileService {
  final Map<String, Map<String, dynamic>> store;
  final Map<String, Map<String, dynamic>> languageDicts;

  /// Kategorie-spezifische Rückgaben für [loadLanguageDictFromDir], Schlüssel
  /// `'<lang>/<category>'` (z. B. `'de/adjectives'`). Hat Vorrang vor
  /// [languageDicts]; ohne Eintrag fällt der Fake auf [languageDicts] zurück
  /// (bestehende Tests bleiben damit unverändert).
  final Map<String, Map<String, dynamic>> dictsByCategory;
  final String appDirValue;
  final bool appDirThrows;

  /// Pfade, bei denen [loadJson] eine [PersistenceException] wirft (simuliert
  /// korrupte/unlesbare Dateien) – additiv, Default = kein Fehlerverhalten.
  final Set<String> corruptPaths;

  /// Pfade, bei denen [saveJson] eine [PersistenceException] wirft
  /// (simulierter Schreibfehler) – additiv, Default = kein Fehlerverhalten.
  final Set<String> failSavePaths;

  /// Pfade, die [initialize] als fehlgeschlagene Asset-Kopien zurückmeldet
  /// (Ticket #42) – Default = leer (vollständig kopiert).
  final Set<String> failedCopyPaths;

  /// Pfade, die [fileExists] als vorhanden meldet (Ticket #168).
  ///
  /// `null` = Altverhalten: jede angefragte Datei gilt als vorhanden (die
  /// bestehenden Tests prüfen nur die Wörterbuch-Auswertung). Ein leeres Set
  /// bildet ein **nicht installiertes Audio-Paket** ab.
  final Set<String>? existingFiles;

  /// Zuletzt per [loadBundledJson] ausgelieferte Daten.
  Map<String, dynamic> bundled;

  int initializeCount = 0;
  int bundledLoadCount = 0;

  FakeFileService({
    Map<String, Map<String, dynamic>>? store,
    Map<String, Map<String, dynamic>>? languageDicts,
    Map<String, Map<String, dynamic>>? dictsByCategory,
    this.bundled = const {},
    this.appDirValue = '',
    this.appDirThrows = false,
    this.corruptPaths = const {},
    this.failSavePaths = const {},
    this.failedCopyPaths = const {},
    this.existingFiles,
  })  : store = store ?? {},
        languageDicts = languageDicts ?? {},
        dictsByCategory = dictsByCategory ?? {};

  @override
  Future<String> get appDir async {
    if (appDirThrows) throw StateError('appDir nicht verfügbar');
    return appDirValue;
  }

  @override
  Future<Set<String>> initialize() async {
    initializeCount++;
    if (failedCopyPaths.isNotEmpty) {
      StorageErrorBus.instance.report(StorageErrorKind.assetsCopyFailed);
    }
    return failedCopyPaths;
  }

  @override
  Future<Map<String, dynamic>> loadJson(String relativePath) async {
    if (corruptPaths.contains(relativePath)) {
      throw PersistenceException(
          relativePath, StateError('simulierter Korruptions-Fehler'));
    }
    return store[relativePath] ?? {};
  }

  @override
  Future<void> saveJson(String relativePath, Map<String, dynamic> data) async {
    if (failSavePaths.contains(relativePath)) {
      throw PersistenceException(
          relativePath, StateError('simulierter Schreibfehler'));
    }
    store[relativePath] = data;
  }

  @override
  Future<void> updateJsonKey(
      String relativePath, String key, Object? value) async {
    final data = Map<String, dynamic>.of(store[relativePath] ?? {});
    data[key] = value;
    store[relativePath] = data;
  }

  @override
  Future<void> deleteFile(String relativePath) async {
    if (appDirThrows) {
      throw PersistenceException(
          relativePath, StateError('simulierter appDir-Fehler'));
    }
    store.remove(relativePath);
    if (appDirValue.isNotEmpty) {
      final file = File('$appDirValue/$relativePath');
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Future<bool> fileExists(String relativePath) async {
    final files = existingFiles;
    if (files == null) return relativePath.isNotEmpty; // Altverhalten.
    return files.contains(relativePath);
  }

  @override
  Future<Map<String, dynamic>> loadBundledJson(String assetPath) async {
    bundledLoadCount++;
    return bundled;
  }

  @override
  Future<Map<String, dynamic>> loadLanguageDictFromDir(
    String langCode, {
    String category = 'verbs',
    DictLayout layout = DictLayout.auto,
  }) async {
    final byCategory = dictsByCategory['$langCode/$category'];
    if (byCategory != null) return byCategory;
    return languageDicts[langCode] ?? {};
  }

  @override
  Future<Set<String>> discoverLanguageDicts() async =>
      Set<String>.of(languageDicts.keys);
}

/// Zeichnet Audio-Aufrufe auf, ohne das audioplayers-Plugin zu berühren.
///
/// Umgesetzt werden nur die öffentlichen Methoden von [AudioService]; die
/// privaten Felder (Cache/Player) gehören nicht zur Schnittstelle ausserhalb
/// der Bibliothek. Die `has*`-Flags steuern, ob Audio „vorhanden" ist
/// (Default: true).
class FakeAudioService implements AudioService {
  final List<String> calls = [];
  bool hasAdjective = true;
  bool hasAdjectiveExample = true;
  bool hasVerb = true;
  bool hasNoun = true;
  bool hasNounPlural = true;
  bool hasFunction = true;
  bool hasExample = true;
  bool hasVerbExample = true;

  @override
  Future<void> playAdjective(
      {required String langCode,
      required String lemma,
      double tempo = AudioService.normalTempo}) async {
    calls.add('adj:$langCode:$lemma:$tempo');
  }

  @override
  Future<bool> hasAdjectiveAudio(
      {required String langCode, required String lemma}) async {
    calls.add('hasAdj:$langCode:$lemma');
    return hasAdjective;
  }

  @override
  Future<void> playAdjectiveExampleAudio(
      {required String langCode,
      required String lemma,
      required int index,
      double tempo = AudioService.normalTempo}) async {
    calls.add('adjExample:$langCode:$lemma:$index:$tempo');
  }

  @override
  Future<bool> hasAdjectiveExampleAudio(
      {required String langCode,
      required String lemma,
      required int index}) async {
    calls.add('hasAdjExample:$langCode:$lemma:$index');
    return hasAdjectiveExample;
  }

  @override
  Future<void> play(
      {required String langCode,
      required String verbKey,
      required String tense,
      required int person,
      double tempo = AudioService.normalTempo}) async {
    calls.add('verb:$langCode:$verbKey:$tense:$person:$tempo');
  }

  @override
  Future<bool> hasAudio(
      {required String langCode,
      required String verbKey,
      required String tense,
      required int person}) async {
    calls.add('hasVerb:$langCode:$verbKey:$tense:$person');
    return hasVerb;
  }

  @override
  Future<void> playNoun(
      {required String langCode,
      required String id,
      double tempo = AudioService.normalTempo}) async {
    calls.add('noun:$langCode:$id:$tempo');
  }

  @override
  Future<bool> hasNounAudio(
      {required String langCode, required String id}) async {
    calls.add('hasNoun:$langCode:$id');
    return hasNoun;
  }

  @override
  Future<void> playNounPlural(
      {required String langCode,
      required String id,
      double tempo = AudioService.normalTempo}) async {
    calls.add('nounPlural:$langCode:$id:$tempo');
  }

  @override
  Future<bool> hasNounPluralAudio(
      {required String langCode, required String id}) async {
    calls.add('hasNounPlural:$langCode:$id');
    return hasNounPlural;
  }

  @override
  Future<void> playFunction(
      {required String langCode,
      required String id,
      double tempo = AudioService.normalTempo}) async {
    calls.add('func:$langCode:$id:$tempo');
  }

  @override
  Future<bool> hasFunctionAudio(
      {required String langCode, required String id}) async {
    calls.add('hasFunc:$langCode:$id');
    return hasFunction;
  }

  @override
  Future<void> playExampleAudio(
      {required String langCode,
      required String category,
      required String id,
      required int index,
      double tempo = AudioService.normalTempo}) async {
    calls.add('example:$langCode:$category:$id:$index:$tempo');
  }

  @override
  Future<bool> hasExampleAudio(
      {required String langCode,
      required String category,
      required String id,
      required int index}) async {
    calls.add('hasExample:$langCode:$category:$id:$index');
    return hasExample;
  }

  @override
  Future<void> playVerbExampleAudio(
      {required String langCode,
      required String verbKey,
      required String tense,
      required int person,
      double tempo = AudioService.normalTempo}) async {
    calls.add('verbExample:$langCode:$verbKey:$tense:$person:$tempo');
  }

  @override
  Future<bool> hasVerbExampleAudio(
      {required String langCode,
      required String verbKey,
      required String tense,
      required int person}) async {
    calls.add('hasVerbExample:$langCode:$verbKey:$tense:$person');
    return hasVerbExample;
  }

  @override
  Future<void> playRelativePath(String path,
      {double tempo = AudioService.normalTempo}) async {
    calls.add('path:$path:$tempo');
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

/// In-Memory [UserManager]-Fake: speichert UserData im Speicher und zählt
/// saveUserdata-Aufrufe.
class FakeUserManager implements UserManager {
  final Map<String, UserData> _users = {};
  final List<String> _registeredUsers = [];

  /// Benutzernamen, für die [loadUserdata] eine [PersistenceException] wirft
  /// (simuliert korrupte User-Datei). Additiv und zur Laufzeit erweiterbar
  /// (mutable Kopie), Default = kein Fehlerverhalten.
  final Set<String> unreadableUsers;

  /// Benutzernamen, für die [saveUserdata] eine [PersistenceException] wirft
  /// (simulierter Schreibfehler) – additiv, Default = kein Fehlerverhalten.
  final Set<String> failSaveUsers;

  /// [loadUserdata]-Aufruf-Indizes (0-basiert), bei denen ebenfalls eine
  /// [PersistenceException] geworfen wird – erlaubt Tests, wo genau ein Load
  /// scheitern soll (z. B. nur der in `_autoSelectCourses`).
  final Set<int> failOnLoadIndex;

  /// Zähler der bisherigen [loadUserdata]-Aufrufe dieser Instanz.
  int loadCount = 0;

  int saveCount = 0;
  bool userLoggedIn = false;
  String loggedUName = '';

  UserData? _lastSaved;

  FakeUserManager({
    Set<String> unreadableUsers = const {},
    Set<String> failSaveUsers = const {},
    Set<int> failOnLoadIndex = const {},
  })  : unreadableUsers = Set<String>.of(unreadableUsers),
        failSaveUsers = Set<String>.of(failSaveUsers),
        failOnLoadIndex = Set<int>.of(failOnLoadIndex);

  UserData? get lastSaved => _lastSaved;

  /// Seedet einen Benutzer, ohne `saveCount` zu erhöhen.
  void seed(String username, UserData data) {
    _users[username] = data;
    _lastSaved = data;
    if (!_registeredUsers.contains(username)) {
      _registeredUsers.add(username);
    }
  }

  UserData? getUser(String username) => _users[username];

  // ── Punktuelle Schreibpfade (Ticket #167) ────────────────────
  //
  // Semantik wie [UserManagerImpl]: der Fake hält alles im Speicher, die
  // Aufrufer verhalten sich aber identisch zu den echten Implementierungen.

  void _guardSave(String username) {
    saveCount++;
    if (failSaveUsers.contains(username)) {
      throw PersistenceException('data_app/files_user/data_$username.json',
          StateError('simulierter Schreibfehler'));
    }
  }

  void _store(String username, UserData data) {
    _users[username] = data;
    _lastSaved = data;
  }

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
    final ud = _users[username];
    final vocab = ud?.vocabByLang[langCode];
    final entry = vocab?[wordKey];
    if (ud == null || vocab == null || entry == null) return;
    _guardSave(username);
    final updated = Map<String, VocabEntry>.from(vocab)
      ..[wordKey] = entry.copyWith(
        level: level,
        status: status,
        lastReviewed: lastReviewed,
        reviewDue: reviewDue,
        clearLastReviewed: lastReviewed == null,
        clearReviewDue: reviewDue == null,
      );
    _store(username,
        ud.copyWith(vocabByLang: {...ud.vocabByLang, langCode: updated}));
  }

  @override
  Future<void> updateDayStreak(String username, DayStreak streak) async {
    final ud = _users[username];
    if (ud == null) return;
    _guardSave(username);
    _store(username, ud.copyWith(dayStreak: streak));
  }

  @override
  Future<void> updateGameRecord(
      String username, GameRecordKind kind, String recordKey, int value) async {
    final ud = _users[username];
    if (ud == null) return;
    _guardSave(username);
    switch (kind) {
      case GameRecordKind.highscore:
        _store(username, ud.copyWith(gameHighscore: value));
      case GameRecordKind.crossword:
        _store(
            username,
            ud.copyWith(
                crosswordBestTimes: {...ud.crosswordBestTimes, recordKey: value}));
      case GameRecordKind.fillIn:
        _store(
            username,
            ud.copyWith(
                fillInBestTimes: {...ud.fillInBestTimes, recordKey: value}));
    }
  }

  @override
  Future<void> insertVocabEntries(
      String username, String langCode, List<VocabEntry> entries) async {
    if (entries.isEmpty) return;
    final ud = _users[username];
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
    _guardSave(username);
    _store(username,
        ud.copyWith(vocabByLang: {...ud.vocabByLang, langCode: vocab}));
  }

  @override
  Future<CreateUserOutcome> createUserFile(
      String username, String mLang, Map<String, dynamic> languageDict) async {
    // Reale Semantik (UserManagerImpl): Unsichere Benutzernamen werden wie in
    // saveUserdata/addNewUserToList/setLoggedUname als PathRejectedException
    // abgelehnt; Namen werden vor dem Speichern getrimmt.
    final normalized = username.trim();
    if (normalized.isEmpty ||
        !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(normalized)) {
      throw PathRejectedException('data_app/files_user/data_$username.json',
          StateError('Ungültiger Benutzername "$username"'));
    }
    if (_users.containsKey(normalized)) {
      return CreateUserOutcome.alreadyExists;
    }
    final userData = UserData(
      uName: normalized,
      mLang: mLang,
      progress: const {'A1': 0, 'A2': 0, 'B1': 0, 'B2': 0, 'C1': 0, 'C2': 0},
      learnedLanguages: const [],
      language: languageDict,
    );
    _users[normalized] = userData;
    _lastSaved = userData;
    return CreateUserOutcome.created;
  }

  @override
  Future<UserData?> loadUserdata(String username) async {
    final idx = loadCount++;
    if (unreadableUsers.contains(username) || failOnLoadIndex.contains(idx)) {
      throw PersistenceException('data_app/files_user/data_$username.json',
          StateError('simulierte korrupte User-Datei'));
    }
    return _users[username];
  }

  @override
  Future<void> saveUserdata(String username, UserData data) async {
    saveCount++;
    if (failSaveUsers.contains(username)) {
      throw PersistenceException('data_app/files_user/data_$username.json',
          StateError('simulierter Schreibfehler'));
    }
    _users[username] = data;
    _lastSaved = data;
  }

  @override
  Future<void> addNewUserToList(String username) async {
    if (!_registeredUsers.contains(username)) {
      _registeredUsers.add(username);
    }
  }

  @override
  Future<DeleteUserOutcome> deleteUser(String username) async {
    _users.remove(username);
    _registeredUsers.remove(username);
    if (loggedUName == username) {
      loggedUName = '';
      userLoggedIn = false;
    }
    return DeleteUserOutcome.deleted;
  }

  @override
  Future<void> changeLoginState({required bool newState}) async {
    userLoggedIn = newState;
  }

  @override
  Future<void> setLoggedUname(String value) async {
    loggedUName = value;
  }

  /// Gleiche Semantik wie [UserManagerImpl.synchronized] (Ticket #164):
  /// Blöcke laufen nacheinander, in Aufruf-Reihenfolge.
  Future<void> _writeQueue = Future.value();

  @override
  Future<T> synchronized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _writeQueue = _writeQueue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }
}

/// In-Memory [VocabManager]-Fake, der Aufrufe zählt.
class FakeVocabManager implements VocabManager {
  final Map<String, Map<String, dynamic>> languageDicts;
  final List<LangDictWord> extractedWords;

  int initCount = 0;
  int migrateCount = 0;
  int loadDictCount = 0;

  FakeVocabManager({
    this.languageDicts = const {},
    this.extractedWords = const [],
  });

  @override
  Future<Map<String, dynamic>> loadLanguageDictFromDir(String langCode,
      {String category = 'verbs'}) async {
    loadDictCount++;
    return languageDicts[langCode] ?? {};
  }

  @override
  List<LangDictWord> extractAllWordsFromLanguageDict(
          Map<String, dynamic> languageDict) =>
      extractedWords;

  @override
  Future<void> initVocabForUser(
      String username, String langCode, String nativeLang) async {
    initCount++;
  }

  @override
  Future<void> migrateVocabForUser(
      String username, String langCode, String nativeLang) async {
    migrateCount++;
  }
}

/// In-Memory [PackManager]-Fake für Widget-Tests (Ticket #108): bildet
/// Manifest-Verfügbarkeit und Installationsstatus über Kurs-Pack-IDs
/// (`<lang>_<level>`) ab. Install/Uninstall mutieren das Set, ohne Netzwerk
/// oder Dateisystem.
class FakePackManager implements PackManager {
  /// Kurs-Pack-IDs, die aktuell als installiert gelten.
  final Set<String> installed;

  /// Installierte Pack-Version je Kurs-Pack-ID (Inhalt der Marker-Datei).
  final Map<String, String> installedVersions;

  /// Kurs-Pack-IDs, für die ein Update angeboten wird (Manifest neuer).
  final Set<String> updatable;

  /// Kurs-Pack-IDs, die im Fake-Manifest existieren (Grundlage der Buttons).
  final Set<String> available;

  int installCount = 0;
  int uninstallCount = 0;
  int manifestLoadCount = 0;
  int ensureLayoutCount = 0;
  int recoverCount = 0;

  /// Optionaler Fehler, den die nächste [install] wirft (für Fehlerpfad-Tests).
  Object? nextInstallError;

  FakePackManager({
    Set<String> installed = const {},
    Map<String, String> installedVersions = const {},
    Set<String> updatable = const {},
    Set<String> available = const {
      'de_a1',
      'en_a1',
      'fr_a1',
      'es_a1',
      'ru_a1',
      'el_a1',
      'it_a1',
      'pt_a1'
    },
  })  : installed = Set<String>.of(installed),
        installedVersions = Map<String, String>.of(installedVersions),
        updatable = Set<String>.of(updatable),
        available = Set<String>.of(available);

  @override
  Future<PackManifest> loadManifest() async {
    manifestLoadCount++;
    return PackManifest(
      schemaVersion: 2,
      version: '1.0.0',
      packs: [
        for (final id in available)
          PackEntry(
            id: id,
            lang: parsePackId(id)?.lang ?? id,
            level: parsePackId(id)?.level ?? 'a1',
            version: '1.0.0',
            url: '',
            sizeBytes: 0,
            sha256: '',
            minAppVersion: '1.0.0',
          ),
      ],
    );
  }

  @override
  Future<void> ensureDictLayout() async {
    ensureLayoutCount++;
  }

  @override
  Future<void> recoverInterruptedOperations() async {
    recoverCount++;
  }

  @override
  Future<PackInstallStatus> installStatus(String packId) async =>
      installed.contains(packId)
          ? PackInstallStatus.installed
          : PackInstallStatus.notInstalled;

  @override
  Future<Set<String>> installedPacks() async => Set<String>.of(installed);

  @override
  Future<Map<String, String>> installedPackVersions() async {
    final result = <String, String>{};
    for (final id in installed) {
      final version = installedVersions[id];
      if (version != null) result[id] = version;
    }
    return result;
  }

  @override
  Future<Set<String>> packsWithUpdates() async => Set<String>.of(updatable);

  @override
  Future<String> appVersion() async => '1.26.0';

  @override
  Future<PackInstallation> install(String packId,
      {void Function(PackInstallStep)? onProgress}) async {
    if (nextInstallError != null) throw nextInstallError!;
    // Fortschritt analog zum echten PackManagerImpl melden, damit Widget-Tests
    // auch den Busy-Zustand (Spinner + Schritttext) darstellen können.
    onProgress?.call(PackInstallStep.downloading);
    onProgress?.call(PackInstallStep.verifying);
    onProgress?.call(PackInstallStep.extracting);
    installCount++;
    installed.add(packId);
    // Nach dem Install/Update ist kein Update-Hinweis mehr nötig.
    updatable.remove(packId);
    final parsed = parsePackId(packId);
    return PackInstallation(
      entry: PackEntry(
        id: packId,
        lang: parsed?.lang ?? packId,
        level: parsed?.level ?? 'a1',
        version: '1.0.0',
        url: '',
        sizeBytes: 0,
        sha256: '',
        isAudio: parsed?.audio ?? false,
      ),
      extractedFiles: const [],
    );
  }

  @override
  Future<void> uninstall(String packId) async {
    uninstallCount++;
    installed.remove(packId);
  }
}

/// [NetworkStatus]-Fake für Tests (Ticket #143): liefert ein festes Ergebnis
/// und zählt die Prüfungen – ohne echte Netzwerk-/DNS-Zugriffe.
class FakeNetworkStatus implements NetworkStatus {
  /// Ergebnis jeder Prüfung.
  final bool online;

  /// Anzahl der bisherigen [isOnline]-Aufrufe.
  int checks = 0;

  FakeNetworkStatus({this.online = true});

  @override
  Future<bool> isOnline() async {
    checks++;
    return online;
  }
}
