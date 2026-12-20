import 'dart:async';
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
import 'package:learn_a_language/services/storage_space.dart';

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

/// `pack.json` eines Packs (`de_a1` = Text-Pack, `de_a1_audio` = Audio-Pack;
/// Ticket #168).
Map<String, dynamic> packJson(String packId) {
  final parsed = parsePackId(packId)!;
  return {
    'id': packId,
    'lang': parsed.lang,
    'level': parsed.level,
    'version': '1.0.0',
    'schema_version': 2,
    'contents': parsed.audio ? ['audio'] : ['language_dict', 'audio'],
    'license': 'test',
  };
}

/// Gültiges ZIP eines Packs: Text-Pack = Wörterbuch + Audio, Audio-Pack =
/// nur Audio (Ticket #168).
List<int> validZip(String packId) {
  final parsed = parsePackId(packId)!;
  final lang = parsed.lang;
  final level = parsed.level;
  if (parsed.audio) {
    return buildZip({
      'pack.json': utf8.encode(jsonEncode(packJson(packId))),
      'audio/$lang/verbs/${lang}_audio_to_be/audio_ich_bin_m.mp3':
          utf8.encode('fake-audio'),
    });
  }
  return buildZip({
    'pack.json': utf8.encode(jsonEncode(packJson(packId))),
    'language_dict/${lang}_verbs/${lang}_verbs_$level/${lang}_to_be.json':
        utf8.encode('{"infinitive":"sein"}'),
    'audio/$lang/verbs/${lang}_audio_to_be/audio_ich_bin_m.mp3':
        utf8.encode('fake-audio'),
  });
}

