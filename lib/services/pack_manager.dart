import 'dart:async';
import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../models/language_registry.dart';
import 'file_service.dart';
import 'pack_paths.dart';

/// Basis-URL der Sprach-Repos: je Sprache ein eigenes Repository
/// (`fl-tech-design/learn_A_language_packs_<lang>`, Ticket #108).
const String packRepoBaseUrl =
    'https://raw.githubusercontent.com/fl-tech-design/learn_A_language_packs_';

/// Pfad des Sprach-Manifests innerhalb eines Sprach-Repos (Branch `main`).
const String packRepoManifestPath = '/main/manifest/manifest.json';

/// Manifest-URLs aller Kurssprachen: pro Sprache das Manifest ihres eigenen
/// Repos (`learn_A_language_packs_<lang>`).
///
/// Die App lädt alle Manifeste parallel und führt sie zu EINEM Kurskatalog
/// zusammen; ein zentrales Aggregator-Manifest ist nicht mehr nötig. Fällt ein
/// Sprach-Repo aus, fehlen nur dessen Kurse – die übrigen bleiben nutzbar.
///
/// Weil jeder Manifest-Eintrag eine beliebige ZIP-`url` trägt, können die
/// Level-ZIPs später ohne App-Änderung in eigene Kurs-Repos wandern.
List<String> defaultPackManifestUrls() => [
      for (final lang in courseCandidateCodes)
        '$packRepoBaseUrl$lang$packRepoManifestPath',
    ];

/// Installationsstatus eines Kurs-Packs.
enum PackInstallStatus { notInstalled, installed }

/// Aktuelle Phase einer Paket-Installation (für die Fortschrittsanzeige).
///
/// Der Aufrufer von [PackManager.install] wird über den `onProgress`-Callback
/// unmittelbar vor jeder Phase informiert:
/// [PackInstallStep.downloading] vor dem Download, [PackInstallStep.verifying]
/// vor der SHA-256-Prüfung und [PackInstallStep.extracting] vor dem Entpacken.
enum PackInstallStep { downloading, verifying, extracting }

/// Fehlerkategorien der Pack-Infrastruktur.
enum PackErrorKind {
  manifestUnavailable,
  packNotFound,
  appVersionTooLow,
  downloadFailed,
  checksumMismatch,
  sizeMismatch,
  corruptZip,
  invalidPack,
  uninstallFailed,
  ioError,
}

/// Kontrollierter Fehler der Pack-Infrastruktur.
///
/// [packId] ist bei manifestweiten Fehlern leer (`''`).
class PackException implements Exception {
  final PackErrorKind kind;
  final String packId;
  final Object? cause;

  const PackException(this.kind, this.packId, [this.cause]);

  @override
  String toString() => 'PackException($kind, pack: '
      '"${packId.isEmpty ? '-' : packId}", cause: $cause)';
}

/// Ein Kurs-Pack-Eintrag im Manifest (Sprache + CEFR-Level, Ticket #108).
class PackEntry {
  /// Pack-ID `<lang>_<level>` (z. B. `de_a1`).
  final String id;
  final String lang;
  final String level;
  final String version;
  final String url;
  final int sizeBytes;
  final String sha256;
  final String minAppVersion;
  final List<String> contents;

  const PackEntry({
    required this.id,
    required this.lang,
    required this.level,
    required this.version,
    required this.url,
    required this.sizeBytes,
    required this.sha256,
    this.minAppVersion = '',
    this.contents = const [],
  });

  factory PackEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final parsed = parseCoursePackId(id);
    if (parsed == null) {
      throw FormatException('manifest: ungültige Pack-ID "$id"');
    }
    final lang = json['lang'] as String? ?? parsed.lang;
    final level = json['level'] as String? ?? parsed.level;
    if (lang != parsed.lang || level != parsed.level) {
      throw FormatException('manifest: id "$id" passt nicht zu lang '
          '"$lang" / level "$level"');
    }
    return PackEntry(
      id: id,
      lang: lang,
      level: level,
      version: json['version'] as String,
      url: json['url'] as String,
      sizeBytes: (json['size_bytes'] as num).toInt(),
      sha256: json['sha256'] as String,
      minAppVersion: json['min_app_version'] as String? ?? '',
      contents: [
        for (final c in (json['contents'] as List? ?? const [])) c as String,
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'lang': lang,
        'level': level,
        'version': version,
        'url': url,
        'size_bytes': sizeBytes,
        'sha256': sha256,
        'min_app_version': minAppVersion,
        'contents': contents,
      };
}

/// Geparstes Manifest mit allen Kurs-Pack-Einträgen.
class PackManifest {
  final int schemaVersion;
  final String version;
  final List<PackEntry> packs;

