import 'dart:developer' show log;
import 'dart:io';

import 'file_service.dart';
import 'pack_layout.dart';
import 'pack_paths.dart';
import 'pack_transaction.dart';

/// Start-Recovery und Layout-Migration der Kurs-Packs (Ticket #125/#127).
///
/// Ausgelagert aus `pack_manager.dart` (Ticket #165, AK 1): Stellt nach einem
/// Abbruch einen konsistenten Zustand wieder her und bringt die Ablage einmalig
/// auf das flache Layout. Fehler werden protokolliert, nie geworfen – der Start
/// darf daran nicht scheitern.
class PackRecovery {
  final FileService fileService;
  final PackLayout layout;

  const PackRecovery({required this.fileService, required this.layout});

  /// Räumt abgebrochene Paket-Operationen aus früheren Läufen auf (Ticket
  /// #127). Fehler werden geloggt und nie an den Aufrufer geworfen.
  Future<void> recoverInterruptedOperations() async {
    try {
      final appDir = await fileService.appDir;
      final tmpRoot = Directory('$appDir/${PackLayout.tmpDirName}');
      if (!await tmpRoot.exists()) return;

      final entities = await tmpRoot.list(followLinks: false).toList();
      for (final entity in entities) {
        final name = PackLayout.lastSegment(entity.path);
        // Text- und Audio-Packs (Ticket #168) haben je ein tmp-Verzeichnis.
        if (entity is! Directory || parsePackId(name) == null) {
          // Fremd-/Altlast (z. B. `.pack_tmp/<packId>.zip`): gefahrlos weg.
          if (entity is Directory) {
            await layout.deleteDirectoryQuietly(entity);
          } else if (entity is File) {
            await layout.deleteFileQuietly(entity);
          }
          continue;
        }
        await _recoverPackTmp(appDir, name, entity);
      }
      await layout.removeTmpRootIfEmpty(tmpRoot);
    } catch (e) {
      log('pack_manager: Recovery fehlgeschlagen ($e)');
    }
  }

  /// Recovery für den tmp-Bereich EINES Kurs-Packs.
  Future<void> _recoverPackTmp(
      String appDir, String packId, Directory packTmpDir) async {
    final txnFile = File('${packTmpDir.path}/${PackLayout.txnFileName}');
    if (!await txnFile.exists()) {
      // Ohne Journal wurde in die Live-Daten nie geschrieben (die Aktivierung
      // beginnt erst nach dem Journal) – reine Altlast.
      await layout.deleteDirectoryQuietly(packTmpDir);
      return;
    }
    final txn = await readTxn(txnFile);
    if (txn == null || txn.packId != packId) {
      log('pack_manager: Journal ${txnFile.path} unbrauchbar – tmp wird '
          'verworfen');
      await layout.deleteDirectoryQuietly(packTmpDir);
      return;
    }

    final marker = await layout.markerFile(packId);
    switch (txn.mode) {
      case TxnMode.install:
        final markerTxn = await layout.readMarkerTxnId(marker);
        if (markerTxn != null && markerTxn == txn.txnId) {
          // Marker-Commit war bereits erfolgreich → nur noch aufräumen.
          log('pack_manager: Installation "$packId" war aktiviert – räume '
              'nur auf');
        } else {
          final rolledBack = await rollbackInstall(fileService: fileService, appDir: appDir, packTmpDir: packTmpDir, txn: txn);
          if (!rolledBack) {
            log('pack_manager: Rollback von "$packId" unvollständig – '
                'Journal bleibt für den nächsten Start');
            return;
          }
          log('pack_manager: abgebrochene Installation "$packId" '
              'zurückgerollt');
        }
        break;
      case TxnMode.uninstall:
        if (await marker.exists()) {
          // Marker existiert noch: Deinstallation war nicht committet → es
          // wurde noch keine Datei gelöscht.
          log('pack_manager: abgebrochene Deinstallation "$packId" verworfen');
        } else {
          final done = await finishUninstallFiles(fileService: fileService, txn: txn);
          if (!done) {
            log('pack_manager: Deinstallation "$packId" weiterhin '
                'unvollständig – Journal bleibt für den nächsten Start');
            return;
          }
          log('pack_manager: Deinstallation "$packId" abgeschlossen');
        }
        break;
    }
    await layout.deleteDirectoryQuietly(packTmpDir);
  }

