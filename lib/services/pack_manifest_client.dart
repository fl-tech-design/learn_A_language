import 'dart:async';
import 'dart:convert';
import 'dart:developer' show log;
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/language_registry.dart';
import 'network_status.dart';
import 'pack_models.dart';
import 'pack_paths.dart';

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

/// Lädt die Manifeste aller Sprach-Repos und führt sie zu EINEM Kurskatalog
/// zusammen.
///
/// Ausgelagert aus `pack_manager.dart` (Ticket #165, AK 1): Der Client kennt
/// nur Netzwerk, Verbindungsprüfung und Manifest-Parsing – keine Dateien, keine
/// Installation.
class PackManifestClient {
  final http.Client httpClient;
  final NetworkStatus networkStatus;

  /// Manifest-URLs aller Sprach-Repos (eine pro Kurssprache).
  final List<String> manifestUrls;

  /// Timeout einer einzelnen Manifest-Abfrage (Ticket #144: von 30 s auf 10 s
  /// gesenkt – „Netz ohne Antwort“ darf die Manifest-/Update-Prüfung nicht
  /// eine halbe Minute aufhalten).
  static const Duration defaultManifestTimeout = Duration(seconds: 10);

  /// Timeout einer einzelnen Manifest-Abfrage (injizierbar, damit Tests nicht
  /// auf das echte Timeout warten müssen).
  final Duration manifestTimeout;

  /// Laufende Manifest-Abfrage: parallele Aufrufer teilen sich das Ergebnis
  /// (Ticket #143 – die Startseite fragt Manifest, Updates und
  /// Muttersprachen-Pflege gleichzeitig ab).
  Future<PackManifest>? _manifestLoad;

  PackManifestClient({
    required this.httpClient,
    required this.networkStatus,
    required this.manifestUrls,
    this.manifestTimeout = defaultManifestTimeout,
  });

  /// Bündelt parallele Manifest-Abfragen (Ticket #143): Die Startseite fragt
  /// Manifest, Updates und Muttersprachen-Pflege gleichzeitig ab – alle teilen
  /// sich jetzt EINEN Batch (8 URLs) statt vier Batches (32 Anfragen).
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
    if (!await networkStatus.isOnline()) {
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
          await httpClient.get(Uri.parse(url)).timeout(manifestTimeout);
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
}
