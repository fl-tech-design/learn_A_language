import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';
import 'dart:typed_data' show ByteData;

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../models/language_registry.dart' show courseCandidateCodes;

import 'pack_paths.dart';
import 'storage_error_bus.dart';

/// Kontrolliert signalisierter Persistenzfehler.
///
/// Wird geworfen, wenn eine Datei existiert, aber nicht gelesen/geparst
/// werden kann (Primärdatei UND `.bak`) oder ein Schreibvorgang fehlschlägt.
/// „Datei existiert nicht" ist KEIN Fehler – das ist der Normalfall und wird
/// weiterhin mit `{}` in [FileService.loadJson] beantwortet.
class PersistenceException implements Exception {
  final String path;
  final Object? cause;

  const PersistenceException(this.path, [this.cause]);

  @override
  String toString() => 'PersistenceException($path, cause: $cause)';
}

/// Wird geworfen, wenn ein aufzulösender Pfad unzulässig ist: leer, NUL-haltig,
/// absolut (auch Windows-Drive), mit `..`/`.`-Segmenten (Slash ODER Backslash)
/// oder ausserhalb des App-Datenverzeichnisses (auch per Symlink-Kette).
///
/// Erbt bewusst von [PersistenceException]; dadurch greifen bestehende
/// `on PersistenceException`-Catch-Blöcke (UI/Manager) weiterhin kontrolliert.
/// Wichtig: Ein abgelehnter Pfad wird bei [FileService.loadJson] NICHT als
/// „Datei existiert nicht" behandelt (kein `{}`), sondern explizit signalisiert.
class PathRejectedException extends PersistenceException {
  PathRejectedException(super.path, [super.cause]);

  @override
  String toString() => 'PathRejectedException($path, cause: $cause)';
}

/// Ablage-Layout der Wörterbuch-Dateien einer Kategorie (Ticket #90).
///
/// Die Formate unterscheiden sich AUSSCHLIESSLICH in der Ablage – der Aufbau
/// der Einträge im JSON ist Sache der Modelle. Dadurch bleiben bestehende
/// Sprachdaten unverändert und ein neues Format ist ein zusätzlicher
/// Enum-Wert plus ein Zweig in
/// [FileServiceImpl.loadLanguageDictFromDir] – aufrufender Code muss nicht
/// angepasst werden (Default [auto]).
enum DictLayout {
  /// Erkennt [library], [bundle] und [categoryFile] in einem Durchlauf.
  auto,

  /// Eine Datei pro Eintrag im Level-Ordner:
  /// `language_dict/<code>_<category>/<code>_<category>_<level>/<code>_<entry>.json`
  /// (Verben).
  library,

  /// Eine Sammeldatei im Level-Ordner, deren Dateiname dem Ordnernamen
  /// entspricht: `…/<code>_<category>_<level>/<code>_<category>_<level>.json`
  /// mit `{entryKey: eintrag}`.
  bundle,

  /// Eine Sammeldatei direkt im Kategorie-Ordner:
  /// `language_dict/<code>_<category>/<code>_<category>_<level>.json`
  /// mit `{entryKey: eintrag}` (Adjektive).
  categoryFile,
}

/// Provides JSON file read/write with automatic first-launch asset copy.
/// Interface extracted from the former static FileService class as part of
/// the static-manager decoupling (point2, Commit A).
abstract class FileService {
  Future<String> get appDir;

  /// Kopiert Bundle-Assets (Basis-/App-Daten, Wörterbücher) ins
  /// App-Datenverzeichnis – beim ersten Start alles, danach nur Wörterbücher.
  ///
  /// Rückgabe: relative Pfade der Dateien, deren Kopie **fehlgeschlagen** ist
  /// (leere Menge = vollständig). Fehlende Bundle-Assets (noch nicht vorhandene
  /// Sprachen) sind bewusst KEIN Fehler und tauchen nicht in der Menge auf.
  /// Bei mindestens einem Kopierfehler wird zusätzlich
  /// [StorageErrorBus] mit [StorageErrorKind.assetsCopyFailed] benachrichtigt.
  Future<Set<String>> initialize();
  Future<Map<String, dynamic>> loadJson(String relativePath);
  Future<void> saveJson(String relativePath, Map<String, dynamic> data);