  // ── Migration: Doppelstruktur (language_dict/<lang>/) → flache Ablage ──

  /// Führt die einmalige Layout-Migration aus (Ticket #125).
  ///
  /// Reihenfolge ist bewusst: ZUERST Marker invalidieren, DANN Altordner
  /// löschen. Scheitert das Aufräumen (z. B. gesperrte Datei), bleibt der
  /// Zustand „nicht installiert“ – der Nutzer installiert neu, statt einen
  /// scheinbar installierten, aber leeren Kurs zu sehen.
  Future<void> ensureLayoutCurrent() async {
    try {
      final appDir = await fileService.appDir;
      final guard = File('$appDir/${PackLayout.markerDirName}/${PackLayout.layoutGuardName}');
      if (await guard.exists()) return;

      await _invalidateLegacyMarkers(appDir);
      await _removeLegacyDictDirs(appDir);

      await guard.parent.create(recursive: true);
      await guard.writeAsString('${DateTime.now().toIso8601String()}\n',
          flush: true);
      log('pack_manager: Alt-Layout (language_dict/<lang>/) invalidiert '
          'und aufgeräumt');
    } catch (e) {
      // Der Start darf nie an der Migration scheitern; die Marker sind zu
      // diesem Zeitpunkt bereits invalidiert (definierter Zustand).
      log('pack_manager: Layout-Migration fehlgeschlagen ($e)');
    }
  }

  /// Löscht alle Marker, die das flache Layout nicht kennzeichnen.
  Future<void> _invalidateLegacyMarkers(String appDir) async {
    final markerDir = Directory('$appDir/${PackLayout.markerDirName}');
    if (!await markerDir.exists()) return;
    final legacy = <File>[];
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = PackLayout.lastSegment(entity.path);
      if (name.startsWith('.') || !name.endsWith('.json')) continue;
      if (await layout.readMarkerDictLayout(entity) == PackLayout.dictLayoutVersion) continue;
      legacy.add(entity);
    }
    for (final marker in legacy) {
      await layout.deleteIfExists(marker);
    }
    if (legacy.isNotEmpty) {
      log('pack_manager: ${legacy.length} Alt-Marker für Neuinstallation '
          'invalidiert');
    }
  }

  /// Entfernt zurückgebliebene Altordner `language_dict/<lang>/`.
  ///
  /// Gelöscht wird ausschliesslich, was die alte Doppelstruktur ausmacht: ein
  /// Ordner, dessen Name ein reiner Sprachcode ist UND der ausschliesslich
  /// Kategorie-Ordner `<code>_*` enthält. Alles andere bleibt unangetastet.
  Future<void> _removeLegacyDictDirs(String appDir) async {
    final dictDir = Directory('$appDir/$dictRoot');
    if (!await dictDir.exists()) return;
    final legacy = <Directory>[];
    await for (final entity in dictDir.list(followLinks: false)) {
      if (entity is! Directory) continue;
      final name = PackLayout.lastSegment(entity.path);
      if (!RegExp(r'^[a-z]{2,3}$').hasMatch(name)) continue;
      if (await _isLegacyLanguageDir(entity, name)) legacy.add(entity);
    }
    for (final dir in legacy) {
      try {
        await dir.delete(recursive: true);
        log('pack_manager: Alt-Layout ${dir.path} entfernt');
      } on FileSystemException catch (e) {
        log('pack_manager: Alt-Layout ${dir.path} nicht entfernbar ($e)');
      }
    }
  }

  /// true, wenn [dir] genau die alte Doppelstruktur ist: ausschliesslich
  /// Kategorie-Ordner `<code>_<category>`, keine Dateien/Fremdordner.
  static Future<bool> _isLegacyLanguageDir(Directory dir, String code) async {
    var hasCategoryDir = false;
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! Directory) return false;
      if (!PackLayout.lastSegment(entity.path).startsWith('${code}_')) return false;
      hasCategoryDir = true;
    }
    return hasCategoryDir;
  }
}
