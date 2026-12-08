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
import 'progress_screen.dart'
    show categoryCountLabel, wordCollectionTitle, wordTopCategoryTitle;

/// Zwischenliste „Sammlungen“ einer Dach-Kategorie (Ticket #91).
///
/// Wird geöffnet, wenn im Lernen- bzw. Fortschritt-Screen eine Top-Kategorie
/// als Button angetippt wird: „Verben“ führt zu „Erste Verben“/„Weitere
/// Verben“, „Adjektive“ zu ihrer Sammlung mit den fünf Gruppen. Im Modus
/// 'learn' öffnet eine Sammlung den Kategorie- bzw. Sammlungs-Screen, im
/// Modus 'progress' die read-only Fortschritts-Gruppe.
class TopCategoryScreen extends StatefulWidget {
  const TopCategoryScreen({super.key});

  @override
  State<TopCategoryScreen> createState() => _TopCategoryScreenState();
}

class _TopCategoryScreenState extends State<TopCategoryScreen> with RouteAware {
  CourseTopCategory? _top;
  String _mode = 'learn';
  Map<String, CategoryCounts> _counts = {};
  bool _subscribed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is TopCategoryScreenArgs && _top == null) {
      _top = topCategoryById(args.topCategoryId);
      _mode = args.mode;
    }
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

  /// Öffnet eine Sammlung: genau eine Kategorie direkt (Lernen bzw.
  /// Fortschritt), sonst die Unterkategorien-Liste.
  void _open(WordCollection collection) {
    if (collection.categories.length == 1) {
      Navigator.of(context).pushNamed(
          _mode == 'progress' ? AppRoutes.progressGroup : AppRoutes.category,
          arguments: collection.categoryIds.first);
    } else {
      Navigator.of(context).pushNamed(AppRoutes.collection,
          arguments:
              CollectionScreenArgs(collectionId: collection.id, mode: _mode));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = _top;
    final collections = top?.collections ?? const <WordCollection>[];

    return Scaffold(
      body: Column(children: [
        BoxTitle(
            title: top != null ? wordTopCategoryTitle(l10n, top) : '',
            onInfo: () => showInfoDialog(
                context,
                _mode == 'progress' ? l10n.infProgress : l10n.infLearning,
                l10n.information)),
        const AppNavBar(),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.contentPadding),
              child: Column(children: [
                const SizedBox(height: 8),
                Text(l10n.catSelectSubcategory,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: AppTheme.lblFontSize)),
                const SizedBox(height: AppTheme.contentSpacing),
                for (final collection in collections)
                  Padding(
                    padding:
                        const EdgeInsets.only(bottom: AppTheme.contentSpacing),
                    child: SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _open(collection),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  wordCollectionTitle(l10n, collection),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: AppTheme.btnFontSize),
                                ),
                              ),
                              Text(
                                _sumCounts(collection).hasWords
                                    ? categoryCountLabel(
                                        l10n, _sumCounts(collection))
                                    : '',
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
              ]),
            ),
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

