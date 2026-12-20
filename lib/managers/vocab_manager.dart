import 'dart:developer' show log;

import '../models/app_models.dart';
import '../models/vocab_key.dart';
import '../services/file_service.dart';
import '../services/pack_paths.dart' show dictCategories;
import '../services/storage_error_bus.dart';
import 'user_manager.dart';

/// Vocabulary management — interface extracted from the former static
/// VocabManager class (point2, Commit A).
abstract class VocabManager {
  /// Einzige Stelle der Level-Semantik (Ticket #51): [maxLevel] und darüber
  /// gilt ein Wort als gelernt. Ein künftiges Stufen-Schema (z. B. 1–10)
  /// erfordert nur eine Änderung an dieser Konstante – keine Magic-Numbers.
  static const int maxLevel = 8;

  /// Höchste Stufe, die die Wartezeit noch verlängert (Ticket #170).
  ///
  /// Ab [maxLevel] bleibt das Wort gelernt (grüner Haken), bleibt aber im
  /// Umlauf: jede richtige Antwort erhöht das Level im Hintergrund weiter, bis
  /// bei [maxTrackLevel] der Deckel [maxIntervalDays] erreicht ist. Danach
  /// wird das Wort in diesem Abstand endlos weiter abgefragt.
  static const int maxTrackLevel = 13;

  /// Obergrenze der Wartezeit in Tagen (Ticket #170): Level ≥ 13 warten
  /// dauerhaft 256 Tage.
  static const int maxIntervalDays = 256;

  /// Level 0 = neues, noch nie gelesenes Wort.
  static bool isNew(int level) => level <= 0;

  /// Level im Bereich 1..(maxLevel-1) = „in Arbeit" (wird wiederholt).
  static bool isInProgress(int level) => level >= 1 && level < maxLevel;

  /// [maxLevel] und darüber = Wort ist gelernt (grüner Haken); es bleibt
  /// seit Ticket #170 dennoch im Umlauf (Wiedervorlage mit wachsendem
  /// Intervall) und zählt weiter als „gelernt".
  static bool isMastered(int level) => level >= maxLevel;

  /// Tages-Intervall der Spaced Repetition für [level]; `null` bedeutet
  /// „kein Intervall" (ungültiges Level < 1) – Aufrufer behandeln das mit
  /// Default/Guard, statt auf eine flache Map zu zugreifen.
  ///
  /// Level 1–8 warten `level` Tage (unverändert). Ab Level 9 verdoppelt sich
  /// die Wartezeit (16, 32, 64, 128, 256); ab [maxTrackLevel] bleibt sie bei
  /// [maxIntervalDays] stehen (Ticket #170).
  static int? intervalDaysFor(int level) {
    if (level < 1) return null;
    if (level <= maxLevel) return level; // linear 1..maxLevel
    final tracked = level > maxTrackLevel ? maxTrackLevel : level;
    return maxLevel * (1 << (tracked - maxLevel)); // 9 → 16 … 13 → 256
  }

  /// Lädt die Wörterbuch-Einträge einer Kategorie (Default `verbs`).
  ///
  /// Kategorien mit anderer Ablage (z. B. `adjectives` als Sammeldatei) werden
  /// vom [FileService] erkannt – hier wird nur die Kategorie durchgereicht.
  Future<Map<String, dynamic>> loadLanguageDictFromDir(String langCode,
      {String category = 'verbs'});
  List<LangDictWord> extractAllWordsFromLanguageDict(
      Map<String, dynamic> languageDict);
  /// Füllt den Wortschatz von [username] für die Zielsprache [langCode] mit
  /// vorhandenen Asset-Daten. [nativeLang] ist die Muttersprache und bestimmt
  /// die Übersetzungsrichtung (`translation`/`examplesNative`). Bestehende
  /// Einträge (Level/Status) bleiben unangetastet.
  Future<void> initVocabForUser(
      String username, String langCode, String nativeLang);
  /// Migriert/synchronisiert den Wortschatz von [username] für [langCode]
  /// gegen die aktuellen Asset-Dicts (Zielsprache [langCode],
  /// Übersetzungsrichtung [nativeLang]).
  Future<void> migrateVocabForUser(
      String username, String langCode, String nativeLang);
}