  const PackManifest({
    required this.schemaVersion,
    required this.version,
    required this.packs,
  });

  factory PackManifest.fromJson(Map<String, dynamic> json) {
    final rawPacks = json['packs'];
    if (rawPacks is! List) {
      throw const FormatException('manifest: "packs" ist keine Liste');
    }
    final packs = <PackEntry>[];
    final seen = <String>{};
    for (final raw in rawPacks) {
      final entry = PackEntry.fromJson(raw as Map<String, dynamic>);
      if (!seen.add(entry.id)) {
        throw FormatException('manifest: doppelte Pack-ID "${entry.id}"');
      }
      packs.add(entry);
    }
    return PackManifest(
      schemaVersion: (json['schema_version'] as num?)?.toInt() ?? 1,
      version: json['version']?.toString() ?? '',
      packs: packs,
    );
  }

  /// Eintrag zu [packId] oder `null`, falls nicht im Manifest.
  PackEntry? entryFor(String packId) {
    for (final p in packs) {
      if (p.id == packId) return p;
    }
    return null;
  }

  /// Alle Pack-IDs des Manifests.
  Set<String> get packIds => {for (final p in packs) p.id};
}

/// Ergebnis einer erfolgreichen Installation.
class PackInstallation {
  final PackEntry entry;

  /// Relativ zum App-Verzeichnis extrahierte Dateipfade (ohne `pack.json`).
  final List<String> extractedFiles;

  const PackInstallation({
    required this.entry,
    required this.extractedFiles,
  });
}

/// Kurs-Pack-Verwaltung (Ticket #108): Manifest laden, Kurse installieren
/// (Download → Grössenprüfung → SHA-256-Prüfung → Entpacken) und
/// deinstallieren.
///
/// Installierte Packs liegen unter `language_dict/<lang>_<category>/`,
/// `audio/<lang>/` und `grammar/grammar_<lang>/` im App-Datenverzeichnis
/// (flache Ablage aus Ticket #125). Ein Kurs-Pack enthält nur die Dateien
/// seines Levels; gemeinsame Audio-Dateien können in mehreren Packs liegen
/// (byte-identisch).
///
/// Der Installationsstatus wird über Marker-Dateien unter
/// `.pack_marker/<packId>.json` geführt. Jeder Marker speichert die
/// installierten Dateien, damit Update/Deinstallieren nur Dateien entfernen,
/// die kein ANDERER installierter Kurs nutzt. Benutzerdaten werden von
/// install/uninstall NIE angefasst.
abstract class PackManager {
  /// Lädt und parst die Manifeste ALLER Sprach-Repos und führt sie zu einem
  /// Kurskatalog zusammen.
  ///
  /// Ein einzelnes nicht erreichbares Sprach-Repo wird übersprungen (dessen
  /// Kurse fehlen dann); erst wenn kein Manifest verfügbar ist, wird
  /// [PackException] (`manifestUnavailable`) geworfen.
  Future<PackManifest> loadManifest();

  /// Installationsstatus von [packId] (ohne Netzwerkzugriff).
  Future<PackInstallStatus> installStatus(String packId);

