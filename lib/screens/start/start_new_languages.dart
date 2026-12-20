import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/app_models.dart';
import '../../models/language_registry.dart';
import '../../services/pack_models.dart';
import '../../services/pack_paths.dart';
import '../../theme/app_theme.dart';

/// „Neue Sprachen entdecken“: Sprachgruppen mit Level-Zeilen und Paket-Buttons.
///
/// Ausgelagert aus `start_screen.dart` (Ticket #165, AK 1). Die Muttersprache
/// ist kein wählbares Lernziel und wird hier ausgeblendet (Ticket #104/#110);
/// ihre Packs pflegt der Startbildschirm im Hintergrund.
class NewLanguagesSection extends StatelessWidget {
  final List<LanguageCourse> courses;
  final List<String> allLangCodes;

  /// Sprachcode der Muttersprache – wird aus der Liste ausgeblendet
  /// (Ticket #110). Ihre Pack-Pflege läuft im Hintergrund.
  final String? motherTongue;

  /// Installierte Kurs-Packs (`<lang>_<level>`).
  final Set<String> installedPackIds;

  /// Installierte Kurse, für die eine neuere Pack-Version vorliegt.
  final Set<String> updatablePackIds;

  /// Im Manifest vorhandene Kurs-Packs (Install-Buttons).
  final Set<String> availablePackIds;

  /// Kurs-Pack, dessen Paket gerade installiert wird.
  final String? busyPackId;

  /// Aktuelle Installations-Phase pro Kurs-Pack (für die Schritt-Anzeige).
  final Map<String, PackInstallStep> installSteps;

  final Set<String> expandedLanguages;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onToggleLanguage;
  final ValueChanged<String> onInstall;
  final ValueChanged<String> onUninstall;

  const NewLanguagesSection({super.key, 
    required this.courses,
    required this.allLangCodes,
    required this.motherTongue,
    required this.installedPackIds,
    required this.updatablePackIds,
    required this.availablePackIds,
    this.busyPackId,
    required this.installSteps,
    required this.expandedLanguages,
    required this.onAdd,
    required this.onToggleLanguage,
    required this.onInstall,
    required this.onUninstall,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final grouped = _groupByLanguage(courses);
    // Ticket #104: Muttersprache aus der Auswahl ausschließen (kein de-de).
    final rows = <Widget>[];
    for (final code in allLangCodes) {
      if (code == motherTongue) continue;
      rows.add(_languageGroup(context, code, grouped[code] ?? const []));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.catNewLang,
            style: const TextStyle(
                fontSize: AppTheme.lblFontSize, color: AppTheme.colorPrimary)),
        const SizedBox(height: 8),
        // Pro Kurssprache: aufklappbare Kurs-Gruppe mit Buttons pro Paket.
        // Ticket #110: Die Muttersprache erscheint hier nicht (skip oben).
        ...rows,
      ],
    );
  }

  /// Level, die für [code] angezeigt werden: im Manifest vorhanden oder
  /// bereits installiert. Reihenfolge = [courseLevels] (A1 … C2).
  List<String> _levelsFor(String code) {
    final result = <String>[];
    for (final level in courseLevels) {
      final packId = coursePackId(code, level);
      if (availablePackIds.contains(packId) ||
          installedPackIds.contains(packId)) {
        result.add(level);
      }
    }
    return result;
  }

  /// Kurs aus [langCourses] zum Level [level] (für den Hinzufügen-Button).
  static LanguageCourse? _courseFor(
      List<LanguageCourse> langCourses, String level) {
    for (final course in langCourses) {
      if (course.level == level) return course;
    }
    return null;
  }

  /// Sprachgruppe: Header mit aufklappbaren Level-Zeilen. Jede Zeile zeigt die
  /// Buttons ihres Kurs-Packs (Installieren/Aktualisieren/Deinstallieren).
  Widget _languageGroup(BuildContext context, String code,
      List<LanguageCourse> langCourses) {
    final l10n = AppLocalizations.of(context);
    // Ticket #110: Jede Gruppe verhält sich gleich – der Header toggelt den
    // Zustand ausschließlich über [expandedLanguages]. Auch Sprachen ohne
    // installiertes Kurs-Pack bleiben damit einklappbar; die Install-Buttons
    // erscheinen nach dem Aufklappen.
    final expanded = expandedLanguages.contains(code);
    final levels = _levelsFor(code);
    final title = courseLanguageName(code);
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
              Image.asset(courseFlagAsset(code), width: 32, height: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                      fontSize: AppTheme.infFontSize, color: Colors.white),
                ),
              ),
              if (levels.isEmpty)
                Text(
                  l10n.noContentYet,
                  style: const TextStyle(
                      fontSize: AppTheme.smallFontSize, color: AppTheme.grey4),
                ),
              if (expanded)
                const Icon(Icons.expand_more, color: AppTheme.grey4, size: 20),
              if (!expanded)
                const Icon(Icons.chevron_right,
                    color: AppTheme.grey4, size: 20),
            ]),
          ),
        ),
        // ── Sub-levels (only when expanded) ──
        if (expanded) ...[
          const SizedBox(height: 4),
          ...levels.map((level) {
            final packId = coursePackId(code, level);
            final audioId = audioPackId(code, level);
            // Ticket #168: Audio ist ein eigenes Paket; die Zeile erscheint nur,
            // wenn das Manifest es anbietet oder es installiert ist.
            final audioVisible = installedPackIds.contains(audioId) ||
                availablePackIds.contains(audioId);
            final course = _courseFor(langCourses, level);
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
                        level,
                        style: const TextStyle(
                            fontSize: AppTheme.infFontSize, color: Colors.white),
                      ),
                      const Spacer(),
                      if (course != null)
                        IconButton(
                          onPressed: () => onAdd(course.id),
                          icon: const Icon(Icons.add_circle_outline,
                              color: AppTheme.colorPrimary, size: 18),
                          padding: EdgeInsets.zero,
                          constraints:
                              const BoxConstraints(minWidth: 24, minHeight: 24),
                          tooltip: l10n.myCourses,
                        ),
                    ]),
                    CoursePackControls(
                      packId: packId,
                      installedPackIds: installedPackIds,
                      updatablePackIds: updatablePackIds,
                      availablePackIds: availablePackIds,
                      busyPackId: busyPackId,
                      installSteps: installSteps,
                      onInstall: onInstall,
                      onUninstall: onUninstall,
                    ),
                    // Ticket #168: Audio-Paket des Kurses (eigener Download).
                    if (audioVisible)
                      Row(children: [
                        Text(
                          l10n.packAudio,
                          style: const TextStyle(
                              fontSize: AppTheme.smallFontSize,
                              color: AppTheme.grey4),
                        ),
                        const Spacer(),
                        CoursePackControls(
                          packId: audioId,
                          installedPackIds: installedPackIds,
                          updatablePackIds: updatablePackIds,
                          availablePackIds: availablePackIds,
                          busyPackId: busyPackId,
                          installSteps: installSteps,
                          onInstall: onInstall,
                          onUninstall: onUninstall,
                        ),
                      ]),
                  ],
                ),
              ),
            );
          }),
        ],
      ]),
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

