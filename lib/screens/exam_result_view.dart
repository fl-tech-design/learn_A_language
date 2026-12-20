import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../managers/exam_builder.dart';
import '../theme/app_theme.dart';

/// Ergebnis einer Prüfung mit Auswertung je Teil und den falschen Aufgaben
/// inklusive Lösung (Ticket #170, Teil B).
class ExamResultView extends StatelessWidget {
  final ExamResult result;

  /// CEFR-Level für die Überschrift (z. B. `A1`).
  final String level;

  final VoidCallback onRetry;
  final VoidCallback onDone;

  const ExamResultView({
    super.key,
    required this.result,
    required this.level,
    required this.onRetry,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wrong = result.wrongIndexes;
    return ListView(
      padding: const EdgeInsets.all(AppTheme.contentPadding),
      children: [
        Text(l10n.examResultTitle,
            style: const TextStyle(
                fontSize: AppTheme.lblFontSize, color: AppTheme.colorPrimary)),
        Text(l10n.btnExam(level),
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              border: Border.all(color: AppTheme.grey3),
              borderRadius: BorderRadius.circular(6)),
          child: Column(children: [
            Text(
                l10n.examScore(
                    result.points, result.total, result.percent),
                style: const TextStyle(
                    fontSize: AppTheme.infFontSize, color: Colors.white)),
            const SizedBox(height: 4),
            Text(result.passed ? l10n.examPassed : l10n.examFailed,
                style: TextStyle(
                    fontSize: AppTheme.infFontSize,
                    fontWeight: FontWeight.bold,
                    color: result.passed ? AppTheme.green2 : AppTheme.red2)),
          ]),
        ),
        const SizedBox(height: 10),
        _partRow(l10n, l10n.examPartReading, ExamPart.reading),
        _partRow(l10n, l10n.examPartGrammar, ExamPart.grammar),
        _partRow(l10n, l10n.examPartVocabulary, ExamPart.vocabulary),
        const SizedBox(height: 12),
        Text(wrong.isEmpty ? l10n.examAllCorrect : l10n.examWrongTitle,
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
        for (final index in wrong)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                border: Border.all(color: AppTheme.grey3),
                borderRadius: BorderRadius.circular(4)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.items[index].question,
                      style: const TextStyle(
                          fontSize: AppTheme.smallFontSize,
                          color: Colors.white)),
                  Text(l10n.examSolution(result.solutionOf(index)),
                      style: const TextStyle(
                          fontSize: AppTheme.smallFontSize,
                          color: AppTheme.green2)),
                ]),
          ),
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onRetry,
            child: Text(l10n.examRetry,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
        const SizedBox(height: AppTheme.contentSpacing),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onDone,
            child: Text(l10n.examDone,
                style: const TextStyle(fontSize: AppTheme.btnFontSize)),
          ),
        ),
      ],
    );
  }

  Widget _partRow(AppLocalizations l10n, String label, ExamPart part) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: Colors.white)),
        ),
        Text(l10n.examPartScore(label, result.pointsIn(part),
            result.paper.pointsFor(part)),
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
      ]),
    );
  }
}