  /// Ermittelt zur Laufzeit, für welche Sprachcodes im App-Datenverzeichnis
  /// tatsächlich Wörterbücher existieren.
  ///
  /// Erwartete Struktur (Ticket #125):
  /// `language_dict/<code>_<category>/<code>_<category>_<level>/*.json`.
  /// Ein Kategorie-Ordner zählt als Nachweis, sobald er mindestens einen
  /// Level-Ordner mit Wörterbuch-Dateien oder eine Sammeldatei enthält.
  ///
  /// Grundlage für das dynamische Anbieten von Kursen/Muttersprachen: Eine neue
  /// Sprache erscheint automatisch, sobald ihre Dicts vorhanden sind – ohne
  /// den Katalog anzufassen. Leeres Verzeichnis/Fehler → `{}` (Fallback auf
  /// Seeds übernimmt der Aufrufer).
  Future<Set<String>> discoverLanguageDicts();
  Future<void> updateJsonKey(String relativePath, String key, Object? value);

  /// Löscht die Datei unter [relativePath], falls sie existiert. Unterliegt
  /// derselben zentralen Pfad-Containment-Prüfung wie Lesen/Schreiben.
  Future<void> deleteFile(String relativePath);

  /// true, wenn die Datei unter [relativePath] im App-Datenverzeichnis
  /// existiert (Ticket #168).
  ///
  /// Ohne installiertes Audio-Paket verweisen die Wörterbücher weiterhin auf
  /// `audio/<lang>/…`-Pfade, die Datei fehlt dann. Fehler (kein
  /// App-Verzeichnis, unerlaubter Pfad) gelten als „existiert nicht" – die
  /// Prüfung darf nie eine Wiedergabe auslösen, nur still bleiben.
  Future<bool> fileExists(String relativePath);

  Future<Map<String, dynamic>> loadBundledJson(String assetPath);

  /// Lädt alle Wörterbuch-Einträge einer Sprache für [category] (Default
  /// `verbs`) aus dem App-Datenverzeichnis.
  ///
  /// Der Loader ist format-agnostisch: Gelesen werden ALLE Level-Ordner der
  /// Kategorie (`language_dict/<code>_<category>/<code>_<category>_*`) UND
  /// Sammeldateien direkt im Kategorie-Ordner – siehe [DictLayout].
  /// Schlüssel des Ergebnisses ist der Eintrags-Schlüssel (bei Einzeldateien
  /// der Dateiname ohne Sprachpräfix und ohne `.json`, z. B. `to_be`; bei
  /// Sammeldateien der Objekt-Schlüssel, z. B. `groß`).
  Future<Map<String, dynamic>> loadLanguageDictFromDir(
    String langCode, {
    String category = 'verbs',
    DictLayout layout = DictLayout.auto,
  });
}

/// Concrete implementation backed by the app documents directory.
///
/// Für Unit-Tests kann ein eigenes Basisverzeichnis übergeben werden
/// ([baseDirOverride]); ohne Angabe wird wie bisher PathProvider genutzt.
class FileServiceImpl implements FileService {
  final String? baseDirOverride;

  /// Injizierbarer Asset-Loader (Default: [rootBundle.load]) – macht die
  /// Kopierlogik in Unit-Tests prüfbar, ohne echte Bundle-Assets zu binden.
  final Future<ByteData> Function(String assetPath) _loadAsset;

  FileServiceImpl({
    this.baseDirOverride,
    Future<ByteData> Function(String assetPath)? loadAsset,
  }) : _loadAsset = loadAsset ?? rootBundle.load;

  String? _appDir;
  String? _canonicalAppDir;

