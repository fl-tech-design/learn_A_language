import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';

import 'file_service.dart';
import 'pack_paths.dart';

/// Dateiablage der Kurs-Packs: Marker, tmp-Bereich und Aufräum-Helfer.
///
/// Ausgelagert aus `pack_manager.dart` (Ticket #165, AK 1). Die Klasse kennt
/// nur das Verzeichnis-Layout und die Marker-Dateien – keine Netzwerk-,
/// Installations- oder Recovery-Logik.
class PackLayout {
  final FileService fileService;

  /// Verzeichnis der Marker-Dateien (`<appDir>/.pack_marker`).
  static const String markerDirName = '.pack_marker';

  /// Verzeichnis der laufenden Operationen (`<appDir>/.pack_tmp`).
  static const String tmpDirName = '.pack_tmp';

  /// Journal-Dateiname der laufenden Transaktion unter `.pack_tmp/<packId>/`.
  static const String txnFileName = 'txn.json';

  /// Staging-Unterordner (neu entpackte Dateien vor der Aktivierung).
  static const String stagingDirName = 'staging';

  /// Backup-Unterordner (gesicherte Zieldateien während der Aktivierung).
  static const String backupDirName = 'backup';

  /// Dateiname des heruntergeladenen ZIP im tmp-Bereich.
  static const String zipFileName = 'download.zip';

  /// Ablage-Layout der Sprachdaten, das diese App-Version versteht
  /// (Ticket #125: `language_dict/<lang>_<category>/…`).
  ///
  /// Marker ohne diese Kennung stammen aus der früheren Doppelstruktur
  /// (`language_dict/<lang>/<lang>_<category>/…`) und werden invalidiert.
  static const int dictLayoutVersion = 2;

  /// Guard-Datei: Alt-Layout wurde bereits invalidiert/aufgeräumt.
  static const String layoutGuardName = '.migrated_dict_layout_v125';

  const PackLayout(this.fileService);

  /// Marker-Datei eines Kurs-Packs.
  Future<File> markerFile(String packId) async {
    final appDir = await fileService.appDir;
    return File('$appDir/$markerDirName/$packId.json');
  }

  /// tmp-Verzeichnis eines Kurs-Packs (Download, Staging, Backup, Journal).
  Future<Directory> packTmpDir(String packId) async {
    final appDir = await fileService.appDir;
    return Directory('$appDir/$tmpDirName/$packId');
  }

  /// Pack-ID eines Markers; `null` für Guard-Dateien und Fremddateien.
  ///
  /// Akzeptiert Text-Packs (`de_a1`) und Audio-Packs (`de_a1_audio`,
  /// Ticket #168) – jedes Paket hat seinen eigenen Marker und damit seinen
  /// eigenen Installations-, Update- und Deinstallations-Zustand.
  static String? markerStem(File marker) {
    final name = lastSegment(marker.path);
    if (!name.endsWith('.json')) return null;
    final stem = name.substring(0, name.length - 5);
    return parsePackId(stem) == null ? null : stem;
  }

  /// Ablage-Layout aus einem Marker; `null` bei fehlender/unlesbarer Datei.
  ///
  /// Marker aus der früheren Doppelstruktur (Ticket #125) führen das Feld
  /// `dict_layout` nicht und gelten damit als veraltet.
  Future<int?> readMarkerDictLayout(File marker) async {
    try {
      final decoded = json.decode(await marker.readAsString());
      if (decoded is Map<String, dynamic>) {
        final layout = decoded['dict_layout'];
        if (layout is num) return layout.toInt();
      }
    } catch (e) {
      log('pack_manager: Marker ${marker.path} unlesbar ($e)');
    }
    return null;
  }

  /// true, wenn [marker] existiert und die flache Ablage (Ticket #125) führt.
  Future<bool> isCurrentLayoutMarker(File marker) async =>
      await marker.exists() &&
      await readMarkerDictLayout(marker) == dictLayoutVersion;

  /// Liest `version` aus einem Marker; `null` bei fehlender oder unlesbarer
  /// Datei (Aufrufer wertet das als „veraltet“).
  Future<String?> readMarkerVersion(File marker) async {
    try {
      final decoded = json.decode(await marker.readAsString());
      if (decoded is Map<String, dynamic>) {
        final version = decoded['version'];
        if (version is String) return version;
      }
    } catch (e) {
      log('pack_manager: Marker ${marker.path} unlesbar ($e)');
    }
    return null;
  }

  /// Dateiliste eines Markers; leere Liste bei fehlender/unlesbarer Datei.
  Future<List<String>> readMarkerFiles(File marker) async {
    try {
      final decoded = json.decode(await marker.readAsString());
      if (decoded is Map<String, dynamic>) {
        final files = decoded['files'];
        if (files is List) {
          return [
            for (final f in files)
              if (f is String && f.isNotEmpty) f,
          ];
        }
      }
    } catch (e) {
      log('pack_manager: Marker ${marker.path} unlesbar ($e)');
    }
    return const [];
  }

