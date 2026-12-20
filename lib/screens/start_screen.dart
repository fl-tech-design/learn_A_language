import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dialogs/confirm_dialog.dart';
import '../dialogs/create_user_dialog.dart';
import '../dialogs/info_dialog.dart';
import '../dialogs/login_dialog.dart';
import '../l10n/app_localizations.dart';
import '../l10n/localized_messages.dart';
import '../managers/data_state.dart';
import '../managers/exam_progress.dart';
import '../managers/user_state.dart';
import '../models/language_registry.dart';
import '../routes.dart';
import '../services/pack_manager.dart';
import '../services/pack_paths.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'start/start_my_courses.dart';
import 'start/start_new_languages.dart';
import 'start/start_user_box.dart';

/// Main menu screen – 1:1 from startpage.py / startpage.kv.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});
  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  bool _checked = false;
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
  /// Ticket #168: Geladen wird ausschliesslich das **Text-Pack**
  /// (`<lang>_<level>`, Wörterbücher + Grammatik). Das Audio-Pack
  /// (`<lang>_<level>_audio`) wird für die Muttersprachen-Rolle nie gebraucht
  /// und deshalb nie automatisch geholt.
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
        await _installPack(packId, withAudio: false);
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
  /// [withAudio] = false lädt nur das Text-Pack (Muttersprachen-Rolle,
  /// Ticket #168); der Standard (Nutzer-Klick auf einen Kurs) zieht das
  /// Audio-Pack mit.
  Future<void> _installPack(String packId, {bool withAudio = true}) async {
    if (_busyPackId != null) return;
    final l10n = AppLocalizations.of(context);
    final success = await _installPackInternal(
        packId, '${l10n.packInstall}: ${_packLabel(packId)}');
    if (!success || !mounted) return;

    // Ticket #168: Ein Kurs besteht aus dem Text-Pack (`de_a1`: Wörterbücher +
    // Grammatik) und dem Audio-Pack (`de_a1_audio`). Wird das Text-Pack
    // installiert oder aktualisiert, zieht das Audio-Pack mit – sofern das
    // Manifest es anbietet und es noch nicht installiert ist. Die
    // Muttersprachen-Rolle lädt bewusst NUR den Text
    // (siehe [_autoMaintainMotherTongue]).
    final parsed = parseCoursePackId(packId);
    if (parsed == null) return; // Audio-Pack: keine Folgeschritte.

    final audioId = audioPackId(parsed.lang, parsed.level);
    if (withAudio &&
        _availablePackIds.contains(audioId) &&
        !_installedPackIds.contains(audioId)) {
      await _installPackInternal(
          audioId, '${l10n.packInstall}: ${_packLabel(audioId)}',
          silentPackNotFound: true);
      if (!mounted) return;
    }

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

  /// Anzeigename eines Kurs-Packs (`de_a1` → „Deutsch A1", `de_a1_audio` →
  /// „Deutsch A1 Audio", Ticket #168).
  String _packLabel(String packId) {
    final parsed = parsePackId(packId);
    if (parsed == null) return packId;
    final base =
        '${courseLanguageName(parsed.lang)} ${parsed.level.toUpperCase()}';
    if (!parsed.audio) return base;
    return '$base ${AppLocalizations.of(context).packAudio}';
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
      // Ticket #165: sprachneutrales Ergebnis → Text in der aktiven Sprache.
      _showSnack(registerUserErrorText(l10n, error,
          name: result['username']));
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
  }

  @override
  Widget build(BuildContext context) {
    final dataState = context.watch<DataState>();
    final userState = context.watch<UserState>();
    final l10n = AppLocalizations.of(context);
    final courses = userState.selectedCourses;
    final newCourses = userState.availableNewCourses;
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
                            child: UserInfoBox(onChangeUser: _showLogin),
                          ),
                        const SizedBox(height: 16),
                        // ── Erststart-Hinweis: noch kein Sprachpaket ──
                        if (_packsLoaded && _installedPackIds.isEmpty) ...[
                          _packHintBanner(),
                          const SizedBox(height: AppTheme.contentSpacing),
                        ],
                        // ── Meine Kurse + Neue Kurse ──
                        // Ticket #169: Die Menüauswahl eines Kurses klappt inline
                        // in der Level-Zeile auf – der Startbildschirm bleibt mit
                        // beiden Abschnitten sichtbar.
                        if (isPortrait) ...[
                          // ── Meine Kurse ──
                          MyCoursesSection(
                            courses: courses,
                            expandedLanguages: _expandedMyLanguages,
                            onRemove: _confirmRemoveCourse,
                            hasContent: userState.courseHasContent,
                            examProgress: (c) => ExamProgress.of(
                                userState.userData?.vocabByLang[c.languageCode]),
                            examUnlocked: (c) => ExamProgress.isUnlocked(
                                userState.userData, c.languageCode, c.level),
                            onToggleLanguage: (code) => setState(() {
                              if (!_expandedMyLanguages.add(code)) {
                                _expandedMyLanguages.remove(code);
                              }
                            }),
                          ),
                          const SizedBox(height: AppTheme.contentSpacing),
                          // ── Neue Kurse ──
                          NewLanguagesSection(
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
                                  child: UserInfoBox(onChangeUser: _showLogin),
                                ),
                                const SizedBox(
                                    width: AppTheme.contentSpacing),
                              ],
                              Expanded(
                                flex: 4,
                                child: MyCoursesSection(
                                  courses: courses,
                                  expandedLanguages: _expandedMyLanguages,
                                  onRemove: _confirmRemoveCourse,
                                  hasContent: userState.courseHasContent,
                                  examProgress: (c) => ExamProgress.of(
                                      userState.userData?.vocabByLang[c.languageCode]),
                                  examUnlocked: (c) => ExamProgress.isUnlocked(
                                      userState.userData, c.languageCode, c.level),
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
                                child: NewLanguagesSection(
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