  /// Bringt die Sprachdaten-Ablage auf das flache Layout aus Ticket #125
  /// (`language_dict/<lang>_<category>/…`).
  ///
  /// Läuft einmalig beim Start (vor der Sprach-Discovery) und ist idempotent:
  /// * Marker aus der früheren Doppelstruktur (`language_dict/<lang>/…`) werden
  ///   invalidiert – die betroffenen Kurse gelten danach als NICHT installiert
  ///   und werden gegen das neue Manifest neu installiert.
  /// * Zurückgebliebene Altordner `language_dict/<lang>/` werden entfernt.
  ///
  /// Fehler werden protokolliert und führen bewusst NICHT zum App-Abbruch: Da
  /// die Marker zuerst invalidiert werden, bleibt der Zustand „nicht
  /// installiert“ – nie ein stiller Halbzustand.
  Future<void> ensureDictLayout();

  /// Aktuelle App-Version als SemVer-String (z. B. `1.26.0` oder `1.26.0+56`),
  /// ermittelt über `package_info_plus`.
  ///
  /// Wirft [PackException] (`ioError`), falls die Version nicht ermittelt
  /// werden kann (z. B. fehlender Plugin-Kanal).
  Future<String> appVersion();

  /// SemVer-Vergleich (nur Major.Minor.Patch, Build nach `+` wird ignoriert):
  /// gibt `true` zurück, wenn [current] grösser oder gleich [required] ist.
  static bool isVersionAtLeast(String current, String required) {
    final a = _parseSemVer(current);
    final b = _parseSemVer(required);
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return true;
  }

  /// Zerlegt einen SemVer-String in `[major, minor, patch]` als Integer.
  /// Der Build-Teil nach `+` (z. B. `+56` in `1.26.0+56`) wird ignoriert.
  static List<int> _parseSemVer(String version) {
    final withoutBuild = version.contains('+')
        ? version.substring(0, version.indexOf('+'))
        : version;
    final parts = withoutBuild.split('.');
    final result = <int>[0, 0, 0];
    for (var i = 0; i < parts.length && i < 3; i++) {
      result[i] = int.tryParse(parts[i].trim()) ?? 0;
    }
    return result;
  }

  /// Alle installierten Kurs-Pack-IDs (`<lang>_<level>`).
  Future<Set<String>> installedPacks();

  /// Installierte Pack-Version je Pack-ID aus den Marker-Dateien
  /// (`.pack_marker/<packId>.json`, ohne Netzwerkzugriff).
  ///
  /// Packs, deren Marker keine lesbare `version` enthält, fehlen in der Map –
  /// der Aufrufer behandelt sie als veraltet.
  Future<Map<String, String>> installedPackVersions();

  /// Pack-IDs installierter Kurse, für die im Manifest eine neuere Version
  /// angeboten wird (Grundlage für die Update-Buttons pro Kurs).
  ///
  /// Netzwerk- und Manifestfehler führen zu einem LEEREN Set – die Startseite
  /// zeigt dann einfach keinen Update-Hinweis (kein Fehlerdialog beim Start).
  Future<Set<String>> packsWithUpdates();

  /// Installiert das Kurs-Pack [packId]: Manifest laden, ZIP von der
  /// unveränderlichen URL laden, Dateigrösse und SHA-256 gegen das Manifest
  /// prüfen, in das App-Datenverzeichnis entpacken, Marker setzen.
  ///
  /// [onProgress] wird – sofern gesetzt – unmittelbar vor jeder Phase
  /// aufgerufen: `downloading` vor dem Download, `verifying` vor der
  /// SHA-256-Prüfung, `extracting` vor dem Entpacken.
  ///
  /// Wirft [PackException] bei Netzwerk-, Prüfsummen- oder Paketfehlern.
  Future<PackInstallation> install(String packId,
      {void Function(PackInstallStep)? onProgress});

  /// Deinstalliert das Kurs-Pack [packId]: Marker und die zugehörigen Dateien
  /// werden gelöscht, sofern kein anderer installierter Kurs sie nutzt.
  /// Benutzerdaten bleiben unberührt.
  Future<void> uninstall(String packId);
}

// ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
// ██  Konkrete Implementierung
// ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀

class PackManagerImpl implements PackManager {
  final FileService _fileService;
  final http.Client _httpClient;

  /// Manifest-URLs aller Sprach-Repos (eine pro Kurssprache).
  final List<String> manifestUrls;

  static const Duration manifestTimeout = Duration(seconds: 30);
  static const Duration downloadTimeout = Duration(seconds: 120);

