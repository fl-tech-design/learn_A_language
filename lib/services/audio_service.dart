import 'dart:math';

import 'package:audioplayers/audioplayers.dart';

import 'file_service.dart';

/// Spielt Audio (Aussprache von Wort/Übersetzung) ab.
///
/// **Verben:** Die Audiodateien liegen pro Verb/Zeitform in der jeweiligen
/// language_dict-JSON unter dem Schlüssel `audio`: ein Array aus ZWEI parallel
/// gefüllten Listen (Index 0 = Stimme m, Index 1 = Stimme f), je 6 Einträge in
/// Konjugationsreihenfolge – identisch zur `translations`-Liste. Die Pfade sind
/// relativ zum App-Datenverzeichnis (z. B. `audio/de/verbs/de_audio_to_work/audio_ich_arbeite_m.mp3`)
/// und werden über [DeviceFileSource] direkt vom App-Speicher abgespielt.
///
/// **Verb-Beispielsätze (Ticket #115):** Jeder Zeitform-Block führt optional
/// `examples_audio` (`{male: [pfad, …], female: [pfad, …]}`, Index = Person
/// 0..5 – identisch zur `translations`-Reihenfolge). [playVerbExampleAudio] /
/// [hasVerbExampleAudio] adressieren ihn über Verb, Zeitform und Person.
///
/// **Adjektive (Ticket #90):** Einträge führen `audio` als Map
/// `{male, female}` (je ein Pfad, keine Personen/Zeitformen). Dafür gibt es
/// [playAdjective]/[hasAdjectiveAudio] – eigener Ladepfad (Kategorie
/// `adjectives`), gleiche Zufalls-/Fallback-Logik wie bei Verben.
///
/// **Adjektiv-Beispielsätze (Ticket #124):** Jeder Adjektiv-Eintrag führt
/// optional `examples_audio` (`{male: [pfad, …], female: [pfad, …]}`, Index =
/// `examples`-Index). [playAdjectiveExampleAudio] / [hasAdjectiveExampleAudio]
/// adressieren ihn über das Lemma (Map-Schlüssel der Kategorie `adjectives`).
///
/// **Nomen und Funktionswörter (Ticket #106):** Sammeldateien mit
/// `entries[]`; jeder Eintrag führt eine sprachunabhängige `id` sowie
/// `audio` (`{male, female}`) und optional `plural_audio` /
/// `examples_audio` (`{male: [pfad, …], female: [pfad, …]}`). Die Methoden
/// [playNoun]/[hasNounAudio], [playNounPlural]/[hasNounPluralAudio],
/// [playFunction]/[hasFunctionAudio] und [playExampleAudio]/[hasExampleAudio]
/// adressieren den Eintrag über diese `id` – gleiche Zufalls-/Fallback-Logik.
///
/// Die Wörterbücher werden ebenfalls aus dem App-Speicher geladen
/// (installierte Sprachpakete, Ticket #68).
///
/// Die Zielsprache wird NICHT mehr aus der Muttersprache abgeleitet: [langCode]
/// kommt vom Kurs-Kontext und bestimmt, welche Wörterbuch-JSON (und damit
/// welche Audio-Pfade) geladen wird.
///
/// Wird pro Wort abgespielt (Stimme zufällig 0/1), mit automatischem Fallback
/// auf die jeweils andere Stimme, falls für die gewürfelte Stimme keine Datei
/// existiert. Fehlt für beide Stimmen ein Pfad, wird lautlos nichts getan.
class AudioService {
  /// Standard-Abspieltempo (Ticket #32): global 0.98, damit manche
  /// TTS-Ausgaben nicht „zu schnell“ wirken.
  static const double normalTempo = 0.98;

  /// Langsames Abspieltempo für den Slow-Button (Anfänger-Modus, Ticket #32,
  /// angepasst auf 0.65 in Ticket #62: spürbar langsamer, aber nicht verzerrt).
  static const double slowTempo = 0.65;

  final FileService _fileService;
  final Random _random = Random();

