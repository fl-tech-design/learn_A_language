/// Kurs-Pack-Verwaltung (Ticket #108, #165).
///
/// Diese Datei ist die Fassade: Sie beschreibt die öffentliche API, bündelt die
/// Bausteine und leitet an sie weiter. Die Arbeitsteilung (Ticket #165, AK 1):
///
/// * `pack_models.dart` – Manifest-Modelle, Enums, [PackException], URLs.
/// * `pack_manifest_client.dart` – Manifest-Abfrage über alle Sprach-Repos.
/// * `pack_layout.dart` – Marker-Dateien, tmp-Bereich, Pfadprüfung.
/// * `pack_transaction.dart` – Journal, Rollback, Uninstall-Nachlauf.
/// * `pack_installer.dart` – Download, Prüfungen, ZIP, Staging, Aktivierung.
/// * `pack_recovery.dart` – Start-Recovery und Layout-Migration.
///
/// Die Modelle werden über diese Datei re-exportiert, damit bestehende Importe
/// (`services/pack_manager.dart`) unverändert funktionieren.
library;

import 'dart:developer' show log;

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'file_service.dart';
import 'network_status.dart';
import 'pack_installer.dart';
import 'pack_layout.dart';
import 'pack_manifest_client.dart';
import 'pack_models.dart';
import 'pack_recovery.dart';
import 'storage_space.dart';

export 'pack_models.dart';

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
  static bool isVersionAtLeast(String current, String required) =>
      semVerAtLeast(current, required);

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

class PackManagerImpl implements PackManager {
  late final PackLayout _layout;
  late final PackManifestClient _manifestClient;
  late final PackInstaller _installer;
  late final PackRecovery _recovery;

  /// Timeout einer Manifest-Abfrage (siehe [PackManifestClient]).
  static const Duration defaultManifestTimeout =
      PackManifestClient.defaultManifestTimeout;

  /// Timeout eines Downloads (siehe [PackInstaller]).
  static const Duration downloadTimeout = PackInstaller.downloadTimeout;

  /// Ablage-Layout der Sprachdaten (siehe [PackLayout]).
  static const int dictLayoutVersion = PackLayout.dictLayoutVersion;

  /// Benötigter freier Platz für eine Installation (Ticket #133).
  static int requiredFreeBytes(int zipBytes) =>
      PackInstaller.requiredFreeBytes(zipBytes);

  PackManagerImpl({
    required FileService fileService,
    http.Client? httpClient,
    List<String>? manifestUrls,
    StorageSpace? storageSpace,
    NetworkStatus? networkStatus,
    Duration manifestTimeout = defaultManifestTimeout,
  }) {
    final client = httpClient ?? http.Client();
    _layout = PackLayout(fileService);
    _manifestClient = PackManifestClient(
      httpClient: client,
      networkStatus: networkStatus ?? NetworkStatusImpl(),
      manifestUrls: manifestUrls ?? defaultPackManifestUrls(),
      manifestTimeout: manifestTimeout,
    );
    _installer = PackInstaller(
      fileService: fileService,
      httpClient: client,
      storageSpace: storageSpace ?? const PlatformStorageSpace(),
      manifestClient: _manifestClient,
      layout: _layout,
    );
    _recovery = PackRecovery(fileService: fileService, layout: _layout);
  }

  @override
  Future<PackManifest> loadManifest() => _manifestClient.loadManifest();

  @override
  Future<PackInstallStatus> installStatus(String packId) async {
    return await _layout
            .isCurrentLayoutMarker(await _layout.markerFile(packId))
        ? PackInstallStatus.installed
        : PackInstallStatus.notInstalled;
  }

  @override
  Future<void> ensureDictLayout() => _recovery.ensureLayoutCurrent();

  @override
  Future<void> recoverInterruptedOperations() =>
      _recovery.recoverInterruptedOperations();

  @override
  Future<Set<String>> installedPacks() => _layout.installedPacks();

  @override
  Future<Map<String, String>> installedPackVersions() =>
      _layout.installedPackVersions();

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
    // Reihenfolge wie bisher: erst Ablage-Layout sicherstellen, dann
    // abgebrochene Operationen bereinigen, erst danach installieren.
    await _recovery.ensureLayoutCurrent();
    await _recovery.recoverInterruptedOperations();
    return _installer.install(packId,
        appVersion: appVersion, onProgress: onProgress);
  }

  @override
  Future<void> uninstall(String packId) async {
    await _recovery.ensureLayoutCurrent();
    await _recovery.recoverInterruptedOperations();
    return _installer.uninstall(packId);
  }
}
