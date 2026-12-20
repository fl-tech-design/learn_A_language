import '../models/app_models.dart';
import 'vocab_manager.dart';

/// Prüfungsreife eines Kurses (Ticket #170, Teil B).
///
/// Zählbasis sind **alle** Karten des Kurses in `UserData.vocabByLang[langCode]`
/// – inklusive der automatisch erzeugten Plural-Karten (`npl_…`, Ticket #102).
/// „Grün" ist eine Karte ab [VocabManager.maxLevel].
class ExamProgress {
  /// Anzahl aller Karten des Kurses.
  final int total;

  /// Anzahl der Karten mit grünem Haken (Level ≥ [VocabManager.maxLevel]).
  final int green;

  const ExamProgress({this.total = 0, this.green = 0});

  /// Kein Wortschatz geladen (Kurs ohne Daten) – nicht freischaltbar.
  static const ExamProgress empty = ExamProgress();

  factory ExamProgress.of(Map<String, VocabEntry>? vocab) {
    if (vocab == null || vocab.isEmpty) return empty;
    var green = 0;
    for (final entry in vocab.values) {
      if (VocabManager.isMastered(entry.level)) green++;
    }
    return ExamProgress(total: vocab.length, green: green);
  }

  /// Alle Karten grün (mindestens eine Karte vorhanden).
  bool get isComplete => total > 0 && green >= total;

  /// Fortschritt in Prozent (0 bei leerem Kurs).
  int get percent => total == 0 ? 0 : (green * 100 / total).round();

  /// Schlüssel des Freischalt-Latch in `UserData.progress`.
  ///
  /// Der Block ist `Map<String,int>` und liegt in JSON wie SQLite als
  /// JSON-Objekt vor – ein zusätzlicher Schlüssel braucht **keine**
  /// Schemaänderung und **keine** Migration (Ticket #170).
  static String latchKey(String langCode, String level) =>
      'exam_${langCode}_${level.toLowerCase()}';

  /// true, wenn der Benutzer die Prüfung dieses Kurses einmal freigeschaltet
  /// hat (Latch) – der Wert bleibt auch nach einem Paket-Update bestehen, das
  /// neue Wörter als Level 0 ergänzt.
  static bool hasLatch(UserData? userData, String langCode, String level) =>
      userData != null &&
      (userData.progress[latchKey(langCode, level)] ?? 0) > 0;

  /// true, wenn die Prüfung geöffnet werden darf: alle Karten grün **oder**
  /// Latch gesetzt (einmal freigeschaltet bleibt frei).
  static bool isUnlocked(UserData? userData, String langCode, String level) {
    if (userData == null) return false;
    if (hasLatch(userData, langCode, level)) return true;
    return ExamProgress.of(userData.vocabByLang[langCode]).isComplete;
  }
}