  /// `txn_id` aus einem Marker; `null` bei fehlender/unlesbarer Datei.
  Future<String?> readMarkerTxnId(File marker) async {
    try {
      final decoded = json.decode(await marker.readAsString());
      if (decoded is Map<String, dynamic>) {
        final txnId = decoded['txn_id'];
        if (txnId is String) return txnId;
      }
    } catch (e) {
      log('pack_manager: Marker ${marker.path} unlesbar ($e)');
    }
    return null;
  }

  /// Alle installierten Kurs-Pack-IDs (`<lang>_<level>`).
  Future<Set<String>> installedPacks() async {
    final appDir = await fileService.appDir;
    final markerDir = Directory('$appDir/$markerDirName');
    if (!await markerDir.exists()) return {};
    final result = <String>{};
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final stem = markerStem(entity);
      if (stem == null) continue;
      if (await readMarkerDictLayout(entity) != dictLayoutVersion) continue;
      result.add(stem);
    }
    return result;
  }

  /// Installierte Pack-Version je Pack-ID aus den Marker-Dateien
  /// (`.pack_marker/<packId>.json`, ohne Netzwerkzugriff).
  ///
  /// Packs, deren Marker keine lesbare `version` enthält, fehlen in der Map –
  /// der Aufrufer behandelt sie als veraltet.
  Future<Map<String, String>> installedPackVersions() async {
    final appDir = await fileService.appDir;
    final markerDir = Directory('$appDir/$markerDirName');
    if (!await markerDir.exists()) return {};
    final result = <String, String>{};
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final stem = markerStem(entity);
      if (stem == null) continue;
      if (await readMarkerDictLayout(entity) != dictLayoutVersion) continue;
      final version = await readMarkerVersion(entity);
      if (version != null && version.isNotEmpty) result[stem] = version;
    }
    return result;
  }

  /// Union aller Dateien der ANDEREN installierten Kurs-Packs.
  Future<Set<String>> filesOfOtherPacks(String packId) async {
    final appDir = await fileService.appDir;
    final markerDir = Directory('$appDir/$markerDirName');
    if (!await markerDir.exists()) return {};
    final result = <String>{};
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final stem = markerStem(entity);
      if (stem == null || stem == packId) continue;
      if (await readMarkerDictLayout(entity) != dictLayoutVersion) continue;
      result.addAll(await readMarkerFiles(entity));
    }
    return result;
  }

  // ── Pfadprüfung und Aufräum-Helfer ─────────────────────────────

  /// Pfadprüfung analog zu `FileService._assertSafeRelativePath` (Ticket #43):
  /// leere Pfade, NUL, absolute Pfade (auch Windows-Drives) sowie `..`/`.`
  /// Segmente (Slash ODER Backslash) werden abgelehnt.
  static String assertSafeRelativePath(String relativePath) {
    if (relativePath.isEmpty) {
      throw const FormatException('Leerer ZIP-Pfad');
    }
    if (relativePath.contains('\x00') ||
        relativePath.startsWith('/') ||
        RegExp(r'^[A-Za-z]:[\/]').hasMatch(relativePath)) {
      throw FormatException('Unerlaubter (absoluter) ZIP-Pfad: $relativePath');
    }
    final segments = relativePath.split(RegExp(r'[\/]'));
    if (segments.any((s) => s == '..' || s == '.')) {
      throw FormatException(
          'Unerlaubte ZIP-Pfadsegmente (.. bzw .): $relativePath');
    }
    return segments.join('/');
  }

  /// Letzter Pfadabschnitt (Dateiname/Ordner-Name).
  static String lastSegment(String path) => path.split(RegExp(r'[\/]')).last;

  Future<void> deleteIfExists(File file) async {
    if (await file.exists()) await file.delete();
  }

  Future<void> deleteDirectoryQuietly(Directory dir) async {
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      log('pack_manager: Löschen von ${dir.path} fehlgeschlagen: $e');
    }
  }

  Future<void> deleteFileQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      log('pack_manager: Löschen von ${file.path} fehlgeschlagen: $e');
    }
  }

  Future<void> removeTmpRootIfEmpty(Directory tmpRoot) async {
    try {
      if (await tmpRoot.exists() && await tmpRoot.list().isEmpty) {
        await tmpRoot.delete();
      }
    } catch (e) {
      log('pack_manager: tmp-Ordner nicht entfernbar ($e)');
    }
  }

  /// Entfernt das tmp-Verzeichnis eines Packs samt leerem `.pack_tmp`-Eltern.
  Future<void> cleanupPackTmp(Directory packTmpDir) async {
    try {
      await deleteDirectoryQuietly(packTmpDir);
      await removeTmpRootIfEmpty(packTmpDir.parent);
    } catch (e) {
      log('pack_manager: tmp-Cleanup fehlgeschlagen: $e');
    }
  }
}
