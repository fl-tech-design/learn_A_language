import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dialogs/info_dialog.dart';
import '../l10n/app_localizations.dart';
import '../managers/navigation_state.dart';
import '../managers/user_state.dart';
import '../models/dialogue_models.dart';
import '../routes.dart';
import '../services/audio_service.dart';
import '../services/dialogue_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

/// Dialog-Ansicht (Ticket #134, Teil A).
///
/// Zeigt die Dialoge des aktiven Kurses (Sprache aus dem Kurs-Kontext, Stufe
/// aus dem Routen-Argument `course.level`) als Liste. Ein Tipp öffnet den
/// Dialog mit den Gesprächsbeiträgen in chronologischer Reihenfolge und
/// Audio-Wiedergabe pro Beitrag.
///
/// Die Inhalte liegen vollständig in den installierten Kurs-Packs
/// (`language_dict/<lang>_dialogues/…`), deshalb funktioniert die Ansicht
/// offline. Fehlt die Datei (nicht installiertes/altes Paket, Stufe ohne
/// Dialoge), erscheint ein Hinweis – kein Absturz.
class DialogueScreen extends StatefulWidget {
  const DialogueScreen({super.key});

  @override
  State<DialogueScreen> createState() => _DialogueScreenState();
}

class _DialogueScreenState extends State<DialogueScreen> {
  Future<DialogueDocument>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_future != null) return;

    // Optionales Routen-Argument: die CEFR-Stufe des geöffneten Kurses
    // (z. B. `'A1'`), wie beim Grammatik-Screen.
    final arg = ModalRoute.of(context)?.settings.arguments;
    final level = (arg is String && arg.trim().isNotEmpty)
        ? arg.trim().toLowerCase()
        : 'a1';

    final lang = context.read<NavigationState>().resolveActiveLang(
          context.read<UserState>().userData,
        );
    _future = context.read<DialogueService>().load(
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
            title: l10n.titPageDialogues,
            onInfo: () =>
                showInfoDialog(context, l10n.infDialogues, l10n.information)),
        const AppNavBar(),
        Expanded(
          child: FutureBuilder<DialogueDocument>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.colorPrimary));
              }
              final document = snapshot.data ?? const DialogueDocument();
              if (document.isEmpty) {
                return Center(
                    child: Padding(
                        padding:
                            const EdgeInsets.all(AppTheme.contentPadding),
                        child: Text(l10n.dialogueNoContent,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: AppTheme.infFontSize,
                                color: AppTheme.grey4))));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppTheme.contentPadding),
                itemCount: document.entries.length,
                itemBuilder: (context, index) {
                  final entry = document.entries[index];
                  return _DialogueTile(
                    entry: entry,
                    levelLabel: document.levelLabel,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DialogueDetailView(entry: entry),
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

/// Ein Dialog in der Übersichtsliste: Titel, Stufe und Audio-Kennzeichnung.
class _DialogueTile extends StatelessWidget {
  final DialogueEntry entry;
  final String levelLabel;
  final VoidCallback onTap;

  const _DialogueTile({
    required this.entry,
    required this.levelLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = entry.title.isNotEmpty ? entry.title : entry.id;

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
          if (entry.hasAudio)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child:
                  Icon(Icons.volume_up, size: 18, color: AppTheme.colorPrimary),
            ),
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: AppTheme.infFontSize, color: Colors.white))),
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

/// Detailansicht eines Dialogs: Hinweis (falls vorhanden) und alle
/// Gesprächsbeiträge in Datenreihenfolge mit Wiedergabe pro Beitrag.
class DialogueDetailView extends StatefulWidget {
  final DialogueEntry entry;

  const DialogueDetailView({super.key, required this.entry});

  @override
  State<DialogueDetailView> createState() => _DialogueDetailViewState();
}

class _DialogueDetailViewState extends State<DialogueDetailView> {
  AudioService? _audio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio ??= context.read<AudioService>();
  }

  @override
  void dispose() {
    // Laufende Wiedergabe beim Verlassen stoppen.
    final audio = _audio;
    if (audio != null) unawaited(audio.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = widget.entry;
    final title = entry.title.isNotEmpty ? entry.title : l10n.titPageDialogues;

    return Scaffold(
      body: Column(children: [
        BoxTitle(
            title: title,
            onInfo: () =>
                showInfoDialog(context, l10n.infDialogues, l10n.information)),
        const AppNavBar(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.contentPadding),
            children: [
              if (entry.note.isNotEmpty)
                Container(
                  margin:
                      const EdgeInsets.only(bottom: AppTheme.contentSpacing),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: AppTheme.grey2.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4)),
                  child: Text(entry.note,
                      style: const TextStyle(
                          fontSize: AppTheme.smallFontSize,
                          color: AppTheme.grey4)),
                ),
              for (final turn in entry.turns)
                _TurnTile(
                  turn: turn,
                  onPlay: turn.hasAudio
                      ? () => _audio?.playRelativePath(turn.audio)
                      : null,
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

/// Ein Gesprächsbeitrag: Sprecher-Kennung (A/B), Text und Wiedergabe.
class _TurnTile extends StatelessWidget {
  final DialogueTurn turn;
  final VoidCallback? onPlay;

  const _TurnTile({required this.turn, this.onPlay});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          border: Border.all(color: AppTheme.grey3),
          borderRadius: BorderRadius.circular(6)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.colorPrimary)),
          child: Text(turn.speaker,
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize,
                  color: AppTheme.colorPrimary,
                  fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 8),
        Expanded(
            child: Text(turn.text,
                style: const TextStyle(
                    fontSize: AppTheme.infFontSize, color: Colors.white))),
        if (onPlay != null)
          IconButton(
            iconSize: 22,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            color: AppTheme.colorPrimary,
            onPressed: onPlay,
            icon: const Icon(Icons.volume_up),
          ),
      ]),
    );
  }
}