/// Gültiges Kurs-ZIP mit frei wählbaren Dateien (ohne eigenen `pack.json`-
/// Eintrag in [files] – der wird automatisch ergänzt).
List<int> zipWithFiles(String packId, Map<String, String> files) {
  return buildZip({
    'pack.json': utf8.encode(jsonEncode(packJson(packId))),
    for (final e in files.entries) e.key: utf8.encode(e.value),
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
            'lang': parsePackId(entry.key)!.lang,
            'level': parsePackId(entry.key)!.level,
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
  final parsed = parsePackId(packId)!;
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

/// Liefert einen festen freien Speicherplatz (oder `null` = keine Abfrage).
class _FakeStorageSpace implements StorageSpace {
  final int? available;

  const _FakeStorageSpace({required this.available});

  @override
  Future<int?> availableBytes(String path) async => available;
}

/// HTTP-Client, der das ZIP in mehreren Chunks ausliefert (Ticket #133).
class _ChunkedClient extends http.BaseClient {
  final Map<String, dynamic> manifest;
  final List<List<int>> chunks;

  _ChunkedClient({required this.manifest, required this.chunks});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final url = request.url.toString();
    if (url.contains('/manifest/')) {
      return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(manifest))), 200);
    }
    return http.StreamedResponse(
      Stream.fromIterable(chunks),
      200,
      contentLength: chunks.fold<int>(0, (sum, c) => sum + c.length),
    );
  }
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

  group('Netzprüfung vor der Manifest-Abfrage (Ticket #143)', () {
    test('offline: keine HTTP-Anfrage, sofort manifestUnavailable', () async {
      var requests = 0;
      final client = MockClient((request) async {
        requests++;
        return http.Response('{}', 200);
      });
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: client,
        networkStatus: FakeNetworkStatus(online: false),
      );

      await expectLater(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
      expect(requests, 0);

      // Auch install() bricht offline sofort ab – ohne Download-Versuch.
      await expectLater(
        manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
      expect(requests, 0);
    });

    test('online: Manifest wird wie bisher geladen', () async {
      final zip = validZip('de_a1');
      final network = FakeNetworkStatus();
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: zip),
        networkStatus: network,
      );

      final manifest = await manager.loadManifest();

      expect(manifest.packs, hasLength(1));
      expect(manifest.packs.first.id, 'de_a1');
      expect(network.checks, 1);
    });

    test('parallele Aufrufe teilen sich EINEN Manifest-Batch', () async {
      final zip = validZip('de_a1');
      var requests = 0;
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      final client = MockClient((request) async {
        requests++;
        return http.Response(jsonEncode(manifest), 200,
            headers: {'content-type': 'application/json'});
      });
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: client,
        networkStatus: FakeNetworkStatus(),
      );

      final results =
          await Future.wait([manager.loadManifest(), manager.loadManifest()]);

      expect(results, hasLength(2));
      expect(results.first.packs.first.id, 'de_a1');
      // defaultPackManifestUrls() = 8 Sprach-Repos: genau EIN Batch, obwohl
      // loadManifest zweimal aufgerufen wurde.
      expect(requests, 8);
    });
  });

  group('Netz ohne Antwort (Ticket #144)', () {
    test('hängende Abfragen enden innerhalb des Manifest-Timeouts', () async {
      final never = Completer<http.Response>();
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: MockClient((request) => never.future),
        networkStatus: FakeNetworkStatus(),
        manifestTimeout: const Duration(milliseconds: 100),
      );

      final watch = Stopwatch()..start();
      await expectLater(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
      watch.stop();
      // Vor #144 hing jede der 8 Abfragen bis zu 30 s; jetzt begrenzt das
      // Manifest-Timeout die Wartezeit.
      expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
    });

    test('harter Netzfehler beendet den Batch sofort', () async {
      final never = Completer<http.Response>();
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: MockClient((request) async {
          if (request.url.toString().contains('packs_de/')) {
            throw http.ClientException('Verbindung abgelehnt', request.url);
          }
          return never.future;
        }),
        networkStatus: FakeNetworkStatus(),
      );

      final watch = Stopwatch()..start();
      await expectLater(
        manager.loadManifest(),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.manifestUnavailable)),
      );
      watch.stop();
      // Ohne Fail-fast würde hier auf das Timeout der übrigen 7 Abfragen
      // gewartet (Default 10 s).
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('HTTP-Fehler eines Repos blockieren die übrigen Sprachen nicht',
        () async {
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: MockClient((request) async {
          if (request.url.toString().contains('packs_el/')) {
            return http.Response('nicht da', 404);
          }
          return http.Response(jsonEncode(manifest), 200,
              headers: {'content-type': 'application/json'});
        }),
        networkStatus: FakeNetworkStatus(),
      );

      final result = await manager.loadManifest();

      // Ein ausgefallenes Repo kostet nur dessen Kurse (Semantik aus #108).
      expect(result.packIds, {'de_a1'});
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
      expect(decoded['txn_id'], isA<String>());
      expect((decoded['txn_id'] as String).isNotEmpty, isTrue);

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

  group('Transaktionssicherheit (Ticket #127)', () {
    /// Altes Kurs-Pack `de_a1` v1.0.0 mit unterscheidbaren Inhalten.
    List<int> oldZip() => zipWithFiles('de_a1', {
          'language_dict/de_verbs/de_verbs_a1/de_to_be.json':
              '{"infinitive":"sein","v":1}',
          'audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3': 'old-audio',
        });

    /// Installiert das alte Kurs-Pack v1.0.0 und liefert dessen Manager.
    Future<PackManagerImpl> installOld() async {
      final zip = oldZip();
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: zip,
          manifest:
              buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length),
        ),
      );
      await manager.install('de_a1');
      return manager;
    }

    File dictFile() => File(
        '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json');
    File audioFile() => File(
        '${tempDir.path}/audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3');

    Future<void> writeTxnFile(String packId, Map<String, dynamic> txn) async {
      final file = File('${tempDir.path}/.pack_tmp/$packId/txn.json');
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(txn));
    }

    test('Downloadfehler lässt das installierte Paket unangetastet', () async {
      await installOld();
      final manifest = buildManifest('de_a1',
          sha256: List.filled(64, 'a').join(), size: 10, version: '1.1.0');
      final client = MockClient((request) async {
        if (request.url.toString().contains('/manifest/')) {
          return http.Response(jsonEncode(manifest), 200);
        }
        return http.Response('kaputt', 500);
      });
      final manager =
          PackManagerImpl(fileService: fileService, httpClient: client);

      await expectLater(
        manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.downloadFailed)),
      );
      expect(await dictFile().readAsString(), '{"infinitive":"sein","v":1}');
      expect(await audioFile().readAsString(), 'old-audio');
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('korruptes ZIP lässt das installierte Paket unangetastet', () async {
      await installOld();
      // Defekter Kompressionsstrom im payload von pack.json: decodeBytes
      // liefert noch ein Archiv, der Inhaltszugriff schlägt fehl.
      final raw = buildZip({
        'pack.json': utf8.encode(jsonEncode(packJson('de_a1'))),
      });
      final garbage = List<int>.of(raw);
      final nameLen = garbage[26] | (garbage[27] << 8);
      final extraLen = garbage[28] | (garbage[29] << 8);
      garbage[30 + nameLen + extraLen + 1] ^= 0xFF;
      final manifest = buildManifest('de_a1',
          sha256: sha256Hex(garbage), size: garbage.length, version: '1.1.0');
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: garbage, manifest: manifest),
      );

      await expectLater(
        manager.install('de_a1'),
        throwsA(isA<PackException>().having((e) => e.kind, 'kind',
            anyOf(PackErrorKind.corruptZip, PackErrorKind.invalidPack))),
      );
      expect(await dictFile().readAsString(), '{"infinitive":"sein","v":1}');
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test(
        'Schreibfehler beim Entpacken (z. B. Speicherplatzmangel) lässt das '
        'alte Paket intakt', () async {
      await installOld();
      // Zweiter Eintrag kollidiert mit der zuvor geschriebenen Datei
      // (Elternpfad ist eine Datei) → Schreibfehler im Staging.
      final newZip = zipWithFiles('de_a1', {
        'language_dict/de_verbs/de_verbs_a1/de_to_be.json': '{"v":2}',
        'language_dict/de_verbs/de_verbs_a1/de_to_be.json/nested.json': '{}',
      });
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: newZip,
          manifest: buildManifest('de_a1',
              sha256: sha256Hex(newZip), size: newZip.length, version: '1.1.0'),
        ),
      );

      await expectLater(
        manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.ioError)),
      );
      // Alte Dateien wurden nie angefasst, Marker bleibt v1.0.0.
      expect(await dictFile().readAsString(), '{"infinitive":"sein","v":1}');
      expect(await audioFile().readAsString(), 'old-audio');
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('Fehler während der Aktivierung stellt den alten Zustand wieder her',
        () async {
      await installOld();
      // Zielpfad des neuen Adjektiv-Files ist ein Verzeichnis → rename
      // schlägt fehl, NACHDEM das Wörterbuch schon ersetzt wurde.
      final blockedDir = Directory(
          '${tempDir.path}/language_dict/de_adjectives/de_adjectives_a1.json');
      await blockedDir.create(recursive: true);
      final newZip = zipWithFiles('de_a1', {
        'language_dict/de_verbs/de_verbs_a1/de_to_be.json': '{"v":2}',
        'language_dict/de_adjectives/de_adjectives_a1.json': '{}',
      });
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: newZip,
          manifest: buildManifest('de_a1',
              sha256: sha256Hex(newZip), size: newZip.length, version: '1.1.0'),
        ),
      );

      await expectLater(
        manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.ioError)),
      );
      // Rollback: v1-Wörterbuch und v1-Audio wieder an ihrem Platz …
      expect(await dictFile().readAsString(), '{"infinitive":"sein","v":1}');
      expect(await audioFile().readAsString(), 'old-audio');
      expect(await blockedDir.exists(), isTrue);
      // … Marker unverändert v1.0.0, keine tmp-Reste.
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('Start-Recovery rollt eine abgebrochene Installation zurück',
        () async {
      final manager = await installOld();
      const relDict = 'language_dict/de_verbs/de_verbs_a1/de_to_be.json';
      const relAudio = 'audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3';
      const relNew = 'language_dict/de_adjectives/de_adjectives_a1.json';

      // Aktivierung mittendrin abgebrochen: alte Dateien im Backup, neue
      // Wörterbuchdatei schon platziert, neues Adjektiv noch nicht.
      final backupDict =
          File('${tempDir.path}/.pack_tmp/de_a1/backup/$relDict');
      await backupDict.parent.create(recursive: true);
      await dictFile().rename(backupDict.path);
      final backupAudio =
          File('${tempDir.path}/.pack_tmp/de_a1/backup/$relAudio');
      await backupAudio.parent.create(recursive: true);
      await audioFile().rename(backupAudio.path);
      await dictFile().parent.create(recursive: true);
      await dictFile().writeAsString('{"v":2}');
      final newTarget = File('${tempDir.path}/$relNew');
      await newTarget.parent.create(recursive: true);
      await newTarget.writeAsString('{}');

      await writeTxnFile('de_a1', {
        'mode': 'install',
        'pack_id': 'de_a1',
        'txn_id': 'abgebrochen-1',
        'version': '1.1.0',
        'new_files': [relDict, relNew],
        'backup_files': [relDict, relAudio],
        'delete_files': [],
      });

      await manager.recoverInterruptedOperations();

      expect(await dictFile().readAsString(), '{"infinitive":"sein","v":1}');
      expect(await audioFile().readAsString(), 'old-audio');
      expect(await newTarget.exists(), isFalse);
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('Start-Recovery räumt eine bereits committete Installation nur auf',
        () async {
      final manager = await installOld();
      final markerFile = File('${tempDir.path}/.pack_marker/de_a1.json');
      final marker =
          json.decode(await markerFile.readAsString()) as Map<String, dynamic>;
      final txnId = marker['txn_id'] as String;
      // Crash nach Marker-Commit: Backup/Journal liegen noch herum.
      final leftover =
          File('${tempDir.path}/.pack_tmp/de_a1/backup/irrelevant.txt');
      await leftover.parent.create(recursive: true);
      await leftover.writeAsString('alt');
      await writeTxnFile('de_a1', {
        'mode': 'install',
        'pack_id': 'de_a1',
        'txn_id': txnId,
        'version': '1.0.0',
        'new_files': ['language_dict/de_verbs/de_verbs_a1/de_to_be.json'],
        'backup_files': ['language_dict/de_verbs/de_verbs_a1/de_to_be.json'],
        'delete_files': [],
      });

      await manager.recoverInterruptedOperations();

      // Kein Rollback: neue Dateien und Marker bleiben, tmp ist weg.
      expect(await dictFile().readAsString(), '{"infinitive":"sein","v":1}');
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('Start-Recovery entfernt verwaiste temporäre Dateien', () async {
      final manager = await installOld();
      final legacyZip = File('${tempDir.path}/.pack_tmp/en_a1.zip');
      await legacyZip.parent.create(recursive: true);
      await legacyZip.writeAsBytes([1, 2, 3]);
      final orphanDir = Directory('${tempDir.path}/.pack_tmp/de_a2');
      await orphanDir.create(recursive: true);
      await File('${orphanDir.path}/download.zip').writeAsBytes([1, 2, 3]);

      await manager.recoverInterruptedOperations();

      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
      expect(await dictFile().exists(), isTrue);
    });

    test('Start-Recovery stellt eine abgebrochene Deinstallation fertig',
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

      // Crash nach Marker-Entfernung: Marker weg, Wörterbuch noch da,
      // Journal listet nur die kurs-eigenen Dateien (ohne geteiltes Audio).
      const dictPath = 'language_dict/de_verbs/de_verbs_a1/de_to_be.json';
      await File('${tempDir.path}/.pack_marker/de_a1.json').delete();
      await writeTxnFile('de_a1', {
        'mode': 'uninstall',
        'pack_id': 'de_a1',
        'txn_id': 'uninstall-1',
        'version': '',
        'new_files': [],
        'backup_files': [],
        'delete_files': [dictPath],
      });

      await manager.recoverInterruptedOperations();

      expect(await File('${tempDir.path}/$dictPath').exists(), isFalse);
      expect(await File('${tempDir.path}/$sharedAudio').exists(), isTrue);
      expect(await manager.installedPacks(), {'de_a2'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('Start-Recovery verwirft eine nicht committete Deinstallation',
        () async {
      final manager = await installOld();
      await writeTxnFile('de_a1', {
        'mode': 'uninstall',
        'pack_id': 'de_a1',
        'txn_id': 'uninstall-2',
        'version': '',
        'new_files': [],
        'backup_files': [],
        'delete_files': ['language_dict/de_verbs/de_verbs_a1/de_to_be.json'],
      });

      await manager.recoverInterruptedOperations();

      // Marker existiert noch → nichts wurde gelöscht, Journal aufgeräumt.
      expect(await dictFile().exists(), isTrue);
      expect(await manager.installedPackVersions(), {'de_a1': '1.0.0'});
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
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
  group('Speicherplatz und Streaming (Ticket #133)', () {
    test('requiredFreeBytes: 2 × ZIP + 10 % Reserve', () {
      expect(PackManagerImpl.requiredFreeBytes(1000), 2200);
      expect(PackManagerImpl.requiredFreeBytes(0), 0);
    });

    test('bricht VOR dem Download ab, wenn der Platz nicht reicht', () async {
      final zip = validZip('de_a1');
      var zipRequests = 0;
      final manager = PackManagerImpl(
        fileService: fileService,
        storageSpace: const _FakeStorageSpace(available: 100),
        httpClient: MockClient((request) async {
          final url = request.url.toString();
          if (url.contains('/manifest/')) {
            return http.Response(
                jsonEncode(buildManifest('de_a1',
                    sha256: sha256Hex(zip), size: zip.length)),
                200);
          }
          zipRequests++;
          return http.Response.bytes(zip, 200);
        }),
      );

      await expectLater(
        manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.insufficientStorage)
            .having((e) => e.cause, 'cause',
                isA<({int required, int available})>())),
      );
      expect(zipRequests, 0, reason: 'kein Download bei zu wenig Platz');
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('ohne Platzabfrage (null) läuft die Installation normal', () async {
      final zip = validZip('de_a1');
      final manager = PackManagerImpl(
        fileService: fileService,
        storageSpace: const _FakeStorageSpace(available: null),
        httpClient: httpClientFor(zipBytes: zip),
      );

      await manager.install('de_a1');

      expect(await manager.installStatus('de_a1'), PackInstallStatus.installed);
    });

    test('lädt streamend in mehreren Chunks und prüft die SHA-256', () async {
      final zip = validZip('de_a1');
      final manifest =
          buildManifest('de_a1', sha256: sha256Hex(zip), size: zip.length);
      final third = zip.length ~/ 3;
      final manager = PackManagerImpl(
        fileService: fileService,
        storageSpace: const _FakeStorageSpace(available: null),
        httpClient: _ChunkedClient(manifest: manifest, chunks: [
          zip.sublist(0, third),
          zip.sublist(third, 2 * third),
          zip.sublist(2 * third),
        ]),
      );

      final result = await manager.install('de_a1');

      expect(result.extractedFiles, hasLength(2));
      expect(
          await File('${tempDir.path}/language_dict/de_verbs/'
                  'de_verbs_a1/de_to_be.json')
              .readAsString(),
          '{"infinitive":"sein"}');
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });

    test('bricht ab, sobald der Server mehr Bytes liefert als im Manifest',
        () async {
      final zip = validZip('de_a1');
      final manifest = buildManifest('de_a1', sha256: sha256Hex(zip), size: 10);
      final manager = PackManagerImpl(
        fileService: fileService,
        storageSpace: const _FakeStorageSpace(available: null),
        httpClient: _ChunkedClient(manifest: manifest, chunks: [zip]),
      );

      await expectLater(
        manager.install('de_a1'),
        throwsA(isA<PackException>()
            .having((e) => e.kind, 'kind', PackErrorKind.sizeMismatch)),
      );
      expect(await Directory('${tempDir.path}/.pack_tmp').exists(), isFalse);
    });
  });

  group('Text- und Audio-Paket getrennt (Ticket #168)', () {
    /// Installiert [packId] mit dem ZIP [zipBytes]; das Manifest enthält nur
    /// diesen einen Eintrag.
    Future<void> installOne(
      String packId,
      List<int> zipBytes, {
      String version = '1.0.0',
    }) async {
      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(
          zipBytes: zipBytes,
          manifest: buildManifest(packId,
              sha256: sha256Hex(zipBytes),
              size: zipBytes.length,
              version: version),
        ),
      );
      await manager.install(packId);
    }

    String audioPath() =>
        '${tempDir.path}/audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3';
    String dictPath() =>
        '${tempDir.path}/language_dict/de_verbs/de_verbs_a1/de_to_be.json';

    test('Audio-Pack hat eigenen Marker und eigenen Status', () async {
      await installOne('de_a1_audio', validZip('de_a1_audio'));

      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      expect(await manager.installedPacks(), {'de_a1_audio'});
      expect(await File(audioPath()).exists(), isTrue);
      expect(await File(dictPath()).exists(), isFalse);
    });

    test('Text-Pack liefert keine Audiodateien', () async {
      final textOnly = zipWithFiles('de_a1', {
        'language_dict/de_verbs/de_verbs_a1/de_to_be.json':
            '{"infinitive":"sein"}',
      });
      await installOne('de_a1', textOnly);

      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: textOnly),
      );

      expect(await manager.installedPacks(), {'de_a1'});
      expect(await File(dictPath()).exists(), isTrue);
      expect(await File(audioPath()).exists(), isFalse);
    });

    test('Text-Update behält die Dateien des Audio-Packs', () async {
      // 1) Alt-Zustand: kombiniertes Paket (Text + Audio) installiert.
      await installOne(
        'de_a1',
        zipWithFiles('de_a1', {
          'language_dict/de_verbs/de_verbs_a1/de_to_be.json':
              '{"infinitive":"sein"}',
          'audio/de/verbs/de_audio_to_be/audio_ich_bin_m.mp3': 'fake-audio',
        }),
      );

      // 2) Audio als eigenes Paket nachziehen (dieselbe Datei).
      await installOne('de_a1_audio', validZip('de_a1_audio'));

      // 3) Text-Update 1.1.0, das die Audiodatei nicht mehr mitbringt.
      await installOne(
        'de_a1',
        zipWithFiles('de_a1', {
          'language_dict/de_verbs/de_verbs_a1/de_to_be.json':
              '{"infinitive":"sein (neu)"}',
        }),
        version: '1.1.0',
      );

      final manager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: validZip('de_a1')),
      );

      expect(await File(audioPath()).exists(), isTrue,
          reason: 'Audio-Pack schützt seine Dateien (filesOfOtherPacks)');
      expect(await File(dictPath()).readAsString(), contains('neu'));
      expect(await manager.installedPacks(), {'de_a1', 'de_a1_audio'});
    });

    test('Deinstallation des Audio-Packs lässt das Text-Pack stehen',
        () async {
      await installOne(
        'de_a1',
        zipWithFiles('de_a1', {
          'language_dict/de_verbs/de_verbs_a1/de_to_be.json':
              '{"infinitive":"sein"}',
        }),
      );
      final audioZip = validZip('de_a1_audio');
      await installOne('de_a1_audio', audioZip);

      final audioManager = PackManagerImpl(
        fileService: fileService,
        httpClient: httpClientFor(zipBytes: audioZip),
      );
      await audioManager.uninstall('de_a1_audio');

      expect(await File(audioPath()).exists(), isFalse);
      expect(await File(dictPath()).exists(), isTrue);
      expect(await audioManager.installedPacks(), {'de_a1'});
    });
  });

}