  static final RegExp _absoluteWindowsDrive = RegExp(r'^[A-Za-z]:[\\/]');
  static final RegExp _pathSeparators = RegExp(r'[\\/]');

  @override
  Future<String> get appDir async {
    if (_appDir != null) return _appDir!;
    if (baseDirOverride != null) {
      _appDir = baseDirOverride;
      return _appDir!;
    }
    final dir = await getApplicationDocumentsDirectory();
    _appDir = dir.path;
    return _appDir!;
  }

  /// Kanonischer (symlink-aufgelöster) Basis-Pfad des App-Datenverzeichnisses.
  /// Existiert das Verzeichnis noch nicht, wird der lexikalische Pfad genutzt.
  Future<String> _canonicalAppDirPath() async {
    if (_canonicalAppDir != null) return _canonicalAppDir!;
    final dir = await appDir;
    var canonical = dir;
    try {
      canonical = await Directory(dir).resolveSymbolicLinks();
    } on FileSystemException {
      log('file_service: appDir nicht auflösbar – nutze lexikalischen Pfad');
    }
    _canonicalAppDir = canonical;
    return canonical;
  }

  /// Lexikalische Pfadprüfung: liefert [relativePath] mit normalisierten
  /// `/`-Separatoren zurück oder wirft [PathRejectedException].
  static String _assertSafeRelativePath(String relativePath) {
    if (relativePath.isEmpty) {
      throw PathRejectedException(relativePath, StateError('Leerer Pfad'));
    }
    if (relativePath.contains('\x00') ||
        relativePath.startsWith('/') ||
        _absoluteWindowsDrive.hasMatch(relativePath)) {
      throw PathRejectedException(
          relativePath, StateError('Unerlaubter (absoluter) Pfad'));
    }
    final segments = relativePath.split(_pathSeparators);
    if (segments.any((s) => s == '..' || s == '.')) {
      throw PathRejectedException(
          relativePath, StateError('Unerlaubte Pfadsegmente (.. bzw. .)'));
    }
    return segments.join('/');
  }

  /// Löst [relativePath] gegen das App-Datenverzeichnis auf.
  Future<String> _resolveAppPath(String relativePath) async {
    final safe = _assertSafeRelativePath(relativePath);
    final dir = await appDir;
    return '$dir/$safe';
  }

  /// Löst [absolutePath] in seinen kanonischen (symlink-aufgelösten) Zielpfad
  /// auf und erzwingt, dass dieser innerhalb des App-Datenverzeichnisses liegt.
  ///
  /// Rückgabe ist der Pfad, der für den tatsächlichen Zugriff verwendet werden
  /// soll: Existiert ein Ziel (Datei oder Parent), wird der AUFGELÖSTE kanonische
  /// Pfad zurückgegeben. Dadurch erfolgen Prüfung und Zugriff auf DASSELBE Ziel –
  /// ein späterer Tausch des Blatt-Symlinks zwischen Prüfung und Zugriff ist damit
  /// nicht mehr ausnutzbar (TOCTOU-Entschärfung, Ticket #43).
  ///
  /// TOCTOU-Restrisiko: dart:io bietet keinen atomaren „O_NOFOLLOW"-Zugriff, daher
  /// lässt sich ein Tausch eines PARENT-Verzeichnisses auf einen Symlink exakt
  /// zwischen Auflösung und Zugriff nicht zuverlässig abwehren. Unter Android ist
  /// das App-Verzeichnis privat und nicht angreifer-beschreibbar; auf Linux-Desktop
  /// besitzt ein Angreifer mit Schreibzugriff auf das App-Verzeichnis ohnehin
  /// direkten Datenzugriff. Existieren weder Datei noch Parent (es kann kein
  /// Symlink vorliegen), wird der originale Pfad unverändert zurückgegeben.
  Future<String> _resolveCanonicalAccessPath(String absolutePath) async {
    final canonicalRoot = await _canonicalAppDirPath();

    String? resolved;
    try {
      resolved = await File(absolutePath).resolveSymbolicLinks();
    } on FileSystemException {
      // Datei existiert (noch) nicht → Parent-Anfrage versuchen.
    }
    if (resolved != null) {
      if (!_isWithin(canonicalRoot, resolved)) {
        throw PathRejectedException(
          absolutePath,
          StateError(
              'Aufgelöster Pfad liegt ausserhalb des App-Verzeichnisses'),
        );
      }
      return resolved;
    }
    try {
      resolved = await File(absolutePath).parent.resolveSymbolicLinks();
    } on FileSystemException {
      // weder Datei noch Parent existieren → keine Symlink-Auflösung nötig.
      return absolutePath;
    }
    if (!_isWithin(canonicalRoot, resolved)) {
      throw PathRejectedException(
        absolutePath,
        StateError('Aufgelöster Pfad liegt ausserhalb des App-Verzeichnisses'),
      );
    }
    return absolutePath;
  }

