import 'dart:async';
import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'file_service.dart';
import 'pack_layout.dart';
import 'pack_manifest_client.dart';
import 'pack_models.dart';
import 'pack_paths.dart';
import 'pack_transaction.dart';
import 'storage_space.dart';

/// Installiert und deinstalliert Kurs-Packs transaktional (Ticket #127).
///
/// Ausgelagert aus `pack_manager.dart` (Ticket #165, AK 1): Die Klasse kennt
/// Download, Grössen-/SHA-256-Prüfung, ZIP-Validierung, Staging, Backup und
/// Rollback. Manifest-Abfrage, Marker-Verwaltung und Recovery liegen in
/// eigenen Bausteinen.
class PackInstaller {
  final FileService fileService;
  final http.Client httpClient;
  final StorageSpace storageSpace;
  final PackManifestClient manifestClient;
  final PackLayout layout;

  /// Timeout eines Downloads (Verbindungsaufbau und Chunks).
  static const Duration downloadTimeout = Duration(seconds: 120);

  const PackInstaller({
    required this.fileService,
    required this.httpClient,
    required this.storageSpace,
    required this.manifestClient,
    required this.layout,
  });

  Future<PackInstallation> install(String packId,
      {required Future<String> Function() appVersion,
      void Function(PackInstallStep)? onProgress}) async {
    // Text-Pack (`de_a1`) und Audio-Pack (`de_a1_audio`, Ticket #168).
    if (parsePackId(packId) == null) {
      throw PackException(PackErrorKind.packNotFound, packId);
    }
    final manifest = await manifestClient.loadManifest();
    final entry = manifest.entryFor(packId);
    if (entry == null) {
      throw PackException(PackErrorKind.packNotFound, packId);
    }

    // 0) App-Versionsprüfung gemäss min_app_version – VOR jedem Download.
    //    Ist die App zu alt, wird der Download abgebrochen, bevor irgendwelche
    //    Netzwerk- oder Dateisystemzugriffe erfolgen. Die erforderliche Version
    //    steckt als [PackException.cause], damit die UI sie anzeigen kann.
    if (entry.minAppVersion.isNotEmpty &&
        !semVerAtLeast(
            await appVersion(), entry.minAppVersion)) {
      throw PackException(
          PackErrorKind.appVersionTooLow, packId, entry.minAppVersion);
    }

    final appDir = await fileService.appDir;
    final packTmpDir = Directory('$appDir/${PackLayout.tmpDirName}/$packId');
    final zipFile = File('${packTmpDir.path}/${PackLayout.zipFileName}');

    // 0b) Speicherplatz-Vorabprüfung (Ticket #133) – VOR jedem Download.
    await _ensureFreeSpace(appDir, entry);

    // 1) ZIP von der unveränderlichen URL in den tmp-Bereich laden
    //    (Live-Daten bleiben dabei unberührt). Der Download läuft streamend:
    //    kein Chunk wird im RAM gehalten, die SHA-256 entsteht unterwegs.
    final digest =
        await _downloadToFile(entry, packTmpDir, zipFile, onProgress);

    // 1b) Grössenprüfung gegen das Manifest – schneller Fehlerfall bei
    //     unvollständigem Download, noch VOR der SHA-256-Auswertung.
    final int actualBytes;
    try {
      actualBytes = await zipFile.length();
    } catch (e) {
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }
    if (actualBytes != entry.sizeBytes) {
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(
        PackErrorKind.sizeMismatch,
        packId,
        (expected: entry.sizeBytes, actual: actualBytes),
      );
    }

    // 2) SHA-256 gegen das Manifest prüfen – erst danach wird irgendetwas
    //    im App-Bereich verändert. Der Digest ist beim Download entstanden
    //    (Ticket #133); hier wird er nur noch verglichen.
    onProgress?.call(PackInstallStep.verifying);
    if (digest.toLowerCase() != entry.sha256.toLowerCase()) {
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.checksumMismatch, packId,
          'erwartet ${entry.sha256}, berechnet $digest');
    }

