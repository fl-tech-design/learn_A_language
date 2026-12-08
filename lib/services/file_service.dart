import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';
import 'dart:typed_data' show ByteData;

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../models/language_registry.dart'
    show courseCandidateCodes;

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
  /// Erwartete Struktur (Ticket #87):
  /// `language_dict/<code>/<code>_<category>/<code>_<category>_<level>/*.json`.
  ///
  /// Grundlage für das dynamische Anbieten von Kursen/Muttersprachen: Eine neue
  /// Sprache erscheint automatisch, sobald ihre Dicts vorhanden sind – ohne
  /// den Katalog anzufassen. Leeres Verzeichnis/Fehler → `{}` (Fallback auf
  /// Seeds übernimmt der Aufrufer).
  Future<Set<String>> discoverLanguageDicts();
  Future<void> updateJsonKey(
      String relativePath, String key, Object? value);

  /// Löscht die Datei unter [relativePath], falls sie existiert. Unterliegt
  /// derselben zentralen Pfad-Containment-Prüfung wie Lesen/Schreiben.
  Future<void> deleteFile(String relativePath);

  Future<Map<String, dynamic>> loadBundledJson(String assetPath);

  /// Lädt alle Wörterbuch-Einträge einer Sprache für [category] (Default
  /// `verbs`) aus dem App-Datenverzeichnis.
  ///
  /// Gelesen werden ALLE Level-Ordner der Kategorie
  /// (`language_dict/<code>/<code>_<category>/<code>_<category>_*`), weil der
  /// Wortschatz sprachweit geteilt ist (A1–C2 nutzen dieselben Einträge).
  /// Schlüssel des Ergebnisses ist der Dateiname ohne Sprachpräfix und ohne
  /// `.json` (z. B. `to_be`).
  Future<Map<String, dynamic>> loadLanguageDictFromDir(
    String langCode, {
    String category = 'verbs',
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
          StateError('Aufgelöster Pfad liegt ausserhalb des App-Verzeichnisses'),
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
    // dieser Copy-Liste – die Installationspfade unter `language_dict/<lang>/`
    // werden von install() direkt in den App-Speicher geschrieben.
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

    // Einmalige Migration der flachen Wörterbuch-Ablage (Stand vor Ticket #87)
    // in die Kategorie-/Level-Struktur. Hängt bewusst NICHT am First-Run-Flag,
    // damit auch Bestandsinstallationen migriert werden.
    await _migrateLegacyDictLayout();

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
      final code = _lastSegment(entity.path);
      // Nur bekannte Kandidaten – verhindert, dass Fremdordner als Sprache
      // auftauchen.
      if (!courseCandidateCodes.contains(code)) continue;
      if (await _hasCategoryDicts(entity, code)) result.add(code);
    }
    return result;
  }

  /// true, wenn `language_dict/<code>/` mindestens einen Kategorie-Ordner mit
  /// mindestens einer Wörterbuch-Datei enthält (Struktur Ticket #87:
  /// `<code>_<category>/<code>_<category>_<level>/<code>_*.json`).
  Future<bool> _hasCategoryDicts(Directory languageDir, String code) async {
    final prefix = dictFilePrefix(code);
    await for (final category in languageDir.list(followLinks: false)) {
      if (category is! Directory) continue;
      if (!_lastSegment(category.path).startsWith(prefix)) continue;
      await for (final level in category.list(followLinks: false)) {
        if (level is! Directory) continue;
        await for (final entry in level.list(followLinks: false)) {
          if (entry is! File || !entry.path.endsWith('.json')) continue;
          if (_lastSegment(entry.path).startsWith(prefix)) return true;
        }
      }
    }
    return false;
  }

  /// Migriert die flache Wörterbuch-Ablage früherer Versionen (Dateien direkt
  /// unter `language_dict/<lang>/`) einmalig nach
  /// `language_dict/<lang>/<lang>_verbs/<lang>_verbs_a1/`.
  ///
  /// Der Loader kennt seit Ticket #87 ausschließlich die neue Struktur, damit
  /// keine dauerhafte Altpfad-Logik entsteht; diese Migration ist das
  /// Sicherheitsnetz für Bestandsinstallationen. Benutzerdaten bleiben
  /// unberührt. Bei Fehlern wird geloggt und beim nächsten Start erneut
  /// versucht (Guard-Datei erst bei vollständigem Erfolg).
  Future<void> _migrateLegacyDictLayout() async {
    final dir = await appDir;
    final guard = File('$dir/.migrated_dict_layout_v87');
    if (await guard.exists()) return;

    var failed = false;
    final root = Directory('$dir/$dictRoot');
    if (await root.exists()) {
      await for (final languageEntry in root.list(followLinks: false)) {
        if (languageEntry is! Directory) continue;
        final code = _lastSegment(languageEntry.path);
        if (!courseCandidateCodes.contains(code)) continue;

        // Nur flach liegende Dateien der Sprache (`<code>_*.json`) – Kategorie-
        // und Level-Ordner (z. B. Adjektive) bleiben unangetastet.
        final legacyFiles = <File>[];
        await for (final entry in languageEntry.list(followLinks: false)) {
          if (entry is! File || !entry.path.endsWith('.json')) continue;
          if (_lastSegment(entry.path).startsWith(dictFilePrefix(code))) {
            legacyFiles.add(entry);
          }
        }
        if (legacyFiles.isEmpty) continue;

        final target = Directory('$dir/${levelDir(code, 'verbs', 'a1')}');
        try {
          await target.create(recursive: true);
          for (final file in legacyFiles) {
            await file.rename('${target.path}/${_lastSegment(file.path)}');
          }
          log('initialize: ${legacyFiles.length} Wörterbuch-Datei(en) für'
              ' "$code" in die Kategorie-/Level-Struktur migriert');
        } catch (e) {
          failed = true;
          log('initialize: Migration der Wörterbuch-Struktur für "$code" '
              'fehlgeschlagen: $e');
        }
      }
    }

    if (failed) return;
    try {
      await guard.create();
    } catch (e) {
      log('initialize: Migrations-Guard nicht schreibbar: $e');
    }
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
          final recovered = _decodeJsonObject(relativePath, await backup.readAsString());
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
  Future<void> saveJson(
      String relativePath, Map<String, dynamic> data) async {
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
  Future<void> _writeFileAtomic(
      String absolutePath, Map<String, dynamic> data,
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

    // Alle Level-Ordner der Kategorie einlesen – der Wortschatz ist sprachweit
    // geteilt (A1–C2 nutzen dieselben Einträge), daher ein gemeinsames Ergebnis.
    await for (final levelEntry in categoryRoot.list(followLinks: false)) {
      if (levelEntry is! Directory) continue;
      if (!_lastSegment(levelEntry.path).startsWith(levelPrefix)) continue;
      await for (final entity in levelEntry.list(followLinks: false)) {
        if (entity is! File || !entity.path.endsWith('.json')) continue;
        final fname = _lastSegment(entity.path);
        if (!fname.startsWith(prefix)) continue;
        final key = fname.substring(prefix.length, fname.length - 5);
        try {
          final content = await entity.readAsString();
          result[key] = json.decode(content);
        } catch (e) {
          log('loadLanguageDictFromDir: $fname konnte nicht gelesen werden: $e');
        }
      }
    }
    return result;
  }
}