  static const String _markerDirName = '.pack_marker';
  static const String _tmpDirName = '.pack_tmp';

  /// Ablage-Layout der Sprachdaten, das diese App-Version versteht
  /// (Ticket #125: `language_dict/<lang>_<category>/…`).
  ///
  /// Marker ohne diese Kennung stammen aus der früheren Doppelstruktur
  /// (`language_dict/<lang>/<lang>_<category>/…`) und werden invalidiert.
  static const int dictLayoutVersion = 2;

  /// Guard-Datei: Alt-Layout wurde bereits invalidiert/aufgeräumt.
  static const String _layoutGuardName = '.migrated_dict_layout_v125';

  PackManagerImpl({
    required FileService fileService,
    http.Client? httpClient,
    List<String>? manifestUrls,
  })  : _fileService = fileService,
        _httpClient = httpClient ?? http.Client(),
        manifestUrls = manifestUrls ?? defaultPackManifestUrls();

  @override
  Future<PackManifest> loadManifest() async {
    final manifests = await Future.wait(
        [for (final url in manifestUrls) _fetchManifest(url)]);

    final packsById = <String, PackEntry>{};
    final versions = <String>{};
    final failedUrls = <String>[];

    for (var i = 0; i < manifests.length; i++) {
      final manifest = manifests[i];
      if (manifest == null) {
        failedUrls.add(manifestUrls[i]);
        continue;
      }
      versions.add(manifest.version);
      for (final entry in manifest.packs) {
        final existing = packsById[entry.id];
        if (existing == null) {
          packsById[entry.id] = entry;
          continue;
        }
        if (!_samePack(existing, entry)) {
          throw PackException(
            PackErrorKind.manifestUnavailable,
            entry.id,
            'doppelte Pack-ID mit abweichenden Daten (${manifestUrls[i]})',
          );
        }
        // Identische Doppel-Einträge (z. B. dasselbe Manifest unter mehreren
        // URLs) werden still zusammengeführt.
      }
    }

    if (packsById.isEmpty) {
      // Kein Sprach-Repo erreichbar bzw. kein gültiges Manifest: Die
      // Startseite zeigt dann wie bisher keine Install-Buttons.
      throw PackException(PackErrorKind.manifestUnavailable, '', failedUrls);
    }

    final packs = packsById.values.toList()..sort(_comparePacks);
    return PackManifest(
      schemaVersion: 2,
      version: versions.length == 1 ? versions.first : 'multi',
      packs: packs,
    );
  }

  /// Lädt und parst das Manifest EINER Sprach-Repo-URL.
  ///
  /// Liefert `null`, wenn das Repo nicht erreichbar oder das Manifest ungültig
  /// ist – ein einzelnes ausgefallenes Sprach-Repo blockiert die übrigen
  /// Sprachen nicht.
  Future<PackManifest?> _fetchManifest(String url) async {
    try {
      final response =
          await _httpClient.get(Uri.parse(url)).timeout(manifestTimeout);
      if (response.statusCode != 200) {
        log('pack_manager: Manifest $url nicht verfügbar '
            '(HTTP ${response.statusCode})');
        return null;
      }
      final decoded = json.decode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Manifest ist kein JSON-Objekt');
      }
      final manifest = PackManifest.fromJson(decoded);
      _validateManifestLanguage(url, manifest);
      return manifest;
    } catch (e) {
      log('pack_manager: Manifest $url unbrauchbar ($e)');
      return null;
    }
  }

  /// Stellt sicher, dass ein Manifest aus `learn_A_language_packs_<lang>`
  /// ausschliesslich Kurse dieser Sprache enthält.
  ///
  /// Bei anderen Hosts (z. B. Tests) entfällt die Prüfung.
  static void _validateManifestLanguage(String url, PackManifest manifest) {
    final repoLang = _repoLanguageForUrl(url);
    if (repoLang == null) return;
    for (final entry in manifest.packs) {
      if (entry.lang != repoLang) {
        throw FormatException('Manifest aus Repo "$repoLang" enthält Kurs '
            '"${entry.id}" für Sprache "${entry.lang}"');
      }
    }
  }

