import '../models/language_registry.dart';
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

  /// Zu wenig freier Speicherplatz für Download und Installation (Ticket #133).
  insufficientStorage,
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

  /// true, wenn dieser Eintrag das **Audio-Paket** des Kurses beschreibt
  /// (`<lang>_<level>_audio`, Ticket #168). Es enthält nur `audio/<lang>/…`;
  /// das Text-Paket `<lang>_<level>` (Wörterbücher + Grammatik) bleibt der
  /// Kurs-Eintrag.
  final bool isAudio;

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
    this.isAudio = false,
  });

  factory PackEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final parsed = parsePackId(id);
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
      isAudio: parsed.audio,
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

/// SemVer-Vergleich (nur Major.Minor.Patch, Build nach `+` wird ignoriert):
/// gibt `true` zurück, wenn [current] grösser oder gleich [required] ist.
bool semVerAtLeast(String current, String required) {
  final a = parseSemVer(current);
  final b = parseSemVer(required);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return true;
}

/// Zerlegt einen SemVer-String in `[major, minor, patch]` als Integer.
/// Der Build-Teil nach `+` (z. B. `+56` in `1.26.0+56`) wird ignoriert.
List<int> parseSemVer(String version) {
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