  static bool _isWithin(String root, String candidate) {
    final r = root.replaceAll('\\', '/');
    final c = candidate.replaceAll('\\', '/');
    return c == r || c.startsWith('$r/');
  }

  @override
  Future<Set<String>> initialize() async {
    final dir = await appDir;
    final flagFile = File('$dir/.initialized');
    final firstRun = !await flagFile.exists();

    // Basis-/App-Daten – seit der Sprachpaket-Auslagerung (Ticket #68) werden
    // NUR diese nicht-Sprach-Grunddaten aus dem Bundle kopiert. Die Wörterbücher
    // (language_dict/audio/grammar) kommen ausschließlich über nachinstallierbare
    // Sprachpakete (PackManager) und sind deshalb NICHT Teil des Bundles bzw.
    // dieser Copy-Liste – die Installationspfade unter
    // `language_dict/<lang>_<category>/` werden von install() direkt in den
    // App-Speicher geschrieben.
    final files = <String>[
      'data_base/base_data.json',
      'data_app/app_data.json',
    ];

    // Echte Kopierfehler (Asset vorhanden, aber Kopie schlägt fehl) werden
    // gesammelt und an den Aufrufer gemeldet (Ticket #42).
    final failedCopies = <String>{};

    for (final rel in files) {
      // Bei Bestandsinstallationen nichts überschreiben: Nur der Erststart
      // kopiert die nicht-Sprach-Grunddaten; User-/Inhaltsdaten (inkl. bereits
      // installierter Sprachpakete) bleiben bei Updates/Neustarts unberührt.
      if (!firstRun) continue;
      final assetPath = 'assets/$rel';
      final targetFile = File('$dir/$rel');

      // Stufe 1: Asset laden. Fehlende Bundle-Assets sind der bewusste
      // Normalfall (neue Sprache kommt später dazu) → kein Fehler, überspringen.
      final ByteData bytes;
      try {
        bytes = await _loadAsset(assetPath);
      } catch (e) {
        log('initialize: Asset $assetPath nicht verfügbar (übersprungen): $e');
        continue;
      }

      // Stufe 2: In App-Verzeichnis schreiben. Echte Kopierfehler (z. B. volle
      // Disk, fehlende Schreibrechte) werden gesammelt und am Ende gemeldet.
      try {
        final parent = targetFile.parent;
        if (!await parent.exists()) {
          await parent.create(recursive: true);
        }
        await targetFile.writeAsBytes(bytes.buffer.asUint8List());
      } catch (e) {
        log('initialize: Kopie von $rel fehlgeschlagen: $e');
        failedCopies.add(rel);
      }
    }

    if (firstRun) await flagFile.create();

    if (failedCopies.isNotEmpty) {
      StorageErrorBus.instance.report(StorageErrorKind.assetsCopyFailed);
    }
    return failedCopies;
  }