  /// Sprachcode aus einer Sprach-Repo-URL (`...packs_<lang>/main/...`).
  static String? _repoLanguageForUrl(String url) {
    const marker = 'learn_A_language_packs_';
    final start = url.indexOf(marker);
    if (start < 0) return null;
    final rest = url.substring(start + marker.length);
    final slash = rest.indexOf('/');
    if (slash <= 0) return null;
    final lang = rest.substring(0, slash);
    return RegExp(r'^[a-z]{2,3}$').hasMatch(lang) ? lang : null;
  }

  /// true, wenn zwei Manifest-Einträge denselben Kurs identisch beschreiben.
  static bool _samePack(PackEntry a, PackEntry b) =>
      a.id == b.id &&
      a.lang == b.lang &&
      a.level == b.level &&
      a.version == b.version &&
      a.url == b.url &&
      a.sizeBytes == b.sizeBytes &&
      a.sha256.toLowerCase() == b.sha256.toLowerCase() &&
      a.minAppVersion == b.minAppVersion;

  /// Stabile Sortierung: Kurssprachen-Reihenfolge, danach CEFR-Level.
  static int _comparePacks(PackEntry a, PackEntry b) {
    final order = courseCandidateCodes;
    final langA = order.indexOf(a.lang);
    final langB = order.indexOf(b.lang);
    final rankA = langA < 0 ? order.length : langA;
    final rankB = langB < 0 ? order.length : langB;
    if (rankA != rankB) return rankA.compareTo(rankB);
    return dictLevelTokens
        .indexOf(a.level)
        .compareTo(dictLevelTokens.indexOf(b.level));
  }

  @override
  Future<PackInstallStatus> installStatus(String packId) async {
    return await _isCurrentLayoutMarker(await _markerFile(packId))
        ? PackInstallStatus.installed
        : PackInstallStatus.notInstalled;
  }

  @override
  Future<void> ensureDictLayout() => _ensureLayoutCurrent();

