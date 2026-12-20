import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../managers/navigation_state.dart';
import '../../models/app_models.dart';
import '../../routes.dart';
import '../../theme/app_theme.dart';

/// Menüauswahl eines Kurses (Lernen/Spiele/Grammatik/Dialoge/Lesetexte).
///
/// Ausgelagert aus `start_screen.dart` (Ticket #165, AK 1). Ticket #169: Die
/// Auswahl steht direkt in der aufgeklappten Level-Zeile; ohne Inhalte sind die
/// Buttons deaktiviert.
class CourseMenu extends StatelessWidget {
  final LanguageCourse course;
  final bool hasContent;

  const CourseMenu({super.key,
    required this.course,
    required this.hasContent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hasContent)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.grey2.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              l10n.noContentYet,
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: AppTheme.grey4),
            ),
          ),
        if (!hasContent) const SizedBox(height: AppTheme.contentSpacing),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: hasContent
                ? () {
                    context.read<NavigationState>().setActiveCourse(course);
                    context.read<NavigationState>().setWordMode('new');
                    Navigator.of(context).pushNamed(AppRoutes.learning);
                  }
                : null,
            child: Text(l10n.btnLearn,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
        const SizedBox(height: AppTheme.contentSpacing),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: hasContent
                ? () {
                    context.read<NavigationState>().setActiveCourse(course);
                    Navigator.of(context).pushNamed(AppRoutes.gamechoose);
                  }
                : null,
            child: Text(l10n.btnGame,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
        const SizedBox(height: AppTheme.contentSpacing),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: hasContent
                ? () {
                    context.read<NavigationState>().setActiveCourse(course);
                    Navigator.of(context).pushNamed(
                      AppRoutes.grammar,
                      arguments: course.level,
                    );
                  }
                : null,
            child: Text(l10n.btnGrammar,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
        const SizedBox(height: AppTheme.contentSpacing),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: hasContent
                ? () {
                    context.read<NavigationState>().setActiveCourse(course);
                    Navigator.of(context).pushNamed(
                      AppRoutes.dialogue,
                      arguments: course.level,
                    );
                  }
                : null,
            child: Text(l10n.btnDialogues,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
        const SizedBox(height: AppTheme.contentSpacing),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: hasContent
                ? () {
                    context.read<NavigationState>().setActiveCourse(course);
                    Navigator.of(context).pushNamed(
                      AppRoutes.reading,
                      arguments: course.level,
                    );
                  }
                : null,
            child: Text(l10n.btnReadings,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
      ],
    );
  }
}
