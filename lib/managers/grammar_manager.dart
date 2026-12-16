import '../models/grammar_models.dart';
import '../services/file_service.dart';

/// Abstraction for the grammar catalogue. Screens depend on this interface,
/// so additional grammar documents/languages can be added later without
/// touching the UI.
abstract class GrammarManager {
  /// Loads (and caches) the grammar document from the app documents
  /// directory (installed language pack, Ticket #68).
  ///
  /// [level] is the CEFR level of the opened course (e.g. `'A1'`), [language]
  /// the course language (L2, e.g. `'en'`). The grammar files are
  /// German-native (L1 `de`, schema 2.0.0):
  /// `grammar/grammar_de/grammar_de_<level>/grammar_<level>_de_<language>.json`.
  /// Without both values an empty document is returned.
  Future<GrammarDocument> load({String? level, String? language});
}

/// Concrete implementation backed by [FileService].
class GrammarManagerImpl implements GrammarManager {
  /// Relative path of a grammar document inside the app documents directory.
  static String pathFor(String level, String language) {
    final lvl = level.toLowerCase();
    final l2 = language.toLowerCase();
    return 'grammar/grammar_de/grammar_de_$lvl/grammar_${lvl}_de_$l2.json';
  }

  final FileService _fileService;
  final Map<String, GrammarDocument> _cache = {};

  GrammarManagerImpl(this._fileService);

  @override
  Future<GrammarDocument> load({String? level, String? language}) async {
    final lvl = (level ?? '').trim().toLowerCase();
    final l2 = (language ?? '').trim().toLowerCase();
    if (lvl.isEmpty || l2.isEmpty) return const GrammarDocument();
    final key = '${lvl}_$l2';
    final cached = _cache[key];
    if (cached != null) return cached;

    Map<String, dynamic> data;
    try {
      data = await _fileService.loadJson(pathFor(lvl, l2));
    } catch (e) {
      // Nicht installiertes Grammatik-Paket/korrupte Datei -> leere Doc.
      data = const {};
    }
    final doc = GrammarDocument.fromJson(data);
    _cache[key] = doc;
    return doc;
  }
}