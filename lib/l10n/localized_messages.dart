import '../managers/storage_user_manager.dart';
import '../managers/user_manager.dart';
import '../managers/user_state.dart';
import 'app_localizations.dart';

/// Übersetzt sprachneutrale Manager-Ergebnisse in die aktive UI-Sprache
/// (Ticket #165).
///
/// Einzige Stelle, an der die Meldungen aus `lib/managers/` zu sichtbarem Text
/// werden. Vorher bauten `UserManagerImpl`, `StorageUserManager` (Duplikat) und
/// `VocabQueries` deutsche Klartext-Meldungen, die Screens zeigten sie direkt
/// an – bei acht UI-Sprachen war das falsch.

/// Meldung für einen gescheiterten `UserState.registerUser`-Aufruf.
///
/// [name] wird für die Benutzerspezifischen Texte gebraucht. Rückgabe ist nie
/// leer, weil [error] immer einen Fehler beschreibt.
String registerUserErrorText(AppLocalizations l10n, RegisterUserError error,
    {String? name}) {
  final user = name ?? '';
  return switch (error) {
    RegisterUserError.invalidName => l10n.msgUserInvalidName,
    RegisterUserError.nameRejected => l10n.msgUserInvalidName,
    RegisterUserError.storageFailure => l10n.msgUserCreateStorageFailed,
    RegisterUserError.alreadyExists => l10n.msgUserAlreadyExists(user),
    RegisterUserError.dataCorrupt => l10n.msgUserDataCorrupt(user),
    RegisterUserError.loginStateFailed => l10n.msgUserLoginStateFailed,
  };
}

/// Meldung für ein `UserManager.deleteUser`-Ergebnis.
///
/// `null` bedeutet: nichts anzuzeigen (Löschen erfolgreich).
String? deleteUserOutcomeText(
    AppLocalizations l10n, DeleteUserOutcome outcome) {
  return switch (outcome) {
    DeleteUserOutcome.deleted => null,
    DeleteUserOutcome.noUsername => l10n.msgUserInvalidName,
    DeleteUserOutcome.notRegistered => l10n.msgUserNotRegistered,
    DeleteUserOutcome.saveFailed => l10n.msgUserDeleteFailed,
    DeleteUserOutcome.fileNotRemoved => l10n.msgUserDeleteFileNotRemoved,
  };
}

/// Meldung für ein `StorageUserManager`-Umschalt-Ergebnis.
///
/// `null` bedeutet: nichts anzuzeigen (Umschalten erfolgreich).
String? storageSwitchErrorText(
    AppLocalizations l10n, StorageSwitchError? error) {
  return switch (error) {
    null => null,
    StorageSwitchError.dbUnavailable => l10n.msgStorageDbUnavailable,
    StorageSwitchError.takeoverFailed => l10n.msgStorageTakeoverFailed,
  };
}
