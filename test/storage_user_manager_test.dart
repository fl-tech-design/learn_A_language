import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_a_language/managers/storage_user_manager.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/services/file_service.dart';
import 'package:learn_a_language/services/storage_error_bus.dart';
import 'package:learn_a_language/services/user_db_store.dart' show deepEquals;

/// Integrationstest der Ablage-Umschaltung (Ticket #167, Version `1.43.0`).
///
/// Arbeitet mit einem echten temporären Verzeichnis: JSON-Datei anlegen,
/// `initialize()` (Migration) laufen lassen und danach prüfen, dass JSON und
/// SQLite denselben Stand haben und die JSON-Datei unverändert bleibt.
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
        AppData(registeredUser: const ['alice'], loggedUName: 'alice')
            .toJson());
    await fs.saveJson(
        'data_app/files_user/data_alice.json', sample().toJson());
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('lal_storage_');
    fs = FileServiceImpl(baseDirOverride: tmp.path);
    StorageErrorBus.instance.clear();
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  test('initialize migriert bestehende JSON-Daten und gleicht sie ab',
      () async {
    await seedJson();
    final mgr = StorageUserManager(fs);
    await mgr.initialize();

    expect(mgr.mode, StorageMode.shadow);
    expect(mgr.dbAvailable, isTrue);
    expect(mgr.lastCheck, isEmpty,
        reason: 'Migration muss ohne Abweichung durchlaufen');
    expect(File('${tmp.path}/data_app/user_data.sqlite').existsSync(), isTrue);

    await mgr.close();
  });

  test('nach Übernahme (adoptDb) liefert SQLite dieselben Daten', () async {
    await seedJson();
    final mgr = StorageUserManager(fs);
    await mgr.initialize();
    expect(mgr.lastCheck, isEmpty);

    expect(await mgr.adoptDb(), isNull);
    expect(mgr.mode, StorageMode.db);

    final loaded = await mgr.loadUserdata('alice');
    expect(loaded, isNotNull);
    expect(deepEquals(sample().toJson(), loaded!.toJson()), isTrue);
    await mgr.close();
  });

  test('Schattenbetrieb schreibt in JSON UND Datenbank', () async {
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
    expect(json.dayStreak!.current, 7);
    expect(json.gameHighscore, 99);
    expect(await mgr.checkAll(), isEmpty);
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

  test('JSON-Datei bleibt nach der Migration unverändert (Sicherung)',
      () async {
    await seedJson();
    final before =
        jsonEncode(await fs.loadJson('data_app/files_user/data_alice.json'));

    final mgr = StorageUserManager(fs);
    await mgr.initialize();
    expect(await mgr.adoptDb(), isNull);

    final after =
        jsonEncode(await fs.loadJson('data_app/files_user/data_alice.json'));
    expect(after, before);
    await mgr.close();
  });

  test('revertToJson schaltet zurück und speichert wieder nur JSON', () async {
    await seedJson();
    final mgr = StorageUserManager(fs);
    await mgr.initialize();
    expect(await mgr.adoptDb(), isNull);

    expect(await mgr.revertToJson(), isNull);
    expect(mgr.mode, StorageMode.json);

    final appData =
        AppData.fromJson(await fs.loadJson('data_app/app_data.json'));
    expect(appData.storageBackend, 'json');
    await mgr.close();
  });
}
