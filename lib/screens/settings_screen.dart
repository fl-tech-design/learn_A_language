import 'dart:developer' show log;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show toBeginningOfSentenceCase;
import 'package:provider/provider.dart';
import '../managers/storage_user_manager.dart';
import '../services/storage_error_bus.dart';
import '../theme/app_theme.dart';
import '../managers/user_state.dart';
import '../managers/data_state.dart';
import '../models/language_registry.dart';
import '../managers/user_manager.dart';
import '../widgets/app_widgets.dart';
import '../dialogs/create_user_dialog.dart';
import '../dialogs/delete_user_dialog.dart';
import '../l10n/app_localizations.dart';
import '../services/file_service.dart';

/// Settings screen – 1:1 from settingpage.py/kv.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _stayLoggedIn = false;
  int _wordsPerSession = 3;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dataState = context.read<DataState>();
    _stayLoggedIn = dataState.appData.stayLoggedIn;
    _wordsPerSession = dataState.appData.wordsPerSession;
  }

  Future<void> _toggleStayLoggedIn(bool? v) async {
    if (v == null) return;
    setState(() => _stayLoggedIn = v);
    final dataState = context.read<DataState>();
    await _updateAppDataKeySafe('stay_logged_in', v);
    await dataState.loadAppData();
  }

  Future<void> _setWordsPerSession(int count) async {
    setState(() => _wordsPerSession = count);
    final dataState = context.read<DataState>();
    await _updateAppDataKeySafe('words_per_session', count);
    await dataState.loadAppData();
  }

  /// Schützt den direkten `updateJsonKey`-Aufruf auf `app_data.json` (dieser
  /// Aufrufpfad läuft NICHT über `DataState.loadAppData`) – Fehler werden
  /// geloggt und einmalig über den StorageErrorBus angezeigt, nie gecrasht.
  Future<void> _updateAppDataKeySafe(String key, Object? value) async {
    try {
      await context
          .read<FileService>()
          .updateJsonKey('data_app/app_data.json', key, value);
    } on PersistenceException catch (e) {
      log('settings: $key konnte nicht gespeichert werden ($e)');
      StorageErrorBus.instance.report(StorageErrorKind.saveFailed);
    }
  }

  Future<void> _requestDeleteUser() async {
    final dataState = context.read<DataState>();
    final um = context.read<UserManager>();
    final l10n = AppLocalizations.of(context);
    final name = await showDeleteUserDialog(
        context,
        l10n.userDelete,
        l10n.infDeleteUser,
        toBeginningOfSentenceCase(l10n.confirm),
        toBeginningOfSentenceCase(l10n.chancel));
    if (name == null || name.isEmpty) return;
    await um.deleteUser(name);
    await dataState.loadAppData();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _requestCreateUser() async {
    final dataState = context.read<DataState>();
    final userState = context.read<UserState>();
    final l10n = AppLocalizations.of(context);
    // Muttersprachen sind auf Sprachen mit vorhandenen Dicts beschränkt.
    final motherTongueCodes =
        context.read<DataState>().availableDictLanguages.toList()..sort();
    final motherTongueLabels = [
      for (final code in motherTongueCodes) _langLabelForCode(l10n, code),
    ];
    final result = await showCreateUserDialog(
        context,
        l10n.uRegistration,
        l10n.infUserReg,
        l10n.mLang,
        motherTongueCodes,
        motherTongueLabels,
        toBeginningOfSentenceCase(l10n.confirm),
        toBeginningOfSentenceCase(l10n.chancel));
    if (result == null) return;
    final error =
        await userState.registerUser(result['username']!, result['m_lang']!);
    if (!mounted || error != null) return;
    await dataState.loadAppData();
    if (!mounted) return;
    setState(() {});
  }

  /// Abschnitt „Muttersprache / Übersetzungsrichtung“: Der Nutzer kann seine
  /// Muttersprache ändern. Das steuert, in welcher Sprache die Übersetzung und
  /// Beispielsätze zu den (in der Kurssprache) gelernten Wörtern angezeigt
  /// werden. Über [UserState.changeMotherTongue] wird der Wortschatz aller
  /// Kurs-Sprachen neu aufgebaut (Fortschritt bleibt erhalten).
  Widget _motherTongueSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userState = context.watch<UserState>();
    final current = userState.userData?.mLang ?? 'de';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.mLang,
            style: const TextStyle(fontSize: AppTheme.lblFontSize)),
        const SizedBox(height: AppTheme.contentSpacing / 2),
        Wrap(
          spacing: 8,
          children: [
            // Muttersprachen-Auswahl ist auf Sprachen mit vorhandenen Dicts
            // beschränkt (aus Discovery inkl. Seeds de/en/fr) – Sprachen ohne
            // `language_dict/` würden leere Übersetzungen liefern.
            for (final code
                in context.read<DataState>().availableDictLanguages.toList()
                  ..sort())
              _motherLangChip(
                  code, _langLabelForCode(l10n, code), current, userState),
          ],
        ),
        const SizedBox(height: 4),
        Text(l10n.motherTongueHint,
            style: const TextStyle(
                fontSize: AppTheme.infFontSize, color: AppTheme.grey4)),
      ],
    );
  }

  /// Lokalisiertes Label für einen Registry-labelKey über `AppLocalizations`.
  static String _langLabel(AppLocalizations l10n, String labelKey) =>
      switch (labelKey) {
        'german' => l10n.german,
        'english' => l10n.english,
        'spanish' => l10n.spanish,
        'french' => l10n.french,
        'russian' => l10n.russian,
        'greek' => l10n.greek,
        'italian' => l10n.italian,
        'portuguese' => l10n.portuguese,
        _ => labelKey,
      };

  /// Lokalisiertes Label für einen Sprachcode (Kurs- oder UI-Sprache).
  ///
  /// UI-Sprachen (de/en/es/fr/ru/el) laufen über [appLanguages]/[_langLabel].
  /// Nicht-UI-Kurssprachen (it/pt, seit der Sprachpaket-Auslagerung
  /// Ticket #68 nachinstallierbar) fallen auf den deutschen Kursnamen zurück.
  /// Das verhindert den `StateError` („No element“) eines
  /// `appLanguages.firstWhere` und damit den weißen Settings-Screen (Ticket #71).
  static String _langLabelForCode(AppLocalizations l10n, String code) {
    for (final lang in appLanguages) {
      if (lang.code == code) return _langLabel(l10n, lang.labelKey);
    }
    return courseLanguageName(code);
  }

  /// Deutscher Sprachname für die `changeLanguage`-Auflösung über die Registry.
  static String _langNameForChangeLanguage(String code) => switch (code) {
        'de' => 'deutsch',
        'en' => 'englisch',
        'es' => 'spanisch',
        'fr' => 'französisch',
        'ru' => 'russisch',
        'el' => 'griechisch',
        'it' => 'italienisch',
        'pt' => 'portugiesisch',
        _ => code,
      };

  Widget _motherLangChip(
      String code, String label, String current, UserState userState) {
    return ChoiceChip(
      label: Text(toBeginningOfSentenceCase(label)),
      selected: current == code,
      onSelected:
          current == code ? null : (_) => userState.changeMotherTongue(code),
    );
  }

  /// Abschnitt „Speicher" (Ticket #167): zeigt Ablage-Modus und
  /// Abgleich-Ergebnis (JSON ↔ SQLite) und erlaubt die Übernahme der
  /// SQLite-Ablage bzw. den Rückfall auf die JSON-Dateien.
  ///
  /// Der Modus wirkt sofort (`StorageUserManager`-Methoden setzen ihn), die
  /// Anzeige wird über `setState` aktualisiert.
  Widget _storageSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final storage = context.read<StorageUserManager>();
    final modeLabel = switch (storage.mode) {
      StorageMode.json => l10n.storageModeJson,
      StorageMode.shadow => l10n.storageModeShadow,
      StorageMode.db => l10n.storageModeDb,
    };
    final check = storage.lastCheck;
    final statusLabel = !storage.dbAvailable
        ? l10n.msgStorageDbUnavailable
        : (check.isEmpty
            ? l10n.storageCheckOk
            : l10n.storageCheckFailed(check.length));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.storage,
            style: const TextStyle(fontSize: AppTheme.lblFontSize)),
        const SizedBox(height: AppTheme.contentSpacing / 2),
        Text(modeLabel, style: const TextStyle(fontSize: AppTheme.infFontSize)),
        const SizedBox(height: 4),
        Text(statusLabel,
            style: const TextStyle(fontSize: AppTheme.infFontSize)),
        for (final line in check.take(5))
          Text('• $line',
              style: const TextStyle(
                  fontSize: AppTheme.infFontSize, color: AppTheme.grey4)),
        const SizedBox(height: 4),
        Text(l10n.storageHint,
            style: const TextStyle(
                fontSize: AppTheme.infFontSize, color: AppTheme.grey4)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton(
              onPressed:
                  storage.dbAvailable ? () => _runStorage(storage.checkAll) : null,
              child: Text(toBeginningOfSentenceCase(l10n.storageCheckNow))),
          if (storage.mode != StorageMode.db)
            OutlinedButton(
                onPressed: storage.dbAvailable
                    ? () => _runStorage(storage.adoptDb,
                        confirm: l10n.storageAdoptConfirm)
                    : null,
                child: Text(toBeginningOfSentenceCase(l10n.storageAdopt))),
          if (storage.mode != StorageMode.json)
            OutlinedButton(
                onPressed: () => _runStorage(storage.revertToJson),
                child: Text(toBeginningOfSentenceCase(l10n.storageRevert))),
        ]),
      ],
    );
  }

  /// Führt eine Speicher-Aktion aus, fragt bei Bedarf nach und meldet das
  /// Ergebnis als SnackBar. `List<String>` = Abweichungen, `String?` = Fehler.
  Future<void> _runStorage(Future<Object?> Function() action,
      {String? confirm}) async {
    if (confirm != null) {
      final l10n = AppLocalizations.of(context);
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(confirm),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(toBeginningOfSentenceCase(l10n.chancel))),
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(toBeginningOfSentenceCase(l10n.confirm))),
          ],
        ),
      );
      if (accepted != true) return;
    }

    final result = await action();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final message = switch (result) {
      null => l10n.storageCheckOk,
      final String text => text,
      final List<String> diffs => diffs.isEmpty
          ? l10n.storageCheckOk
          : l10n.storageCheckFailed(diffs.length),
      _ => l10n.storageCheckOk,
    };
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Column(children: [
        BoxTitle(title: l10n.titPageSett),
        const AppNavBar(),
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.contentPadding),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.languages,
                          style:
                              const TextStyle(fontSize: AppTheme.lblFontSize)),
                      // UI-Sprachwahl: volle Registry (de/en/es/fr/ru).
                      for (final lang in appLanguages) ...[
                        const SizedBox(height: AppTheme.contentSpacing),
                        FlagBox(
                            flagAsset: lang.flagAsset,
                            label: _langLabel(l10n, lang.labelKey),
                            onTap: () => context
                                .read<DataState>()
                                .changeLanguage(
                                    _langNameForChangeLanguage(lang.code))),
                      ],
                      const SizedBox(height: 20),
                      _motherTongueSection(context),
                      const SizedBox(height: 20),
                      _storageSection(context),
                      const SizedBox(height: 20),
                      Row(children: [
                        SizedBox(
                            width: 40,
                            child: Checkbox(
                                value: _stayLoggedIn,
                                onChanged: _toggleStayLoggedIn,
                                activeColor: AppTheme.colorPrimary)),
                        const SizedBox(width: AppTheme.contentSpacing),
                        Text(l10n.stayLoggedIn,
                            style: const TextStyle(
                                fontSize: AppTheme.lblFontSize)),
                      ]),
                      const SizedBox(height: 16),
                      Text(l10n.wordsPerSession,
                          style:
                              const TextStyle(fontSize: AppTheme.lblFontSize)),
                      const SizedBox(height: 8),
                      Row(
                          children: [3, 5, 10].map((n) {
                        final selected = _wordsPerSession == n;
                        return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                                label: Text(switch (n) {
                                  3 => l10n.words3,
                                  5 => l10n.words5,
                                  10 => l10n.words10,
                                  _ => '$n',
                                }),
                                selected: selected,
                                onSelected: (_) => _setWordsPerSession(n)));
                      }).toList()),
                      const SizedBox(height: 20),
                      SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: OutlinedButton(
                              onPressed: _requestDeleteUser,
                              child: Text(
                                  toBeginningOfSentenceCase(l10n.btnDeleteUser),
                                  style: const TextStyle(
                                      fontSize: AppTheme.btnFontSize)))),
                      const SizedBox(height: AppTheme.contentSpacing),
                      SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: OutlinedButton(
                              onPressed: _requestCreateUser,
                              child: Text(
                                  toBeginningOfSentenceCase(l10n.btnAddUser),
                                  style: const TextStyle(
                                      fontSize: AppTheme.btnFontSize)))),
                    ]))),
        // Version erscheint künftig zentral in der BoxBottom-Mitte (Ticket #63).
        const BoxBottom(onExit: AppTheme.closeApp),
      ]),
    );
  }
}
