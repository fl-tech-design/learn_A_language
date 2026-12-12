import '../routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../managers/data_state.dart';
import '../managers/navigation_state.dart';
import '../managers/user_state.dart';
import '../managers/vocab_queries.dart';
import '../models/app_models.dart';
import '../widgets/app_widgets.dart';
import '../dialogs/info_dialog.dart';
import '../l10n/app_localizations.dart';
import 'word_labels.dart'
    show categoryCountLabel, wordTopCategoryTitle;

/// Learning category selection screen.
///
/// Zeigt die Lern-Sammlungen ("Erste Verben" direkt lernbar, "Weitere Verben"
/// mit 5 Unterkategorien) sowie den Ordner "Gelernte Wörter" mit allen fertig
/// gelernten Wörtern (maxLevel). Ein Tipp öffnet den Kategorie- bzw.
/// Sammlungs-Screen. In jeder Kategorie gibt es die Modi Neue/Fällige/Gelesene
/// Wörter – jeweils nur mit den Daten dieser Kategorie.
class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});
  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> with RouteAware {
  Map<String, CategoryCounts> _counts = {};
  bool _subscribed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshCounts();
    if (!_subscribed) {
      final route = ModalRoute.of(context);
      if (route is PageRoute) {
        routeObserver.subscribe(this, route);
        _subscribed = true;
      }
    }
  }

  @override
  void didPopNext() {
    _refreshCounts();
  }

  @override
  void dispose() {
    if (_subscribed) {
      routeObserver.unsubscribe(this);
    }
    super.dispose();
  }

  Future<void> _refreshCounts() async {
    final uname = context.read<DataState>().appData.loggedUName;
    if (uname.isEmpty) return;
    final lang = context
        .read<NavigationState>()
        .resolveActiveLang(context.read<UserState>().userData);
    final counts = await context
        .read<VocabQueries>()
        .getCategoryCounts(uname, langCode: lang);
    if (mounted) setState(() => _counts = counts);
  }

  /// Aggregiert die Zähler aller Kategorien einer Sammlung.
  CategoryCounts _sumCounts(WordCollection collection) {
    var total = 0;
    var n = 0;
    var d = 0;
    var l = 0;
    for (final catId in collection.categoryIds) {
      final c = _counts[catId];
      if (c == null) continue;
      total += c.total;
      n += c.newCount;
      d += c.dueCount;
      l += c.learnedCount;
    }
    return CategoryCounts(
      total: total,
      newCount: n,
      dueCount: d,
      learnedCount: l,
    );
  }

  /// Öffnet eine Dach-Kategorie: bei genau einer Sammlung direkt deren
  /// Unterkategorien (Ticket #107), sonst die Zwischenliste der Sammlungen
  /// (Ticket #91, z. B. „Verben“ -> Erste/Weitere Verben).
  void _openTopCategory(CourseTopCategory top) {
    final collections = top.collections;
    if (collections.length == 1) {
      final collection = collections.single;
      if (collection.categories.length == 1) {
        Navigator.of(context).pushNamed(AppRoutes.category,
            arguments: collection.categoryIds.first);
      } else {
        Navigator.of(context).pushNamed(AppRoutes.collection,
            arguments: CollectionScreenArgs(collectionId: collection.id));
      }
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.topCategory,
        arguments: TopCategoryScreenArgs(topCategoryId: top.id));
  }

  /// Zähler über alle Sammlungen einer Dach-Kategorie (für den Top-Button).
  CategoryCounts _topCounts(CourseTopCategory top) {
    var total = 0;
    var n = 0;
    var d = 0;
    var l = 0;
    for (final collection in top.collections) {
      final c = _sumCounts(collection);
      total += c.total;
      n += c.newCount;
      d += c.dueCount;
      l += c.learnedCount;
    }
    return CategoryCounts(
      total: total,
      newCount: n,
      dueCount: d,
      learnedCount: l,
    );
  }

  /// Anzahl aller fertig gelernten Wörter (maxLevel) über alle Kategorien.
  int get _learnedAllCount {
    var l = 0;
    for (final c in _counts.values) {
      l += c.learnedCount;
    }
    return l;
  }

  /// Öffnet den Ordner „Gelernte Wörter": alle auf maxLevel gelernten Karten.
  void _openLearnedWords() {
    if (_learnedAllCount == 0) return;
    final nav = context.read<NavigationState>();
    nav.setWordMode('learned');
    nav.setSelectedCategoryId(null);
    Navigator.of(context).pushNamed(AppRoutes.word);
  }

  /// Ordner-Button für alle fertig gelernten Wörter (maxLevel).
  Widget _learnedWordsButton() {
    final l10n = AppLocalizations.of(context);
    final count = _learnedAllCount;
    return SizedBox(
        height: 50,
        width: double.infinity,
        child: OutlinedButton(
          onPressed: count == 0 ? null : _openLearnedWords,
          child: Text('${l10n.catLearnedWords} ($count)',
              style: const TextStyle(fontSize: AppTheme.btnFontSize)),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topCategories = courseTopCategories.toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return Scaffold(
      body: Column(children: [
        BoxTitle(
            title: l10n.titPageLearning,
            onInfo: () =>
                showInfoDialog(context, l10n.infLearning, l10n.information)),
        const AppNavBar(),
        Expanded(
            child: SingleChildScrollView(
                child: Padding(
                    padding: const EdgeInsets.all(AppTheme.contentPadding),
                    child: Column(children: [
                      const SizedBox(height: 8),
                      Text(l10n.catSelect,
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(fontSize: AppTheme.lblFontSize)),
                      const SizedBox(height: AppTheme.contentSpacing),
                      for (final top in topCategories)
                        if (_topCounts(top).hasWords)
                          Padding(
                            padding: const EdgeInsets.only(
                                bottom: AppTheme.contentSpacing),
                            child: SizedBox(
                              height: 50,
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => _openTopCategory(top),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          wordTopCategoryTitle(l10n, top),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              fontSize: AppTheme.btnFontSize),
                                        ),
                                      ),
                                      Text(
                                        categoryCountLabel(
                                            l10n, _topCounts(top)),
                                        style: const TextStyle(
                                            fontSize: AppTheme.smallFontSize,
                                            color: AppTheme.grey4),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      const SizedBox(height: AppTheme.contentSpacing),
                      _learnedWordsButton(),
                    ])))),
        BoxBottom(
            onSettings: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
            onExit: AppTheme.closeApp),
      ]),
    );
  }
}