  @override
  Future<Set<String>> installedPacks() async {
    final markerDir = Directory('${await _fileService.appDir}/$_markerDirName');
    if (!await markerDir.exists()) return {};
    final result = <String>{};
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final stem = _markerStem(entity);
      if (stem == null) continue;
      if (await _readMarkerDictLayout(entity) != dictLayoutVersion) continue;
      result.add(stem);
    }
    return result;
  }

  @override
  Future<Map<String, String>> installedPackVersions() async {
    final markerDir = Directory('${await _fileService.appDir}/$_markerDirName');
    if (!await markerDir.exists()) return {};
    final result = <String, String>{};
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final stem = _markerStem(entity);
      if (stem == null) continue;
      if (await _readMarkerDictLayout(entity) != dictLayoutVersion) continue;
      final version = await _readMarkerVersion(entity);
      if (version != null && version.isNotEmpty) result[stem] = version;
    }
    return result;
  }

  @override
  Future<Set<String>> packsWithUpdates() async {
    final installed = await installedPacks();
    if (installed.isEmpty) return {};

    final PackManifest manifest;
    try {
      manifest = await loadManifest();
    } on PackException catch (e) {
      // Offline/kaputtes Manifest: kein Update-Hinweis, kein UI-Fehler.
      log('pack_manager: Update-Prüfung übersprungen ($e)');
      return {};
    }

    final versions = await installedPackVersions();
    final result = <String>{};
    for (final packId in installed) {
      final entry = manifest.entryFor(packId);
      if (entry == null) continue; // Kurs nicht (mehr) im Manifest
      final current = versions[packId];
      // Ohne lesbare Version gilt das installierte Pack als veraltet.
      if (current == null ||
          !PackManager.isVersionAtLeast(current, entry.version)) {
        result.add(packId);
      }
    }
    return result;
  }

  @override
  Future<String> appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (e) {
      throw PackException(PackErrorKind.ioError, '', e);
    }
  }

  @override
  Future<PackInstallation> install(String packId,
      {void Function(PackInstallStep)? onProgress}) async {
    await _ensureLayoutCurrent();
    if (parseCoursePackId(packId) == null) {
      throw PackException(PackErrorKind.packNotFound, packId);
    }
    final manifest = await loadManifest();
    final entry = manifest.entryFor(packId);
    if (entry == null) {
      throw PackException(PackErrorKind.packNotFound, packId);
    }

    // 0) App-Versionsprüfung gemäss min_app_version – VOR jedem Download.
    //    Ist die App zu alt, wird der Download abgebrochen, bevor irgendwelche
    //    Netzwerk- oder Dateisystemzugriffe erfolgen. Die erforderliche Version
    //    steckt als [PackException.cause], damit die UI sie anzeigen kann.
    if (entry.minAppVersion.isNotEmpty &&
        !PackManager.isVersionAtLeast(
            await appVersion(), entry.minAppVersion)) {
      throw PackException(
          PackErrorKind.appVersionTooLow, packId, entry.minAppVersion);
    }

    final appDir = await _fileService.appDir;
    final tmpFile = File('$appDir/$_tmpDirName/$packId.zip');

    // 1) ZIP von der unveränderlichen URL laden.
    final http.Response response;
    try {
      onProgress?.call(PackInstallStep.downloading);
      await tmpFile.parent.create(recursive: true);
      response =
          await _httpClient.get(Uri.parse(entry.url)).timeout(downloadTimeout);
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.downloadFailed, packId, e);
    }
    if (response.statusCode != 200) {
      await _cleanupTmp(tmpFile);
      throw PackException(
          PackErrorKind.downloadFailed, packId, 'HTTP ${response.statusCode}');
    }
    try {
      await tmpFile.writeAsBytes(response.bodyBytes, flush: true);
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 1b) Grössenprüfung gegen das Manifest – schneller Fehlerfall bei
    //     unvollständigem Download, noch VOR der aufwendigen SHA-256-Prüfung.
    final int actualBytes;
    try {
      actualBytes = await tmpFile.length();
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.ioError, packId, e);
    }
    if (actualBytes != entry.sizeBytes) {
      await _cleanupTmp(tmpFile);
      throw PackException(
        PackErrorKind.sizeMismatch,
        packId,
        (expected: entry.sizeBytes, actual: actualBytes),
      );
    }

    // 2) SHA-256 gegen das Manifest prüfen – erst danach wird irgendetwas
    //    im App-Bereich verändert.
    final List<int> zipBytes;
    final String digest;
    try {
      onProgress?.call(PackInstallStep.verifying);
      zipBytes = await tmpFile.readAsBytes();
      digest = sha256.convert(zipBytes).toString();
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.ioError, packId, e);
    }
    if (digest.toLowerCase() != entry.sha256.toLowerCase()) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.checksumMismatch, packId,
          'erwartet ${entry.sha256}, berechnet $digest');
    }

    // 3) Entpacken mit Pfad-Sicherheit.
    final Archive archive;
    try {
      onProgress?.call(PackInstallStep.extracting);
      archive = ZipDecoder().decodeBytes(zipBytes);
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.corruptZip, packId, e);
    }

    // 4) pack.json VOR jedem Schreiben validieren: die id muss zur Kurs-ID
    //    passen. Erst danach werden bestehende Pack-Dateien entfernt – ein
    //    fehlerhaftes ZIP kann ein installiertes Pack also nie beschädigen.
    String? packJsonId;
    try {
      for (final f in archive) {
        if (!f.isFile) continue;
        final name = _zipEntryName(f.name);
        if (name == 'pack.json') {
          packJsonId = _parsePackJsonId(f.content as List<int>);
          continue;
        }
        // Alle Pfade VOR dem Löschen bestehender Pack-Daten validieren, damit
        // ein manipuliertes ZIP kein installiertes Pack entfernt.
        _assertSafeRelativePath(name);
      }
    } on FormatException catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.invalidPack, packId, e);
    }
    if (packJsonId != packId) {
      await _cleanupTmp(tmpFile);
      throw PackException(
          PackErrorKind.invalidPack,
          packId,
          'pack.json-id erwartet "$packId", gefunden '
          '"${packJsonId ?? 'kein pack.json im ZIP'}"');
    }

    // 5) Alte Dateien DIESES Kurses entfernen (Update ohne Altlasten), aber
    //    nur solche, die kein anderer installierter Kurs nutzt – gemeinsame
    //    Audio-Dateien liegen in mehreren Kurs-Packs.
    try {
      await _deleteOwnFiles(packId);
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 6) Entpacken mit Pfad-Sicherheit.
    final extracted = <String>[];
    try {
      for (final f in archive) {
        if (!f.isFile) continue; // Verzeichnisse werden implizit angelegt.
        final name = _zipEntryName(f.name);
        if (name == 'pack.json') {
          // Pack-Metadaten: bereits validiert, werden NICHT in den App-Bereich
          // geschrieben (kollidiert sonst über Kurse hinweg).
          continue;
        }
        final safePath = _assertSafeRelativePath(name);
        final target = File('$appDir/$safePath');
        await target.parent.create(recursive: true);
        await target.writeAsBytes(f.content as List<int>, flush: true);
        extracted.add(safePath);
      }
    } on PackException {
      await _cleanupTmp(tmpFile);
      rethrow;
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.invalidPack, packId, e);
    }

    // 7) Marker setzen (Status, installierte Version und Dateiliste).
    try {
      final marker = await _markerFile(packId);
      await marker.parent.create(recursive: true);
      await marker.writeAsString(
          json.encode({
            'id': packId,
            'version': entry.version,
            'dict_layout': dictLayoutVersion,
            'installed_at': DateTime.now().toIso8601String(),
            'files': extracted,
          }),
          flush: true);
    } catch (e) {
      await _cleanupTmp(tmpFile);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 8) Temporäre Datei entfernen.
    await _cleanupTmp(tmpFile);

    log('pack_manager: Kurs-Pack "$packId" (${entry.version}) installiert '
        '(${extracted.length} Dateien)');
    return PackInstallation(entry: entry, extractedFiles: extracted);
  }

  @override
  Future<void> uninstall(String packId) async {
    await _ensureLayoutCurrent();
    try {
      await _deleteOwnFiles(packId);
      await _deleteIfExists(await _markerFile(packId));
    } catch (e) {
      throw PackException(PackErrorKind.uninstallFailed, packId, e);
    }
    log('pack_manager: Kurs-Pack "$packId" deinstalliert');
  }

  Future<File> _markerFile(String packId) async {
    final appDir = await _fileService.appDir;
    return File('$appDir/$_markerDirName/$packId.json');
  }

  /// Pack-ID eines Markers; `null` für Guard-Dateien und Fremddateien.
  static String? _markerStem(File marker) {
    final name = _lastSegment(marker.path);
    if (!name.endsWith('.json')) return null;
    final stem = name.substring(0, name.length - 5);
    return parseCoursePackId(stem) == null ? null : stem;
  }

  /// Ablage-Layout aus einem Marker; `null` bei fehlender/unlesbarer Datei.
  ///
  /// Marker aus der früheren Doppelstruktur (Ticket #125) führen das Feld
  /// `dict_layout` nicht und gelten damit als veraltet.
  Future<int?> _readMarkerDictLayout(File marker) async {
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
  Future<bool> _isCurrentLayoutMarker(File marker) async =>
      await marker.exists() &&
      await _readMarkerDictLayout(marker) == dictLayoutVersion;

  /// Liest `version` aus einem Marker; `null` bei fehlender oder unlesbarer
  /// Datei (Aufrufer wertet das als „veraltet“).
  Future<String?> _readMarkerVersion(File marker) async {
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
  Future<List<String>> _readMarkerFiles(File marker) async {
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

  /// Union aller Dateien der ANDEREN installierten Kurs-Packs.
  Future<Set<String>> _filesOfOtherPacks(String packId) async {
    final markerDir = Directory('${await _fileService.appDir}/$_markerDirName');
    if (!await markerDir.exists()) return {};
    final result = <String>{};
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final stem = _markerStem(entity);
      if (stem == null || stem == packId) continue;
      if (await _readMarkerDictLayout(entity) != dictLayoutVersion) continue;
      result.addAll(await _readMarkerFiles(entity));
    }
    return result;
  }

  /// Löscht die eigenen Dateien eines Kurs-Packs, sofern kein anderer
  /// installierter Kurs sie nutzt (gemeinsames Audio).
  Future<void> _deleteOwnFiles(String packId) async {
    final marker = await _markerFile(packId);
    // Nur aktuelle Marker kennen die flache Ablage; Altlasten aus der
    // Doppelstruktur räumt [_ensureLayoutCurrent] auf.
    if (await _readMarkerDictLayout(marker) != dictLayoutVersion) return;
    final own = await _readMarkerFiles(marker);
    if (own.isEmpty) return;
    final others = await _filesOfOtherPacks(packId);
    for (final rel in own) {
      if (others.contains(rel)) continue;
      // Zentraler Pfadschutz (Ticket #43) – Marker-Inhalte sind nicht
      // vertrauenswürdiger als ZIP-Pfade.
      await _fileService.deleteFile(rel);
    }
  }

  Future<void> _deleteIfExists(File file) async {
    if (await file.exists()) await file.delete();
  }

  Future<void> _cleanupTmp(File tmpFile) async {
    try {
      if (await tmpFile.exists()) await tmpFile.delete();
      // Leeren tmp-Ordner mitentfernen; nicht leer (z. B. paralleler
      // Download) bleibt er bestehen und wird von Directory.delete geworfen.
      final parent = tmpFile.parent;
      if (await parent.exists()) await parent.delete();
    } catch (e) {
      log('pack_manager: tmp-Cleanup fehlgeschlagen: $e');
    }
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

  /// Pfadprüfung analog zu `FileService._assertSafeRelativePath` (Ticket #43):
  /// leere Pfade, NUL, absolute Pfade (auch Windows-Drives) sowie `..`/`.`
  /// Segmente (Slash ODER Backslash) werden abgelehnt.
  static String _assertSafeRelativePath(String relativePath) {
    if (relativePath.isEmpty) {
      throw const FormatException('Leerer ZIP-Pfad');
    }
    if (relativePath.contains('\x00') ||
        relativePath.startsWith('/') ||
        RegExp(r'^[A-Za-z]:[\\/]').hasMatch(relativePath)) {
      throw FormatException('Unerlaubter (absoluter) ZIP-Pfad: $relativePath');
    }
    final segments = relativePath.split(RegExp(r'[\\/]'));
    if (segments.any((s) => s == '..' || s == '.')) {
      throw FormatException(
          'Unerlaubte ZIP-Pfadsegmente (.. bzw. .): $relativePath');
    }
    return segments.join('/');
  }

  /// Letzter Pfadabschnitt (Dateiname/Ordner-Name).
  static String _lastSegment(String path) => path.split(RegExp(r'[\/]')).last;

  // ── Migration: Doppelstruktur (language_dict/<lang>/) → flache Ablage ──

  /// Führt die einmalige Layout-Migration aus (Ticket #125).
  ///
  /// Reihenfolge ist bewusst: ZUERST Marker invalidieren, DANN Altordner
  /// löschen. Scheitert das Aufräumen (z. B. gesperrte Datei), bleibt der
  /// Zustand „nicht installiert“ – der Nutzer installiert neu, statt einen
  /// scheinbar installierten, aber leeren Kurs zu sehen.
  Future<void> _ensureLayoutCurrent() async {
    try {
      final appDir = await _fileService.appDir;
      final guard = File('$appDir/$_markerDirName/$_layoutGuardName');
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
    final markerDir = Directory('$appDir/$_markerDirName');
    if (!await markerDir.exists()) return;
    final legacy = <File>[];
    await for (final entity in markerDir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = _lastSegment(entity.path);
      if (name.startsWith('.') || !name.endsWith('.json')) continue;
      if (await _readMarkerDictLayout(entity) == dictLayoutVersion) continue;
      legacy.add(entity);
    }
    for (final marker in legacy) {
      await _deleteIfExists(marker);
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
      final name = _lastSegment(entity.path);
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
      if (!_lastSegment(entity.path).startsWith('${code}_')) return false;
      hasCategoryDir = true;
    }
    return hasCategoryDir;
  }
}