/// Lokalisierte Bezeichnung der aktuellen Installations-Phase. Fallback auf
/// den Download, solange der `onProgress`-Callback noch nicht gefeuert hat.
String packStepLabel(AppLocalizations l10n, PackInstallStep? step) {
  switch (step ?? PackInstallStep.downloading) {
    case PackInstallStep.downloading:
      return l10n.packStepDownloading;
    case PackInstallStep.verifying:
      return l10n.packStepVerifying;
    case PackInstallStep.extracting:
      return l10n.packStepExtracting;
  }
}

/// Buttons eines Kurs-Packs: Installieren, Aktualisieren, Deinstallieren –
/// abhängig von Manifest-Verfügbarkeit, Installation und Update-Prüfung.
/// Jeder Kurs (Sprache + Level) hat damit seinen eigenen Button.
class CoursePackControls extends StatelessWidget {
  final String packId;
  final Set<String> installedPackIds;
  final Set<String> updatablePackIds;
  final Set<String> availablePackIds;
  final String? busyPackId;
  final Map<String, PackInstallStep> installSteps;
  final ValueChanged<String> onInstall;
  final ValueChanged<String> onUninstall;

  const CoursePackControls({super.key, 
    required this.packId,
    required this.installedPackIds,
    required this.updatablePackIds,
    required this.availablePackIds,
    this.busyPackId,
    required this.installSteps,
    required this.onInstall,
    required this.onUninstall,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (busyPackId == packId) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        Text(
          packStepLabel(l10n, installSteps[packId]),
          style: const TextStyle(
              fontSize: AppTheme.smallFontSize, color: AppTheme.grey4),
        ),
        const SizedBox(width: 8),
        const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2)),
      ]);
    }

    final installed = installedPackIds.contains(packId);
    final available = availablePackIds.contains(packId) || installed;
    if (!available) return const SizedBox.shrink();

    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (!installed)
        OutlinedButton(
          onPressed: () => onInstall(packId),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            minimumSize: const Size(0, 30),
            side: const BorderSide(color: AppTheme.colorPrimary),
            foregroundColor: AppTheme.colorPrimary,
          ),
          child: Text(l10n.packInstall,
              style: const TextStyle(fontSize: AppTheme.smallFontSize)),
        ),
      if (installed && updatablePackIds.contains(packId))
        OutlinedButton(
          onPressed: () => onInstall(packId),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            minimumSize: const Size(0, 28),
            side: const BorderSide(color: AppTheme.colorPrimary),
            foregroundColor: AppTheme.colorPrimary,
          ),
          child: Text(l10n.packUpdate,
              style: const TextStyle(fontSize: AppTheme.smallFontSize)),
        ),
      if (installed)
        IconButton(
          onPressed: () => onUninstall(packId),
          icon: const Icon(Icons.delete_outline,
              color: AppTheme.grey4, size: 20),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          tooltip: l10n.packUninstall,
        ),
    ]);
  }
}
