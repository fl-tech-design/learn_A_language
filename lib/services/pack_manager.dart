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
import 'network_status.dart';
import 'pack_paths.dart';
import 'storage_space.dart';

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
///
/// Installation und Deinstallation sind transaktional abgesichert
/// (Ticket #127): Neue Dateien werden zuerst in ein Staging-Verzeichnis unter
/// `.pack_tmp/<packId>/` entpackt und geprüft. Die Aktivierung sichert
/// bestehende Zieldateien in ein Backup und verschiebt die neuen Dateien an
/// ihren Platz; der atomar geschriebene Marker ist der Commit-Punkt. Bricht
/// eine Operation ab (Fehler oder App-Abbruch), wird der alte Zustand beim
/// nächsten Start über `recoverInterruptedOperations()` wiederhergestellt.
abstract class PackManager {
  /// Lädt und parst die Manifeste ALLER Sprach-Repos und führt sie zu einem
  /// Kurskatalog zusammen.
  ///
  /// Ticket #143: VOR der Abfrage wird die Verbindung geprüft. Ohne Netz wird
  /// sofort [PackException] (`manifestUnavailable`) geworfen – die App wartet
  /// offline nicht auf HTTP-Timeouts. Parallele Aufrufer teilen sich EINE
  /// Abfrage.
  ///
  /// Ein einzelnes nicht erreichbares Sprach-Repo wird übersprungen (dessen
  /// Kurse fehlen dann); erst wenn kein Manifest verfügbar ist, wird
  /// [PackException] (`manifestUnavailable`) geworfen.
  ///
  /// Ticket #144: Antwortet das Netz nicht (Captive Portal, blockierter Host),
  /// beendet ein Netz-/Timeout-Fehler das Warten sofort – die Abfrage ist nach
  /// dem Manifest-Timeout (10 s) spätestens beendet, statt bis zu 30 s zu
  /// hängen. Bereits eingetroffene Manifeste werden weiterverwendet.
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

  /// Erkennt abgebrochene Paket-Operationen (Install/Update/Uninstall) aus
  /// früheren Läufen und stellt einen konsistenten Zustand wieder her
  /// (Ticket #127).
  ///
  /// Läuft beim Start vor der Sprach-Discovery und ist idempotent:
  /// * Eine angefangene Installation ohne Marker-Commit wird aus dem Backup
  ///   zurückgerollt – alte Dateien und alter Marker bleiben erhalten.
  /// * Eine bereits committete Installation wird nur noch aufgeräumt.
  /// * Eine angefangene Deinstallation wird – falls der Marker schon entfernt
  ///   ist – fertiggestellt, sonst verworfen (es wurde noch nichts gelöscht).
  /// * Verwaiste temporäre Dateien/Ordner unter `.pack_tmp/` werden entfernt.
  ///
  /// Fehler werden protokolliert und führen bewusst NICHT zum App-Abbruch.
  Future<void> recoverInterruptedOperations();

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

  /// Installiert (oder aktualisiert) das Kurs-Pack [packId] transaktional:
  /// Manifest laden, freien Speicherplatz prüfen, ZIP von der unveränderlichen
  /// URL streamend in den tmp-Bereich laden (Prüfsumme entsteht dabei),
  /// Dateigrösse und SHA-256 gegen das Manifest prüfen, ZIP-Inhalt
  /// validieren, in ein Staging-Verzeichnis entpacken und vollständig prüfen,
  /// erst danach aktivieren (bestehende Zieldateien ins Backup, neue Dateien
  /// an ihren Platz) und den Marker atomar schreiben.
  ///
  /// Ticket #133: Download und Entpacken laufen streamend – die RAM-Spitze
  /// hängt an der grössten Einzeldatei, nicht an der Paketgrösse. Reicht der
  /// freie Speicherplatz nicht (2 × ZIP + 10 %), bricht die Installation mit
  /// [PackErrorKind.insufficientStorage] ab, BEVOR Daten geladen werden.
  ///
  /// Schlägt ein Schritt fehl, bleibt die bestehende Installation erhalten
  /// (Rollback). Bricht der Prozess ab, stellt
  /// [recoverInterruptedOperations] beim nächsten Start den alten Zustand
  /// wieder her.
  ///
  /// [onProgress] wird – sofern gesetzt – unmittelbar vor jeder Phase
  /// aufgerufen: `downloading` vor dem Download, `verifying` vor der
  /// SHA-256-Prüfung, `extracting` vor dem Entpacken ins Staging.
  ///
  /// Wirft [PackException] bei Netzwerk-, Prüfsummen-, Paket- oder
  /// Dateisystemfehlern.
  Future<PackInstallation> install(String packId,
      {void Function(PackInstallStep)? onProgress});