/// Concrete implementation backed by [UserManager] and [FileService].
class VocabManagerImpl implements VocabManager {
  final UserManager _userManager;
  final FileService _fileService;

  VocabManagerImpl(this._userManager, this._fileService);

  /// Lädt UserData, ohne dass eine korrupte Datei den Aufrufer crasht
  /// (Log + einmalige Bus-Meldung, Rückgabe `null` wie bei fehlender Datei).
  Future<UserData?> _loadSafe(String username) async {
    try {
      return await _userManager.loadUserdata(username);
    } on PersistenceException catch (e) {
      log('vocab_manager: Userdaten für $username unlesbar ($e)');
      StorageErrorBus.instance.report(StorageErrorKind.userDataUnloadable);
      return null;
    }
  }

  /// Speichert UserData; Fehler werden geloggt und per Bus gemeldet, statt
  /// den Aufrufer (Login, main.dart, Init/Migration) crashen zu lassen.
  Future<void> _saveSafe(String username, UserData data) async {
    try {
      await _userManager.saveUserdata(username, data);
    } on PathRejectedException catch (e) {
      log('vocab_manager: Speichern für $username abgelehnt ($e)');
      StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
    } on PersistenceException catch (e) {
      log('vocab_manager: Speichern für $username fehlgeschlagen ($e)');
      StorageErrorBus.instance.report(StorageErrorKind.progressNotSaved);
    }
  }

  @override
  Future<Map<String, dynamic>> loadLanguageDictFromDir(
      String langCode, {String category = 'verbs'}) async {
    return _fileService.loadLanguageDictFromDir(langCode, category: category);
  }

  /// Lädt die Wörter ALLER [dictCategories] einer Sprache
  /// (Verben + Adjektive + Nomen + Funktionswörter).
  ///
  /// Eine fehlende Kategorie ist der Normalfall (z. B. Packs ohne Adjektivdatei)
  /// und liefert keine Wörter – kein Fehler.
  Future<List<LangDictWord>> _allWords(String langCode) async {
    final words = <LangDictWord>[];
    for (final category in dictCategories) {
      final dict = await loadLanguageDictFromDir(langCode, category: category);
      if (dict.isEmpty) continue;
      words.addAll(extractAllWordsFromLanguageDict(dict));
    }
    return words;
  }

  /// true, wenn [data] ein Adjektiv-Eintrag ist (Ticket #90).
  ///
  /// Adjektive haben `word` plus adjektivtypische Felder; Verb-Einträge nutzen
  /// `infinitive` + Zeitformen bzw. (Legacy) `translation`. Die Prüfung hält
  /// beide Schemata getrennt, ohne die Kategorie kennen zu müssen.
  static bool _isAdjectiveEntry(Map<String, dynamic> data) =>
      data.containsKey('word') &&
      (data.containsKey('group') ||
          data.containsKey('opposite') ||
          data.containsKey('comparative') ||
          data.containsKey('superlative'));

  /// true, wenn [id] ein bekanntes Funktionswort-ID-Präfix trägt
  /// (`num_01`, `weekday_01`, …) – Fallback, wenn die Kategorie-Metadaten der
  /// Sammeldatei fehlen (Ticket #98).
  static bool _isFunctionEntryId(dynamic id) =>
      id is String && funcGroupOf(funcVocabKeyById(id)) != null;

  /// Beispielsätze eines Adjektiv-Eintrags; `['']` = keine Beispiele.
  static List<String> _examplesOf(dynamic value) {
    if (value is List) {
      final list = value
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList();
      if (list.isNotEmpty) return list;
    }
    return [''];
  }

