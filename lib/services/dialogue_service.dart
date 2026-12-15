import 'dart:developer' show log;

import '../models/dialogue_models.dart';
import 'file_service.dart';
import 'pack_paths.dart' show collectionFile;

/// Lädt die Dialog-Inhalte eines Kurses (Ticket #134).
///
/// Die Datei liegt als Sammeldatei direkt im Kategorie-Ordner
/// (`language_dict/<lang>_dialogues/<lang>_dialogues_<level>.json`) und kommt
/// mit dem Kurs-Pack (Ticket #68/#125) – kein Bundle-Asset, keine
/// Pack-Änderung nötig.
///
/// Fehlerverhalten: fehlt die Datei (Sprachpaket nicht installiert, altes Pack
/// ohne Dialoge, Stufe ohne Dialoge) oder ist sie unlesbar, wird ein LEERES
/// Dokument geliefert. Die App zeigt dann ihren Hinweis an und stürzt nicht ab.
abstract class DialogueService {
  Future<DialogueDocument> load({required String langCode, String level});
}

/// Konkrete Implementierung auf Basis von [FileService] mit Cache je
/// Sprache/Stufe.
class DialogueServiceImpl implements DialogueService {
  final FileService _fileService;
  final Map<String, DialogueDocument> _cache = {};

  DialogueServiceImpl(this._fileService);

  @override
  Future<DialogueDocument> load({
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
          collectionFile(langCode, 'dialogues', level: normalizedLevel));
    } catch (e) {
      // Korrupte/unlesbare Datei oder nicht installiertes Paket: leeres
      // Dokument statt Fehler (Akzeptanzkriterium von #134).
      log('dialogue_service: Dialoge $cacheKey nicht ladbar ($e)');
      const empty = DialogueDocument();
      _cache[cacheKey] = empty;
      return empty;
    }

    final document = DialogueDocument.fromJson(data);
    _cache[cacheKey] = document;
    return document;
  }
}