  /// Deinstalliert das Kurs-Pack [packId] transaktional: Die zu löschenden
  /// Dateien werden zuerst bestimmt (ohne Dateien, die ein anderer
  /// installierter Kurs nutzt) und in einem Journal festgehalten, dann wird
  /// der Marker als Commit-Punkt entfernt und erst danach werden die Dateien
  /// gelöscht. Ein Abbruch wird von [recoverInterruptedOperations] beim
  /// nächsten Start bereinigt. Benutzerdaten bleiben unberührt.
  Future<void> uninstall(String packId);
}

// ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
// ██  Konkrete Implementierung
// ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀

/// Ergebnis eines Manifest-Batches (Ticket #144): das je URL geladene Manifest
/// (`null` = nicht erreichbar oder ungültig) und – falls das Netz nicht
/// antwortete – die auslösende Ursache.
class _ManifestBatch {
  final List<PackManifest?> manifests;
  final Object? networkError;

  const _ManifestBatch(this.manifests, {this.networkError});
}

/// Signal aus [_fetchManifest]: Das Netz hat nicht geantwortet (Timeout,
/// Socket-/Client-Fehler) – anders als ein einzelnes kaputtes Repo, das nur
/// dessen Kurse kostet (Ticket #108).
class _ManifestNetworkError implements Exception {
  final Object cause;

  const _ManifestNetworkError(this.cause);

  @override
  String toString() => 'ManifestNetworkError($cause)';
}

class PackManagerImpl implements PackManager {
  final FileService _fileService;
  final http.Client _httpClient;

  /// Verbindungsprüfung vor jeder Manifest-Abfrage (Ticket #143).
  final NetworkStatus _networkStatus;

  /// Abfrage des freien Speicherplatzes für die Vorab-Prüfung (Ticket #133).
  final StorageSpace _storageSpace;

  /// Manifest-URLs aller Sprach-Repos (eine pro Kurssprache).
  final List<String> manifestUrls;

  /// Laufende Manifest-Abfrage: parallele Aufrufer teilen sich das Ergebnis
  /// (Ticket #143 – die Startseite fragt Manifest, Updates und
  /// Muttersprachen-Pflege gleichzeitig ab).
  Future<PackManifest>? _manifestLoad;

  /// Timeout einer einzelnen Manifest-Abfrage (Ticket #144: von 30 s auf 10 s
  /// gesenkt – „Netz ohne Antwort“ darf die Manifest-/Update-Prüfung nicht
  /// eine halbe Minute aufhalten).
  static const Duration defaultManifestTimeout = Duration(seconds: 10);
  static const Duration downloadTimeout = Duration(seconds: 120);

  /// Timeout einer einzelnen Manifest-Abfrage (injizierbar, damit Tests nicht
  /// auf das echte Timeout warten müssen).
  final Duration manifestTimeout;

  static const String _markerDirName = '.pack_marker';
  static const String _tmpDirName = '.pack_tmp';

  /// Journal-Dateiname der laufenden Transaktion unter `.pack_tmp/<packId>/`.
  static const String _txnFileName = 'txn.json';

  /// Staging-Unterordner (neu entpackte Dateien vor der Aktivierung).
  static const String _stagingDirName = 'staging';

  /// Backup-Unterordner (gesicherte Zieldateien während der Aktivierung).
  static const String _backupDirName = 'backup';