  @override
  List<LangDictWord> extractAllWordsFromLanguageDict(
      Map<String, dynamic> languageDict) {
    final words = <LangDictWord>[];

    // Kategorie-Metadaten einer Sammeldatei (`{"category": "nouns", ...}`,
    // Ticket #98). Adjektive (`{lemma: eintrag}`) und Verben (Einzeldateien)
    // führen dieses Feld nicht.
    final metaCategory = languageDict['category']?.toString();

    void recurse(dynamic data, String currentKey) {
      if (data is Map<String, dynamic>) {
        // Nomen (Ticket #98): `entries[]` mit id/group/word/plural/note.
        // Key = `noun_<id>` (sprachunabhängig, analog `adj_<id>`). Der Zweig
        // MUSS vor `_isAdjectiveEntry` stehen – Nomen führen ebenfalls
        // `word` + `group` und würden sonst als Adjektiv einsortiert.
        // Fallback ohne Kategorie-Metadaten: das `plural`-Feld ist der
        // zuverlässige Marker (immer vorhanden, ggf. `null`).
        if (data.containsKey('word') &&
            (metaCategory == 'nouns' || data.containsKey('plural'))) {
          final rawWord = data['word']?.toString().trim() ?? '';
          if (rawWord.isNotEmpty) {
            final rawId = data['id']?.toString().trim() ?? '';
            final id = rawId.isNotEmpty ? rawId : currentKey.split('/').last;
            words.add(LangDictWord(
              key: nounVocabKeyById(id),
              word: rawWord,
              // Kurssprach-Form wie bei Adjektiven (#91); die Übersetzung
              // bezieht `initVocabForUser` aus der Muttersprach-Datei.
              translation: rawWord,
              examples: _examplesOf(data['examples']),
              plural: data['plural']?.toString(),
              note: data['note']?.toString(),
            ));
            return;
          }
        }

        // Funktionswörter (Ticket #98): `entries[]` mit id/group/word/note
        // (kein `plural`). Key = `func_<id>`; die Gruppe kommt aus der
        // expliziten ID-Präfix-Tabelle (`color_01` -> `colors`).
        // Fallback ohne Kategorie-Metadaten: bekanntes ID-Präfix.
        if (data.containsKey('word') &&
            (metaCategory == 'functions' || _isFunctionEntryId(data['id']))) {
          final rawWord = data['word']?.toString().trim() ?? '';
          if (rawWord.isNotEmpty) {
            final rawId = data['id']?.toString().trim() ?? '';
            final id = rawId.isNotEmpty ? rawId : currentKey.split('/').last;
            words.add(LangDictWord(
              key: funcVocabKeyById(id),
              word: rawWord,
              translation: rawWord,
              examples: _examplesOf(data['examples']),
              note: data['note']?.toString(),
            ));
            return;
          }
        }

        // Adjektiv-Schema (Ticket #90/#91): `word` + adjektivtypische Felder.
        // Key = `adj_<id>` (ohne Zeitform/Person); `id` ist die
        // sprachunabhängige Kennung aus den Daten (`size_01`). Fehlt sie
        // (Altbestand), dient das Lemma als ID – der Key bleibt dann
        // `adj_<lemma>` wie bisher (abwärtskompatibel).
        if (_isAdjectiveEntry(data)) {
          final rawWord = data['word']?.toString().trim() ?? '';
          final lemma = rawWord.isNotEmpty
              ? rawWord
              : currentKey.split('/').last;
          final rawId = data['id']?.toString().trim() ?? '';
          final id = rawId.isNotEmpty ? rawId : lemma;
          words.add(LangDictWord(
            key: adjVocabKeyById(id),
            word: lemma,
            // Kurssprach-Form. `initVocabForUser` übernimmt sie als `word`
            // und bezieht `translation` aus der Muttersprach-Datei mit
            // derselben ID. Vorher stand hier '' – dadurch waren Wort und
            // Übersetzung leer und eine leere Eingabe galt als richtig.
            translation: lemma,
            examples: _examplesOf(data['examples']),
            // Optional in den Daten (Ticket #98/#101): Adjektive führen sie
            // normalerweise nicht, einzelne Packs (z. B. el) nutzen `note`.
            plural: data['plural']?.toString(),
            note: data['note']?.toString(),
          ));
          return;
        }

        // New list-based verb schema: tense level has 'translations' list
        if (!data.containsKey('translation') &&
            !data.containsKey('word') &&
            data.containsKey('translations') &&
            data['translations'] is List) {
          final segments = currentKey.split('/');
          if (segments.length >= 2) {
            final verbName = segments[0];
            final tenseName = segments[1];
            final infinitive =
                (languageDict[verbName] is Map<String, dynamic>)
                    ? (languageDict[verbName] as Map<String, dynamic>)[
                                'infinitive']
                            ?.toString() ??
                        verbName.replaceAll('_', ' ')
                    : verbName.replaceAll('_', ' ');
            final translations = (data['translations'] as List)
                .map((e) => e.toString())
                .toList();
            final allExamples = data['examples'] as List?;
            for (var i = 0; i < translations.length; i++) {
              final wordKey = '${verbName}_${tenseName}_$i';
              final exList = <String>[];
              if (allExamples != null && i < allExamples.length) {
                final row = allExamples[i];
                if (row is List) exList.addAll(row.map((e) => e.toString()));
              }
              words.add(LangDictWord(
                key: wordKey,
                word: infinitive,
                translation: translations[i],
                examples: exList.isNotEmpty ? exList : [''],
              ));
            }
          }
          return;
        }

        // Legacy map-based schema: person-level objects with 'translation'
        if (data.containsKey('translation') && !data.containsKey('word')) {
          final wordKey = currentKey.split('/').last;
          final wordText = wordKey.replaceAll('_', ' ');
          final rawExamples = data['example'] ?? data['examples'] ?? {};
          final examples = <String>[];
          if (rawExamples is Map) {
            examples.addAll(rawExamples.values.map((e) => e.toString()));
          } else if (rawExamples is String && rawExamples.isNotEmpty) {
            examples.add(rawExamples);
          }
          words.add(LangDictWord(
            key: wordKey,
            word: wordText,
            translation: data['translation']?.toString() ?? '',
            examples: examples.isNotEmpty ? examples : [''],
          ));
        } else {
          data.forEach((key, value) {
            final newKey = currentKey.isEmpty ? key : '$currentKey/$key';
            recurse(value, newKey);
          });
        }
      } else if (data is List) {
        for (final item in data) {
          recurse(item, currentKey);
        }
      }
    }

    recurse(languageDict, '');
    return words;
  }