  @override
  Future<Set<String>> discoverLanguageDicts() async {
    final String langRootPath;
    try {
      langRootPath = await _resolveAppPath(dictRoot);
    } on PathRejectedException catch (e) {
      log('discoverLanguageDicts: Pfad unzulässig ($e)');
      return {};
    }
    final langRoot = Directory(langRootPath);
    if (!await langRoot.exists()) return {};

    final result = <String>{};
    await for (final entity in langRoot.list(followLinks: false)) {
      if (entity is! Directory) continue;
      final parsed = parseCategoryDirName(_lastSegment(entity.path));
      if (parsed == null) continue;
      // Nur bekannte Kandidaten – verhindert, dass Fremdordner als Sprache
      // auftauchen. Altordner der früheren Doppelstruktur (`language_dict/de`)
      // werden von [parseCategoryDirName] gar nicht erst akzeptiert.
      if (!courseCandidateCodes.contains(parsed.lang)) continue;
      if (await _categoryDirHasDicts(entity, parsed.lang, parsed.category)) {
        result.add(parsed.lang);
      }
    }
    return result;
  }

  /// true, wenn der Kategorie-Ordner `language_dict/<code>_<category>`/
  /// mindestens eine Wörterbuch-Datei enthält.
  ///
  /// Als Nachweis zählen (Ticket #90): Einzeldateien im Level-Ordner
  /// (`<code>_<category>_<level>/<code>_*.json`) und eine Sammeldatei direkt
  /// im Kategorie-Ordner (`<code>_<category>_<level>.json`). Die Prüfung ist
  /// kategorie-agnostisch – neue Gruppen brauchen keine Codeänderung.
  Future<bool> _categoryDirHasDicts(
      Directory categoryDir, String code, String category) async {
    final prefix = dictFilePrefix(code);
    final levelPrefix = levelDirPrefix(code, category);
    await for (final entry in categoryDir.list(followLinks: false)) {
      final name = _lastSegment(entry.path);
      if (entry is Directory) {
        if (!name.startsWith(levelPrefix)) continue;
        await for (final file in entry.list(followLinks: false)) {
          if (file is! File || !file.path.endsWith('.json')) continue;
          if (_lastSegment(file.path).startsWith(prefix)) return true;
        }
        continue;
      }
      if (entry is! File || !name.endsWith('.json')) continue;
      if (!name.startsWith(prefix)) continue;
      final stem = name.substring(prefix.length, name.length - 5);
      if (_isCategoryBundleStem(stem, category)) return true;
    }
    return false;
  }

  static String _lastSegment(String path) => path.split(_pathSeparators).last;

  @override
  Future<Map<String, dynamic>> loadJson(String relativePath) async {
    final file = File(
        await _resolveCanonicalAccessPath(await _resolveAppPath(relativePath)));

    // ── Normalfall: Datei fehlt → {} (semantisch „nicht vorhanden"). ──
    if (!await file.exists()) return {};

    // ── Fehlerfall: Datei existiert, ist aber unlesbar/korrupt. ──
    try {
      return _decodeJsonObject(relativePath, await file.readAsString());
    } catch (e) {
      log('loadJson: $relativePath unlesbar/korrupt ($e)');

      // Backup-Generation als Rettung versuchen.
      final backup = File('${file.path}.bak');
      if (await backup.exists()) {
        try {
          final recovered =
              _decodeJsonObject(relativePath, await backup.readAsString());
          log('loadJson: $relativePath aus .bak gerettet');
          // Primärdatei atomar reparieren, OHNE das .bak anzufassen
          // (rotierte saveJson später das unreparierte .bak, wäre die
          // Rettung nur einmal wirksam gewesen).
          try {
            await _writeFileAtomic(file.path, recovered, rotateBackup: false);
          } on Exception catch (e2) {
            log('loadJson: Reparatur von $relativePath fehlgeschlagen ($e2)');
            StorageErrorBus.instance.report(StorageErrorKind.userDataRecovered);
          }
          return recovered;
        } catch (e2) {
          log('loadJson: Backup $relativePath.bak ebenfalls unbrauchbar ($e2)');
        }
      }

      throw PersistenceException(relativePath, e);
    }
  }

