import 'dart:developer' show log;
import 'dart:io';

import 'package:flutter/services.dart';

/// Abfrage des freien Speicherplatzes eines Verzeichnisses (Ticket #133).
///
/// Die Vorab-Prüfung vor einer Paket-Installation ist eine Verbesserung, keine
/// Voraussetzung: Ist die Abfrage auf einer Plattform nicht möglich, liefert
/// [availableBytes] `null` und der Aufrufer überspringt die Prüfung. Eine
/// fehlende Abfrage darf eine Installation NIE blockieren.
abstract class StorageSpace {
  const StorageSpace();

  /// Freie Bytes im Dateisystem von [path] oder `null`, wenn die Abfrage auf
  /// dieser Plattform nicht möglich ist.
  Future<int?> availableBytes(String path);
}

/// Plattform-Abfrage des freien Speicherplatzes (Ticket #133).
///
/// * Android: `StatFs.availableBytes` über den MethodChannel
///   `learn_a_language/storage` (siehe `MainActivity.kt`).
/// * Linux/macOS: `df -kP <pfad>` (POSIX-Ausgabe, 4. Spalte = freie KiB).
/// * Windows: PowerShell `System.IO.DriveInfo(...).AvailableFreeSpace`.
///
/// Es wird bewusst KEINE zusätzliche Abhängigkeit eingeführt.
class PlatformStorageSpace implements StorageSpace {
  const PlatformStorageSpace();

  /// MethodChannel zur nativen Speicherplatz-Abfrage (Android).
  static const MethodChannel channel =
      MethodChannel('learn_a_language/storage');

  @override
  Future<int?> availableBytes(String path) async {
    try {
      if (Platform.isAndroid) {
        return await channel.invokeMethod<int>('availableBytes', {'path': path});
      }
      if (Platform.isLinux || Platform.isMacOS) {
        return await _dfAvailableBytes(path);
      }
      if (Platform.isWindows) {
        return await _windowsAvailableBytes(path);
      }
    } catch (e) {
      // Bewusst kein Fehler nach aussen: ohne Abfrage keine Vorab-Prüfung.
      log('storage_space: freier Platz für "$path" nicht ermittelbar ($e)');
    }
    return null;
  }

  /// Freie Bytes über `df -kP` (portabel, ohne FFI/Abhängigkeit).
  Future<int?> _dfAvailableBytes(String path) async {
    final result = await Process.run('df', ['-kP', path]);
    if (result.exitCode != 0) return null;
    final lines = (result.stdout as String).trim().split('\n');
    if (lines.length < 2) return null;
    final columns = lines.last.trim().split(RegExp(r'\s+'));
    if (columns.length < 4) return null;
    final kib = int.tryParse(columns[3]);
    return kib == null ? null : kib * 1024;
  }

  /// Freie Bytes des Laufwerks von [path] über PowerShell.
  Future<int?> _windowsAvailableBytes(String path) async {
    final drive = _windowsDrive(path);
    if (drive == null) return null;
    final result = await Process.run('powershell', [
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      '(New-Object System.IO.DriveInfo("$drive")).AvailableFreeSpace',
    ]);
    if (result.exitCode != 0) return null;
    return int.tryParse((result.stdout as String).trim());
  }

  /// Laufwerksbuchstabe (`D:`) eines Windows-Pfads; `null` bei unbekannter Form.
  ///
  /// Bewusst nur der Laufwerksbuchstabe: Er wird in den PowerShell-Aufruf
  /// interpoliert und ist damit auf `[A-Za-z]:` beschränkt.
  static String? _windowsDrive(String path) {
    final match = RegExp(r'^([A-Za-z]):').firstMatch(path);
    if (match == null) return null;
    return '${match.group(1)}:';
  }
}
