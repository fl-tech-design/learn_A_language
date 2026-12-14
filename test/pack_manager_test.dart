import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:learn_a_language/models/language_registry.dart';
import 'package:learn_a_language/services/pack_manager.dart';
import 'package:learn_a_language/services/pack_paths.dart';

import 'helpers/fakes.dart';

/// Erzeugt ein ZIP aus `files` (Pfad -> Inhalt) per [ZipEncoder].
List<int> buildZip(Map<String, List<int>> files) {
  final archive = Archive();
  for (final e in files.entries) {
    archive.add(ArchiveFile(e.key, e.value.length, e.value));
  }
  return ZipEncoder().encode(archive);
}

String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

/// `pack.json` eines Kurs-Packs (`de_a1`).
Map<String, dynamic> packJson(String packId) {
  final parsed = parseCoursePackId(packId)!;
  return {
    'id': packId,
    'lang': parsed.lang,
    'level': parsed.level,
    'version': '1.0.0',
    'schema_version': 2,
    'contents': ['language_dict', 'audio'],
    'license': 'test',
  };
}

/// Gültiges ZIP eines Kurs-Packs (Wörterbuch + Audio + `pack.json`).
List<int> validZip(String packId) {
  final parsed = parseCoursePackId(packId)!;
  final lang = parsed.lang;
  final level = parsed.level;
  return buildZip({
    'pack.json': utf8.encode(jsonEncode(packJson(packId))),
    'language_dict/${lang}_verbs/${lang}_verbs_$level/${lang}_to_be.json':
        utf8.encode('{"infinitive":"sein"}'),
    'audio/$lang/verbs/${lang}_audio_to_be/audio_ich_bin_m.mp3':
        utf8.encode('fake-audio'),
  });
}

/// Manifest (Schema 2) für beliebige Kurs-Packs.
Map<String, dynamic> manifestFor(Map<String, List<int>> zips) => {
      'schema_version': 2,
      'version': '1.0.0',
      'packs': [
        for (final entry in zips.entries)
          {
            'id': entry.key,
            'lang': parseCoursePackId(entry.key)!.lang,
            'level': parseCoursePackId(entry.key)!.level,
            'version': '1.0.0',
            'url': 'https://example.com/${entry.key}.zip',
            'size_bytes': entry.value.length,
            'sha256': sha256Hex(entry.value),
            'min_app_version': '1.13.0',
            'contents': ['language_dict', 'audio'],
          },
      ],
    };

/// Manifest für ein einzelnes Kurs-Pack mit frei wählbarer Version/SHA/Grösse.
Map<String, dynamic> buildManifest(
  String packId, {
  required String sha256,
  required int size,
  String version = '1.0.0',
}) {
  final parsed = parseCoursePackId(packId)!;
  return {
    'schema_version': 2,
    'version': version,
    'packs': [
      {
        'id': packId,
        'lang': parsed.lang,
        'level': parsed.level,
        'version': version,
        'url': 'https://example.com/$packId.zip',
        'size_bytes': size,
        'sha256': sha256,
        'min_app_version': '1.13.0',
        'contents': ['language_dict', 'audio'],
      },
    ],
  };
}

MockClient _client(Map<String, List<int>> zips, Map<String, dynamic> manifest) {
  return MockClient((request) async {
    final url = request.url.toString();
    if (url.contains('/manifest/')) {
      return http.Response(jsonEncode(manifest), 200,
          headers: {'content-type': 'application/json'});
    }
    for (final entry in zips.entries) {
      if (url.contains('/${entry.key}.zip')) {
        return http.Response.bytes(entry.value, 200,
            headers: {'content-type': 'application/zip'});
      }
    }
    return http.Response('not found', 404);
  });
}