  /// Decodiert [content] als JSON-Objekt. Wirft [FormatException] bei
  /// ungültigem JSON oder wenn der Top-Level-Typ kein Map ist (z. B.
  /// `[1,2,3]` oder `"text"`) – bewusst OHNE `TypeError`.
  static Map<String, dynamic> _decodeJsonObject(
      String relativePath, String content) {
    final decoded = json.decode(content);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException(
          '$relativePath: erwartet JSON-Objekt, gefunden ${decoded.runtimeType}');
    }
    return decoded;
  }

  @override
  Future<void> saveJson(String relativePath, Map<String, dynamic> data) async {
    final target = await _resolveAppPath(relativePath);
    await _writeFileAtomic(target, data, rotateBackup: true);
  }

  /// Schreibt [data] atomar als JSON nach [relativePath].
  ///
  /// Ablauf (`flush: true`, damit der Inhalt vor dem `rename` auf der Platte
  /// liegt – Stromverlust-Sicherheit):
  /// 1. Existierende Zieldatei → eine Generation als `.bak` rotieren
  ///    (nur wenn [rotateBackup] gesetzt ist – die Rettung in [loadJson]
  ///    repariert die Primärdatei, ohne das Backup anzufassen).
  /// 2. Temp-Datei `$path.tmp` im SELBEN Verzeichnis schreiben → eine volle
  ///    Disk bricht hier, Zieldatei und Backup bleiben intakt.
  /// 3. `tmp.rename(path)` → atomarer Umstieg (gleiches Dateisystem).
  ///
  /// Fehler werden protokolliert und als [PersistenceException] signalisiert –
  /// niemals still geschluckt.
  Future<void> _writeFileAtomic(String absolutePath, Map<String, dynamic> data,
      {required bool rotateBackup}) async {
    const encoder = JsonEncoder.withIndent('  ');
    // TOCTOU-Entschärfung (Ticket #43): Zugriff über den aufgelösten kanonischen
    // Zielpfad statt über den Originalpfad. Ablehnungen (PathRejectedException)
    // werden NIE als generischer Persistenzfehler verpackt, sondern durchgereicht.
    final targetPath = await _resolveCanonicalAccessPath(absolutePath);
    final file = File(targetPath);
    final parent = file.parent;

    try {
      if (!await parent.exists()) {
        await parent.create(recursive: true);
      }
      if (rotateBackup && await file.exists()) {
        await File('$targetPath.bak')
            .writeAsString(await file.readAsString(), flush: true);
      }
      final tmp = File('$targetPath.tmp');
      await tmp.writeAsString(encoder.convert(data), flush: true);
      await tmp.rename(targetPath);
    } catch (e) {
      if (e is PathRejectedException) rethrow;
      log('saveJson: Schreiben von $targetPath fehlgeschlagen: $e');
      throw PersistenceException(targetPath, e);
    }
  }

  @override
  Future<void> updateJsonKey(
      String relativePath, String key, Object? value) async {
    final data = await loadJson(relativePath);
    data[key] = value;
    await saveJson(relativePath, data);
  }

  @override
  Future<bool> fileExists(String relativePath) async {
    try {
      final target = await _resolveAppPath(relativePath);
      return await File(target).exists();
    } catch (e) {
      log('fileExists: Prüfung von $relativePath fehlgeschlagen: $e');
      return false;
    }
  }

  @override
  Future<void> deleteFile(String relativePath) async {
    final target =
        await _resolveCanonicalAccessPath(await _resolveAppPath(relativePath));
    final file = File(target);
    if (!await file.exists()) return;
    try {
      await file.delete();
    } catch (e) {
      log('deleteFile: Löschen von $target fehlgeschlagen: $e');
      throw PersistenceException(target, e);
    }
  }

  @override
  Future<Map<String, dynamic>> loadBundledJson(String assetPath) async {
    try {
      final content = await rootBundle.loadString(assetPath);
      final decoded = json.decode(content);
      if (decoded is! Map<String, dynamic>) {
        throw FormatException('$assetPath: kein JSON-Objekt');
      }
      return decoded;
    } catch (e) {
      // Bundle-Assets sind read-only; {} bleibt hier der vertragliche
      // „nicht verfügbar"-Fallback (Normalfall), aber der Fehler wird sichtbar.
      log('loadBundledJson: $assetPath konnte nicht geladen werden: $e');
      return {};
    }
  }

  @override
  Future<Map<String, dynamic>> loadLanguageDictFromDir(
    String langCode, {
    String category = 'verbs',
    DictLayout layout = DictLayout.auto,
  }) async {
    final String categoryPath;
    try {
      categoryPath = await _resolveAppPath(categoryDir(langCode, category));
    } on PathRejectedException catch (e) {
      // Unsicherer Sprachcode → kein Zugriff ausserhalb des App-Verzeichnisses;
      // `{}` ist der best-effort-Fallback (read-only, wie bei fehlendem Ordner).
      log('loadLanguageDictFromDir: unsicherer Sprachcode "$langCode" ($e)');
      return {};
    }
    final categoryRoot = Directory(categoryPath);
    if (!await categoryRoot.exists()) return {};

    final result = <String, dynamic>{};
    final prefix = dictFilePrefix(langCode);
    final levelPrefix = levelDirPrefix(langCode, category);
    final levelDirs = <Directory>[];
    final categoryBundles = <File>[];

    // Kategorie-Ordner einmal einlesen: Level-Ordner (library/bundle) und
    // Sammeldateien direkt im Ordner (categoryFile) werden getrennt gesammelt.
    await for (final entity in categoryRoot.list(followLinks: false)) {
      final name = _lastSegment(entity.path);
      if (entity is Directory) {
        if (name.startsWith(levelPrefix)) levelDirs.add(entity);
        continue;
      }
      if (entity is! File || !name.endsWith('.json')) continue;
      if (!name.startsWith(prefix)) continue;
      final stem = name.substring(prefix.length, name.length - 5);
      if (!_isCategoryBundleStem(stem, category)) continue;
      categoryBundles.add(entity);
    }

    // Ticket #164: deterministische Reihenfolge (a1 vor a2 …). `Directory.list`
    // garantiert keine Ordnung; ohne Sortierung hinge es vom Dateisystem ab,
    // welche Datei die Metadaten (`language`/`category`/`level`) liefert und in
    // welcher Reihenfolge die `entries[]`-Listen zusammengeführt werden.
    levelDirs.sort((a, b) => _lastSegment(a.path).compareTo(_lastSegment(b.path)));
    categoryBundles
        .sort((a, b) => _lastSegment(a.path).compareTo(_lastSegment(b.path)));

    final readLevels = layout == DictLayout.auto ||
        layout == DictLayout.library ||
        layout == DictLayout.bundle;

    // Alle Level-Ordner der Kategorie einlesen – der Wortschatz ist sprachweit
    // geteilt (A1–C2 nutzen dieselben Einträge), daher ein gemeinsames Ergebnis.
    if (readLevels) {
      for (final levelDir in levelDirs) {
        final levelName = _lastSegment(levelDir.path);
        await for (final entity in levelDir.list(followLinks: false)) {
          if (entity is! File || !entity.path.endsWith('.json')) continue;
          final fname = _lastSegment(entity.path);
          if (!fname.startsWith(prefix)) continue;

          // `bundle`: die Datei heisst wie ihr Level-Ordner und enthält ALLE
          // Einträge des Levels (`{entryKey: eintrag}`).
          final isBundleFile = fname == '$levelName.json';
          if (layout == DictLayout.bundle) {
            if (isBundleFile) await _mergeBundleFile(result, entity);
            continue;
          }
          if (layout == DictLayout.auto && isBundleFile) {
            await _mergeBundleFile(result, entity);
            continue;
          }

          // `library`: eine Datei = ein Eintrag (bisheriges Verhalten).
          final key = fname.substring(prefix.length, fname.length - 5);
          await _mergeEntryFile(result, entity, key);
        }
      }
    }

    // `categoryFile`: Sammeldatei(en) direkt im Kategorie-Ordner. Sie werden
    // ZULETZT gelesen und füllen nur fehlende Schlüssel – Einzeldateien aus
    // Level-Ordnern haben Vorrang (Verben bleiben dadurch unverändert).
    if (layout == DictLayout.auto || layout == DictLayout.categoryFile) {
      for (final file in categoryBundles) {
        await _mergeBundleFile(result, file);
      }
    }

    return result;
  }

  /// true, wenn [stem] (Dateiname ohne Sprachpräfix und `.json`) die Form
  /// `<category>_<level>` hat – die Namenskonvention einer Sammeldatei direkt
  /// im Kategorie-Ordner (z. B. `adjectives_a1`).
  ///
  /// Bewusst OHNE Kategorie-Hardcodierung: Neue Kategorien und Level funktionieren
  /// automatisch, weil ausschliesslich die übergebenen Parameter geprüft werden.
  static bool _isCategoryBundleStem(String stem, String category) {
    final catPrefix = '${category}_';
    if (!stem.startsWith(catPrefix)) return false;
    return dictLevelTokens.contains(stem.substring(catPrefix.length));
  }

  /// Übernimmt einen Einzeleintrag aus einer library-Datei.
  Future<void> _mergeEntryFile(
      Map<String, dynamic> target, File file, String key) async {
    try {
      target[key] = json.decode(await file.readAsString());
    } catch (e) {
      log('loadLanguageDictFromDir: ${_lastSegment(file.path)}'
          ' konnte nicht gelesen werden: $e');
    }
  }

  /// Übernimmt alle Einträge einer Sammeldatei (`{entryKey: eintrag}`).
  ///
  /// Bereits geladene Schlüssel bleiben unangetastet (Vorrang der
  /// Einzeldateien). Ein unlesbares oder falsch geformtes JSON wird geloggt und
  /// übersprungen – fehlende Daten sind kein Fehlerfall.
  ///
  /// Sonderfall `entries[]` (Ticket #164): Nomen-, Funktionswort- und
  /// Dialogdateien der Sprachpakete führen ihre Einträge als Liste unter dem
  /// Schlüssel `entries` (`{language, category, level, entries: [...]}`). Würde
  /// dieser Schlüssel wie jeder andere behandelt, bliebe nur die Liste der
  /// ERSTEN Datei erhalten – alle weiteren Level derselben Kategorie (z. B. A2)
  /// würden still verworfen. Deshalb werden `entries`-Listen aneinandergehängt;
  /// die Dateien werden dafür in [loadLanguageDictFromDir] nach Namen sortiert
  /// (a1 vor a2 …), damit die Reihenfolge deterministisch ist. Die
  /// Metadaten-Schlüssel (`language`, `category`, `level`) behalten den Wert
  /// der ersten Datei.
  Future<void> _mergeBundleFile(Map<String, dynamic> target, File file) async {
    final Map<String, dynamic> content;
    try {
      final decoded = json.decode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        log('loadLanguageDictFromDir: ${_lastSegment(file.path)}'
            ' ist keine Sammeldatei (kein JSON-Objekt)');
        return;
      }
      content = decoded;
    } catch (e) {
      log('loadLanguageDictFromDir: ${_lastSegment(file.path)}'
          ' konnte nicht gelesen werden: $e');
      return;
    }
    content.forEach((key, value) {
      if (key == 'entries' && value is List && target[key] is List) {
        target[key] = <dynamic>[...(target[key] as List), ...value];
        return;
      }
      target.putIfAbsent(key, () => value);
    });
  }
}
