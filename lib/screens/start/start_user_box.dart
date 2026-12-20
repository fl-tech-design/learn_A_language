import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../managers/data_state.dart';
import '../../managers/navigation_state.dart';
import '../../managers/vocab_queries.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';

/// Benutzer-Box mit Fortschrittszahlen und „Benutzer wechseln“.
///
/// Ausgelagert aus `start_screen.dart` (Ticket #165, AK 1). Abonniert den
/// globalen [routeObserver] und aktualisiert die Zahlen über
/// [RouteAware.didPopNext], sobald eine Route darüber geschlossen wird.
class UserInfoBox extends StatefulWidget {
  /// Wird vom „Benutzer wechseln“-Button ausgelöst.
  ///
  /// Früher holte sich die Box den State des Startbildschirms über
  /// `findAncestorStateOfType` (Ticket #165: jetzt expliziter Callback).
  final VoidCallback onChangeUser;

  const UserInfoBox({super.key, required this.onChangeUser});

  @override
  State<UserInfoBox> createState() => _UserInfoBoxState();
}

class _UserInfoBoxState extends State<UserInfoBox> with RouteAware {
  bool _subscribed = false;

  /// Gecachte Stats-Future: wird NUR neu erzeugt, wenn sich der Benutzer
  /// oder [NavigationState.statsVersion] aendert. Ein Rebuild ohne solche
  /// Aenderung (Orientierung, Locale, Parent-setState) laedt nicht neu.
  Future<UserStats>? _statsFuture;
  String? _statsUser;
  int? _statsVersion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_subscribed) {
      final route = ModalRoute.of(context);
      if (route != null) {
        routeObserver.subscribe(this, route);
        _subscribed = true;
      }
    }
  }

  @override
  void didPopNext() {
    context.read<NavigationState>().notifyStatsChanged();
  }

  @override
  void dispose() {
    if (_subscribed) routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dataState = context.watch<DataState>();
    final navState = context.watch<NavigationState>();
    final l10n = AppLocalizations.of(context);
    final username = dataState.appData.loggedUName;

    if (username.isEmpty) {
      _statsFuture = null;
      _statsUser = null;
      _statsVersion = null;
      return const SizedBox.shrink();
    }
    final version = navState.statsVersion;
    if (_statsFuture == null ||
        _statsUser != username ||
        _statsVersion != version) {
      _statsFuture = context.read<VocabQueries>().getUserStats(username);
      _statsUser = username;
      _statsVersion = version;
    }

    return FutureBuilder<UserStats>(
        future: _statsFuture,
        builder: (ctx, snapshot) {
          final stats = snapshot.data;
          if (stats == null) {
            return const SizedBox.shrink();
          }
          return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration:
                  BoxDecoration(border: Border.all(color: AppTheme.grey3)),
              child: _buildBoxBody(l10n, stats, username));
        });
  }

  Widget _buildBoxBody(
      AppLocalizations l10n, UserStats stats, String username) {
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    final statsCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(username,
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: Color(0xFFFFB31A))),
        Text('${l10n.catNewWords}: ${stats.newCount}',
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: Colors.white70)),
        Text('${l10n.catDueWords}: ${stats.dueCount}',
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: Colors.white70)),
        Text('${l10n.catReadWords}: ${stats.readCount}',
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: Colors.white70)),
        Text('${l10n.catLearnedWords}: ${stats.learnedCount}',
            style: const TextStyle(
                fontSize: AppTheme.smallFontSize, color: Colors.white70)),
        if (stats.streak.current > 0)
          Text(l10n.streakAndRecord(stats.streak.current, stats.streak.longest),
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: Color(0xFFFFB31A))),
      ],
    );
    final buttonsCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _actionOutlined(l10n.btnChangeUser, widget.onChangeUser),
      ],
    );
    if (isPortrait) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: statsCol),
          const SizedBox(width: 10),
          SizedBox(width: 170, child: buttonsCol),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        statsCol,
        const SizedBox(height: 6),
        buttonsCol,
      ],
    );
  }

  Widget _actionOutlined(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 10),
        foregroundColor: AppTheme.grey5,
        side: const BorderSide(color: AppTheme.grey3),
        minimumSize: const Size(0, 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child:
          Text(label, style: const TextStyle(fontSize: AppTheme.smallFontSize)),
    );
  }
}