  @override
  Future<void> initVocabForUser(
          String username, String langCode, String nativeLang) =>
      // Ticket #164: Lesen → Ändern → Schreiben in der gemeinsamen
      // Schreib-Warteschlange des UserManager.
      _userManager.synchronized(
          () => _initVocab(username, langCode, nativeLang));

  Future<void> _initVocab(
      String username, String langCode, String nativeLang) async {
    final ud = await _loadSafe(username);
    if (ud == null || langCode.isEmpty) return;

    // Zielsprache des Kurses (z. B. 'de', 'en', 'fr') – NICHT aus der
    // Muttersprache abgeleitet. Geladen werden ALLE Kategorien (Verben +
    // Adjektive, Ticket #90).
    final targetWords = await _allWords(langCode);
    if (targetWords.isEmpty) return;

    // Übersetzungsrichtung über die Muttersprache.
    final nativeWords = <String, String>{};
    final nativeExamples = <String, List<String>>{};
    if (nativeLang.isNotEmpty) {
      for (final nw in await _allWords(nativeLang)) {
        nativeWords[nw.key] = nw.translation;
        nativeExamples[nw.key] = nw.examples;
      }
    }

    // Bestehende Einträge UNVERÄNDERT behalten (Fortschritt/Level/Status),
    // nur fehlende Kurs-Wörter als neue Wörter ergänzen (idempotent; ersetzt
    // das frühere early-exit bei vollem vocab). Je Zielsprache getrennt.
    final langVocab = Map<String, VocabEntry>.from(
        ud.vocabByLang[langCode] ?? const <String, VocabEntry>{});
    final newEntries = <VocabEntry>[];
    for (final tw in targetWords) {
      if (langVocab.containsKey(tw.key)) continue;
      final entry = VocabEntry(
        key: tw.key,
        word: tw.translation,
        translation: nativeWords[tw.key] ?? tw.translation,
        examples: tw.examples,
        examplesNative: nativeExamples[tw.key] ?? [''],
        // Nomen (Ticket #99): Plural und Hinweis mit übernehmen.
        plural: tw.plural,
        note: tw.note,
      );
      langVocab[tw.key] = entry;
      newEntries.add(entry);
    }

    // Ticket #167: nur die NEUEN Wörter einfügen (eine Aktion je fehlendem
    // Wort); vorhandene Zeilen inkl. Fortschritt bleiben unberührt.
    if (newEntries.isNotEmpty) {
      await _userManager.insertVocabEntries(username, langCode, newEntries);
    }

    // Eingebettetes language-Feld einmalig leeren, damit künftig IMMER die
    // aktuellen Asset-Dicts als Quelle dienen (bisher übernahm es login).
    //
    // Wichtig: dafür den FRISCHEN Stand laden – ein Zurückschreiben von [ud]
    // würde die eben eingefügten Wörter als „nicht mehr vorhanden" löschen.
    if (ud.language.isNotEmpty) {
      final fresh = await _loadSafe(username);
      if (fresh != null) {
        await _saveSafe(username, fresh.copyWith(language: const {}));
      }
    }
  }

