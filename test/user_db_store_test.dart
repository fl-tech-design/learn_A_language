import 'package:flutter_test/flutter_test.dart';
import 'package:learn_a_language/models/app_models.dart';
import 'package:learn_a_language/services/app_database.dart';
import 'package:learn_a_language/services/user_db_store.dart';

/// Tests der SQLite-Benutzerdaten (Ticket #167, Schattenbetrieb).
///
/// Geprüft wird die Schicht [UserDbStore]: Schreiben, Lesen, Rücklesbarkeit
/// (identisches [UserData.toJson]) und der Abgleich JSON ↔ DB.
void main() {
  late AppDatabase db;
  late UserDbStore store;

  UserData sample() => UserData(
        uName: 'alice',
        mLang: 'de',
        progress: const {'A1': 3, 'A2': 0, 'B1': 0, 'B2': 0, 'C1': 0, 'C2': 0},
        learnedLanguages: const ['de'],
        language: const {'legacy': true},
        vocabByLang: {
          'de': {
            'to_be': VocabEntry(
              key: 'to_be',
              word: 'sein',
              translation: 'to be',
              examples: const ['Ich bin hier.'],
              examplesNative: const ['I am here.'],
              level: 2,
              status: 'seen',
              lastReviewed: '2026-12-19T20:00:00.000',
              reviewDue: '2026-12-21',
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
          'en': {
            'to_be': VocabEntry(
              key: 'to_be',
              word: 'to be',
              translation: 'sein',
              examples: const [],
              examplesNative: const [],
              level: 5,
              status: 'seen',
              reviewDue: '2027-01-01',
            ),
          },
        },
        dayStreak: const DayStreak(current: 4, longest: 9, lastDate: '2026-12-19'),
        gameHighscore: 42,
        crosswordBestTimes: const {'A1': 120},
        fillInBestTimes: const {'A1': 75, 'A2': 90},
        selectedCourses: const ['de_a1', 'en_a1'],
      );

  setUp(() {
    db = AppDatabase.memory();
    store = UserDbStore(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('speichern und laden ergibt identisches UserData.toJson', () async {
    final data = sample();
    await store.save('alice', data);

    final loaded = await store.load('alice');
    expect(loaded, isNotNull);
    expect(deepEquals(data.toJson(), loaded!.toJson()), isTrue);
  });

  test('zweites Speichern ohne Änderung erzeugt keinen Abgleich-Fehler',
      () async {
    final data = sample();
    await store.save('alice', data);
    await store.save('alice', data);

    expect(await store.diff('alice', data), isEmpty);
  });

  test('geänderter Wortfortschritt wird übernommen (Delta)', () async {
    final data = sample();
    await store.save('alice', data);

    final vocab = Map<String, VocabEntry>.from(data.vocabByLang['de']!);
    vocab['water'] = vocab['water']!.copyWith(
      level: 4,
      status: 'seen',
      reviewDue: '2026-12-30',
    );
    final changed = data.copyWith(vocabByLang: {
      ...data.vocabByLang,
      'de': vocab,
    });
    await store.save('alice', changed);

    final loaded = await store.load('alice');
    final entry = loaded!.vocabByLang['de']!['water']!;
    expect(entry.level, 4);
    expect(entry.reviewDue, '2026-12-30');
    expect(await store.diff('alice', changed), isEmpty);
  });

  test('entfernte Sprache und entfernte Wörter verschwinden aus der DB',
      () async {
    await store.save('alice', sample());

    final data = sample();
    final reduced = data.copyWith(vocabByLang: {
      'de': {'to_be': data.vocabByLang['de']!['to_be']!},
    });
    await store.save('alice', reduced);

    final loaded = await store.load('alice');
    expect(loaded!.vocabByLang.keys, ['de']);
    expect(loaded.vocabByLang['de']!.containsKey('water'), isFalse);
  });

  test('delete entfernt alle Tabellenzeilen des Benutzers', () async {
    await store.save('alice', sample());
    await store.delete('alice');
    expect(await store.load('alice'), isNull);
  });

  test('Benutzername wird als Wert gebunden – keine SQL-Injection', () async {
    // Klassischer Injection-Versuch: würde der Name in den SQL-Text gelangen,
    // wäre die Tabelle danach weg.
    const attack = "a'; DROP TABLE users;--";
    final data = sample().copyWith(uName: attack);

    await store.save(attack, data);
    final loaded = await store.load(attack);
    expect(loaded?.uName, attack);

    // Tabellen müssen weiterhin existieren und lesbar sein.
    await store.save('bob', sample().copyWith(uName: 'bob'));
    expect(await store.load('bob'), isNotNull);
    expect(await store.load(attack), isNotNull);

    final users = await db.select(db.users).get();
    expect(users.length, 2);
  });

  test('integrity_check meldet ok', () async {
    expect(await db.integrityOk(), isTrue);
  });

  // ── Punktuelle Updates (Ticket #167, AC 1) ────────────────────
  test('updateVocabEntry ändert genau eine Zeile', () async {
    await store.save('alice', sample());
    final before = await db.select(db.vocabEntries).get();
    before.sort((a, b) => a.wordKey.compareTo(b.wordKey));

    expect(
      await store.updateVocabEntry('alice', 'de', 'water',
          level: 6, status: 'seen', reviewDue: '2026-12-31'),
      isTrue,
    );

    final after = await db.select(db.vocabEntries).get();
    after.sort((a, b) => a.wordKey.compareTo(b.wordKey));
    final changed = <String>[
      for (var i = 0; i < before.length; i++)
        if (before[i].level != after[i].level ||
            before[i].status != after[i].status ||
            before[i].reviewDue != after[i].reviewDue)
          before[i].wordKey,
    ];
    expect(changed, ['water'], reason: 'nur das beantwortete Wort geändert');
  });

  test('updateVocabEntry meldet false für unbekannte Wörter', () async {
    await store.save('alice', sample());
    expect(
      await store.updateVocabEntry('alice', 'de', 'gibt_es_nicht',
          level: 1, status: 'seen'),
      isFalse,
    );
  });

  test('Antwort + Streak + Rekord parallel: alle drei landen in der DB',
      () async {
    await store.save('alice', sample());

    await Future.wait([
      store.updateVocabEntry('alice', 'de', 'water',
          level: 4, status: 'seen', reviewDue: '2026-12-30'),
      store.updateDayStreak('alice',
          const DayStreak(current: 5, longest: 9, lastDate: '2026-12-19')),
      store.updateBestTime('alice', 'crossword', 'A1', 99),
      store.updateHighscore('alice', 77),
    ]);

    final loaded = await store.load('alice');
    expect(loaded!.vocabByLang['de']!['water']!.level, 4);
    expect(loaded.dayStreak!.current, 5);
    expect(loaded.crosswordBestTimes['A1'], 99);
    expect(loaded.gameHighscore, 77);
    // Unbeteiligte Wörter bleiben unverändert.
    expect(loaded.vocabByLang['de']!['to_be']!.level, 2);
  });

  test('insertVocabIfMissing überschreibt vorhandenen Fortschritt nicht',
      () async {
    await store.save('alice', sample());
    // Fortschritt setzen, der nicht überschrieben werden darf.
    await store.updateVocabEntry('alice', 'de', 'water',
        level: 5, status: 'seen', reviewDue: '2026-12-28');

    await store.insertVocabIfMissing('alice', 'de', [
      VocabEntry(
        key: 'water',
        word: 'das Wasser',
        translation: 'water',
        examples: const [],
        examplesNative: const [],
      ),
      VocabEntry(
        key: 'bread',
        word: 'das Brot',
        translation: 'bread',
        examples: const [],
        examplesNative: const [],
      ),
    ]);

    final loaded = await store.load('alice');
    expect(loaded!.vocabByLang['de']!['water']!.level, 5,
        reason: 'vorhandener Fortschritt bleibt');
    expect(loaded.vocabByLang['de']!.containsKey('bread'), isTrue);
  });
}
