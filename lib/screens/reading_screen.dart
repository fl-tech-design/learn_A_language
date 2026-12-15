import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dialogs/info_dialog.dart';
import '../l10n/app_localizations.dart';
import '../managers/navigation_state.dart';
import '../managers/user_state.dart';
import '../models/reading_models.dart';
import '../routes.dart';
import '../services/reading_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

/// Lesetext-Ansicht mit Verständnisfragen (Ticket #134, Teil B).
///
/// Drei Ebenen: Gruppen → Texte einer Gruppe → Text mit Fragen. Jede Frage wird
/// direkt nach der Auswahl ausgewertet (richtig/falsch inkl. korrekter Antwort);
/// der Stand der aktuellen Übung steht als „Richtig: x / y“ oben. Es wird
/// bewusst NICHTS gespeichert – die bestehende Lernfortschrittsverwaltung bleibt
/// unverändert (Akzeptanzkriterium von #134).
///
/// Die Inhalte liegen vollständig in den installierten Kurs-Packs
/// (`language_dict/<lang>_reading_texts/…`), deshalb funktioniert die Ansicht
/// offline. Fehlt die Datei (nicht installiertes/altes Paket, Stufe ohne
/// Lesetexte), erscheint ein Hinweis – kein Absturz.
class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  Future<ReadingDocument>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_future != null) return;

    // Optionales Routen-Argument: die CEFR-Stufe des geöffneten Kurses.
    final arg = ModalRoute.of(context)?.settings.arguments;
    final level = (arg is String && arg.trim().isNotEmpty)
        ? arg.trim().toLowerCase()
        : 'a1';

    final lang = context.read<NavigationState>().resolveActiveLang(
          context.read<UserState>().userData,
        );
    _future = context.read<ReadingService>().load(
          langCode: lang,
          level: level,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Column(children: [
        BoxTitle(
            title: l10n.titPageReadings,
            onInfo: () =>
                showInfoDialog(context, l10n.infReadings, l10n.information)),
        const AppNavBar(),
        Expanded(
          child: FutureBuilder<ReadingDocument>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.colorPrimary));
              }
              final document = snapshot.data ?? const ReadingDocument();
              if (document.isEmpty) {
                return Center(
                    child: Padding(
                        padding:
                            const EdgeInsets.all(AppTheme.contentPadding),
                        child: Text(l10n.readingNoContent,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: AppTheme.infFontSize,
                                color: AppTheme.grey4))));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppTheme.contentPadding),
                itemCount: document.groups.length,
                itemBuilder: (context, index) {
                  final group = document.groups[index];
                  return _GroupTile(
                    group: group,
                    levelLabel: document.levelLabel,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReadingGroupView(group: group),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        BoxBottom(
            onSettings: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
            onExit: AppTheme.closeApp),
      ]),
    );
  }
}

/// Eine Gruppe in der Übersicht: Titel (Zielsprache), Stufe, Anzahl Texte.
class _GroupTile extends StatelessWidget {
  final ReadingGroup group;
  final String levelLabel;
  final VoidCallback onTap;

  const _GroupTile({
    required this.group,
    required this.levelLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = group.title.isNotEmpty ? group.title : group.id;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            border: Border.all(color: AppTheme.grey3),
            borderRadius: BorderRadius.circular(6)),
        child: Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: AppTheme.infFontSize, color: Colors.white))),
          const SizedBox(width: 8),
          const Icon(Icons.menu_book, size: 18, color: AppTheme.colorPrimary),
          const SizedBox(width: 4),
          Text('${group.texts.length}',
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
          const SizedBox(width: 8),
          if (levelLabel.isNotEmpty)
            Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: AppTheme.grey2,
                    borderRadius: BorderRadius.circular(4)),
                child: Text(levelLabel,
                    style: const TextStyle(
                        fontSize: AppTheme.smallFontSize,
                        color: AppTheme.colorPrimary))),
        ]),
      ),
    );
  }
}

/// Liste der Texte einer Gruppe (Vorschau des Textanfangs + Fragen-Anzahl).
class ReadingGroupView extends StatelessWidget {
  final ReadingGroup group;

  const ReadingGroupView({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = group.title.isNotEmpty ? group.title : l10n.titPageReadings;

    return Scaffold(
      body: Column(children: [
        BoxTitle(
            title: title,
            onInfo: () =>
                showInfoDialog(context, l10n.infReadings, l10n.information)),
        const AppNavBar(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(AppTheme.contentPadding),
            itemCount: group.texts.length,
            itemBuilder: (context, index) {
              final text = group.texts[index];
              return _TextTile(
                text: text,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReadingTextView(text: text),
                  ),
                ),
              );
            },
          ),
        ),
        BoxBottom(
            onSettings: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
            onExit: AppTheme.closeApp),
      ]),
    );
  }
}

/// Ein Lesetext in der Liste: Anfang des Textes und Anzahl der Fragen.
class _TextTile extends StatelessWidget {
  final ReadingText text;
  final VoidCallback onTap;