    // 3) ZIP aus der DATEI decodieren (Ticket #133): Nur die Verzeichnis-
    //    struktur landet im RAM, die Inhalte werden beim Entpacken einzeln
    //    gelesen und sofort wieder freigegeben.
    final InputStream zipInput;
    try {
      zipInput = InputFileStream(zipFile.path);
    } catch (e) {
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }
    final List<String> newFiles;
    final stagingRoot = Directory('${packTmpDir.path}/${PackLayout.stagingDirName}');
    try {
      newFiles = await _extractValidatedZip(
        packId: packId,
        zipInput: zipInput,
        stagingRoot: stagingRoot,
        onProgress: onProgress,
      );
    } on PackException {
      await _closeQuietly(zipInput);
      await layout.cleanupPackTmp(packTmpDir);
      rethrow;
    } catch (e) {
      await _closeQuietly(zipInput);
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.corruptZip, packId, e);
    }
    await _closeQuietly(zipInput);

    // 4)+5) Inhalt validieren und in das Staging-Verzeichnis entpacken –
    //       beides passiert in _extractValidatedZip (Ticket #127/#133).

    // 6) Transaktionsplan: Frühere Dateien dieses Kurses werden nur angefasst,
    //    wenn kein anderer installierter Kurs sie nutzt (gemeinsames Audio).
    final marker = await layout.markerFile(packId);
    final oldFiles = await layout.readMarkerDictLayout(marker) == PackLayout.dictLayoutVersion
        ? await layout.readMarkerFiles(marker)
        : const <String>[];
    final others = await layout.filesOfOtherPacks(packId);
    final newSet = newFiles.toSet();
    final obsolete = <String>{
      for (final rel in oldFiles)
        if (!others.contains(rel) && !newSet.contains(rel)) rel,
    };

    // Vorhandene Zieldateien, die überschrieben oder entfernt werden, kommen
    // vor der Aktivierung ins Backup – Grundlage für Rollback und Recovery.
    final backupFiles = <String>[];
    for (final rel in <String>{...newFiles, ...obsolete}) {
      try {
        final safe = PackLayout.assertSafeRelativePath(rel);
        if (await File('$appDir/$safe').exists()) backupFiles.add(safe);
      } on FormatException catch (e) {
        log('pack_manager: ungültiger Marker-Pfad "$rel" ignoriert ($e)');
      }
    }

    final txn = PackTransaction(
      mode: TxnMode.install,
      packId: packId,
      txnId: '${DateTime.now().microsecondsSinceEpoch}',
      version: entry.version,
      newFiles: newFiles,
      backupFiles: backupFiles,
    );
    try {
      await writeTxn(packTmpDir, txn);
    } catch (e) {
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 7) Aktivierung: Bestehende Zieldateien ins Backup verschieben, danach
    //    die neuen Dateien aus dem Staging an ihren Platz verschieben
    //    (rename innerhalb desselben Dateisystems). Bei einem Fehler wird der
    //    alte Zustand vollständig wiederhergestellt.
    try {
      for (final rel in backupFiles) {
        final target = File('$appDir/$rel');
        final backup = File('${packTmpDir.path}/${PackLayout.backupDirName}/$rel');
        await backup.parent.create(recursive: true);
        await target.rename(backup.path);
      }
      for (final rel in newFiles) {
        final staged = File('${stagingRoot.path}/$rel');
        final target = File('$appDir/$rel');
        await target.parent.create(recursive: true);
        await staged.rename(target.path);
      }
    } catch (e) {
      final rolledBack = await rollbackInstall(
          fileService: fileService,
          appDir: appDir,
          packTmpDir: packTmpDir,
          txn: txn);
      log('pack_manager: Aktivierung von "$packId" fehlgeschlagen ($e), '
          'Rollback ${rolledBack ? 'erfolgreich' : 'unvollständig'}');
      if (rolledBack) await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 8) Commit-Punkt: Marker atomar schreiben (tmp + rename). Erst danach
    //    gilt die neue Installation; davor bleibt der alte Zustand intakt.
    try {
      final markerTmp = File('${marker.path}.tmp');
      await marker.parent.create(recursive: true);
      await markerTmp.writeAsString(
          json.encode({
            'id': packId,
            'version': entry.version,
            'dict_layout': PackLayout.dictLayoutVersion,
            'installed_at': DateTime.now().toIso8601String(),
            'files': newFiles,
            'txn_id': txn.txnId,
          }),
          flush: true);
      await markerTmp.rename(marker.path);
    } catch (e) {
      await layout.deleteFileQuietly(File('${marker.path}.tmp'));
      final rolledBack = await rollbackInstall(
          fileService: fileService,
          appDir: appDir,
          packTmpDir: packTmpDir,
          txn: txn);
      log('pack_manager: Marker für "$packId" nicht schreibbar ($e), '
          'Rollback ${rolledBack ? 'erfolgreich' : 'unvollständig'}');
      if (rolledBack) await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 9) Nach dem Commit: Staging, Backup und Journal entfernen. Fehler hier
    //    sind unkritisch – die Start-Recovery räumt Reste auf.
    await layout.cleanupPackTmp(packTmpDir);

    log('pack_manager: Kurs-Pack "$packId" (${entry.version}) installiert '
        '(${newFiles.length} Dateien)');
    return PackInstallation(entry: entry, extractedFiles: newFiles);
  }

  /// Prüft VOR dem Download, ob der freie Platz für ZIP und Installation
  /// reicht (Ticket #133).
  ///
  /// Ist die Abfrage auf der Plattform nicht möglich (`null`), wird die
  /// Prüfung still übersprungen – sie darf eine Installation nie blockieren.
  Future<void> _ensureFreeSpace(String appDir, PackEntry entry) async {
    final available = await storageSpace.availableBytes(appDir);
    if (available == null) return;
    final required = requiredFreeBytes(entry.sizeBytes);
    if (available < required) {
      throw PackException(PackErrorKind.insufficientStorage, entry.id,
          (required: required, available: available));
    }
  }

  /// Benötigter freier Platz für eine Installation (Ticket #133).
  ///
  /// ZIP + entpackte Dateien (≈ ZIP-Grösse, weil Audio bereits komprimiert
  /// ist) plus 10 % Reserve für Backup, Journal und Staging-Reste.
  static int requiredFreeBytes(int zipBytes) => (zipBytes * 2.2).ceil();

  /// Lädt [entry] streamend nach [zipFile] und berechnet dabei die SHA-256
  /// (Ticket #133).
  ///
  /// Kein Chunk wird vollständig im RAM gehalten: Jeder Block geht direkt in
  /// die Datei UND in die laufende Prüfsummen-Berechnung. Liefert der Server
  /// mehr Bytes als im Manifest angekündigt, wird sofort abgebrochen.
  ///
  /// Rückgabe: Hex-Digest des Downloads.
  Future<String> _downloadToFile(
    PackEntry entry,
    Directory packTmpDir,
    File zipFile,
    void Function(PackInstallStep)? onProgress,
  ) async {
    final digestSink = PackDigestSink();
    final shaSink = sha256.startChunkedConversion(digestSink);
    IOSink? sink;
    var received = 0;
    try {
      onProgress?.call(PackInstallStep.downloading);
      await packTmpDir.create(recursive: true);
      sink = zipFile.openWrite();
      final response = await httpClient
          .send(http.Request('GET', Uri.parse(entry.url)))
          .timeout(downloadTimeout);
      if (response.statusCode != 200) {
        throw PackException(PackErrorKind.downloadFailed, entry.id,
            'HTTP ${response.statusCode}');
      }
      await for (final chunk in response.stream.timeout(downloadTimeout)) {
        received += chunk.length;
        if (received > entry.sizeBytes) {
          // Mehr Daten als angekündigt: abbrechen statt den Rest zu laden.
          throw PackException(PackErrorKind.sizeMismatch, entry.id,
              (expected: entry.sizeBytes, actual: received));
        }
        sink.add(chunk);
        shaSink.add(chunk);
      }
      await sink.flush();
      await sink.close();
      sink = null;
      shaSink.close();
    } on PackException {
      await _closeSinkQuietly(sink);
      await layout.cleanupPackTmp(packTmpDir);
      rethrow;
    } on FileSystemException catch (e) {
      await _closeSinkQuietly(sink);
      await layout.cleanupPackTmp(packTmpDir);
      throw _ioPackException(entry.id, e);
    } catch (e) {
      await _closeSinkQuietly(sink);
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.downloadFailed, entry.id, e);
    }
    final digest = digestSink.value;
    if (digest == null) {
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(
          PackErrorKind.ioError, entry.id, 'SHA-256 nicht berechnet');
    }
    return digest.toString();
  }

  /// Validiert das ZIP und entpackt es streamend ins Staging-Verzeichnis
  /// (Ticket #127/#133).
  ///
  /// Reihenfolge: erst alle Eintragsnamen prüfen (sichere Pfade, keine
  /// Duplikate) und `pack.json` lesen, erst danach schreiben. Jeder Eintrag
  /// wird einzeln dekomprimiert und sofort aus dem Speicher freigegeben – die
  /// RAM-Spitze hängt damit an der GRÖSSTEN Einzeldatei, nicht an der
  /// Paketgrösse.
  Future<List<String>> _extractValidatedZip({
    required String packId,
    required InputStream zipInput,
    required Directory stagingRoot,
    void Function(PackInstallStep)? onProgress,
  }) async {
    final Archive archive;
    try {
      // throwOnError prüft zusätzlich die CRC32 jedes Eintrags.
      archive = ZipDecoder().decodeStream(zipInput, throwOnError: true);
    } catch (e) {
      throw PackException(PackErrorKind.corruptZip, packId, e);
    }

    // Inhalt VOR jedem Schreiben validieren: pack.json-id, sichere Pfade und
    // keine doppelten Ziele. Ein fehlerhaftes ZIP kann ein bestehendes Paket
    // dadurch nie beschädigen.
    String? packJsonId;
    final entries = <({String path, ArchiveFile file})>[];
    try {
      final seen = <String>{};
      for (final f in archive) {
        if (!f.isFile) continue;
        final name = _zipEntryName(f.name);
        if (name == 'pack.json') {
          packJsonId = _parsePackJsonId(f.content);
          f.clear();
          continue;
        }
        final safePath = PackLayout.assertSafeRelativePath(name);
        if (!seen.add(safePath)) {
          throw FormatException('doppelter ZIP-Pfad: $safePath');
        }
        entries.add((path: safePath, file: f));
      }
    } on FormatException catch (e) {
      throw PackException(PackErrorKind.invalidPack, packId, e);
    } catch (e) {
      // Beschädigter ZIP-Inhalt (z. B. defekter Kompressionsstrom) – fällt
      // erst beim Lesen des Dateiinhalts auf.
      throw PackException(PackErrorKind.corruptZip, packId, e);
    }
    if (packJsonId != packId) {
      throw PackException(
          PackErrorKind.invalidPack,
          packId,
          'pack.json-id erwartet "$packId", gefunden '
          '"${packJsonId ?? 'kein pack.json im ZIP'}"');
    }

    // In ein separates Staging-Verzeichnis entpacken (Ticket #127): Die
    // Live-Daten bleiben unangetastet, bis das neue Paket vollständig
    // extrahiert und geprüft ist.
    final newFiles = <String>[for (final e in entries) e.path];
    try {
      onProgress?.call(PackInstallStep.extracting);
      for (final e in entries) {
        final staged = File('${stagingRoot.path}/${e.path}');
        await staged.parent.create(recursive: true);
        final out = OutputFileStream(staged.path);
        try {
          e.file.decompress(out);
        } finally {
          await out.close();
          // Inhalt sofort freigeben: Der nächste Eintrag braucht den Platz.
          e.file.clear();
        }
        // Vollständigkeitsprüfung: Die Datei muss exakt die im ZIP-Header
        // angekündigte (entpackte) Grösse haben.
        if (await staged.length() != e.file.size) {
          throw StateError('Staging unvollständig: ${e.path}');
        }
      }
    } on ArchiveException catch (e) {
      throw PackException(PackErrorKind.corruptZip, packId, e);
    } on FileSystemException catch (e) {
      throw _ioPackException(packId, e);
    } catch (e) {
      throw PackException(PackErrorKind.ioError, packId, e);
    }
    return newFiles;
  }

  /// Ordnet einen Dateisystemfehler ein: „kein Platz" bekommt eine eigene
  /// Kategorie (Ticket #133), alles andere bleibt [PackErrorKind.ioError].
  static PackException _ioPackException(
      String packId, FileSystemException e) {
    final code = e.osError?.errorCode;
    // ENOSPC (Linux/Android 28), EDQUOT (122), Windows ERROR_DISK_FULL (112).
    final noSpace = code == 28 || code == 122 || code == 112;
    return PackException(
        noSpace ? PackErrorKind.insufficientStorage : PackErrorKind.ioError,
        packId,
        e);
  }

  /// Schliesst einen ZIP-Eingabestrom ohne Fehler nach aussen.
  ///
  /// Wichtig vor jedem Aufräumen des tmp-Bereichs: Unter Windows lässt sich
  /// eine noch offene Datei nicht löschen.
  static Future<void> _closeQuietly(InputStream input) async {
    try {
      await input.close();
    } catch (e) {
      log('pack_manager: ZIP-Strom nicht schliessbar ($e)');
    }
  }

  /// Schliesst einen Datei-Sink ohne Fehler nach aussen.
  static Future<void> _closeSinkQuietly(IOSink? sink) async {
    if (sink == null) return;
    try {
      await sink.close();
    } catch (e) {
      log('pack_manager: Download-Sink nicht schliessbar ($e)');
    }
  }

  Future<void> uninstall(String packId) async {
    final appDir = await fileService.appDir;
    final marker = await layout.markerFile(packId);
    final packTmpDir = Directory('$appDir/${PackLayout.tmpDirName}/$packId');

    try {
      // Zu löschende Dateien VOR dem Marker-Entfernen bestimmen: nur Dateien
      // dieses Kurses, die kein anderer installierter Kurs nutzt.
      final own = await layout.readMarkerDictLayout(marker) == PackLayout.dictLayoutVersion
          ? await layout.readMarkerFiles(marker)
          : const <String>[];
      final others = await layout.filesOfOtherPacks(packId);
      final toDelete = <String>[
        for (final rel in own.toSet())
          if (!others.contains(rel)) rel,
      ];

      // Journal schreiben, damit ein Abbruch nach dem Marker-Entfernen beim
      // nächsten Start fertiggestellt wird (Ticket #127).
      final txn = PackTransaction(
        mode: TxnMode.uninstall,
        packId: packId,
        txnId: '${DateTime.now().microsecondsSinceEpoch}',
        version: '',
        deleteFiles: toDelete,
      );
      await packTmpDir.create(recursive: true);
      await writeTxn(packTmpDir, txn);

      // Commit-Punkt: Marker entfernen → der Kurs gilt als nicht installiert.
      await layout.deleteIfExists(marker);

      var allDeleted = true;
      for (final rel in toDelete) {
        try {
          await fileService.deleteFile(rel);
        } catch (e) {
          allDeleted = false;
          log('pack_manager: Löschen von "$rel" fehlgeschlagen ($e)');
        }
      }
      if (allDeleted) {
        await layout.cleanupPackTmp(packTmpDir);
      } else {
        // Journal behalten: die Start-Recovery versucht das Löschen erneut.
        log('pack_manager: Deinstallation "$packId" unvollständig – Journal '
            'bleibt für die Recovery');
      }
    } on PackException {
      rethrow;
    } catch (e) {
      await layout.cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.uninstallFailed, packId, e);
    }
    log('pack_manager: Kurs-Pack "$packId" deinstalliert');
  }

  /// Liest `id` aus `pack.json`; `null` bei unlesbarem/ungültigem Inhalt.
  static String? _parsePackJsonId(List<int> content) {
    try {
      final decoded = json.decode(utf8.decode(content));
      if (decoded is Map<String, dynamic>) {
        final id = decoded['id'];
        return id is String ? id : null;
      }
    } catch (_) {
      // wird vom Aufrufer als invalidPack behandelt
    }
    return null;
  }

  /// Normalisierter ZIP-Eintragsname: Backslashes → Slash, führendes `./` weg.
  static String _zipEntryName(String rawName) {
    final name = rawName.replaceAll('\\', '/');
    return name.startsWith('./') ? name.substring(2) : name;
  }

}

/// Sammelt das Ergebnis einer laufenden Hash-Berechnung (Ticket #133).
///
/// Wird von [PackManagerImpl._downloadToFile] als Sink an
/// `sha256.startChunkedConversion` übergeben: Der Digest steht nach
/// `close()` des Chunked-Sinks in [value].
class PackDigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