  /// Wörterbuch-Cache je Sprache UND Kategorie (Ticket #90: `verbs` +
  /// `adjectives`).
  ///
  /// Es wird bewusst KEIN Dateipfad gebildet: der Loader kennt die Ablage
  /// (Einzeldateien oder Sammeldatei, Ticket #87/#90) und liefert alle Einträge
  /// einer Kategorie in einem Aufruf. Damit bleibt diese Klasse frei von
  /// Pfadlogik – auch für künftige Level, Kategorien und Formate.
  final Map<String, Map<String, dynamic>> _dictCache = {};
  AudioPlayer? _player;

  AudioService({required FileService fileService})
      : _fileService = fileService;

  Future<Map<String, dynamic>> _loadVerb(String lang, String verbKey) async {
    final dict = await _dictFor(lang);
    final data = dict[verbKey];
    return data is Map<String, dynamic> ? data : const {};
  }

  /// Wörterbuch einer Kategorie (Default `verbs`), pro Sprache gecacht.
  Future<Map<String, dynamic>> _dictFor(String lang,
      [String category = 'verbs']) async {
    final cacheKey = '$lang/$category';
    final cached = _dictCache[cacheKey];
    if (cached != null) return cached;
    Map<String, dynamic> dict;
    try {
      dict =
          await _fileService.loadLanguageDictFromDir(lang, category: category);
    } catch (e) {
      // Nicht installiertes Paket/korrupte Datei -> Stille statt Fehler.
      dict = const {};
    }
    _dictCache[cacheKey] = dict;
    return dict;
  }

  String _at(dynamic audio, int voice, int person) {
    if (audio is! List || audio.length <= voice) return '';
    final list = audio[voice];
    if (list is List && person >= 0 && person < list.length) {
      final p = list[person];
      if (p is String) return p;
    }
    return '';
  }

  /// Liefert die app-verzeichnis-relativen Pfade beider Stimmen (m, f) zum
  /// Eintrag.
  ///
  /// Rückgabe als Record `(m, f)`; leere Strings bedeuten „keine Datei“.
  Future<(String, String)> _bothPaths(String lang, String verbKey,
      String tense, int person) async {
    if (verbKey.isEmpty) return ('', '');
    final verb = await _loadVerb(lang, verbKey);
    final tenseData = verb[tense];
    if (tenseData is! Map) return ('', '');
    final audio = tenseData['audio'];
    if (audio is! List || audio.length < 2) return ('', '');
    return (
      _at(audio, 0, person),
      _at(audio, 1, person),
    );
  }

  /// True, wenn für den Eintrag in [langCode] mindestens ein Audio existiert.
  Future<bool> hasAudio({required String langCode, required String verbKey,
      required String tense, required int person}) async {
    final (m, f) = await _bothPaths(langCode, verbKey, tense, person);
    return _anyAudioExists(m, f);
  }

  /// Spielt die Aussprache zum Eintrag ab (Stimme zufällig m/f, mit Fallback).
  ///
  /// [tempo] ist die Abspielgeschwindigkeit (1.0 = Original); Standard siehe
  /// [normalTempo], der Slow-Button nutzt [slowTempo] (Ticket #32).
  /// Plattformen ohne `setPlaybackRate` spielen unverändert (still abgefangen).
  Future<void> play({required String langCode, required String verbKey,
      required String tense, required int person,
      double tempo = normalTempo}) async {
    if (verbKey.isEmpty) return;
    final (m, f) = await _bothPaths(langCode, verbKey, tense, person);
    await _playOneOf(m, f, tempo);
  }

  /// True, wenn für Beispielsatz [person] des Verbs [verbKey] in [tense]
  /// Audio existiert (Ticket #115).
  Future<bool> hasVerbExampleAudio({
    required String langCode,
    required String verbKey,
    required String tense,
    required int person,
  }) async {
    final (m, f) = await _verbExamplePaths(langCode, verbKey, tense, person);
    return _anyAudioExists(m, f);
  }

