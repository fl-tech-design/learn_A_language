import '../routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/app_models.dart';
import '../models/language_registry.dart';
import '../managers/user_state.dart';
import '../managers/data_state.dart';
import '../managers/navigation_state.dart';
import '../managers/vocab_queries.dart';
import '../widgets/app_widgets.dart';
import '../services/pack_manager.dart';
import '../services/pack_paths.dart';
import '../dialogs/login_dialog.dart';
import '../dialogs/create_user_dialog.dart';
import '../dialogs/info_dialog.dart';
import '../dialogs/confirm_dialog.dart';
import '../l10n/app_localizations.dart';

/// Main menu screen – 1:1 from startpage.py / startpage.kv.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});
  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  bool _checked = false;
  String? _selectedCourseId;
  final Set<String> _expandedMyLanguages = {};
  final Set<String> _expandedNewLanguages = {};

  /// Installierte Kurs-Packs (Marker-basiert, über den PackManager).
  Set<String> _installedPackIds = {};
  bool _packsLoaded = false;

  /// Im Manifest vorhandene Kurs-Packs – nur dafür gibt es Install-Buttons.
  Set<String> _availablePackIds = {};
  bool _manifestLoaded = false;

  /// Installierte Kurse, für die im Manifest eine neuere Pack-Version vorliegt
  /// (Update-Button auf der jeweiligen Level-Zeile).
  Set<String> _updatablePackIds = {};
  bool _updateCheckStarted = false;

  /// Kurs-Pack, dessen Paket gerade installiert/deinstalliert wird (Spinner).
  String? _busyPackId;

  /// Aktuelle Installations-Phase pro Kurs-Pack (für die Fortschrittsanzeige).
  final Map<String, PackInstallStep> _packInstallSteps = {};

  /// Zuletzt behandelte Muttersprache (Skip-Guard): jede Muttersprache wird pro
  /// Sitzung bzw. pro User-Wechsel GENAU EINMAL geprüft (Install + Update) –
  /// verhindert Doppel-Downloads bei Rebuilds/Mehrfach-Triggers.
  String? _autoMaintainHandledLang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkUser();
    if (!_packsLoaded) {
      _packsLoaded = true;
      _loadInstalledPacks();
    }
    if (!_manifestLoaded) {
      _manifestLoaded = true;
      _loadManifestPacks();
    }
    if (!_updateCheckStarted) {
      _updateCheckStarted = true;
      _checkPackUpdates();
    }
    // Muttersprache des eingeloggten Users (falls vorhanden) im Hintergrund
    // pflegen: fehlendes Paket installieren bzw. veraltetes aktualisieren.
    _autoMaintainMotherTongue();
  }

  /// Lädt die installierten Kurs-Packs (Marker-basiert, ohne Netzwerk).
  Future<void> _loadInstalledPacks() async {
    final packs = await context.read<PackManager>().installedPacks();
    if (!mounted) return;
    setState(() => _installedPackIds = packs);
  }

  /// Lädt die im Manifest vorhandenen Kurs-Packs (für die Install-Buttons).
  /// Manifestfehler (offline) führen zu einem leeren Set – es werden dann
  /// einfach keine Install-Buttons angeboten.
  Future<void> _loadManifestPacks() async {
    Set<String> ids = {};
    try {
      ids = (await context.read<PackManager>().loadManifest()).packIds;
    } on PackException {
      ids = {};
    }
    if (!mounted) return;
    setState(() => _availablePackIds = ids);
  }

  /// Prüft einmal pro Sitzung im Hintergrund, für welche installierten Kurse
  /// eine neuere Pack-Version im Manifest vorliegt. Offline- oder
  /// Manifestfehler liefern ein leeres Set – die Startseite verhält sich dann
  /// wie bisher.
  Future<void> _checkPackUpdates() async {
    final packManager = context.read<PackManager>();
    final updates = await packManager.packsWithUpdates();
    if (!mounted) return;
    setState(() => _updatablePackIds = updates);
  }

  /// Pflegt die Muttersprache des eingeloggten Users im Hintergrund (Ticket
  /// #104): Für die Level der gewählten Kurse (ohne Kurse: A1) werden fehlende
  /// Kurs-Packs installiert bzw. veraltete aktualisiert. Nur die Muttersprache
  /// wird automatisch gepflegt – alle anderen Packs zeigen weiterhin nur die
  /// Buttons.
  ///
  /// Wichtige Regeln (Ticket #68, #104, #108):
  /// - Ohne eingeloggten User bzw. ohne bekannte Muttersprache passiert NICHTS
  ///   (kein Download vor der Registrierung).
  /// - Bereits installierte Packs werden nicht neu heruntergeladen, außer das
  ///   Manifest bietet eine neuere Version des Levels an.
  /// - pro Muttersprache genau einmal prüfen
  ///   (Skip-Guard [_autoMaintainHandledLang]).
  Future<void> _autoMaintainMotherTongue() async {
    if (_busyPackId != null) return;
    final userState = context.read<UserState>();
    final mLang = userState.userData?.mLang;
    if (mLang == null || mLang.isEmpty) return;
    if (_autoMaintainHandledLang == mLang) return; // schon behandelt
    _autoMaintainHandledLang = mLang;

    final packManager = context.read<PackManager>();
    final installed = await packManager.installedPacks();
    if (!mounted) return;
    setState(() => _installedPackIds = installed);

    final PackManifest manifest;
    try {
      manifest = await packManager.loadManifest();
    } on PackException {
      return; // Offline: kein automatischer Download.
    }

    final updates = await packManager.packsWithUpdates();
    if (!mounted) return;
    setState(() => _updatablePackIds = updates);

    final levels = userState.selectedCourses.isEmpty
        ? <String>{'a1'}
        : {for (final c in userState.selectedCourses) c.level.toLowerCase()};
    for (final level in levels) {
      final packId = coursePackId(mLang, level);
      if (manifest.entryFor(packId) == null) continue;
      if (!installed.contains(packId) || updates.contains(packId)) {
        await _installPack(packId);
      }
    }
  }

  void _checkUser() {
    if (_checked) return;
    final dataState = context.read<DataState>();
    final users = dataState.appData.registeredUser;
    if (users.isEmpty || !dataState.appData.stayLoggedIn) {
      _checked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (users.isEmpty) {
          _showCreateUser();
        } else {
          _showLogin();
        }
      });
    } else {
      _checked = true;
    }
  }

  /// Installiert das Kurs-Pack [packId]: Download → SHA-256-Prüfung →
  /// Entpacken (PackManager). Danach werden Kurs-Katalog und Muttersprachen
  /// neu erkannt.
  ///
  /// Ist [packId] ein Lernkurs, wird zusätzlich das Muttersprachen-Pack
  /// desselben Levels sichergestellt (Übersetzungen).
  Future<void> _installPack(String packId) async {
    if (_busyPackId != null) return;
    final l10n = AppLocalizations.of(context);
    final success = await _installPackInternal(
        packId, '${l10n.packInstall}: ${_packLabel(packId)}');
    if (!success || !mounted) return;

    final parsed = parseCoursePackId(packId);
    if (parsed == null) return;
    final mLang = context.read<UserState>().userData?.mLang;
    if (mLang == null || mLang.isEmpty || mLang == parsed.lang) return;
    final motherId = coursePackId(mLang, parsed.level);
    if (_installedPackIds.contains(motherId)) return;
    // Fehlt das Muttersprachen-Level im Manifest, wird es still übersprungen.
    await _installPackInternal(
        motherId,
        '${l10n.packInstall}: '
        '${courseLanguageName(mLang)} ${parsed.level.toUpperCase()}',
        silentPackNotFound: true);
  }

  /// Führt die Installation aus (Busy-State, Fortschritt, Meldungen).
  Future<bool> _installPackInternal(String packId, String message,
      {bool silentPackNotFound = false}) async {
    setState(() => _busyPackId = packId);
    final l10n = AppLocalizations.of(context);
    final packManager = context.read<PackManager>();
    final dataState = context.read<DataState>();
    final userState = context.read<UserState>();
    try {
      await packManager.install(packId, onProgress: (step) {
        if (mounted) setState(() => _packInstallSteps[packId] = step);
      });
      await _loadInstalledPacks();
      // Nach erfolgreichem Install/Update ist kein Update-Hinweis mehr nötig.
      if (mounted) setState(() => _updatablePackIds.remove(packId));
      await dataState.refreshLanguages();
      // Ticket #74: Wortschatz der installierten Sprache für einen
      // eingeloggten Nutzer sofort sicherstellen (init + Migration). Ohne
      // diesen Aufruf blieben bestehende el/ru-Kurse leer, bis zum nächsten
      // Login – die Spiele zeigten „Keine gelesenen Wörter".
      final uname = userState.userData?.uName;
      final lang = parseCoursePackId(packId)?.lang;
      if (uname != null && uname.isNotEmpty && lang != null) {
        await userState.ensureVocabForLang(lang);
      }
      if (mounted) _showSnack(message);
      return true;
    } on PackException catch (e) {
      if (silentPackNotFound && e.kind == PackErrorKind.packNotFound) {
        return false;
      }
      final String errorText;
      if (e.kind == PackErrorKind.sizeMismatch) {
        // Unvollständiger Download: erwartete/erhaltene Größe aus dem
        // `cause`-Record anzeigen (schneller Fehlerfall vor der SHA-Prüfung).
        final size = e.cause;
        if (size is ({int expected, int actual})) {
          errorText = l10n.packInstallSizeMismatch(size.expected, size.actual);
        } else {
          errorText = l10n.packInstallFailed(e.toString());
        }
      } else if (e.kind == PackErrorKind.appVersionTooLow) {
        // App zu alt: erforderliche min_app_version aus dem Manifest anzeigen.
        errorText = l10n.packInstallVersionTooLow(e.cause?.toString() ?? '');
      } else if (e.kind == PackErrorKind.insufficientStorage) {
        // Ticket #133: benötigten/verfügbaren Platz aus dem `cause`-Record
        // anzeigen (in MiB, damit die Zahl lesbar bleibt).
        final space = e.cause;
        if (space is ({int required, int available})) {
          errorText = l10n.packInstallInsufficientSpace(
              _toMiB(space.required), _toMiB(space.available));
        } else {
          errorText = l10n.packInstallFailed(e.toString());
        }
      } else {
        errorText = l10n.packInstallFailed(e.toString());
      }
      if (mounted) _showSnack(errorText);
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _busyPackId = null;
          _packInstallSteps.remove(packId);
        });
      }
    }
  }

  /// Anzeigename eines Kurs-Packs (`de_a1` → „Deutsch A1").
  String _packLabel(String packId) {
    final parsed = parseCoursePackId(packId);
    if (parsed == null) return packId;
    return '${courseLanguageName(parsed.lang)} ${parsed.level.toUpperCase()}';
  }

  /// Bytes als aufgerundete MiB (für Fehlermeldungen, Ticket #133).
  static int _toMiB(int bytes) => (bytes / (1024 * 1024)).ceil();

  /// Deinstalliert das Kurs-Pack [packId] nach Bestätigung.
  Future<void> _uninstallPack(String packId) async {
    if (_busyPackId != null) return;
    final l10n = AppLocalizations.of(context);
    final packManager = context.read<PackManager>();
    final dataState = context.read<DataState>();
    final label = _packLabel(packId);
    final message = '${l10n.packUninstall}: $label';
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.packUninstallTitle,
      message: l10n.packUninstallMsg(label),
      confirmText: l10n.confirm,
      cancelText: l10n.chancel,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busyPackId = packId);
    try {
      await packManager.uninstall(packId);
      await _loadInstalledPacks();
      await dataState.refreshLanguages();
      if (mounted) _showSnack(message);
    } on PackException catch (e) {
      final errorText = l10n.packUninstallFailed(e.toString());
      if (mounted) _showSnack(errorText);
    } finally {
      if (mounted) setState(() => _busyPackId = null);
    }
  }

  /// Hinweis-Banner für den Erststart: noch kein Sprachpaket installiert.
  Widget _packHintBanner() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.colorPrimary),
        borderRadius: BorderRadius.circular(6),
        color: AppTheme.colorPrimary.withValues(alpha: 0.15),
      ),
      child: Row(
        children: [
          const Icon(Icons.download, color: AppTheme.colorPrimary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.packInstallHint,
              style: const TextStyle(
                  fontSize: AppTheme.smallFontSize, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showLogin() async {
    final dataState = context.read<DataState>();
    final l10n = AppLocalizations.of(context);
    final userState = context.read<UserState>();
    final result = await showLoginDialog(
      context,
      dataState.appData.registeredUser,
      l10n.btnChangeUser,
      l10n.btnAddUser,
      l10n.chancel,
    );
    if (result == null) return;
    if (result == '__add__') {
      await _showCreateUser();
    } else {
      final error = await userState.login(result);
      if (!mounted) return;
      if (error != null) {
        _showSnack(error);
        return;
      }
      await dataState.loadAppData();
      if (!mounted) return;
      setState(() {});
    }
  }

  Future<void> _showCreateUser() async {
    final dataState = context.read<DataState>();
    final l10n = AppLocalizations.of(context);
    final userState = context.read<UserState>();
    // Muttersprachen-Auswahl: ALLE nachinstallierbaren Sprach-Kandidaten (nicht
    // nur bereits installierte Dicts) – damit sich der allererste User VOR dem
    // ersten Pack-Download registrieren kann; danach installiert die App dessen
    // Muttersprache automatisch (siehe _autoInstallMotherTongue).
    final motherTongueCodes = List<String>.of(courseCandidateCodes)
      ..sort((a, b) => courseLanguageName(a).compareTo(courseLanguageName(b)));
    final motherTongueLabels = [
      for (final code in motherTongueCodes) courseLanguageName(code),
    ];
    final result = await showCreateUserDialog(
      context,
      l10n.uRegistration,
      l10n.infUserReg,
      l10n.mLang,
      motherTongueCodes,
      motherTongueLabels,
      l10n.confirm,
      l10n.chancel,
    );
    if (result == null) return;
    final error =
        await userState.registerUser(result['username']!, result['m_lang']!);
    if (!mounted) return;
    if (error != null) {
      _showSnack(error);
      return;
    }
    await dataState.loadAppData();
    if (!mounted) return;
    setState(() {});
  }

  /// Einmalige, dezente Hinweis-Anzeige nach einer Nutzeraktion (kein Dialog,
  /// kein Dauer-Spam – nur ein SnackBar pro Aktion).
  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmRemoveCourse(String courseId) async {
    final userState = context.read<UserState>();
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.titRemoveCourse,
      message: l10n.msgRemoveCourse,
      confirmText: l10n.confirm,
      cancelText: l10n.chancel,
    );
    if (confirmed != true || !mounted) return;
    await userState.removeCourse(courseId);
    if (!mounted) return;
    setState(() {
      if (_selectedCourseId == courseId) _selectedCourseId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dataState = context.watch<DataState>();
    final userState = context.watch<UserState>();
    final l10n = AppLocalizations.of(context);
    final courses = userState.selectedCourses;
    final newCourses = userState.availableNewCourses;
    final selectedCourse =
        _selectedCourseId != null ? availableCourses[_selectedCourseId] : null;
    // Alle potenziellen Kurssprachen (inkl. noch nicht installierter Packs).
    final allLangCodes = List<String>.of(courseCandidateCodes)
      ..sort((a, b) => courseLanguageName(a).compareTo(courseLanguageName(b)));
    // Ticket #104: Die Muttersprache ist kein auswählbares Lernziel (kein
    // de-de) – sie erscheint als eigene, nicht klickbare Zeile.
    final motherTongue = userState.userData?.mLang;

    return Scaffold(
      body: Column(
        children: [
          BoxTitle(
            title: l10n.titPageStart,
            onInfo: () =>
                showInfoDialog(context, l10n.infStart, l10n.information),
          ),
          Expanded(
            child: OrientationBuilder(
              builder: (context, orientation) {
                final isPortrait = orientation == Orientation.portrait;
                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.contentPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── UserInfoBox (top, full width) – nur Portrait.
                        // Im Landscape ist sie Teil der 3-Spalten-Gruppe.
                        if (isPortrait &&
                            dataState.appData.loggedUName.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                                bottom: AppTheme.contentSpacing),
                            child: _UserInfoBox(),
                          ),
                        const SizedBox(height: 16),
                        // ── Erststart-Hinweis: noch kein Sprachpaket ──
                        if (_packsLoaded && _installedPackIds.isEmpty) ...[
                          _packHintBanner(),
                          const SizedBox(height: AppTheme.contentSpacing),
                        ],
                        // ── Course detail or Meine Kurse + Neue Kurse ──
                        if (selectedCourse != null)
                          _CourseDetailView(
                            course: selectedCourse,
                            onBack: () =>
                                setState(() => _selectedCourseId = null),
                            hasContent:
                                userState.courseHasContent(selectedCourse),
                          )
                        else ...[
                          if (isPortrait) ...[
                            // ── Meine Kurse ──
                            _MyCoursesSection(
                              courses: courses,
                              installedPackIds: _installedPackIds,
                              updatablePackIds: _updatablePackIds,
                              availablePackIds: _availablePackIds,
                              busyPackId: _busyPackId,
                              installSteps: _packInstallSteps,
                              onInstall: _installPack,
                              onUninstall: _uninstallPack,
                              selectedId: _selectedCourseId,
                              expandedLanguages: _expandedMyLanguages,
                              onTap: (id) => setState(() {
                                _selectedCourseId =
                                    _selectedCourseId == id ? null : id;
                              }),
                              onRemove: _confirmRemoveCourse,
                              onToggleLanguage: (code) => setState(() {
                                if (!_expandedMyLanguages.add(code)) {
                                  _expandedMyLanguages.remove(code);
                                }
                              }),
                            ),
                            const SizedBox(height: AppTheme.contentSpacing),
                            // ── Neue Kurse ──
                            _NewLanguagesSection(
                              courses: newCourses,
                              allLangCodes: allLangCodes,
                              motherTongue: motherTongue,
                              installedPackIds: _installedPackIds,
                              updatablePackIds: _updatablePackIds,
                              availablePackIds: _availablePackIds,
                              busyPackId: _busyPackId,
                              installSteps: _packInstallSteps,
                              expandedLanguages: _expandedNewLanguages,
                              onAdd: (id) async {
                                await userState.addCourse(id);
                                if (mounted) setState(() {});
                              },
                              onToggleLanguage: (code) => setState(() {
                                if (!_expandedNewLanguages.add(code)) {
                                  _expandedNewLanguages.remove(code);
                                }
                              }),
                              onInstall: _installPack,
                              onUninstall: _uninstallPack,
                            ),
                          ] else ...[
                            // Landscape: UserInfoBox + Meine Kurse + Neue
                            // Kurse nebeneinander (3 Spalten).
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (dataState
                                    .appData.loggedUName.isNotEmpty) ...[
                                  Expanded(
                                    flex: 3,
                                    child: _UserInfoBox(),
                                  ),
                                  const SizedBox(
                                      width: AppTheme.contentSpacing),
                                ],
                                Expanded(
                                  flex: 4,
                                  child: _MyCoursesSection(
                                    courses: courses,
                                    installedPackIds: _installedPackIds,
                                    updatablePackIds: _updatablePackIds,
                                    availablePackIds: _availablePackIds,
                                    busyPackId: _busyPackId,
                                    installSteps: _packInstallSteps,
                                    onInstall: _installPack,
                                    onUninstall: _uninstallPack,
                                    selectedId: _selectedCourseId,
                                    expandedLanguages: _expandedMyLanguages,
                                    onTap: (id) => setState(() {
                                      _selectedCourseId =
                                          _selectedCourseId == id ? null : id;
                                    }),
                                    onRemove: _confirmRemoveCourse,
                                    onToggleLanguage: (code) => setState(() {
                                      if (!_expandedMyLanguages.add(code)) {
                                        _expandedMyLanguages.remove(code);
                                      }
                                    }),
                                  ),
                                ),
                                const SizedBox(width: AppTheme.contentSpacing),
                                Expanded(
                                  flex: 5,
                                  child: _NewLanguagesSection(
                                    courses: newCourses,
                                    allLangCodes: allLangCodes,
                                    motherTongue: motherTongue,
                                    installedPackIds: _installedPackIds,
                                    updatablePackIds: _updatablePackIds,
                                    availablePackIds: _availablePackIds,
                                    busyPackId: _busyPackId,
                                    installSteps: _packInstallSteps,
                                    expandedLanguages: _expandedNewLanguages,
                                    onAdd: (id) async {
                                      await userState.addCourse(id);
                                      if (mounted) setState(() {});
                                    },
                                    onToggleLanguage: (code) => setState(() {
                                      if (!_expandedNewLanguages.add(code)) {
                                        _expandedNewLanguages.remove(code);
                                      }
                                    }),
                                    onInstall: _installPack,
                                    onUninstall: _uninstallPack,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          BoxBottom(
            onSettings: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
            onExit: AppTheme.closeApp,
          ),
        ],
      ),
    );
  }
}

/// User info box with stats – extracted as separate widget for efficiency.
/// Subscribes to the global [routeObserver] and refreshes the stats via
/// [RouteAware.didPopNext] whenever a route on top is popped back to it.
class _UserInfoBox extends StatefulWidget {
  @override
  State<_UserInfoBox> createState() => _UserInfoBoxState();
}

class _UserInfoBoxState extends State<_UserInfoBox> with RouteAware {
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
        _actionOutlined(l10n.btnChangeUser, () {
          final st = context.findAncestorStateOfType<_StartScreenState>();
          st?._showLogin();
        }),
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

/// Vertical list of the user's courses, grouped by language with foldable levels.
class _MyCoursesSection extends StatelessWidget {
  final List<LanguageCourse> courses;
  final Set<String> installedPackIds;
  final Set<String> updatablePackIds;
  final Set<String> availablePackIds;
  final String? busyPackId;
  final Map<String, PackInstallStep> installSteps;
  final ValueChanged<String> onInstall;
  final ValueChanged<String> onUninstall;
  final String? selectedId;
  final Set<String> expandedLanguages;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onToggleLanguage;

  const _MyCoursesSection({
    required this.courses,
    required this.installedPackIds,
    required this.updatablePackIds,
    required this.availablePackIds,
    this.busyPackId,
    required this.installSteps,
    required this.onInstall,
    required this.onUninstall,
    required this.selectedId,
    required this.expandedLanguages,
    required this.onTap,
    required this.onRemove,
    required this.onToggleLanguage,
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
                  final selected = c.id == selectedId;
                  return Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 6),
                    child: GestureDetector(
                      onTap: () => onTap(c.id),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: selected
                                ? AppTheme.colorPrimary
                                : AppTheme.grey3,
                            width: selected ? 2 : 1,
                          ),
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
                              if (selected)
                                const Icon(Icons.check_circle,
                                    color: AppTheme.colorPrimary, size: 18),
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
                            _CoursePackControls(
                              packId: coursePackId(c.languageCode, c.level),
                              installedPackIds: installedPackIds,
                              updatablePackIds: updatablePackIds,
                              availablePackIds: availablePackIds,
                              busyPackId: busyPackId,
                              installSteps: installSteps,
                              onInstall: onInstall,
                              onUninstall: onUninstall,
                            ),
                          ],
                        ),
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

/// Course detail view with Lern/Spiele/Grammatik/Dialoge/Lesetexte buttons.
/// Buttons are disabled when [hasContent] is false (no words/grammar for this level yet).
class _CourseDetailView extends StatelessWidget {
  final LanguageCourse course;
  final VoidCallback onBack;
  final bool hasContent;

  const _CourseDetailView({
    required this.course,
    required this.onBack,
    required this.hasContent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.colorPrimary, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Image.asset(course.flagAsset, width: 32, height: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${course.languageName} ${course.level}',
                  style: const TextStyle(
                      fontSize: AppTheme.lblFontSize,
                      color: AppTheme.colorPrimary)),
            ),
            TextButton(
              onPressed: onBack,
              child: Text(l10n.back,
                  style: const TextStyle(
                      fontSize: AppTheme.smallFontSize,
                      color: AppTheme.colorPrimary)),
            ),
          ]),
          const SizedBox(height: 12),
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
      ),
    );
  }
}

/// Section showing available new language courses, grouped by language with
/// foldable levels. Die Muttersprache ist kein auswählbares Lernziel und wird
/// hier vollständig ausgeblendet (Ticket #104, #110); ihre Packs werden im
/// Hintergrund gepflegt.
class _NewLanguagesSection extends StatelessWidget {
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

  const _NewLanguagesSection({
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
                    _CoursePackControls(
                      packId: packId,
                      installedPackIds: installedPackIds,
                      updatablePackIds: updatablePackIds,
                      availablePackIds: availablePackIds,
                      busyPackId: busyPackId,
                      installSteps: installSteps,
                      onInstall: onInstall,
                      onUninstall: onUninstall,
                    ),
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
String _packStepLabel(AppLocalizations l10n, PackInstallStep? step) {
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
class _CoursePackControls extends StatelessWidget {
  final String packId;
  final Set<String> installedPackIds;
  final Set<String> updatablePackIds;
  final Set<String> availablePackIds;
  final String? busyPackId;
  final Map<String, PackInstallStep> installSteps;
  final ValueChanged<String> onInstall;
  final ValueChanged<String> onUninstall;

  const _CoursePackControls({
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
          _packStepLabel(l10n, installSteps[packId]),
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
