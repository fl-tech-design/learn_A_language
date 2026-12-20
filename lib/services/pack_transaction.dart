import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';

import 'file_service.dart';
import 'pack_layout.dart';

/// Modus einer Paket-Transaktion (Ticket #127).
enum TxnMode { install, uninstall }

/// Journal einer Paket-Transaktion (Ticket #127).
///
/// Liegt unter `.pack_tmp/<packId>/txn.json` und beschreibt, wie eine
/// unterbrochene Operation fortgesetzt oder zurückgerollt wird.
class PackTransaction {
  final TxnMode mode;
  final String packId;

  /// Eindeutige Transaktions-ID; steht nach dem Commit auch im Marker.
  final String txnId;
  final String version;

  /// Beim Install: alle neuen Dateien (Zielpfade relativ zum appDir).
  final List<String> newFiles;

  /// Beim Install: Dateien, die vor der Aktivierung ins Backup verschoben
  /// wurden (Überschreibungen und veraltete Dateien dieses Kurses).
  final List<String> backupFiles;

  /// Beim Uninstall: zu löschende Dateien (ohne gemeinsam genutzte).
  final List<String> deleteFiles;

  const PackTransaction({
    required this.mode,
    required this.packId,
    required this.txnId,
    required this.version,
    this.newFiles = const [],
    this.backupFiles = const [],
    this.deleteFiles = const [],
  });

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'pack_id': packId,
        'txn_id': txnId,
        'version': version,
        'new_files': newFiles,
        'backup_files': backupFiles,
        'delete_files': deleteFiles,
      };

  static PackTransaction? fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'];
    final packId = json['pack_id'];
    final txnId = json['txn_id'];
    if (modeName is! String || packId is! String || txnId is! String) {
      return null;
    }
    if (packId.isEmpty || txnId.isEmpty) return null;
    final TxnMode mode;
    if (modeName == TxnMode.install.name) {
      mode = TxnMode.install;
    } else if (modeName == TxnMode.uninstall.name) {
      mode = TxnMode.uninstall;
    } else {
      return null;
    }
    List<String> stringList(Object? raw) => [
          if (raw is List)
            for (final e in raw)
              if (e is String && e.isNotEmpty) e,
        ];
    return PackTransaction(
      mode: mode,
      packId: packId,
      txnId: txnId,
      version: json['version'] is String ? json['version'] as String : '',
      newFiles: stringList(json['new_files']),
      backupFiles: stringList(json['backup_files']),
      deleteFiles: stringList(json['delete_files']),
    );
  }
}

/// Schreibt das Transaktions-Journal atomar (tmp + rename).
Future<void> writeTxn(Directory packTmpDir, PackTransaction txn) async {
  final file = File('${packTmpDir.path}/${PackLayout.txnFileName}');
  final tmp = File('${file.path}.tmp');
  await tmp.writeAsString(json.encode(txn.toJson()), flush: true);
  await tmp.rename(file.path);
}

/// Liest das Journal; `null` bei fehlender/unlesbarer Datei.
Future<PackTransaction?> readTxn(File txnFile) async {
  try {
    final decoded = json.decode(await txnFile.readAsString());
    if (decoded is Map<String, dynamic>) {
      return PackTransaction.fromJson(decoded);
    }
  } catch (e) {
    log('pack_manager: Journal ${txnFile.path} unlesbar ($e)');
  }
  return null;
}

/// Stellt den alten Zustand einer nicht committeten Installation wieder her:
/// neu platzierte Dateien ohne Backup werden gelöscht, gesicherte Dateien
/// zurück an ihren Platz verschoben.
///
/// Rückgabe `true`, wenn alle Schritte fehlerfrei waren. Ist sie `false`,
/// bleibt das Journal für einen weiteren Recovery-Versuch liegen.
Future<bool> rollbackInstall({
  required FileService fileService,
  required String appDir,
  required Directory packTmpDir,
  required PackTransaction txn,
}) async {
  var ok = true;
  final backupSet = txn.backupFiles.toSet();
  for (final rel in txn.newFiles) {
    if (backupSet.contains(rel)) continue;
    try {
      final safe = PackLayout.assertSafeRelativePath(rel);
      await fileService.deleteFile(safe);
    } catch (e) {
      ok = false;
      log('pack_manager: Rollback: Löschen von "$rel" fehlgeschlagen ($e)');
    }
  }
  for (final rel in txn.backupFiles) {
    try {
      final safe = PackLayout.assertSafeRelativePath(rel);
      final backup =
          File('${packTmpDir.path}/${PackLayout.backupDirName}/$safe');
      if (!await backup.exists()) continue;
      final target = File('$appDir/$safe');
      await target.parent.create(recursive: true);
      await backup.rename(target.path);
    } catch (e) {
      ok = false;
      log('pack_manager: Rollback: Wiederherstellen von "$rel" '
          'fehlgeschlagen ($e)');
    }
  }
  return ok;
}

/// Löscht die im Uninstall-Journal gelisteten Dateien nach.
Future<bool> finishUninstallFiles({
  required FileService fileService,
  required PackTransaction txn,
}) async {
  var ok = true;
  for (final rel in txn.deleteFiles) {
    try {
      final safe = PackLayout.assertSafeRelativePath(rel);
      await fileService.deleteFile(safe);
    } catch (e) {
      ok = false;
      log('pack_manager: Recovery: Löschen von "$rel" fehlgeschlagen ($e)');
    }
  }
  return ok;
}