  /// Spielt Beispielsatz [person] eines Verbs ab (Ticket #115); Stimme
  /// zufällig m/f mit Fallback, fehlende Datei = Stille.
  Future<void> playVerbExampleAudio({
    required String langCode,
    required String verbKey,
    required String tense,
    required int person,
    double tempo = normalTempo,
  }) async {
    final (m, f) = await _verbExamplePaths(langCode, verbKey, tense, person);
    await _playOneOf(m, f, tempo);
  }

  /// Stimmen-Pfade eines Verb-Beispielsatzes
  /// (`examples_audio.male[person]` / `.female[person]`); '' = keine Datei.
  Future<(String, String)> _verbExamplePaths(
      String lang, String verbKey, String tense, int person) async {
    if (verbKey.isEmpty || tense.isEmpty) return ('', '');
    final verb = await _loadVerb(lang, verbKey);
    final tenseData = verb[tense];
    if (tenseData is! Map) return ('', '');
    final examples = tenseData['examples_audio'];
    if (examples is! Map) return ('', '');
    String at(String voice) {
      final list = examples[voice];
      if (list is List && person >= 0 && person < list.length) {
        final p = list[person];
        if (p is String) return p;
      }
      return '';
    }

    return (at('male'), at('female'));
  }

  /// True, wenn für das Adjektiv [lemma] in [langCode] mindestens ein Audio existiert.
  Future<bool> hasAdjectiveAudio(
      {required String langCode, required String lemma}) async {
    final (m, f) = await _adjectivePaths(langCode, lemma);
    return _anyAudioExists(m, f);
  }

  /// Spielt die Aussprache eines Adjektivs ab (Stimme zufällig m/f, mit Fallback).
  Future<void> playAdjective(
      {required String langCode,
      required String lemma,
      double tempo = normalTempo}) async {
    final (m, f) = await _adjectivePaths(langCode, lemma);
    await _playOneOf(m, f, tempo);
  }

  /// Liefert die app-verzeichnis-relativen Audio-Pfade beider Stimmen eines
  /// Adjektivs (Ticket #90: `audio: {male, female}`); '' = keine Datei.
  Future<(String, String)> _adjectivePaths(String lang, String lemma) async {
    if (lemma.isEmpty) return ('', '');
    final dict = await _dictFor(lang, 'adjectives');
    final entry = dict[lemma];
    if (entry is! Map) return ('', '');
    final audio = entry['audio'];
    if (audio is! Map) return ('', '');
    String path(String voice) {
      final p = audio[voice];
      return p is String ? p : '';
    }

    return (path('male'), path('female'));
  }

  /// True, wenn für Beispielsatz [index] des Adjektivs [lemma] in [langCode]
  /// Audio existiert (Ticket #124).
  Future<bool> hasAdjectiveExampleAudio(
      {required String langCode,
      required String lemma,
      required int index}) async {
    final (m, f) = await _adjectiveExamplePaths(langCode, lemma, index);
    return _anyAudioExists(m, f);
  }

  /// Spielt Beispielsatz [index] eines Adjektivs ab (Ticket #124); Stimme
  /// zufällig m/f mit Fallback, fehlende Datei = Stille.
  Future<void> playAdjectiveExampleAudio(
      {required String langCode,
      required String lemma,
      required int index,
      double tempo = normalTempo}) async {
    final (m, f) = await _adjectiveExamplePaths(langCode, lemma, index);
    await _playOneOf(m, f, tempo);
  }

  /// Stimmen-Pfade eines Adjektiv-Beispielsatzes (`examples_audio.male[index]`
  /// / `.female[index]`); '' = keine Datei. Adjektive werden – anders als
  /// Nomen/Funktionswörter – über ihr Lemma adressiert (Map-Schlüssel).
  Future<(String, String)> _adjectiveExamplePaths(
      String lang, String lemma, int index) async {
    if (lemma.isEmpty) return ('', '');
    final dict = await _dictFor(lang, 'adjectives');
    final entry = dict[lemma];
    if (entry is! Map) return ('', '');
    final examples = entry['examples_audio'];
    if (examples is! Map) return ('', '');
    String at(String voice) {
      final list = examples[voice];
      if (list is List && index >= 0 && index < list.length) {
        final p = list[index];
        if (p is String) return p;
      }
      return '';
    }

    return (at('male'), at('female'));
  }

