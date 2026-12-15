import 'dart:async';
import 'dart:developer' show log;
import 'dart:io';

/// Host der Sprachpaket-Quelle (Manifeste und Kurs-ZIPs): dieselbe Quelle, die
/// [PackManagerImpl] über `packRepoBaseUrl` anspricht.
const String packSourceHost = 'raw.githubusercontent.com';

/// Verbindungsprüfung vor jeder Manifest-/Update-Prüfung (Ticket #143).
///
/// Offline darf die App NICHT auf HTTP-Timeouts warten (früher bis zu 30 s pro
/// Manifest-Abfrage): Die Startseite prüft zuerst, ob überhaupt eine
/// Verbindung besteht, und setzt Manifest- und Update-Prüfung sonst aus.
///
/// Das Ergebnis wird kurz zwischengespeichert (online länger als offline),
/// damit mehrere Aufrufe pro Start nur EINE Prüfung auslösen.
abstract class NetworkStatus {
  /// true, wenn die Paketquelle erreichbar erscheint.
  Future<bool> isOnline();
}

/// Standard-Implementierung mit Bordmitteln aus `dart:io` – es wird bewusst
/// KEIN zusätzliches Connectivity-Paket benötigt.
class NetworkStatusImpl implements NetworkStatus {
  /// Obergrenze einer einzelnen Prüfung: länger darf der Start nie warten
  /// (früher bis zu 30 s pro Manifest-Abfrage, Ticket #143).
  static const Duration defaultTimeout = Duration(seconds: 5);

  /// Ein „online“-Ergebnis bleibt 60 s gültig (spart wiederholte Prüfungen).
  static const Duration defaultOnlineTtl = Duration(seconds: 60);

  /// Ein „offline“-Ergebnis bleibt nur kurz gültig, damit die App nach dem
  /// Aktivieren von WLAN/Mobilfunk schnell wieder installieren kann.
  static const Duration defaultOfflineTtl = Duration(seconds: 10);

  final Duration timeout;
  final Duration onlineTtl;
  final Duration offlineTtl;

  /// Injizierbare Prüfung (Tests); Default ist [_defaultProbe].
  final Future<bool> Function() _probe;

  bool? _lastResult;
  DateTime? _lastCheck;
  Future<bool>? _inFlight;

  NetworkStatusImpl({
    this.timeout = defaultTimeout,
    this.onlineTtl = defaultOnlineTtl,
    this.offlineTtl = defaultOfflineTtl,
    Future<bool> Function()? probe,
  }) : _probe = probe ?? _defaultProbe;

  @override
  Future<bool> isOnline() {
    final last = _lastResult;
    final lastCheck = _lastCheck;
    if (last != null && lastCheck != null) {
      final ttl = last ? onlineTtl : offlineTtl;
      if (DateTime.now().difference(lastCheck) < ttl) {
        return Future<bool>.value(last);
      }
    }
    // Parallele Aufrufer (Startseite fragt Manifest, Updates und
    // Muttersprachen-Pflege gleichzeitig ab) teilen sich EINE Prüfung.
    final running = _inFlight;
    if (running != null) return running;
    final check = _check();
    _inFlight = check;
    return check;
  }

  Future<bool> _check() async {
    var online = false;
    try {
      // In Future<bool> normalisieren: Eine Test-Probe kann als Future<Never>
      // typisiert sein (`() async => throw ...`); ohne die Normalisierung
      // passt der Rückgabetyp von `onTimeout` nicht zum generischen T.
      final probe = Future<bool>.value(_probe());
      online = await probe.timeout(timeout, onTimeout: () => false);
    } catch (e) {
      log('network_status: Verbindungsprüfung fehlgeschlagen ($e)');
    }
    _lastResult = online;
    _lastCheck = DateTime.now();
    _inFlight = null;
    log('network_status: ${online ? 'online' : 'offline'}');
    return online;
  }

  /// Standardprüfung: zuerst die lokalen Schnittstellen (Flugmodus bzw. „kein
  /// Netz“ erkennt das sofort, ohne Netzwerk-Roundtrip), danach die
  /// Namensauflösung des Paket-Hosts.
  ///
  /// `NetworkInterface.list()` nutzt per Default `InternetAddressType.any` –
  /// bewusst ohne IPv4-Filter, weil ein reiner IPv4-Filter IPv6-only-
  /// Mobilfunknetze fälschlich als „offline“ einstufen würde.
  static Future<bool> _defaultProbe() async {
    try {
      final interfaces = await NetworkInterface.list();
      // Nur Loopback-Adressen = kein Netz (Flugmodus): sofort offline, ohne
      // DNS-Wartezeit.
      final interfaceAddresses = interfaces.expand((i) => i.addresses);
      if (!interfaceAddresses.any((a) => !a.isLoopback)) return false;
    } on Exception catch (e) {
      // Unbekannt – die Namensauflösung entscheidet.
      log('network_status: Schnittstellen nicht lesbar ($e)');
    }
    final addresses = await InternetAddress.lookup(packSourceHost);
    return addresses.isNotEmpty;
  }
}
