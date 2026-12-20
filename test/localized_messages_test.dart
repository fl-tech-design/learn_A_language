import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:learn_a_language/l10n/app_localizations.dart';
import 'package:learn_a_language/l10n/localized_messages.dart';
import 'package:learn_a_language/managers/storage_user_manager.dart';
import 'package:learn_a_language/managers/user_manager.dart';
import 'package:learn_a_language/managers/user_state.dart';

/// Ticket #165: Die Meldungen aus `lib/managers/` sind sprachneutral und werden
/// erst hier über die `.arb`-Einträge zu Text. Der Test belegt für alle acht
/// UI-Sprachen, dass die Schlüssel vorhanden, die Platzhalter gefüllt und die
/// Texte tatsächlich übersetzt sind.
void main() {
  const languages = ['de', 'en', 'el', 'es', 'fr', 'it', 'pt', 'ru'];

  Future<AppLocalizations> load(String code) =>
      AppLocalizations.delegate.load(Locale(code));

  for (final code in languages) {
    test('$code: alle neuen Meldungen sind übersetzt', () async {
      final l10n = await load(code);

      // Antwort-Meldungen (vorher fest deutsch in vocab_queries.dart).
      expect(l10n.msgAnswerCorrect, isNotEmpty);
      expect(l10n.msgAnswerCorrectMastered(8), contains('8'));
      expect(l10n.msgAnswerWrong('Haus'), contains('Haus'));
      expect(l10n.msgAnswerWordNotFound, isNotEmpty);
      expect(l10n.msgAnswerInternalError, isNotEmpty);
      expect(l10n.msgAnswerNotSaved, isNotEmpty);

      // Benutzer-Meldungen (vorher fest deutsch in user_manager.dart,
      // storage_user_manager.dart, user_state.dart).
      expect(l10n.msgUserAlreadyExists('bob'), contains('bob'));
      expect(l10n.msgUserCreated('bob'), contains('bob'));
      expect(l10n.msgUserDataCorrupt('bob'), contains('bob'));
      expect(l10n.msgUserInvalidName, isNotEmpty);
      expect(l10n.msgUserCreateStorageFailed, isNotEmpty);
      expect(l10n.msgUserLoginStateFailed, isNotEmpty);
      expect(l10n.msgUserDeleteFailed, isNotEmpty);
      expect(l10n.msgUserDeleteFileNotRemoved, isNotEmpty);
      expect(l10n.msgUserNotRegistered, isNotEmpty);
      expect(l10n.msgStorageDbUnavailable, isNotEmpty);
      expect(l10n.msgStorageTakeoverFailed, isNotEmpty);
    });
  }

  test('de und en liefern unterschiedliche Texte (echte Übersetzung)', () async {
    final de = await load('de');
    final en = await load('en');

    expect(de.msgAnswerCorrect, isNot(en.msgAnswerCorrect));
    expect(de.msgUserInvalidName, isNot(en.msgUserInvalidName));
    expect(de.msgStorageTakeoverFailed, isNot(en.msgStorageTakeoverFailed));
  });

  test('Mapping: RegisterUserError → Text', () async {
    final l10n = await load('de');

    expect(
        registerUserErrorText(l10n, RegisterUserError.alreadyExists,
            name: 'bob'),
        contains('bob'));
    expect(registerUserErrorText(l10n, RegisterUserError.invalidName),
        l10n.msgUserInvalidName);
    expect(registerUserErrorText(l10n, RegisterUserError.storageFailure),
        l10n.msgUserCreateStorageFailed);
    expect(registerUserErrorText(l10n, RegisterUserError.loginStateFailed),
        l10n.msgUserLoginStateFailed);
  });

  test('Mapping: DeleteUserOutcome → Text (Erfolg ergibt keinen Text)', () async {
    final l10n = await load('en');

    expect(deleteUserOutcomeText(l10n, DeleteUserOutcome.deleted), isNull);
    expect(deleteUserOutcomeText(l10n, DeleteUserOutcome.notRegistered),
        l10n.msgUserNotRegistered);
    expect(deleteUserOutcomeText(l10n, DeleteUserOutcome.saveFailed),
        l10n.msgUserDeleteFailed);
    expect(deleteUserOutcomeText(l10n, DeleteUserOutcome.fileNotRemoved),
        l10n.msgUserDeleteFileNotRemoved);
    expect(deleteUserOutcomeText(l10n, DeleteUserOutcome.noUsername),
        l10n.msgUserInvalidName);
  });

  test('Mapping: StorageSwitchError → Text (Erfolg ergibt keinen Text)',
      () async {
    final l10n = await load('es');

    expect(storageSwitchErrorText(l10n, null), isNull);
    expect(storageSwitchErrorText(l10n, StorageSwitchError.dbUnavailable),
        l10n.msgStorageDbUnavailable);
    expect(storageSwitchErrorText(l10n, StorageSwitchError.takeoverFailed),
        l10n.msgStorageTakeoverFailed);
  });
}
