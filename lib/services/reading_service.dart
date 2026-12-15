import 'dart:developer' show log;

import '../models/reading_models.dart';
import 'file_service.dart';
import 'pack_paths.dart' show collectionFile;

/// Lädt die Lesetexte eines Kurses (Ticket #134, Teil B).
///
/// Die Datei liegt als Sammeldatei direkt im Kategorie-Ordner
/// (`language_dict/<lang>_reading_texts/<lang>_reading_texts_<level>.json`) und
/// kommt mit dem Kurs-Pack (Ticket #68/#125) – kein Bundle-Asset, keine
/// Pack-Änderung nötig.
///
/// Fehlerverhalten: fehlt die Datei (Sprachpaket nicht installiert, altes Pack
/// ohne Lesetexte, Stufe ohne Lesetexte) oder ist sie unlesbar, wird ein LEERES
/// Dokument geliefert. Die App zeigt dann ihren Hinweis an und stürzt nicht ab.
abstract class ReadingService {
  Future<ReadingDocument> load({required String langCode, String level});
}

/// Konkrete Implementierung auf Basis von [FileService] mit Cache je
/// Sprache/Stufe.
class ReadingServiceImpl implements ReadingService {
  final FileService _fileService;
  final Map<String, ReadingDocument> _cache = {};

  ReadingServiceImpl(this._fileService);

  @override
  Future<ReadingDocument> load({
    required String langCode,
    String level = 'a1',
  }) async {
    final normalizedLevel = level.trim().toLowerCase();
    final cacheKey = '$langCode/$normalizedLevel';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final Map<String, dynamic> data;
    try {
      data = await _fileService.loadJson(
          collectionFile(langCode, 'reading_texts', level: normalizedLevel));
    } catch (e) {
      // Korrupte/unlesbare Datei oder nicht installiertes Paket: leeres
      // Dokument statt Fehler (Akzeptanzkriterium von #134).
      log('reading_service: Lesetexte $cacheKey nicht ladbar ($e)');
      const empty = ReadingDocument();
      _cache[cacheKey] = empty;
      return empty;
    }

    final document = ReadingDocument.fromJson(data);
    _cache[cacheKey] = document;
    return document;
  }
}
