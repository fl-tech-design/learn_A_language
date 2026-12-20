import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../managers/exam_progress.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import 'start_course_menu.dart';

/// Liste der gewählten Kurse, nach Sprache gruppiert („Meine Sprachen“).
///
/// Ausgelagert aus `start_screen.dart` (Ticket #165, AK 1). Ticket #169: Die
/// Level-Karte zeigt oben links das Level, oben rechts den Minus-Button; die
/// Menüauswahl steht direkt darunter.
class MyCoursesSection extends StatelessWidget {
  final List<LanguageCourse> courses;
  final Set<String> expandedLanguages;
  final ValueChanged<String> onRemove;

  /// Prüft, ob der Kurs Inhalte hat (steuert die Inline-Menüauswahl,
  /// Ticket #169).
  final bool Function(LanguageCourse course) hasContent;

  final ValueChanged<String> onToggleLanguage;

  /// Prüfungsreife des Kurses (Ticket #170, Teil B).
  final ExamProgress Function(LanguageCourse course) examProgress;

  /// true = Prüfung des Kurses ist freigeschaltet (alle Karten grün oder
  /// Freischalt-Latch gesetzt).
  final bool Function(LanguageCourse course) examUnlocked;

  const MyCoursesSection({super.key, 
    required this.courses,
    required this.expandedLanguages,
    required this.onRemove,
    required this.hasContent,
    required this.onToggleLanguage,
    required this.examProgress,
    required this.examUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (courses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(border: Border.all(color: AppTheme.grey3)),
        child: Text(l10n.noCourses,
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
      );
    }
    final grouped = _groupByLanguage(courses);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.myCourses,
            style: const TextStyle(
                fontSize: AppTheme.lblFontSize, color: AppTheme.colorPrimary)),
        const SizedBox(height: 8),
        ...grouped.entries.map((entry) {
          final code = entry.key;
          final langCourses = entry.value;
          final expanded = expandedLanguages.contains(code);
          final first = langCourses.first;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(children: [
              // ── Language header ──
              GestureDetector(
                onTap: () => onToggleLanguage(code),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.grey3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Row(children: [
                    Image.asset(first.flagAsset, width: 32, height: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        first.languageName,
                        style: const TextStyle(
                            fontSize: AppTheme.infFontSize,
                            color: Colors.white),
                      ),
                    ),
                    if (expanded)
                      const Icon(Icons.expand_more,
                          color: AppTheme.grey4, size: 20),
                    if (!expanded)
                      const Icon(Icons.chevron_right,
                          color: AppTheme.grey4, size: 20),
                  ]),
                ),
              ),
              // ── Sub-levels (only when expanded) ──
              if (expanded) ...[
                const SizedBox(height: 4),
                ...langCourses.map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 6),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.grey3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text(
                              c.level,
                              style: const TextStyle(
                                  fontSize: AppTheme.infFontSize,
                                  color: Colors.white),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => onRemove(c.id),
                              icon: const Icon(Icons.remove_circle_outline,
                                  color: AppTheme.grey4, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                  minWidth: 24, minHeight: 24),
                              tooltip: l10n.titRemoveCourse,
                            ),
                          ]),
                          // Ticket #169: Menüauswahl direkt sichtbar (ohne
                          // Antippen); Paket-Buttons nur in „Neue Sprachen“.
                          CourseMenu(
                            course: c,
                            hasContent: hasContent(c),
                            examProgress: examProgress(c),
                            examUnlocked: examUnlocked(c),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ]),
          );
        }),
      ],
    );
  }

  /// Groups courses by their language code.
  static Map<String, List<LanguageCourse>> _groupByLanguage(
      List<LanguageCourse> courses) {
    final map = <String, List<LanguageCourse>>{};
    for (final c in courses) {
      (map[c.languageCode] ??= []).add(c);
    }
    return map;
  }
}
