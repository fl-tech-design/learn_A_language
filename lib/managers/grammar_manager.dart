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
  /// the course language (L2, e.g. `'en'`) and [nativeLanguage] the mother
  /// tongue (L1, e.g. `'fr'`, Ticket #161). The grammar files are keyed by
  /// L1 and L2 (schema 2.0.0):
  /// `grammar/grammar_<l1>/grammar_<l1>_<level>/grammar_<level>_<l1>_<l2>.json`.
  /// Without [level] or [language] an empty document is returned. When the
  /// L1 file is missing, the loader falls back to the German L1 set
  /// ([GrammarManagerImpl.defaultNativeLanguage]).
  Future<GrammarDocument> load({
    String? level,
    String? language,
    String? nativeLanguage,
  });

  /// L1 of the grammar file that was actually loaded last (after any
  /// fallback), e.g. `'de'`. `null` before the first [load] call.
  String? get lastNativeLanguage;
}

/// Concrete implementation backed by [FileService].
class GrammarManagerImpl implements GrammarManager {
  /// Mother tongue used when no L1 is known or its grammar file is missing.
  static const String defaultNativeLanguage = 'de';

  /// Relative path of a grammar document inside the app documents directory.
  ///
  /// [nativeLanguage] is the mother tongue (L1), [level] the CEFR level and
  /// [language] the course language (L2).
  static String pathFor(
    String level,
    String language, {
    String nativeLanguage = defaultNativeLanguage,
  }) {
    final lvl = level.toLowerCase();
    final l2 = language.toLowerCase();
    final l1 = nativeLanguage.toLowerCase();
    return 'grammar/grammar_$l1/grammar_${l1}_$lvl/grammar_${lvl}_${l1}_$l2.json';
  }

  final FileService _fileService;
  final Map<String, GrammarDocument> _cache = {};
  String? _lastNative;

  GrammarManagerImpl(this._fileService);

  @override
  String? get lastNativeLanguage => _lastNative;

  @override
  Future<GrammarDocument> load({
    String? level,
    String? language,
    String? nativeLanguage,
  }) async {
    final lvl = (level ?? '').trim().toLowerCase();
    final l2 = (language ?? '').trim().toLowerCase();
    if (lvl.isEmpty || l2.isEmpty) return const GrammarDocument();

    final requested = (nativeLanguage ?? '').trim().toLowerCase();
    final l1 = requested.isEmpty ? defaultNativeLanguage : requested;
    final key = '${l1}_${lvl}_$l2';
    final cached = _cache[key];
    if (cached != null) {
      _lastNative = l1;
      return cached;
    }

    var used = l1;
    var data = await _tryLoad(pathFor(lvl, l2, nativeLanguage: used));
    if (_isMissing(data) && used != defaultNativeLanguage) {
      // Kein L1-Satz für diese Muttersprache installiert → bisheriges
      // Verhalten (deutscher Satz) beibehalten (Ticket #161).
      used = defaultNativeLanguage;
      data = await _tryLoad(pathFor(lvl, l2, nativeLanguage: used));
    }

    final doc = GrammarDocument.fromJson(data);
    _cache[key] = doc;
    _lastNative = used;
    return doc;
  }

  Future<Map<String, dynamic>> _tryLoad(String path) async {
    try {
      return await _fileService.loadJson(path);
    } catch (e) {
      // Nicht installiertes Grammatik-Paket/korrupte Datei → als fehlend
      // behandeln; der Aufrufer entscheidet über den Fallback.
      return const {};
    }
  }

  /// `true`, wenn unter dem Pfad keine Grammatikdatei liegt: Der
  /// [FakeFileService] liefert für unbekannte Pfade `{}`, der echte
  /// [FileService] wirft (wird in [_tryLoad] zu `{}`).
  static bool _isMissing(Map<String, dynamic> data) =>
      data.isEmpty ||
      (data['schema_version'] == null && data['blocks'] == null);
}