  @override
  Future<void> migrateVocabForUser(
          String username, String langCode, String nativeLang) =>
      // Ticket #164: Lesen → Ändern → Schreiben in der gemeinsamen
      // Schreib-Warteschlange des UserManager.
      _userManager.synchronized(
          () => _migrateVocab(username, langCode, nativeLang));

  Future<void> _migrateVocab(
      String username, String langCode, String nativeLang) async {
    final ud = await _loadSafe(username);
    if (ud == null) return;
    final langVocab = ud.vocabByLang[langCode];
    if (langVocab == null || langVocab.isEmpty) return;

    final vocabMap = Map<String, VocabEntry>.from(langVocab);
    var changed = false;

    final targetWordsMap = <String, String>{};
    final targetWordObjects = <String, LangDictWord>{};
    // ALLE Kategorien (Verben + Adjektive, Ticket #90).
    for (final tw in await _allWords(langCode)) {
      targetWordsMap[tw.key] = tw.translation;
      targetWordObjects[tw.key] = tw;
    }

    final nativeWords = <String, String>{};
    final nativeWordsMap = <String, LangDictWord>{};
    if (nativeLang.isNotEmpty) {
      for (final nw in await _allWords(nativeLang)) {
        nativeWords[nw.key] = nw.translation;
        nativeWordsMap[nw.key] = nw;
      }
    }

    // Pass 0a: Adjektiv-Keys vom Lemma-Schema (`adj_<lemma>`, Ticket #90) auf
    // das ID-Schema (`adj_<group>_<nr>`, Ticket #91) umziehen. Ohne diesen
    // Schritt blieben die Alt-Einträge als unsichtbare „neue Wörter“ in den
    // Userdaten (Level/Status gingen verloren, Adjektive würden doppelt
    // angelegt). Zuordnung über das Lemma; Level/Status/Fälligkeit bleiben.
    final adjLemmaToKey = <String, String>{};
    for (final e in targetWordObjects.entries) {
      if (!isAdjectiveKey(e.key)) continue;
      adjLemmaToKey[e.value.word] = e.key;
    }
    if (adjLemmaToKey.isNotEmpty) {
      for (final oldKey in vocabMap.keys.toList()) {
        if (!isAdjectiveKey(oldKey) || adjGroupOf(oldKey) != null) continue;
        final lemma = adjLemma(oldKey);
        final newKey = lemma == null ? null : adjLemmaToKey[lemma];
        if (newKey == null) continue;
        final ve = vocabMap.remove(oldKey)!;
        if (!vocabMap.containsKey(newKey)) {
          vocabMap[newKey] = ve.copyWith(
            key: newKey,
            word: targetWordsMap[newKey] ?? ve.word,
            translation: nativeWords[newKey] ?? ve.translation,
          );
        }
        changed = true;
      }
    }

    // Pass 0: Alte Key-Formate (z. B. 'i_want', 'he_she_it_is' aus der
    // Kivy-Ära) auf das neue Schema ('<verb>_<tense>_<person>') mappen.
    // Zuordnung über Wort + Übersetzung gegen das aktuelle Wörterbuch;
    // Level/Status/Fälligkeitsdaten der Bestands-Einträge bleiben erhalten.
    if (targetWordsMap.isNotEmpty) {
      final wordToKeys = <String, Set<String>>{};
      for (final e in targetWordsMap.entries) {
        wordToKeys.putIfAbsent(e.value, () => <String>{}).add(e.key);
      }
      final transToKeys = <String, Set<String>>{};
      for (final e in nativeWords.entries) {
        transToKeys.putIfAbsent(e.value, () => <String>{}).add(e.key);
      }

      for (final oldKey in vocabMap.keys.toList()) {
        if (targetWordsMap.containsKey(oldKey)) continue; // bereits neues Schema
        final ve = vocabMap[oldKey]!;
        final wordMatches = wordToKeys[ve.word] ?? const <String>{};
        final transMatches = transToKeys[ve.translation] ?? const <String>{};
        final candidates = wordMatches.intersection(transMatches);
        if (candidates.length != 1) continue; // nicht eindeutig -> behalten
        final newKey = candidates.first;
        final tw = targetWordObjects[newKey];
        final nw = nativeWordsMap[newKey];
        final examples =
            (tw != null && tw.examples.isNotEmpty) ? tw.examples : ve.examples;
        final examplesNative = (nw != null && nw.examples.isNotEmpty)
            ? nw.examples
            : ve.examplesNative;
        vocabMap.remove(oldKey);
        vocabMap[newKey] = ve.copyWith(
          key: newKey,
          word: tw?.translation ?? ve.word,
          translation: nativeWords[newKey] ?? ve.translation,
          examples: examples,
          examplesNative: examplesNative,
        );
        changed = true;
      }
    }

    // Pass 0b: Level-Reparatur (Ticket #61). Bestandswörter mit
    // status 'seen' aber level 0 (meist aus der Kivy-Ära, bevor gelesene
    // Wörter automatisch level >= 1 bekamen) blockieren die Nicht-Turbo-Spiele
    // (Kreuzwort, Hangman, Lückentext, Wortsuche). Ein gelesenes Wort ist per
    // Semantik „in Arbeit" → mindestens Level 1.
    for (final key in vocabMap.keys.toList()) {
      final ve = vocabMap[key]!;
      if (ve.status == 'seen' && VocabManager.isNew(ve.level)) {
        vocabMap[key] = ve.copyWith(level: 1);
        changed = true;
      }
    }

    // Pass 1: sync word/translation/examples_native with dictionaries
    for (final key in vocabMap.keys.toList()) {
      var ve = vocabMap[key]!;

      // status based on level (only if still default 'new')
      if (!VocabManager.isNew(ve.level) && ve.status == 'new') {
        ve = ve.copyWith(status: 'seen');
        changed = true;
      }

      // word sync from target dictionary
      if (targetWordsMap.containsKey(key)) {
        final correctWord = targetWordsMap[key]!;
        if (ve.word != correctWord) {
          ve = ve.copyWith(word: correctWord);
          changed = true;
        }
      }

      // translation sync from native dictionary
      if (nativeWords.containsKey(key)) {
        final correctTrans = nativeWords[key]!;
        if (ve.translation != correctTrans) {
          ve = ve.copyWith(translation: correctTrans);
          changed = true;
        }
      }

      // examples_native sync from native dictionary
      if (nativeWordsMap.containsKey(key)) {
        final nw = nativeWordsMap[key]!;
        final nativeExamples = nw.examples;
        if (nativeExamples.isNotEmpty) {
          bool differ =
              ve.examplesNative.length != nativeExamples.length;
          if (!differ) {
            for (var i = 0; i < nativeExamples.length; i++) {
              if (ve.examplesNative[i] != nativeExamples[i]) {
                differ = true;
                break;
              }
            }
          }
          if (differ) {
            ve = ve.copyWith(examplesNative: nativeExamples);
            changed = true;
          }
        }
      }

      // plural/note sync from target dictionary (Ticket #99). Nomen-Packs
      // tragen die Felder, Adjektive/Verben liefern `null` – dann werden
      // vorhandene Altwerte entfernt (clear-Plural/clear-Note).
      final tw = targetWordObjects[key];
      if (tw != null && (ve.plural != tw.plural || ve.note != tw.note)) {
        ve = ve.copyWith(
          plural: tw.plural,
          note: tw.note,
          clearPlural: tw.plural == null,
          clearNote: tw.note == null,
        );
        changed = true;
      }

      vocabMap[key] = ve;
    }

    // Ticket #102: Plural-Karten für bereits gelesene Nomen anlegen
    // (Vorderseite = Lemma, Rückseite = Plural). Bewusst NICHT für neue Nomen
    // (level 0) – sonst entstünden beim ersten Start Dutzende fällige Karten.
    // Die Karte zählt nicht in der Kategorie-Zählung (`nounGroupOf` matcht
    // `npl_`-Keys nicht); sie lebt im SRS-Pool. Pass 2 berechnet danach das
    // erste Wiederholungsintervall.
    final todayIso = DateTime.now().toIso8601String();
    for (final tw in targetWordObjects.values) {
      final plural = tw.plural;
      final id = nounId(tw.key);
      if (plural == null || id == null) continue;
      final base = vocabMap[tw.key];
      if (base == null || VocabManager.isNew(base.level)) continue;
      final pluralKey = nounPluralKeyById(id);
      if (vocabMap.containsKey(pluralKey)) continue;
      vocabMap[pluralKey] = VocabEntry(
        key: pluralKey,
        word: plural, // SRS-Lösung (Buchstaben-Eingabe)
        translation: tw.word, // Vorderseite/Hinweis: das Lemma
        examples: tw.examples,
        examplesNative: const [''],
        level: 1,
        status: 'seen',
        lastReviewed: todayIso,
      );
      changed = true;
    }

    // Pass 2: recalculate review_due for seen words. Ticket #170: auch für
    // Level ≥ maxLevel – gelernte Wörter bleiben im Umlauf und brauchen eine
    // gültige Fälligkeit, sonst wären sie dauerhaft sofort fällig.
    for (final key in vocabMap.keys.toList()) {
      final ve = vocabMap[key]!;
      if (ve.status != 'seen' || VocabManager.isNew(ve.level)) continue;
      if (ve.lastReviewed == null || ve.lastReviewed!.isEmpty) continue;
      final lastReviewed = DateTime.tryParse(ve.lastReviewed!);
      if (lastReviewed == null) continue;

      final days = VocabManager.intervalDaysFor(ve.level);
      if (days == null) continue;
      final due = lastReviewed.add(Duration(days: days));
      final newDue =
          '${due.year}-${due.month.toString().padLeft(2, '0')}-${due.day.toString().padLeft(2, '0')}';
      if (ve.reviewDue != newDue) {
        vocabMap[key] = ve.copyWith(reviewDue: newDue);
        changed = true;
      }
    }

    if (changed) {
      final vocabByLang =
          Map<String, Map<String, VocabEntry>>.from(ud.vocabByLang)
            ..[langCode] = vocabMap;
      await _saveSafe(username, ud.copyWith(vocabByLang: vocabByLang));
    }
  }
}