  const _TextTile({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final preview = text.text.length > 90
        ? '${text.text.substring(0, 90)}…'
        : text.text;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            border: Border.all(color: AppTheme.grey3),
            borderRadius: BorderRadius.circular(6)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(preview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: AppTheme.infFontSize, color: Colors.white)),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.help_outline,
                size: 16, color: AppTheme.colorPrimary),
            const SizedBox(width: 4),
            Text('${text.questions.length}',
                style: const TextStyle(
                    fontSize: AppTheme.smallFontSize, color: AppTheme.grey4)),
          ]),
        ]),
      ),
    );
  }
}

/// Textansicht mit Verständnisfragen und sofortiger Auswertung je Frage.
class ReadingTextView extends StatefulWidget {
  final ReadingText text;

  const ReadingTextView({super.key, required this.text});

  @override
  State<ReadingTextView> createState() => _ReadingTextViewState();
}

class _ReadingTextViewState extends State<ReadingTextView> {
  /// Gewählte Option je Frage (`null` = noch nicht beantwortet).
  late final List<int?> _selected =
      List<int?>.filled(widget.text.questions.length, null);

  int get _correctCount {
    var correct = 0;
    for (var i = 0; i < _selected.length; i++) {
      if (_selected[i] == widget.text.questions[i].answer) correct++;
    }
    return correct;
  }

  void _answer(int questionIndex, int optionIndex) {
    // Einmalige Antwort: eine gegebene Auswertung bleibt stehen.
    if (_selected[questionIndex] != null) return;
    setState(() => _selected[questionIndex] = optionIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final questions = widget.text.questions;

    return Scaffold(
      body: Column(children: [
        BoxTitle(
            title: l10n.titPageReadings,
            onInfo: () =>
                showInfoDialog(context, l10n.infReadings, l10n.information)),
        const AppNavBar(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.contentPadding),
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.grey3),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(widget.text.text,
                    style: const TextStyle(
                        fontSize: AppTheme.infFontSize, color: Colors.white)),
              ),
              if (questions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                      l10n.readingResult(_correctCount, questions.length),
                      style: const TextStyle(
                          fontSize: AppTheme.smallFontSize,
                          color: AppTheme.colorPrimary)),
                ),
              for (var i = 0; i < questions.length; i++)
                _QuestionCard(
                  question: questions[i],
                  selected: _selected[i],
                  onSelect: (option) => _answer(i, option),
                ),
            ],
          ),
        ),
        BoxBottom(
            onSettings: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
            onExit: AppTheme.closeApp),
      ]),
    );
  }
}

/// Eine Frage mit ihren Optionen. Nach der Auswahl ist die Frage gesperrt und
/// zeigt sofort die Rückmeldung (richtige Option grün, falsche Wahl rot).
class _QuestionCard extends StatelessWidget {
  final ReadingQuestion question;
  final int? selected;
  final ValueChanged<int> onSelect;

  const _QuestionCard({
    required this.question,
    required this.selected,
    required this.onSelect,
  });

  bool get _answered => selected != null;
  bool get _isCorrect => selected == question.answer;

  Color _borderColor(int index) {
    if (!_answered) return AppTheme.grey3;
    if (index == question.answer) return AppTheme.green2;
    if (index == selected) return AppTheme.red2;
    return AppTheme.grey2;
  }

  IconData _icon(int index) {
    if (!_answered) return Icons.radio_button_unchecked;
    if (index == question.answer) return Icons.check_circle;
    if (index == selected) return Icons.cancel;
    return Icons.radio_button_unchecked;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          border: Border.all(color: AppTheme.grey3),
          borderRadius: BorderRadius.circular(6)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(question.question,
            style: const TextStyle(
                fontSize: AppTheme.infFontSize, color: Colors.white)),
        const SizedBox(height: 6),
        for (var i = 0; i < question.options.length; i++)
          InkWell(
            onTap: _answered ? null : () => onSelect(i),
            borderRadius: BorderRadius.circular(4),
            child: Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                  border: Border.all(color: _borderColor(i)),
                  borderRadius: BorderRadius.circular(4)),
              child: Row(children: [
                Icon(_icon(i),
                    size: 16,
                    color: _answered && i == question.answer
                        ? AppTheme.green2
                        : (_answered && i == selected
                            ? AppTheme.red2
                            : AppTheme.grey4)),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(question.options[i],
                        style: const TextStyle(
                            fontSize: AppTheme.infFontSize,
                            color: Colors.white))),
              ]),
            ),
          ),
        if (_answered)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              _isCorrect
                  ? l10n.readingCorrect
                  : l10n.readingWrongAnswer(question.correctOption),
              style: TextStyle(
                  fontSize: AppTheme.smallFontSize,
                  color: _isCorrect ? AppTheme.green2 : AppTheme.red2),
            ),
          ),
      ]),
    );
  }
}