MockClient httpClientFor({
  required List<int> zipBytes,
  Map<String, dynamic>? manifest,
  int manifestStatus = 200,
}) {
  final effectiveManifest = manifest ??
      buildManifest('de_a1',
          sha256: sha256Hex(zipBytes), size: zipBytes.length);
  return MockClient((request) async {
    final url = request.url.toString();
    if (url.contains('/manifest/')) {
      if (manifestStatus != 200) {
        return http.Response('kaputt', manifestStatus);
      }
      return http.Response(jsonEncode(effectiveManifest), 200,
          headers: {'content-type': 'application/json'});
    }
    if (url.endsWith('.zip')) {
      return http.Response.bytes(zipBytes, 200,
          headers: {'content-type': 'application/zip'});
    }
    return http.Response('not found', 404);
  });
}

void main() {
  late Directory tempDir;
  late FakeFileService fileService;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pack_manager_test_');
    fileService = FakeFileService(appDirValue: tempDir.path);
    // App-Version für die min_app_version-Prüfung bereitstellen. Standard ist
    // hoch genug (1.26.0 >= min 1.13.0), damit die Install-Tests laufen;
    // Tests für den Fehlerpfad überschreiben das lokal.
    TestWidgetsFlutterBinding.ensureInitialized();
    PackageInfo.setMockInitialValues(
      appName: 'learn_a_language',
      packageName: 'learn_a_language',
      version: '1.26.0+56',
      buildNumber: '56',
      buildSignature: '',
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  group('loadManifest (Schema 2)', () {
    test('parst Kurs-Packs mit lang/level', () async {
      final zip = validZip('de_a1');
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );

      final manifest = await manager.loadManifest();

      expect(manifest.schemaVersion, 2);
      expect(manifest.version, '1.0.0');
      expect(manifest.packs, hasLength(1));
      expect(manifest.packs.first.id, 'de_a1');
      expect(manifest.packs.first.lang, 'de');
      expect(manifest.packs.first.level, 'a1');
      expect(manifest.packs.first.sha256, sha256Hex(zip));
    });

    test('wirft manifestUnavailable bei HTTP-Fehler', () async {
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient:
            httpClientFor(zipBytes: validZip('de_a1'), manifestStatus: 500),
      );

      expect(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
    });

    test('wirft manifestUnavailable bei ungültiger Pack-ID', () async {
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      (manifest['packs'] as List).first['id'] = 'de_a9'; // ungültiges Level
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip, manifest: manifest),
      );

      expect(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
    });

    test('wirft manifestUnavailable bei doppelter Pack-ID', () async {
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      manifest['packs'] = [
        ...(manifest['packs'] as List<dynamic>),
        (manifest['packs'] as List<dynamic>).first,
      ];
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip, manifest: manifest),
      );

      expect(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
    });
  });

  group('appVersion / isVersionAtLeast', () {
    test('liefert die aktuelle App-Version aus package_info_plus', () async {
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      expect(await manager.appVersion(), '1.26.0+56');
    });

    test('vergleicht Major/Minor/Patch korrekt', () {
      expect(PackManager.isVersionAtLeast('2.0.0', '1.26.0'), isTrue);
      expect(PackManager.isVersionAtLeast('1.26.0', '1.26.0'), isTrue);
      expect(PackManager.isVersionAtLeast('1.27.0', '1.26.0'), isTrue);
      expect(PackManager.isVersionAtLeast('1.26.1', '1.26.0'), isTrue);
      expect(PackManager.isVersionAtLeast('1.25.0', '1.26.0'), isFalse);
      expect(PackManager.isVersionAtLeast('1.26.0', '1.26.1'), isFalse);
    });

    test('ignoriert den Build-Teil nach +', () {
      expect(PackManager.isVersionAtLeast('1.26.0+55', '1.26.0'), isTrue);
      expect(PackManager.isVersionAtLeast('2.0.0+1', '1.26.0+56'), isTrue);
      expect(PackManager.isVersionAtLeast('1.25.0+99', '1.26.0'), isFalse);
    });
  });

  group('install (Kurs-Pack)', () {
    test('installiert Paket: SHA-Prüfung, Entpacken, Marker mit Dateiliste',
        () async {
      final zip = validZip('de_a1');
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );

      final result = await manager.install('de_a1');

      expect(result.entry.id, 'de_a1');
      expect(result.extractedFiles,
          contains('language_dict/de_verbs/de_verbs_a1/de_to_be.json'));
      expect(result.extractedFiles,
          contains('audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3'));

      expect(
          await File(
                  '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json')
              .exists(),
          isTrue);
      expect(await File('${tempDir.path}/pack.json').exists(), isFalse);

      final marker = File('${tempDir.path}/.pack_marker/de_a1.json');
      expect(await marker.exists(), isTrue);
      final decoded = json.decode(await marker.readAsString());
      expect(decoded['id'], 'de_a1');
      expect(decoded['version'], '1.0.0');
      expect(decoded['files'], hasLength(2));

      expect(await manager.installStatus('de_a1'), PackInstallStatus.installed);
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test(
        'meldet die Installationsphasen über onProgress in der richtigen Reihenfolge',
        () async {
      final zip = validZip('de_a1');
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );
      final steps = <PackInstallStep>[];

      await manager.install('de_a1', onProgress: steps.add);

      expect(steps, [
        PackInstallStep.downloading,
        PackInstallStep.verifying,
        PackInstallStep.extracting,
      ]);
    });

    test('bricht mit appVersionTooLow ab, wenn die App zu alt ist', () async {
      PackageInfo.setMockInitialValues(
        appName: 'learn_a_language',
        packageName: 'learn_a_language',
        version: '1.25.0',
        buildNumber: '55',
        buildSignature: '',
      );
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      (manifest['packs'] as List).first['min_app_version'] = '1.26.0';
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip, manifest: manifest),
      );

      expect(
        () => manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.appVersionTooLow)
            .having((e) => e.cause, 'cause', '1.26.0')),
      );
      expect(
          await manager.installStatus('de_a1'), PackInstallStatus.notInstalled);
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('wirft packNotFound für unbekannte Pack-ID', () async {
      final zip = validZip('de_a1');
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );

      expect(
        () => manager.install('xx_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.packNotFound)),
      );
      expect(
        () => manager.install('de_c2'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.packNotFound)),
      );
    });

    test('wirft checksumMismatch und extrahiert NICHTS bei falscher SHA-256',
        () async {
      final zip = validZip('de_a1');
      final manifest = buildManifest('de_a1',
          sha256: List.filled(64, '0').join(), size: zip.length);
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip, manifest: manifest),
      );

      expect(
        () => manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.checksumMismatch)),
      );

      expect(
          await File(
                  '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json')
              .exists(),
          isFalse);
      expect(
          await manager.installStatus('de_a1'), PackInstallStatus.notInstalled);
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('wirft sizeMismatch bei falscher Dateigrösse und extrahiert NICHTS',
        () async {
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: 999);
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip, manifest: manifest),
      );

      expect(
        () => manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.sizeMismatch)
            .having(
                (e) => e.cause, 'cause', (expected: 999, actual: zip.length))),
      );

      expect(
          await File(
                  '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json')
              .exists(),
          isFalse);
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('wirft invalidPack bei falscher pack.json-id', () async {
      // pack.json sagt "en_a1", installiert wird aber "de_a1".
      final zip = buildZip({
        'pack.json': utf8.encode(jsonEncode(packJson('en_a1'))),
        'language_dict/de_verbs/de_verbs_a1/de_to_be.json': utf8.encode('{}'),
      });
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );

      expect(
        () => manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.invalidPack)),
      );
      expect(
          await manager.installStatus('de_a1'), PackInstallStatus.notInstalled);
    });

    test('wehrt Pfad-Traversal im ZIP ab (../)', () async {
      final zip = buildZip({
        'pack.json': utf8.encode(jsonEncode(packJson('de_a1'))),
        '../evil.txt': utf8.encode('böse'),
      });
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );

      expect(
        () => manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.invalidPack)),
      );
      expect(await File('${tempDir.parent.path}/evil.txt').exists(), isFalse);
    });
  });

  group('installStatus / installedPacks / uninstall', () {
    test('Startzustand: nichts installiert', () async {
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      expect(await manager.installedPacks(), isEmpty);
      expect(
          await manager.installStatus('de_a1'), PackInstallStatus.notInstalled);
    });

    test('uninstall entfernt Marker und die Dateien des Kurses', () async {
      final zip = validZip('de_a1');
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );
      await manager.install('de_a1');

      await manager.uninstall('de_a1');

      expect(
          await manager.installStatus('de_a1'), PackInstallStatus.notInstalled);
      expect(await manager.installedPacks(), isEmpty);
      expect(
          await File(
                  '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json')
              .exists(),
          isFalse);
      expect(
          await File(
                  '${tempDir.path}/audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3')
              .exists(),
          isFalse);
      expect(await File('${tempDir.path}/.pack_marker/de_a1.json').exists(),
          isFalse);
    });

    test('uninstall ist idempotent (kein Fehler, wenn nichts installiert)',
        () async {
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      await manager.uninstall('de_a1');

      expect(
          await manager.installStatus('de_a1'), PackInstallStatus.notInstalled);
    });

    test('geteiltes Audio bleibt erhalten, wenn ein anderer Kurs es nutzt',
        () async {
      final zipA1 = validZip('de_a1');
      const sharedAudio = 'audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3';
      final zipA2 = buildZip({
        'pack.json': utf8.encode(jsonEncode(packJson('de_a2'))),
        'language_dict/de_adjectives/de_adjectives_a2.json': utf8.encode('{}'),
        sharedAudio: utf8.encode('fake-audio'),
      });
      final zips = {'de_a1': zipA1, 'de_a2': zipA2};
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: _client(zips, manifestFor(zips)),
      );

      await manager.install('de_a1');
      await manager.install('de_a2');
      await manager.uninstall('de_a1');

      // Nur die Datei, die ausschliesslich zu de_a1 gehörte, ist entfernt.
      expect(
          await File(
                  '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json')
              .exists(),
          isFalse);
      expect(
          await File(
                  '${tempDir.path}/language_dict/de_adjectives/de_adjectives_a2.json')
              .exists(),
          isTrue);
      // Gemeinsames Audio bleibt für de_a2 erhalten.
      expect(await File('${tempDir.path}/$sharedAudio').exists(), isTrue);
      expect(await manager.installedPacks(), {'de_a2'});
    });
  });

  group('installedPackVersions / packsWithUpdates', () {
    /// Schreibt einen Installations-Marker mit beliebigem Inhalt.
    Future<void> writeMarker(String packId, Map<String, dynamic> data) async {
      final marker = File('${tempDir.path}/.pack_marker/$packId.json');
      await marker.parent.create(recursive: true);
      await marker.writeAsString(jsonEncode(data));
    }

    test('liest installierte Versionen aus den Marker-Dateien', () async {
      await writeMarker(
          'de_a1', {'id': 'de_a1', 'dict_layout': 2, 'version': '1.2.0'});
      // Marker ohne version (z. B. manuell angelegt) wird ausgelassen.
      await writeMarker('en_a1', {'id': 'en_a1', 'dict_layout': 2});
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      expect(await manager.installedPackVersions(), {'de_a1': '1.2.0'});
    });

    test('bietet Update pro Kurs an, wenn die Manifest-Version neuer ist',
        () async {
      final zip = validZip('de_a1');
      await writeMarker(
          'de_a1', {'id': 'de_a1', 'dict_layout': 2, 'version': '1.0.0'});
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: zip,
          manifest: buildManifest('de_a1',
              sha256: sha256Hex(zip), size: zip.length, version: '1.1.0'),
        ),
      );

      expect(await manager.packsWithUpdates(), {'de_a1'});
    });

    test('kein Update bei gleicher Version', () async {
      final zip = validZip('de_a1');
      await writeMarker(
          'de_a1', {'id': 'de_a1', 'dict_layout': 2, 'version': '1.1.0'});
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: zip,
          manifest: buildManifest('de_a1',
              sha256: sha256Hex(zip), size: zip.length, version: '1.1.0'),
        ),
      );

      expect(await manager.packsWithUpdates(), isEmpty);
    });

    test('kein Update, wenn die installierte Version neuer ist', () async {
      final zip = validZip('de_a1');
      await writeMarker(
          'de_a1', {'id': 'de_a1', 'dict_layout': 2, 'version': '2.0.0'});
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: zip,
          manifest: buildManifest('de_a1',
              sha256: sha256Hex(zip), size: zip.length, version: '1.1.0'),
        ),
      );

      expect(await manager.packsWithUpdates(), isEmpty);
    });

    test('Marker ohne Version gilt als veraltet', () async {
      final zip = validZip('de_a1');
      await writeMarker('de_a1', {'id': 'de_a1', 'dict_layout': 2});
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );

      expect(await manager.packsWithUpdates(), {'de_a1'});
    });

    test('ignoriert installierte Kurse ohne Manifest-Eintrag', () async {
      final zip = validZip('de_a1');
      await writeMarker(
          'de_a1', {'id': 'de_a1', 'dict_layout': 2, 'version': '1.0.0'});
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: zip,
          // Manifest kennt nur "en_a1" – für "de_a1" kein Update-Angebot.
          manifest: buildManifest('en_a1',
              sha256: sha256Hex(zip), size: zip.length, version: '1.1.0'),
        ),
      );

      expect(await manager.packsWithUpdates(), isEmpty);
    });

    test('Netzwerkfehler führt zu leerem Set statt Exception', () async {
      await writeMarker(
          'de_a1', {'id': 'de_a1', 'dict_layout': 2, 'version': '1.0.0'});
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient:
            httpClientFor(zipBytes: validZip('de_a1'), manifestStatus: 500),
      );

      expect(await manager.packsWithUpdates(), isEmpty);
    });

    test('Update entfernt Altdateien des Kurses, Benutzerdaten bleiben',
        () async {
      // Altlast aus einer früheren Pack-Version (in der alten Dateiliste).
      const stalePath = 'language_dict/de_verbs/de_verbs_a1/de_old.json';
      final stale = File('${tempDir.path}/$stalePath');
      await stale.parent.create(recursive: true);
      await stale.writeAsString('{}');
      await writeMarker('de_a1', {
        'id': 'de_a1',
        'dict_layout': 2,
        'version': '1.0.0',
        'files': [stalePath],
      });
      // Benutzerdaten liegen ausserhalb der Pack-Ordner.
      final userFile =
          File('${tempDir.path}/data_app/files_user/data_alice.json');
      await userFile.parent.create(recursive: true);
      await userFile.writeAsString('{}');

      final zip = validZip('de_a1');
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: zip,
          manifest: buildManifest('de_a1',
              sha256: sha256Hex(zip), size: zip.length, version: '1.1.0'),
        ),
      );

      await manager.install('de_a1');

      expect(await stale.exists(), isFalse);
      expect(await userFile.exists(), isTrue);
      expect(await manager.installedPackVersions(), {'de_a1': '1.1.0'});
      expect(
          await File(
                  '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json')
              .exists(),
          isTrue);
    });

    test('fehlerhaftes ZIP lässt das installierte Paket unangetastet',
        () async {
      const existingPath = 'language_dict/de_verbs/de_verbs_a1/de_to_be.json';
      final existing = File('${tempDir.path}/$existingPath');
      await existing.parent.create(recursive: true);
      await existing.writeAsString('{"infinitive":"sein"}');
      await writeMarker('de_a1', {
        'id': 'de_a1',
        'dict_layout': 2,
        'version': '1.0.0',
        'files': [existingPath],
      });

      // pack.json sagt "en_a1", installiert werden soll "de_a1".
      final zip = buildZip({
        'pack.json': utf8.encode(jsonEncode(packJson('en_a1'))),
        'language_dict/de_verbs/de_verbs_a1/de_to_be.json': utf8.encode('{}'),
      });
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
      );

      expect(
        () => manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.invalidPack)),
      );
      // Bestehende Dateien und Marker-Version bleiben erhalten.
      expect(await existing.exists(), isTrue);
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
    });
  });

  group('Layout-Migration (Ticket #125: flache language_dict-Struktur)', () {
    Future<void> writeMarker(String packId, Map<String, dynamic> data) async {
      final marker = File('${tempDir.path}/.pack_marker/$packId.json');
      await marker.parent.create(recursive: true);
      await marker.writeAsString(jsonEncode(data));
    }

    test('invalidiert Alt-Marker und entfernt den Altordner', () async {
      // Alt-Layout: language_dict/de/de_verbs/… plus Marker ohne dict_layout.
      final dict = File(
          '${tempDir.path}/language_dict/de/de_verbs/de_verbs_a1/de_to_be.json');
      await dict.parent.create(recursive: true);
      await dict.writeAsString('{"infinitive":"sein"}');
      await writeMarker('de', {'id': 'de', 'version': '1.4.0'});
      await writeMarker('de_a1', {'id': 'de_a1', 'version': '1.4.0'});

      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      await manager.ensureDictLayout();

      expect(await manager.installedPacks(), isEmpty);
      expect(
          await manager.installStatus('de_a1'), PackInstallStatus.notInstalled);
      expect(
          await File('${tempDir.path}/.pack_marker/de.json').exists(), isFalse);
      expect(await File('${tempDir.path}/.pack_marker/de_a1.json').exists(),
          isFalse);
      expect(await Directory('${tempDir.path}/language_dict/de').exists(),
          isFalse);
      // Guard-Datei dokumentiert den einmaligen Lauf.
      expect(
          await File('${tempDir.path}/.pack_marker/.migrated_dict_layout_v125')
              .exists(),
          isTrue);
      // Zweiter Lauf ist ein No-Op (kein Fehler, keine Änderung).
      await manager.ensureDictLayout();
      expect(await manager.installedPacks(), isEmpty);
    });

    test('lässt aktuelle Marker und die flache Ablage unangetastet', () async {
      final dict = File(
          '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json');
      await dict.parent.create(recursive: true);
      await dict.writeAsString('{"infinitive":"sein"}');
      await writeMarker('de_a1', {
        'id': 'de_a1',
        'dict_layout': PackManagerImpl.dictLayoutVersion,
        'version': '1.0.0',
        'files': ['language_dict/de_verbs/de_verbs_a1/de_to_be.json'],
      });

      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      await manager.ensureDictLayout();

      expect(await manager.installedPacks(), {'de_a1'});
      expect(await dict.exists(), isTrue);
      expect(await File('${tempDir.path}/.pack_marker/de_a1.json').exists(),
          isTrue);
    });

    test('lässt Ordner mit unbekanntem Inhalt unangetastet', () async {
      // Weder reiner Sprachcode noch reine Kategorie-Struktur.
      final keep = File('${tempDir.path}/language_dict/not_a_language/x.json');
      await keep.parent.create(recursive: true);
      await keep.writeAsString('{}');

      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      await manager.ensureDictLayout();

      expect(await keep.exists(), isTrue);
    });
  });

  group('Multi-Manifest (ein Repo pro Sprache)', () {
    test('führt Manifeste mehrerer Sprach-Repos zusammen', () async {
      final zipDe = validZip('de_a1');
      final zipEn = validZip('en_a1');
      final manifests = <String, Map<String, dynamic>>{
        'https://example.com/a/manifest.json': buildManifest('de_a1',
            sha256: sha256Hex(zipDe), size: zipDe.length),
        'https://example.com/b/manifest.json': buildManifest('en_a1',
            sha256: sha256Hex(zipEn), size: zipEn.length),
      };
      final manager = PackManagerImpl(
        fileService: fileService,
        manifestUrls: manifests.keys.toList(),
        httpClient: MockClient((request) async {
          final body = manifests[request.url.toString()];
          if (body == null) return http.Response('not found', 404);
          return http.Response(jsonEncode(body), 200);
        }),
      );

      final manifest = await manager.loadManifest();

      expect(manifest.packIds, {'de_a1', 'en_a1'});
      expect(manifest.version, '1.0.0');
    });

    test('ein ausgefallenes Sprach-Repo blockiert die übrigen nicht', () async {
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      final manager = PackManagerImpl(
        fileService: fileService,
        manifestUrls: const [
          'https://example.com/a/manifest.json',
          'https://example.com/b/manifest.json',
        ],
        httpClient: MockClient((request) async {
          if (request.url.toString().contains('/a/')) {
            return http.Response(jsonEncode(manifest), 200);
          }
          return http.Response('kaputt', 500);
        }),
      );

      expect((await manager.loadManifest()).packIds, {'de_a1'});
    });

    test('wirft manifestUnavailable, wenn kein Manifest erreichbar ist',
        () async {
      final manager = PackManagerImpl(
        fileService: fileService,
        manifestUrls: const [
          'https://example.com/a/manifest.json',
          'https://example.com/b/manifest.json',
        ],
        httpClient: MockClient((_) async => http.Response('kaputt', 404)),
      );

      expect(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
    });

    test('identische Doppel-Einträge werden zusammengeführt', () async {
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      final manager = PackManagerImpl(
        fileService: fileService,
        manifestUrls: const [
          'https://example.com/a/manifest.json',
          'https://example.com/b/manifest.json',
        ],
        httpClient:
            MockClient((_) async => http.Response(jsonEncode(manifest), 200)),
      );

      expect((await manager.loadManifest()).packIds, {'de_a1'});
    });

    test('abweichende doppelte Pack-ID wirft manifestUnavailable', () async {
      final zip = validZip('de_a1');
      final a =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      final b = buildManifest('de_a1',
          sha256: sha256Hex(zip), size: zip.length, version: '1.1.0');
      final manager = PackManagerImpl(
        fileService: fileService,
        manifestUrls: const [
          'https://example.com/a/manifest.json',
          'https://example.com/b/manifest.json',
        ],
        httpClient: MockClient((request) async {
          final body = request.url.toString().contains('/a/') ? a : b;
          return http.Response(jsonEncode(body), 200);
        }),
      );

      expect(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
    });

    test('install nutzt den Eintrag des passenden Sprach-Repos', () async {
      final zipDe = validZip('de_a1');
      final zipEn = validZip('en_a1');
      final a =
          buildManifest('de_a1', sha256: sha256Hex(zipDe), size: zipDe.length);
      final b =
          buildManifest('en_a1', sha256: sha256Hex(zipEn), size: zipEn.length);
      final manager = PackManagerImpl(
        fileService: fileService,
        manifestUrls: const [
          'https://example.com/a/manifest.json',
          'https://example.com/b/manifest.json',
        ],
        httpClient: MockClient((request) async {
          final url = request.url.toString();
          if (url.contains('/a/manifest')) {
            return http.Response(jsonEncode(a), 200);
          }
          if (url.contains('/b/manifest')) {
            return http.Response(jsonEncode(b), 200);
          }
          if (url.contains('/en_a1.zip')) {
            return http.Response.bytes(zipEn, 200);
          }
          return http.Response('not found', 404);
        }),
      );

      await manager.install('en_a1');

      expect(await manager.installStatus('en_a1'), PackInstallStatus.installed);
      expect(
          await File('${tempDir.path}/language_dict/en_verbs/'
                  'en_verbs_a1/en_to_be.json')
              .exists(),
          isTrue);
    });

    test('defaultPackManifestUrls deckt alle Kurs-Sprachen ab', () {
      final urls = defaultPackManifestUrls();
      expect(urls, hasLength(courseCandidateCodes.length));
      for (final lang in courseCandidateCodes) {
        expect(
          urls,
          contains('https://raw.githubusercontent.com/fl-tech-design/'
              'learn_A_language_packs_$lang/main/manifest/manifest.json'),
        );
      }
    });
  });
}
