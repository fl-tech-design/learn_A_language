import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/services/network_status.dart';

/// Verbindungsprüfung vor der Manifest-/Update-Prüfung (Ticket #143).
void main() {
  group('NetworkStatus (Ticket #143)', () {
    test('liefert das Ergebnis der Prüfung', () async {
      final online = NetworkStatusImpl(probe: () async => true);
      final offline = NetworkStatusImpl(probe: () async => false);

      expect(await online.isOnline(), isTrue);
      expect(await offline.isOnline(), isFalse);
    });

    test('ein "online" bleibt innerhalb der TTL zwischengespeichert', () async {
      var calls = 0;
      final status = NetworkStatusImpl(
        onlineTtl: const Duration(seconds: 30),
        probe: () async {
          calls++;
          return true;
        },
      );

      expect(await status.isOnline(), isTrue);
      expect(await status.isOnline(), isTrue);
      expect(calls, 1);
    });

    test('ein "offline" verfällt nach der kürzeren Offline-TTL', () async {
      var calls = 0;
      final status = NetworkStatusImpl(
        offlineTtl: Duration.zero,
        probe: () async {
          calls++;
          return false;
        },
      );

      expect(await status.isOnline(), isFalse);
      expect(await status.isOnline(), isFalse);
      expect(calls, 2);
    });

    test('parallele Aufrufer teilen sich EINE Prüfung', () async {
      final gate = Completer<void>();
      var calls = 0;
      final status = NetworkStatusImpl(probe: () async {
        calls++;
        await gate.future;
        return true;
      });

      final first = status.isOnline();
      final second = status.isOnline();
      gate.complete();

      expect(await first, isTrue);
      expect(await second, isTrue);
      expect(calls, 1);
    });

    test('hängende Prüfung gilt nach dem Timeout als offline', () async {
      final status = NetworkStatusImpl(
        timeout: const Duration(milliseconds: 10),
        probe: () => Completer<bool>().future, // antwortet nie
      );

      expect(await status.isOnline(), isFalse);
    });

    test('Fehler in der Prüfung gilt als offline', () async {
      final status = NetworkStatusImpl(
        probe: () async => throw const SocketExceptionStub(),
      );

      expect(await status.isOnline(), isFalse);
    });
  });
}

/// Minimaler Fehler-Stellvertreter (kein `dart:io`-Import nötig).
class SocketExceptionStub implements Exception {
  const SocketExceptionStub();
}
