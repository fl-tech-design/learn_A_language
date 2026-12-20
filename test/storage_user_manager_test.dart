import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_a_language/managers/storage_user_manager.dart';
import 'package:learn_a_language/managers/user_manager.dart' show CreateUserOutcome;
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/services/file_service.dart';
import 'package:learn_a_language/services/storage_error_bus.dart';
import 'package:learn_a_language/services/user_db_store.dart' show deepEquals;

/// Integrationstest der Ablage-Umschaltung (Ticket #167, ab `1.43.1`).
///
/// Arbeitet mit einem echten temporären Verzeichnis: JSON-Datei anlegen,
/// `initialize()` (Migration) laufen lassen und danach prüfen, dass SQLite die
/// Quelle ist, die JSON-Datei unverändert bleibt und der Notausgang funktioniert.
void main() {
  late Directory tmp;
  late FileServiceImpl fs;

  UserData sample() => UserData(
        uName: 'alice',
        mLang: 'de',
        progress: const {'A1': 2, 'A2': 0, 'B1': 0, 'B2': 0, 'C1': 0, 'C2': 0},
        learnedLanguages: const ['de'],
        language: const {},
        vocabByLang: {
          'de': {
            'to_be': VocabEntry(
              key: 'to_be',
              word: 'sein',
              translation: 'to be',
              examples: const ['Ich bin hier.'],
              examplesNative: const ['I am here.'],
              level: 3,
              status: 'seen',
              reviewDue: '2026-12-20',
            ),
            'water': VocabEntry(
              key: 'water',
              word: 'das Wasser',
              translation: 'water',
              examples: const ['Das Wasser ist kalt.'],
              examplesNative: const ['The water is cold.'],
              note: 'meist Singular',
            ),
          },
        },
        dayStreak: const DayStreak(current: 4, longest: 9, lastDate: '2026-12-19'),
        gameHighscore: 42,
        crosswordBestTimes: const {'A1': 120},
        fillInBestTimes: const {'A1': 75},
        selectedCourses: const ['de_a1'],
      );

  Future<void> seedJson() async {
    await fs.saveJson(
        'data_app/app_data.json',
        AppData(registeredUser: const ['alice'], loggedUName: 'alice').toJson());
    await fs.saveJson('data_app/files_user/data_alice.json', sample().toJson());
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('lal_storage_');
    fs = FileServiceImpl(baseDirOverride: tmp.path);
    StorageErrorBus.instance.clear();
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  test('initialize migriert die JSON-Daten und macht SQLite zur Quelle',
      () async {
    await seedJson();
    final mgr = StorageUserManager(fs);
    await mgr.initialize();

    expect(mgr.mode, StorageMode.db);
    expect(mgr.dbAvailable, isTrue);
    expect(File('${tmp.path}/data_app/user_data.sqlite').existsSync(), isTrue);

    final loaded = await mgr.loadUserdata('alice');
    expect(loaded, isNotNull);
    expect(deepEquals(sample().toJson(), loaded!.toJson()), isTrue);
    await mgr.close();
  });

  test('JSON-Datei bleibt nach der Migration unverändert (Sicherung)',
      () async {
    await seedJson();
    final before =
        jsonEncode(await fs.loadJson('data_app/files_user/data_alice.json'));

    final mgr = StorageUserManager(fs);
    await mgr.initialize();

    final after =
        jsonEncode(await fs.loadJson('data_app/files_user/data_alice.json'));
    expect(after, before);
    await mgr.close();
  });

  test('Speichern schreibt nur in die Datenbank, nicht mehr in JSON', () async {
    await seedJson();
    final mgr = StorageUserManager(fs);
    await mgr.initialize();

    final data = (await mgr.loadUserdata('alice'))!;
    await mgr.saveUserdata(
        'alice',
        data.copyWith(
            dayStreak: const DayStreak(
                current: 7, longest: 9, lastDate: '2026-12-19'),
            gameHighscore: 99));

    final json = UserData.fromJson(
        await fs.loadJson('data_app/files_user/data_alice.json'));
    expect(json.dayStreak!.current, 4, reason: 'JSON bleibt eingefroren');
    expect(json.gameHighscore, 42);

    final fromDb = (await mgr.loadUserdata('alice'))!;
    expect(fromDb.dayStreak!.current, 7);
    expect(fromDb.gameHighscore, 99);
    await mgr.close();
  });

  test('Rückfall: ohne Datenbank bleibt JSON maßgeblich', () async {
    await seedJson();
    final mgr = StorageUserManager(fs, enableDatabase: false);
    await mgr.initialize();

    expect(mgr.mode, StorageMode.json);
    expect(mgr.dbAvailable, isFalse);
    expect(await mgr.loadUserdata('alice'), isNotNull);
  });

  test('Notausgang hin und zurück: JSON, dann wieder SQLite', () async {
    await seedJson();
    final mgr = StorageUserManager(fs);
    await mgr.initialize();

    // Notausgang: zurück auf JSON-Dateien.
    expect(await mgr.revertToJson(), isNull);
    expect(mgr.mode, StorageMode.json);
    final appData =
        AppData.fromJson(await fs.loadJson('data_app/app_data.json'));
    expect(appData.storageBackend, 'json');

    // Speichern landet wieder in der JSON-Datei.
    final data = (await mgr.loadUserdata('alice'))!;
    await mgr.saveUserdata('alice', data.copyWith(gameHighscore: 55));
    final json = UserData.fromJson(
        await fs.loadJson('data_app/files_user/data_alice.json'));
    expect(json.gameHighscore, 55);

    // Zurück auf SQLite: der JSON-Stand wird übernommen.
    expect(await mgr.useDb(), isNull);
    expect(mgr.mode, StorageMode.db);
    final fromDb = (await mgr.loadUserdata('alice'))!;
    expect(fromDb.gameHighscore, 55);
    await mgr.close();
  });

  test('useDb ohne geöffnete Datenbank meldet dbUnavailable (Ticket #165)',
      () async {
    await fs.saveJson('data_app/app_data.json', AppData().toJson());
    final mgr = StorageUserManager(fs);
    await mgr.initialize();
    await mgr.close();

    // Nach close() gibt es keinen Store mehr: das Umschalten liefert ein
    // sprachneutrales Ergebnis statt eines deutschen Klartexts.
    expect(await mgr.useDb(), StorageSwitchError.dbUnavailable);
  });

  test('createUserFile legt im DB-Modus keine JSON-Datei an', () async {
    await fs.saveJson('data_app/app_data.json', AppData().toJson());
    final mgr = StorageUserManager(fs);
    await mgr.initialize();
    expect(mgr.mode, StorageMode.db);

    final outcome = await mgr.createUserFile('bob', 'de', const {});
    expect(outcome, CreateUserOutcome.created);
    expect(
        File('${tmp.path}/data_app/files_user/data_bob.json').existsSync(),
        isFalse);
    expect(await mgr.loadUserdata('bob'), isNotNull);
    await mgr.close();
  });
}
