import '../routes.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../l10n/app_localizations.dart';
import '../models/app_models.dart';
import 'progress_screen.dart' show wordCategoryTitle;
import 'word_search_screen.dart';

/// Wortsuche level select screen – 1:1-Muster von
/// `crossword_lv_select_screen.dart`, erweitert um die Kategorie-Auswahl
/// (Ticket #77).
///
/// Der Bildschirm bietet den globalen Wortpool („alle Kategorien“) und die
/// sechs datengetriebenen Kategorien aus [courseWordCategories] als Auswahl;
/// darunter wählt man die Schwierigkeit (3/6/9 Wörter, Engine unverändert).
class WordSearchLvSelectScreen extends StatefulWidget {
  const WordSearchLvSelectScreen({super.key});

  @override
  State<WordSearchLvSelectScreen> createState() =>
      _WordSearchLvSelectScreenState();
}

class _WordSearchLvSelectScreenState extends State<WordSearchLvSelectScreen> {
  /// Gewählte Kategorie-Id; null = alle Kategorien (globaler Pool).
  String? _categoryId;

  void _startGame(BuildContext context, String difficulty) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            WordSearchScreen(difficulty: difficulty, category: _categoryId),
      ),
    );
  }

  /// Auswahl-Button für Kategorie/„Alle Kategorien“. Die aktive Wahl wird über
  /// Rahmen- und Textfarbe markiert (bestehende AppTheme-Farben).
  Widget _selectButton({
    required String label,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
        height: 50,
        width: double.infinity,
        child: OutlinedButton(
            onPressed: onPressed,
            style: selected
                ? OutlinedButton.styleFrom(
                    side:
                        const BorderSide(color: AppTheme.colorPrimary, width: 3),
                    foregroundColor: AppTheme.colorPrimary)
                : null,
            child: Text(label, style: const TextStyle(fontSize: 16))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Column(children: [
        BoxTitle(title: l10n.btnWordSearch),
        const AppNavBar(),
        Expanded(
            child: SingleChildScrollView(
                child: Padding(
                    padding: const EdgeInsets.all(AppTheme.contentPadding),
                    child: Column(children: [
                      SizedBox(
                          height: 80,
                          child: Center(
                              child: Text(l10n.catSelect,
                                  style: const TextStyle(
                                      fontSize: AppTheme.lblFontSize)))),
                      const SizedBox(height: AppTheme.contentSpacing),
                      _selectButton(
                          label: l10n.wsAllCategories,
                          selected: _categoryId == null,
                          onPressed: () => setState(() => _categoryId = null)),
                      for (final cat in courseWordCategories) ...[
                        const SizedBox(height: AppTheme.contentSpacing),
                        _selectButton(
                            label: wordCategoryTitle(l10n, cat),
                            selected: _categoryId == cat.id,
                            onPressed: () =>
                                setState(() => _categoryId = cat.id)),
                      ],
                      const SizedBox(height: AppTheme.contentSpacing),
                      SizedBox(
                          height: 80,
                          child: Center(
                              child: Text(l10n.selectDifficulty,
                                  style: const TextStyle(
                                      fontSize: AppTheme.lblFontSize)))),
                      const SizedBox(height: AppTheme.contentSpacing),
                      SizedBox(
                          height: 56,
                          width: double.infinity,
                          child: OutlinedButton(
                              onPressed: () => _startGame(context, 'easy'),
                              child: Text(l10n.wsEasy,
                                  style: const TextStyle(fontSize: 16)))),
                      const SizedBox(height: AppTheme.contentSpacing),
                      SizedBox(
                          height: 56,
                          width: double.infinity,
                          child: OutlinedButton(
                              onPressed: () => _startGame(context, 'medium'),
                              child: Text(l10n.wsMedium,
                                  style: const TextStyle(fontSize: 16)))),
                      const SizedBox(height: AppTheme.contentSpacing),
                      SizedBox(
                          height: 56,
                          width: double.infinity,
                          child: OutlinedButton(
                              onPressed: () => _startGame(context, 'hard'),
                              child: Text(l10n.wsHard,
                                  style: const TextStyle(fontSize: 16)))),
                    ])))),
        BoxBottom(
            onSettings: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
            onExit: AppTheme.closeApp),
      ]),
    );
  }
}