  /// Dateiname des heruntergeladenen ZIP im tmp-Bereich.
  static const String _zipFileName = 'download.zip';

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
    StorageSpace? storageSpace,
    NetworkStatus? networkStatus,
    this.manifestTimeout = defaultManifestTimeout,
  })  : _fileService = fileService,
        _httpClient = httpClient ?? http.Client(),
        _networkStatus = networkStatus ?? NetworkStatusImpl(),
        _storageSpace = storageSpace ?? const PlatformStorageSpace(),
        manifestUrls = manifestUrls ?? defaultPackManifestUrls();

  /// Bündelt parallele Manifest-Abfragen (Ticket #143): Die Startseite fragt
  /// Manifest, Updates und Muttersprachen-Pflege gleichzeitig ab – alle teilen
  /// sich jetzt EINEN Batch (8 URLs) statt vier Batches (32 Anfragen).
  @override
  Future<PackManifest> loadManifest() {
    final running = _manifestLoad;
    if (running != null) return running;
    final load = _loadManifestOnce();
    _manifestLoad = load;
    load.then<void>((_) => _clearManifestLoad(load),
        onError: (Object _) => _clearManifestLoad(load));
    return load;
  }

  void _clearManifestLoad(Future<PackManifest> load) {
    if (identical(_manifestLoad, load)) _manifestLoad = null;
  }

  /// Eigentliche Manifest-Abfrage. Ticket #143: Ist keine Verbindung
  /// vorhanden, wird KEINE HTTP-Anfrage gestartet – der Aufrufer bekommt
  /// sofort `manifestUnavailable`, statt auf HTTP-Timeouts zu warten.
  ///
  /// Ticket #144: Antwortet das Netz nicht, endet das Warten beim ersten
  /// Netz-/Timeout-Fehler; bis dahin eingetroffene Manifeste werden
  /// zusammengeführt (siehe [_fetchAllManifests]).
  Future<PackManifest> _loadManifestOnce() async {
    if (!await _networkStatus.isOnline()) {
      log('pack_manager: offline – Manifest-/Update-Prüfung ausgesetzt');
      throw PackException(PackErrorKind.manifestUnavailable, '', manifestUrls);
    }

    final batch = await _fetchAllManifests();
    final manifests = batch.manifests;
    if (batch.networkError != null) {
      log('pack_manager: Netz ohne Antwort – Manifest-Batch vorzeitig beendet '
          '(${batch.networkError})');
    }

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

  /// Lädt alle Manifeste parallel und wartet dabei NICHT auf die langsamste
  /// Abfrage, wenn das Netz zwar besteht, aber nicht antwortet (Ticket #144).
  ///
  /// Endet eine Abfrage mit einem Netz-/Timeout-Fehler, wird das Warten
  /// beendet. Bis dahin eingetroffene Manifeste bleiben erhalten, damit ein
  /// einzelnes ausgefallenes Repo die übrigen Sprachen nicht blockiert
  /// (Ticket #108); ist nichts eingetroffen, wirft der Aufrufer sofort
  /// `manifestUnavailable`. HTTP-Fehler und ungültige Manifeste eines
  /// einzelnen Repos beenden den Batch nicht.
  Future<_ManifestBatch> _fetchAllManifests() {
    final results = List<PackManifest?>.filled(manifestUrls.length, null);
    if (manifestUrls.isEmpty) {
      return Future<_ManifestBatch>.value(_ManifestBatch(results));
    }

    final done = Completer<_ManifestBatch>();
    var pending = manifestUrls.length;

    for (var i = 0; i < manifestUrls.length; i++) {
      final index = i;
      final url = manifestUrls[index];
      _fetchManifest(url).then<void>((manifest) {
        if (done.isCompleted) return;
        results[index] = manifest;
        pending--;
        if (pending == 0) done.complete(_ManifestBatch(results));
      }, onError: (Object error) {
        if (done.isCompleted) return;
        if (error is _ManifestNetworkError) {
          log('pack_manager: Manifest-Abfrage für $url abgebrochen '
              '(${error.cause}) – restliche Antworten werden nicht abgewartet');
          done.complete(_ManifestBatch(results, networkError: error.cause));
          return;
        }
        // Fehler ausserhalb der Netzwerk-Schicht (z. B. Programmierfehler in
        // der Auswertung): wie ein ausgefallenes Repo behandeln.
        results[index] = null;
        pending--;
        if (pending == 0) done.complete(_ManifestBatch(results));
      });
    }

    return done.future;
  }

  /// Lädt und parst das Manifest EINER Sprach-Repo-URL.
  ///
  /// Liefert `null`, wenn das Repo nicht erreichbar oder das Manifest ungültig
  /// ist – ein einzelnes ausgefallenes Sprach-Repo blockiert die übrigen
  /// Sprachen nicht.
  ///
  /// Netz-/Timeout-Fehler werden dagegen als [_ManifestNetworkError]
  /// weitergegeben (Ticket #144): Sie betreffen alle Repos und beenden den
  /// Batch, statt den vollen Timeout abzuwarten.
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
    } on TimeoutException catch (e) {
      throw _ManifestNetworkError(e);
    } on SocketException catch (e) {
      throw _ManifestNetworkError(e);
    } on http.ClientException catch (e) {
      throw _ManifestNetworkError(e);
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
  Future<void> recoverInterruptedOperations() =>
      _recoverInterruptedOperations();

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
    await _recoverInterruptedOperations();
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
    final packTmpDir = Directory('$appDir/$_tmpDirName/$packId');
    final zipFile = File('${packTmpDir.path}/$_zipFileName');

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
      await _cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }
    if (actualBytes != entry.sizeBytes) {
      await _cleanupPackTmp(packTmpDir);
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
      await _cleanupPackTmp(packTmpDir);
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
      await _cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }
    final List<String> newFiles;
    final stagingRoot = Directory('${packTmpDir.path}/$_stagingDirName');
    try {
      newFiles = await _extractValidatedZip(
        packId: packId,
        zipInput: zipInput,
        stagingRoot: stagingRoot,
        onProgress: onProgress,
      );
    } on PackException {
      await _closeQuietly(zipInput);
      await _cleanupPackTmp(packTmpDir);
      rethrow;
    } catch (e) {
      await _closeQuietly(zipInput);
      await _cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.corruptZip, packId, e);
    }
    await _closeQuietly(zipInput);

    // 4)+5) Inhalt validieren und in das Staging-Verzeichnis entpacken –
    //       beides passiert in _extractValidatedZip (Ticket #127/#133).

    // 6) Transaktionsplan: Frühere Dateien dieses Kurses werden nur angefasst,
    //    wenn kein anderer installierter Kurs sie nutzt (gemeinsames Audio).
    final marker = await _markerFile(packId);
    final oldFiles = await _readMarkerDictLayout(marker) == dictLayoutVersion
        ? await _readMarkerFiles(marker)
        : const <String>[];
    final others = await _filesOfOtherPacks(packId);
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
        final safe = _assertSafeRelativePath(rel);
        if (await File('$appDir/$safe').exists()) backupFiles.add(safe);
      } on FormatException catch (e) {
        log('pack_manager: ungültiger Marker-Pfad "$rel" ignoriert ($e)');
      }
    }

    final txn = _PackTransaction(
      mode: _TxnMode.install,
      packId: packId,
      txnId: '${DateTime.now().microsecondsSinceEpoch}',
      version: entry.version,
      newFiles: newFiles,
      backupFiles: backupFiles,
    );
    try {
      await _writeTxn(packTmpDir, txn);
    } catch (e) {
      await _cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 7) Aktivierung: Bestehende Zieldateien ins Backup verschieben, danach
    //    die neuen Dateien aus dem Staging an ihren Platz verschieben
    //    (rename innerhalb desselben Dateisystems). Bei einem Fehler wird der
    //    alte Zustand vollständig wiederhergestellt.
    try {
      for (final rel in backupFiles) {
        final target = File('$appDir/$rel');
        final backup = File('${packTmpDir.path}/$_backupDirName/$rel');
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
      final rolledBack = await _rollbackInstall(appDir, packTmpDir, txn);
      log('pack_manager: Aktivierung von "$packId" fehlgeschlagen ($e), '
          'Rollback ${rolledBack ? 'erfolgreich' : 'unvollständig'}');
      if (rolledBack) await _cleanupPackTmp(packTmpDir);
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
            'dict_layout': dictLayoutVersion,
            'installed_at': DateTime.now().toIso8601String(),
            'files': newFiles,
            'txn_id': txn.txnId,
          }),
          flush: true);
      await markerTmp.rename(marker.path);
    } catch (e) {
      await _deleteFileQuietly(File('${marker.path}.tmp'));
      final rolledBack = await _rollbackInstall(appDir, packTmpDir, txn);
      log('pack_manager: Marker für "$packId" nicht schreibbar ($e), '
          'Rollback ${rolledBack ? 'erfolgreich' : 'unvollständig'}');
      if (rolledBack) await _cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.ioError, packId, e);
    }

    // 9) Nach dem Commit: Staging, Backup und Journal entfernen. Fehler hier
    //    sind unkritisch – die Start-Recovery räumt Reste auf.
    await _cleanupPackTmp(packTmpDir);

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
    final available = await _storageSpace.availableBytes(appDir);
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
    final digestSink = _DigestSink();
    final shaSink = sha256.startChunkedConversion(digestSink);
    IOSink? sink;
    var received = 0;
    try {
      onProgress?.call(PackInstallStep.downloading);
      await packTmpDir.create(recursive: true);
      sink = zipFile.openWrite();
      final response = await _httpClient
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
      await _cleanupPackTmp(packTmpDir);
      rethrow;
    } on FileSystemException catch (e) {
      await _closeSinkQuietly(sink);
      await _cleanupPackTmp(packTmpDir);
      throw _ioPackException(entry.id, e);
    } catch (e) {
      await _closeSinkQuietly(sink);
      await _cleanupPackTmp(packTmpDir);
      throw PackException(PackErrorKind.downloadFailed, entry.id, e);
    }
    final digest = digestSink.value;
    if (digest == null) {
      await _cleanupPackTmp(packTmpDir);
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
        final safePath = _assertSafeRelativePath(name);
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

  @override
  Future<void> uninstall(String packId) async {
    await _ensureLayoutCurrent();
    await _recoverInterruptedOperations();
    final appDir = await _fileService.appDir;
    final marker = await _markerFile(packId);
    final packTmpDir = Directory('$appDir/$_tmpDirName/$packId');

    try {
      // Zu löschende Dateien VOR dem Marker-Entfernen bestimmen: nur Dateien
      // dieses Kurses, die kein anderer installierter Kurs nutzt.
      final own = await _readMarkerDictLayout(marker) == dictLayoutVersion
          ? await _readMarkerFiles(marker)
          : const <String>[];
      final others = await _filesOfOtherPacks(packId);
      final toDelete = <String>[
        for (final rel in own.toSet())
          if (!others.contains(rel)) rel,
      ];

      // Journal schreiben, damit ein Abbruch nach dem Marker-Entfernen beim
      // nächsten Start fertiggestellt wird (Ticket #127).
      final txn = _PackTransaction(
        mode: _TxnMode.uninstall,
        packId: packId,
        txnId: '${DateTime.now().microsecondsSinceEpoch}',
        version: '',
        deleteFiles: toDelete,
      );
      await packTmpDir.create(recursive: true);
      await _writeTxn(packTmpDir, txn);

      // Commit-Punkt: Marker entfernen → der Kurs gilt als nicht installiert.
      await _deleteIfExists(marker);

      var allDeleted = true;
      for (final rel in toDelete) {
        try {
          await _fileService.deleteFile(rel);
        } catch (e) {
          allDeleted = false;
          log('pack_manager: Löschen von "$rel" fehlgeschlagen ($e)');
        }
      }
      if (allDeleted) {
        await _cleanupPackTmp(packTmpDir);
      } else {
        // Journal behalten: die Start-Recovery versucht das Löschen erneut.
        log('pack_manager: Deinstallation "$packId" unvollständig – Journal '
            'bleibt für die Recovery');
      }
    } on PackException {
      rethrow;
    } catch (e) {
      await _cleanupPackTmp(packTmpDir);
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

  Future<void> _deleteIfExists(File file) async {
    if (await file.exists()) await file.delete();
  }

  // ── Transaktion: Journal, Rollback, Recovery (Ticket #127) ──

  /// Schreibt das Transaktions-Journal atomar (tmp + rename).
  Future<void> _writeTxn(Directory packTmpDir, _PackTransaction txn) async {
    final file = File('${packTmpDir.path}/$_txnFileName');
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(json.encode(txn.toJson()), flush: true);
    await tmp.rename(file.path);
  }

  /// Liest das Journal; `null` bei fehlender/unlesbarer Datei.
  Future<_PackTransaction?> _readTxn(File txnFile) async {
    try {
      final decoded = json.decode(await txnFile.readAsString());
      if (decoded is Map<String, dynamic>) {
        return _PackTransaction.fromJson(decoded);
      }
    } catch (e) {
      log('pack_manager: Journal ${txnFile.path} unlesbar ($e)');
    }
    return null;
  }

  /// `txn_id` aus einem Marker; `null` bei fehlender/unlesbarer Datei.
  Future<String?> _readMarkerTxnId(File marker) async {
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

  /// Stellt den alten Zustand einer nicht committeten Installation wieder
  /// her: neu platzierte Dateien ohne Backup werden gelöscht, gesicherte
  /// Dateien zurück an ihren Platz verschoben.
  ///
  /// Rückgabe `true`, wenn alle Schritte fehlerfrei waren. Ist sie `false`,
  /// bleibt das Journal für einen weiteren Recovery-Versuch liegen.
  Future<bool> _rollbackInstall(
      String appDir, Directory packTmpDir, _PackTransaction txn) async {
    var ok = true;
    final backupSet = txn.backupFiles.toSet();
    for (final rel in txn.newFiles) {
      if (backupSet.contains(rel)) continue;
      try {
        final safe = _assertSafeRelativePath(rel);
        await _fileService.deleteFile(safe);
      } catch (e) {
        ok = false;
        log('pack_manager: Rollback: Löschen von "$rel" fehlgeschlagen ($e)');
      }
    }
    for (final rel in txn.backupFiles) {
      try {
        final safe = _assertSafeRelativePath(rel);
        final backup = File('${packTmpDir.path}/$_backupDirName/$safe');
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
  Future<bool> _finishUninstallFiles(_PackTransaction txn) async {
    var ok = true;
    for (final rel in txn.deleteFiles) {
      try {
        final safe = _assertSafeRelativePath(rel);
        await _fileService.deleteFile(safe);
      } catch (e) {
        ok = false;
        log('pack_manager: Recovery: Löschen von "$rel" fehlgeschlagen ($e)');
      }
    }
    return ok;
  }

  /// Räumt abgebrochene Paket-Operationen aus früheren Läufen auf (Ticket
  /// #127). Fehler werden geloggt und nie an den Aufrufer geworfen.
  Future<void> _recoverInterruptedOperations() async {
    try {
      final appDir = await _fileService.appDir;
      final tmpRoot = Directory('$appDir/$_tmpDirName');
      if (!await tmpRoot.exists()) return;

      final entities = await tmpRoot.list(followLinks: false).toList();
      for (final entity in entities) {
        final name = _lastSegment(entity.path);
        if (entity is! Directory || parseCoursePackId(name) == null) {
          // Fremd-/Altlast (z. B. `.pack_tmp/<packId>.zip`): gefahrlos weg.
          if (entity is Directory) {
            await _deleteDirectoryQuietly(entity);
          } else if (entity is File) {
            await _deleteFileQuietly(entity);
          }
          continue;
        }
        await _recoverPackTmp(appDir, name, entity);
      }
      await _removeTmpRootIfEmpty(tmpRoot);
    } catch (e) {
      log('pack_manager: Recovery fehlgeschlagen ($e)');
    }
  }

  /// Recovery für den tmp-Bereich EINES Kurs-Packs.
  Future<void> _recoverPackTmp(
      String appDir, String packId, Directory packTmpDir) async {
    final txnFile = File('${packTmpDir.path}/$_txnFileName');
    if (!await txnFile.exists()) {
      // Ohne Journal wurde in die Live-Daten nie geschrieben (die Aktivierung
      // beginnt erst nach dem Journal) – reine Altlast.
      await _deleteDirectoryQuietly(packTmpDir);
      return;
    }
    final txn = await _readTxn(txnFile);
    if (txn == null || txn.packId != packId) {
      log('pack_manager: Journal ${txnFile.path} unbrauchbar – tmp wird '
          'verworfen');
      await _deleteDirectoryQuietly(packTmpDir);
      return;
    }

    final marker = await _markerFile(packId);
    switch (txn.mode) {
      case _TxnMode.install:
        final markerTxn = await _readMarkerTxnId(marker);
        if (markerTxn != null && markerTxn == txn.txnId) {
          // Marker-Commit war bereits erfolgreich → nur noch aufräumen.
          log('pack_manager: Installation "$packId" war aktiviert – räume '
              'nur auf');
        } else {
          final rolledBack = await _rollbackInstall(appDir, packTmpDir, txn);
          if (!rolledBack) {
            log('pack_manager: Rollback von "$packId" unvollständig – '
                'Journal bleibt für den nächsten Start');
            return;
          }
          log('pack_manager: abgebrochene Installation "$packId" '
              'zurückgerollt');
        }
        break;
      case _TxnMode.uninstall:
        if (await marker.exists()) {
          // Marker existiert noch: Deinstallation war nicht committet → es
          // wurde noch keine Datei gelöscht.
          log('pack_manager: abgebrochene Deinstallation "$packId" verworfen');
        } else {
          final done = await _finishUninstallFiles(txn);
          if (!done) {
            log('pack_manager: Deinstallation "$packId" weiterhin '
                'unvollständig – Journal bleibt für den nächsten Start');
            return;
          }
          log('pack_manager: Deinstallation "$packId" abgeschlossen');
        }
        break;
    }
    await _deleteDirectoryQuietly(packTmpDir);
  }

  Future<void> _cleanupPackTmp(Directory packTmpDir) async {
    try {
      await _deleteDirectoryQuietly(packTmpDir);
      await _removeTmpRootIfEmpty(packTmpDir.parent);
    } catch (e) {
      log('pack_manager: tmp-Cleanup fehlgeschlagen: $e');
    }
  }

  Future<void> _deleteDirectoryQuietly(Directory dir) async {
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      log('pack_manager: Löschen von ${dir.path} fehlgeschlagen: $e');
    }
  }

  Future<void> _deleteFileQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      log('pack_manager: Löschen von ${file.path} fehlgeschlagen: $e');
    }
  }

  Future<void> _removeTmpRootIfEmpty(Directory tmpRoot) async {
    try {
      if (await tmpRoot.exists() && await tmpRoot.list().isEmpty) {
        await tmpRoot.delete();
      }
    } catch (e) {
      log('pack_manager: tmp-Ordner nicht entfernbar ($e)');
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

/// Modus einer Paket-Transaktion (Ticket #127).
enum _TxnMode { install, uninstall }

/// Journal einer Paket-Transaktion (Ticket #127).
///
/// Liegt unter `.pack_tmp/<packId>/txn.json` und beschreibt, wie eine
/// unterbrochene Operation fortgesetzt oder zurückgerollt wird.
class _PackTransaction {
  final _TxnMode mode;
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

  const _PackTransaction({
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

  static _PackTransaction? fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'];
    final packId = json['pack_id'];
    final txnId = json['txn_id'];
    if (modeName is! String || packId is! String || txnId is! String) {
      return null;
    }
    if (packId.isEmpty || txnId.isEmpty) return null;
    final _TxnMode mode;
    if (modeName == _TxnMode.install.name) {
      mode = _TxnMode.install;
    } else if (modeName == _TxnMode.uninstall.name) {
      mode = _TxnMode.uninstall;
    } else {
      return null;
    }
    List<String> stringList(Object? raw) => [
          if (raw is List)
            for (final e in raw)
              if (e is String && e.isNotEmpty) e,
        ];
    return _PackTransaction(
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

/// Sammelt das Ergebnis einer laufenden Hash-Berechnung (Ticket #133).
///
/// Wird von [PackManagerImpl._downloadToFile] als Sink an
/// `sha256.startChunkedConversion` übergeben: Der Digest steht nach
/// `close()` des Chunked-Sinks in [value].
class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