  /// sprachunabhängige `id` (Ticket #106). Diese Kategorien liegen als
  /// Sammeldatei mit `entries[]` vor – nicht als `{key: eintrag}`-Map.
  Future<Map<String, dynamic>> _entryById(
      String lang, String category, String id) async {
    if (id.isEmpty) return const {};
    final dict = await _dictFor(lang, category);
    final entries = dict['entries'];
    if (entries is! List) return const {};
    for (final e in entries) {
      if (e is Map && e['id']?.toString() == id) {
        return Map<String, dynamic>.from(e);
      }
    }
    return const {};
  }

  /// Liest die beiden Stimmen-Pfade eines Audio-Map-Feldes (`audio`,
  /// `plural_audio`) aus einem Eintrag; '' = keine Datei.
  (String, String) _pathsOf(Map<String, dynamic> entry, String field) {
    final audio = entry[field];
    if (audio is! Map) return ('', '');
    String path(String voice) {
      final p = audio[voice];
      return p is String ? p : '';
    }

    return (path('male'), path('female'));
  }

  /// True, wenn für das Nomen [id] in [langCode] Lemma-Audio existiert.
  Future<bool> hasNounAudio(
      {required String langCode, required String id}) async {
    final entry = await _entryById(langCode, 'nouns', id);
    final (m, f) = _pathsOf(entry, 'audio');
    return _anyAudioExists(m, f);
  }

  /// Spielt die Aussprache eines Nomens ab (Stimme zufällig m/f, mit Fallback).
  Future<void> playNoun(
      {required String langCode,
      required String id,
      double tempo = normalTempo}) async {
    final entry = await _entryById(langCode, 'nouns', id);
    final (m, f) = _pathsOf(entry, 'audio');
    await _playOneOf(m, f, tempo);
  }

  /// True, wenn für das Nomen [id] in [langCode] ein Plural-Audio existiert.
  Future<bool> hasNounPluralAudio(
      {required String langCode, required String id}) async {
    final entry = await _entryById(langCode, 'nouns', id);
    final (m, f) = _pathsOf(entry, 'plural_audio');
    return _anyAudioExists(m, f);
  }

  /// Spielt die Pluralform eines Nomens ab (Ticket #106).
  Future<void> playNounPlural(
      {required String langCode,
      required String id,
      double tempo = normalTempo}) async {
    final entry = await _entryById(langCode, 'nouns', id);
    final (m, f) = _pathsOf(entry, 'plural_audio');
    await _playOneOf(m, f, tempo);
  }

  /// True, wenn für das Funktionswort [id] in [langCode] Audio existiert.
  Future<bool> hasFunctionAudio(
      {required String langCode, required String id}) async {
    final entry = await _entryById(langCode, 'functions', id);
    final (m, f) = _pathsOf(entry, 'audio');
    return _anyAudioExists(m, f);
  }

  /// Spielt die Aussprache eines Funktionsworts ab (Ticket #106).
  Future<void> playFunction(
      {required String langCode,
      required String id,
      double tempo = normalTempo}) async {
    final entry = await _entryById(langCode, 'functions', id);
    final (m, f) = _pathsOf(entry, 'audio');
    await _playOneOf(m, f, tempo);
  }

  /// True, wenn für Beispielsatz [index] des Eintrags Audio existiert.
  ///
  /// [category] ist `nouns` oder `functions` (Ticket #106).
  Future<bool> hasExampleAudio(
      {required String langCode,
      required String category,
      required String id,
      required int index}) async {
    final (m, f) = await _examplePaths(langCode, category, id, index);
    return _anyAudioExists(m, f);
  }

  /// Spielt Beispielsatz [index] des Eintrags ab (Ticket #106).
  Future<void> playExampleAudio(
      {required String langCode,
      required String category,
      required String id,
      required int index,
      double tempo = normalTempo}) async {
    final (m, f) = await _examplePaths(langCode, category, id, index);
    await _playOneOf(m, f, tempo);
  }

  /// Stimmen-Pfade eines Beispielsatzes (`examples_audio.male[index]` /
  /// `.female[index]`); '' = keine Datei.
  Future<(String, String)> _examplePaths(String lang, String category,
      String id, int index) async {
    final entry = await _entryById(lang, category, id);
    final examples = entry['examples_audio'];
    if (examples is! Map) return ('', '');
    String at(String voice) {
      final list = examples[voice];
      if (list is List && index >= 0 && index < list.length) {
        final p = list[index];
        if (p is String) return p;
      }
      return '';
    }

    return (at('male'), at('female'));
  }

  /// Spielt eine app-relative Audiodatei direkt ab (Ticket #134: Dialog-Turns).
  ///
  /// Anders als die Wort-Methoden gibt es hier keine Stimmwahl – der Pfad
  /// stammt direkt aus den Dialogdaten (`turns[].audio`, z. B.
  /// `audio/de/dialogues/de_dialogue_greet_01_turn1_m.mp3`). Ein leerer Pfad
  /// bedeutet „kein Audio vorhanden" und wird still übergangen.
  Future<void> playRelativePath(String path,
      {double tempo = normalTempo}) async {
    if (path.isEmpty) return;
    // Ticket #168: Ohne installiertes Audio-Paket existiert die Datei nicht.
    if (!await _audioExists(path)) return;
    _player ??= AudioPlayer();
    try {
      await _player!.setPlaybackRate(tempo);
    } catch (_) {
      // Nicht unterstützte Plattform: mit Original-Tempo weiter.
    }
    await _player!.stop();
    final appDir = await _fileService.appDir;
    await _player!.play(DeviceFileSource('$appDir/$path'));
  }

  /// true, wenn die app-relative Audiodatei tatsächlich existiert
  /// (Ticket #168).
  ///
  /// Seit der Trennung von Text- und Audio-Paket verweisen die Wörterbücher
  /// weiterhin auf `audio/<lang>/…`; ohne installiertes Audio-Paket gibt es
  /// diese Dateien nicht. Dann bleibt der Audio-Button aus und die Wiedergabe
  /// still, statt in einen Fehler zu laufen.
  Future<bool> _audioExists(String path) async {
    if (path.isEmpty) return false;
    try {
      return await _fileService.fileExists(path);
    } catch (_) {
      return false;
    }
  }

  /// True, wenn mindestens eine der beiden Stimmen als Datei vorhanden ist.
  Future<bool> _anyAudioExists(String m, String f) async =>
      await _audioExists(m) || await _audioExists(f);

  /// Spielt eine der beiden Stimmen ab (Zufall + Fallback, Stille statt Fehler).
  Future<void> _playOneOf(String m, String f, double tempo) async {
    final voice = _random.nextInt(2);
    var path = voice == 0 ? m : f;
    if (path.isEmpty) path = voice == 0 ? f : m;
    if (path.isEmpty) return; // Stille statt Fehler.
    // Ticket #168: Fehlt die Datei (Audio-Paket nicht installiert), wird die
    // andere Stimme versucht; ist auch die nicht vorhanden, bleibt es still.
    if (!await _audioExists(path)) {
      final other = voice == 0 ? f : m;
      if (other == path || !await _audioExists(other)) return;
      path = other;
    }

    _player ??= AudioPlayer();
    try {
      await _player!.setPlaybackRate(tempo);
    } catch (_) {
      // Nicht unterstützte Plattform: mit Original-Tempo weiter.
    }
    await _player!.stop();
    // Audio liegt nach der Sprachpaket-Auslagerung (Ticket #68) im
    // App-Datenverzeichnis, nicht mehr im Bundle.
    final appDir = await _fileService.appDir;
    await _player!.play(DeviceFileSource('$appDir/$path'));
  }

  /// Stoppt die laufende Wiedergabe (vor Screen-Wechsel).
  Future<void> stop() async {
    if (_player != null) await _player!.stop();
  }

  Future<void> dispose() async {
    if (_player != null) await _player!.dispose();
    _dictCache.clear();
  }
}