// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get btnReadings => 'Lesetexte';

  @override
  String get titPageReadings => 'Lesetexte';

  @override
  String get readingNoContent =>
      'Keine Lesetexte vorhanden. Prüfe, ob das Sprachpaket installiert und aktuell ist.';

  @override
  String get infReadings =>
      'Lies kurze Alltagstexte und beantworte die Verständnisfragen. Jede Antwort wird sofort geprüft. Die Lesetexte sind offline verfügbar.';

  @override
  String get readingCorrect => 'Richtig';

  @override
  String readingWrongAnswer(String answer) {
    return 'Nicht richtig – richtig ist: $answer';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total richtig';
  }

  @override
  String get btnDialogues => 'Dialoge';

  @override
  String get titPageDialogues => 'Dialoge';

  @override
  String get dialogueNoContent =>
      'Keine Dialoge vorhanden. Prüfe, ob das Sprachpaket installiert und aktuell ist.';

  @override
  String get infDialogues =>
      'Höre Alltagsgespräche und lies mit. Tippe auf das Lautsprecher-Symbol, um einen Beitrag abzuspielen. Die Dialoge sind offline verfügbar.';

  @override
  String get btnHome => 'Startseite';

  @override
  String get allDueDone => 'Alle fälligen Wörter bearbeitet!';

  @override
  String get back => 'Zurück';

  @override
  String get baseTitle => 'Neue App';

  @override
  String get btnAddUser => '+ Neuer User';

  @override
  String get btnChangeUser => 'User wechseln';

  @override
  String get btnCheck => 'Prüfen';

  @override
  String get btnContinue => 'Weiter';

  @override
  String get btnCrossword => 'Kreuzworträtsel';

  @override
  String get btnDeleteUser => 'Benutzer löschen';

  @override
  String get btnEndSession => 'Beenden';

  @override
  String get btnGame => 'Spiele';

  @override
  String get btnGrammar => 'Grammatik';

  @override
  String get btnLearn => 'Lernen';

  @override
  String get btnNewWords => 'Neue Wörter';

  @override
  String get btnNext => 'Nächstes Wort';

  @override
  String get btnNextWord => 'Nächstes Wort';

  @override
  String get btnPrev => 'Vor';

  @override
  String get btnRead => 'Gelesen';

  @override
  String get btnReview => 'Wiederholung';

  @override
  String get btnTurbo => 'Turbo';

  @override
  String get btnWordSearch => 'Wortsuche';

  @override
  String get catDueWords => 'Fällige Wörter';

  @override
  String get catInProgressWords => 'In Arbeit';

  @override
  String get catVerbs => 'Verben';

  @override
  String get catLearnedWords => 'Gelernte Wörter';

  @override
  String get catMoreVerbs => 'Weitere Verben';

  @override
  String get catNewLang => 'Neue Sprachen entdecken';

  @override
  String get catNewWords => 'Neue Wörter';

  @override
  String get catReadWords => 'Gelesene Wörter';

  @override
  String get catSelect => 'Wähle eine Kategorie';

  @override
  String get catSelectSubcategory => 'Wähle eine Unterkategorie';

  @override
  String get chancel => 'Abbrechen';

  @override
  String get close => 'Schliessen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get difficultyEasy => 'Leicht (20s / +3s)';

  @override
  String get difficultyEasyShort => 'Leicht';

  @override
  String get difficultyHard => 'Schwer (10s / +1s)';

  @override
  String get difficultyHardShort => 'Schwer';

  @override
  String get difficultyMedium => 'Mittel (15s / +2s)';

  @override
  String get difficultyMediumShort => 'Mittel';

  @override
  String get english => 'Englisch';

  @override
  String get examplesTitle => 'Beispiele:';

  @override
  String get exit => 'Beenden';

  @override
  String get feedbackCorrect => 'Richtig!';

  @override
  String get feedbackCorrectWouldBe => 'Richtig wäre:';

  @override
  String get feedbackWrong => 'Falsch!';

  @override
  String get free => 'Frei';

  @override
  String get grammarContrast => 'Kontrast';

  @override
  String get grammarExamFocus => 'Prüfungshinweis';

  @override
  String get grammarExamples => 'Beispiele';

  @override
  String get grammarExplanation => 'Erklärung';

  @override
  String get grammarNoTopics => 'Keine Grammatik-Themen verfügbar.';

  @override
  String get grammarPitfall => 'Typischer Fehler';

  @override
  String get grammarQuickCheck => 'Kurzer Check';

  @override
  String get grammarSolution => 'Lösung';

  @override
  String get infGrammar =>
      'Wähle ein Grammatik-Thema, um die Erklärung in deiner Muttersprache zu lesen.';

  @override
  String get titPageGrammar => 'Grammatik';

  @override
  String get gameBack => 'Zurück';

  @override
  String get gameLives => 'Leben';

  @override
  String get gameOver => 'Spiel vorbei!';

  @override
  String get gameRecordPrefix => 'R: ';

  @override
  String get gameRestart => 'Neustart';

  @override
  String get gameScore => 'Pkt';

  @override
  String get gameTime => 'Zeit';

  @override
  String get german => 'Deutsch';

  @override
  String get infDeleteUser =>
      'Benutzername eingeben, der gelöscht werden soll.';

  @override
  String get infLearning =>
      'Wähle hier aus, welche Wort-Gruppe du lernen möchtest.';

  @override
  String get infSettings =>
      'Hier können Sie diverse Grundeinstellungen für die App vornehmen. Wie Sprache usw.';

  @override
  String get infStart =>
      'Du befindest Dich auf der Startseite. Von hier aus geht es los in in die ganze App.';

  @override
  String get infUserReg => 'Bitte einen \nBenutzername \neingeben.';

  @override
  String get infUsername => 'Mindestens 1 Zeichen eingeben.';

  @override
  String get infWord =>
      'Lies Wort und Übersetzung, dann klicke auf \"Gelesen\".';

  @override
  String get information => 'Information';

  @override
  String get inputHint => 'Lies das Wort und klicke auf \"Gelesen\"';

  @override
  String get inputHintDue => 'Tippe die Übersetzung';

  @override
  String labLevel(int level) {
    return 'Level: $level';
  }

  @override
  String get languages => 'Sprachen';

  @override
  String get limitReached => 'Tageslimit erreicht!';

  @override
  String get loading => 'Laden';

  @override
  String get loadingComplete => 'Daten wurden geladen.';

  @override
  String get mLang => 'Muttersprache';

  @override
  String get msgRemoveCourse =>
      'Wenn du den Kurs entfernst, werden alle zugehörigen Lernfortschritte gelöscht.\n\nFortfahren?';

  @override
  String get myCourses => 'Meine Sprachen';

  @override
  String get newRecord => 'Neuer Rekord!';

  @override
  String get noContentYet => 'Noch keine Inhalte verfügbar.';

  @override
  String get noCourses => 'Keine Kurse';

  @override
  String get noDueWords => 'Keine fälligen Wörter!';

  @override
  String get dueWordsDone => 'Super! Du hast es für heute geschafft.';

  @override
  String get noLearnedWords =>
      'Keine gelesenen Wörter zum Spielen.\nLerne zuerst neue Wörter!';

  @override
  String get noNewLang => 'Keine neuen Sprachen verfügbar';

  @override
  String get noUReg => 'Kein Benutzer registriert';

  @override
  String get noWords => 'Keine Wörter verfügbar';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Rekord: $highscore $label';
  }

  @override
  String get register => 'Registrieren';

  @override
  String get selectDifficulty => 'Wähle eine Schwierigkeit:';

  @override
  String get settings => 'Einstellungen';

  @override
  String get stayLoggedIn => 'Eingeloggt bleiben';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Tag $current  |  Rekord: $longest';
  }

  @override
  String get titChooseGame => 'Spiel wählen';

  @override
  String get titPageLearning => 'Lernen';

  @override
  String get titPageSett => 'Einstellungen';

  @override
  String get titPageStart => 'Startseite';

  @override
  String get titRemoveCourse => 'Kurs entfernen';

  @override
  String get translationLabel => 'Übersetzung:';

  @override
  String get uLogin => 'Login';

  @override
  String get uName => 'Benutzername';

  @override
  String get uRegistration => 'Benutzer registrieren';

  @override
  String get userDelete => 'Benutzer löschen';

  @override
  String get welcomeMessage => 'Willkommen bei unserer App!';

  @override
  String get words10 => '10 Wörter';

  @override
  String get words3 => '3 Wörter';

  @override
  String get words5 => '5 Wörter';

  @override
  String get wordsPerSession => 'Wörter pro Sitzung';

  @override
  String get wsHint => 'Finde diese Wörter:';

  @override
  String get wsSolution => 'Lösung zeigen';

  @override
  String get wsAllFound => 'Alle Wörter gefunden!';

  @override
  String get wsAllCategories => 'Alle Kategorien';

  @override
  String get wsEasy => 'Leicht (3 Wörter)';

  @override
  String get wsMedium => 'Mittel (6 Wörter)';

  @override
  String get wsHard => 'Schwer (9 Wörter)';

  @override
  String get crosswordBestTime => 'Bestzeit';

  @override
  String get crosswordEasy => 'Leicht (5 Wörter)';

  @override
  String get crosswordHard => 'Schwer (8 Wörter)';

  @override
  String get crosswordMedium => 'Mittel (12 Wörter)';

  @override
  String get crosswordTime => 'Zeit (s)';

  @override
  String get btnProgress => 'Lernfortschritt';

  @override
  String get infProgress =>
      'Wähle eine Kategorie, um den Fortschritt ihrer Wörter zu sehen.';

  @override
  String get catFirstVerbs => 'Erste Verben';

  @override
  String get catGrpAlltag => 'Alltag & Bedürfnisse';

  @override
  String get catGrpMovement => 'Bewegung & Aufenthalt';

  @override
  String get catGrpLearning => 'Lernen & Kommunikation';

  @override
  String get catGrpWork => 'Handeln & Arbeit';

  @override
  String get catGrpEnjoy => 'Genuss & Hilfe';

  @override
  String get catAdjectives => 'Adjektive';

  @override
  String get catGrpSize => 'Grösse';

  @override
  String get catGrpQuality => 'Qualität';

  @override
  String get catGrpState => 'Zustand';

  @override
  String get catGrpSenses => 'Sinne';

  @override
  String get catGrpFeelings => 'Gefühle';

  @override
  String get catNouns => 'Nomen';

  @override
  String get catFunctions => 'Funktionswörter';

  @override
  String get catGrpNounPeople => 'Menschen';

  @override
  String get catGrpNounHome => 'Zuhause';

  @override
  String get catGrpNounFood => 'Essen';

  @override
  String get catGrpNounWork => 'Arbeit';

  @override
  String get catGrpNounLeisure => 'Freizeit';

  @override
  String get catGrpFuncNumbers => 'Zahlen';

  @override
  String get catGrpFuncTime => 'Zeit';

  @override
  String get catGrpFuncDays => 'Wochentage';

  @override
  String get catGrpFuncMonths => 'Monate';

  @override
  String get catGrpFuncSeasons => 'Jahreszeiten';

  @override
  String get catGrpFuncColors => 'Farben';

  @override
  String get catGrpFuncPrepositions => 'Präpositionen';

  @override
  String get catGrpFuncQuestionWords => 'Fragewörter';

  @override
  String get catGrpFuncPossessives => 'Possessivbegleiter';

  @override
  String get tensePast => 'Vergangenheit';

  @override
  String get tensePresent => 'Gegenwart';

  @override
  String get tenseFuture => 'Zukunft';

  @override
  String get colWord => 'Wort';

  @override
  String get colLevel => 'Level';

  @override
  String get labPlural => 'Plural';

  @override
  String get labBaseForm => 'Grundform';

  @override
  String get labNewShort => 'Neu';

  @override
  String get labDueShort => 'Fällig';

  @override
  String get labLearnedShort => 'Gelernt';

  @override
  String get msgSaveFailed =>
      'Speichern fehlgeschlagen. Der letzte Fortschritt konnte nicht gesichert werden.';

  @override
  String get msgUserDataRecovered =>
      'Deine Benutzerdaten waren beschädigt und wurden aus einer Sicherung wiederhergestellt.';

  @override
  String get msgUserDataUnloadable =>
      'Deine Benutzerdaten konnten nicht geladen werden.';

  @override
  String get msgAppDataRecovered =>
      'Die App-Daten waren beschädigt. Die Benutzerliste wurde aus den vorhandenen Dateien wiederhergestellt.';

  @override
  String get msgAssetsCopyFailed =>
      'Beim Start konnten nicht alle Wörterbücher kopiert werden. Die App ist möglicherweise unvollständig.';

  @override
  String get btnHangman => 'Hangman';

  @override
  String get hangmanEasy => 'Leicht — Übersetzung';

  @override
  String get hangmanMedium => 'Mittel — Beispielsatz (Muttersprache)';

  @override
  String get hangmanHard => 'Schwer — Beispielsatz (Zielsprache)';

  @override
  String get hangmanLives => 'Leben';

  @override
  String get hangmanWrongLetters => 'Falsche Buchstaben:';

  @override
  String get hangmanRoundLost => 'Runde verloren!';

  @override
  String get hangmanRoundWon => 'Runde gewonnen!';

  @override
  String get btnFillIn => 'Fill In';

  @override
  String get fillInEasy => 'Leicht (25 Sätze)';

  @override
  String get fillInHard => 'Schwer (100 Sätze)';

  @override
  String get fillInMedium => 'Mittel (50 Sätze)';

  @override
  String get fillInTime => 'Zeit';

  @override
  String get fillInBestTime => 'Bestzeit';

  @override
  String get fillInPoints => 'Punkte';

  @override
  String get fillInSkip => 'Überspringen';

  @override
  String get spanish => 'Spanisch';

  @override
  String get french => 'Französisch';

  @override
  String get russian => 'Russisch';

  @override
  String get greek => 'Griechisch';

  @override
  String get italian => 'Italienisch';

  @override
  String get portuguese => 'Portugiesisch';

  @override
  String get motherTongueHint =>
      'Bestimmt die Übersetzungsrichtung (Wort und Übersetzung) für alle gewählten Kurs-Sprachen.';

  @override
  String get packInstall => 'Installieren';

  @override
  String get packUpdate => 'Aktualisieren';

  @override
  String get packUninstall => 'Deinstallieren';

  @override
  String get packAudio => 'Audio';

  @override
  String get packInstallHint =>
      'Bitte installiere zuerst ein Sprachpaket, um mit dem Lernen zu beginnen.';

  @override
  String get packStepDownloading => 'Daten werden heruntergeladen...';

  @override
  String get packStepVerifying => 'Datenpaket wird geprüft...';

  @override
  String get packStepExtracting => 'Wird installiert...';

  @override
  String packInstallFailed(String reason) {
    return 'Sprachpaket konnte nicht installiert werden: $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'Dieses Sprachpaket erfordert App-Version $version oder höher. Bitte aktualisiere die App.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'Das heruntergeladene Sprachpaket ist unvollständig: $expected Bytes erwartet, aber nur $actual Bytes erhalten. Bitte versuche es erneut.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'Zu wenig Speicherplatz: Das Sprachpaket benötigt ca. $requiredMiB MiB, verfügbar sind $availableMiB MiB. Bitte gib Speicher frei und versuche es erneut.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'Sprachpaket konnte nicht deinstalliert werden: $reason';
  }

  @override
  String get packUninstallTitle => 'Sprachpaket deinstallieren';

  @override
  String packUninstallMsg(String language) {
    return 'Sprachpaket für $language deinstallieren? Dein Lernfortschritt bleibt erhalten.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'Datenbank nicht verfügbar – die App nutzt weiterhin die JSON-Dateien.';

  @override
  String get msgStorageDbShadowFailed =>
      'SQLite-Daten weichen von den JSON-Daten ab. Die JSON-Dateien bleiben unverändert.';

  @override
  String get storage => 'Speicher (Benutzerdaten)';

  @override
  String get storageModeJson => 'Ablage: nur JSON-Dateien';

  @override
  String get storageModeDb => 'Ablage: SQLite';

  @override
  String get storageRevert => 'Bei JSON bleiben';

  @override
  String get storageHint =>
      'Beim ersten Start werden deine JSON-Daten einmalig übernommen. Die JSON-Dateien bleiben als Sicherung erhalten.';

  @override
  String get storageDbActive => 'Deine Daten liegen in der Datenbank (SQLite).';

  @override
  String get storageUseDb => 'SQLite wieder verwenden';

  @override
  String get storageRevertConfirm =>
      'Zurück auf JSON-Dateien wechseln? Änderungen ab jetzt liegen nur noch in den JSON-Dateien, die Datenbank bleibt stehen.';

  @override
  String get msgAnswerCorrect => 'Richtig! Gut gemacht.';

  @override
  String msgAnswerCorrectMastered(int level) {
    return 'Ausgezeichnet! Wort gelernt (Level $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'Leider falsch. Richtig wäre: $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Wort nicht gefunden.';

  @override
  String get msgAnswerInternalError => 'Interner Fehler.';

  @override
  String get msgAnswerNotSaved =>
      'Fortschritt konnte nicht gespeichert werden.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'Benutzer $name existiert bereits.';
  }

  @override
  String msgUserCreated(String name) {
    return 'Benutzer $name wurde erfolgreich erstellt.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'Benutzerdaten für $name sind beschädigt und konnten nicht gelesen werden.';
  }

  @override
  String get msgUserInvalidName =>
      'Benutzer konnte nicht erstellt werden (ungültiger Name).';

  @override
  String get msgUserCreateStorageFailed =>
      'Benutzer konnte nicht erstellt werden (Speicherfehler).';

  @override
  String get msgUserLoginStateFailed =>
      'Benutzer wurde angelegt, aber die Anmeldung konnte nicht gespeichert werden.';

  @override
  String get msgUserDeleteFailed =>
      'Benutzer konnte nicht gelöscht werden (Speichern fehlgeschlagen).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'Benutzer wurde entfernt, die Benutzerdatei konnte aber nicht gelöscht werden.';

  @override
  String get msgStorageTakeoverFailed =>
      'Übernahme in die Datenbank fehlgeschlagen.';

  @override
  String get msgUserNotRegistered => 'Benutzer ist nicht registriert.';

  @override
  String btnExam(String level) {
    return 'Prüfung $level';
  }

  @override
  String get titPageExam => 'Prüfung';

  @override
  String get infExam =>
      'Die Prüfung stellt Aufgaben zu Leseverstehen, Grammatik und Wortschatz aus deinem Kurs zusammen. Sie läuft offline und ohne Zeitlimit.';

  @override
  String get examIntroText =>
      'Jetzt wird es ernst: Die Prüfung prüft dein Leseverstehen, deine Grammatik und deinen Wortschatz – ähnlich wie eine offizielle A1-Prüfung, mit ein paar Aufgaben mehr.';

  @override
  String examIntroFacts(int percent) {
    return '3 Teile · 30 Aufgaben · kein Zeitlimit · $percent % zum Bestehen';
  }

  @override
  String get examStart => 'Prüfung starten';

  @override
  String get examCancel => 'Abbrechen';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total grün';
  }

  @override
  String get examTestStartTitle => 'Testlauf';

  @override
  String get examTestStartQuestion =>
      'Die Prüfung ist noch nicht freigeschaltet (noch nicht alle Wörter grün). Trotzdem als Testlauf starten?';

  @override
  String get examPreparing => 'Prüfung wird vorbereitet …';

  @override
  String get examNoData =>
      'Für diesen Kurs liegen noch keine Prüfungsaufgaben vor.';

  @override
  String get examPartReading => 'Leseverstehen';

  @override
  String get examPartGrammar => 'Grammatik';

  @override
  String get examPartVocabulary => 'Wortschatz';

  @override
  String examCounter(int current, int total) {
    return 'Aufgabe $current von $total';
  }

  @override
  String examTranslate(String word) {
    return 'Übersetze: „$word“';
  }

  @override
  String get examNext => 'Weiter';

  @override
  String get examEvaluate => 'Auswerten';

  @override
  String get examResultTitle => 'Ergebnis';

  @override
  String examScore(int points, int total, int percent) {
    return '$points von $total Punkten ($percent %)';
  }

  @override
  String get examPassed => 'Bestanden';

  @override
  String get examFailed => 'Nicht bestanden';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part: $points von $total';
  }

  @override
  String get examWrongTitle => 'Diese Aufgaben waren falsch:';

  @override
  String examSolution(String solution) {
    return 'Richtig: $solution';
  }

  @override
  String get examAllCorrect => 'Alle Aufgaben richtig.';

  @override
  String get examRetry => 'Nochmal';

  @override
  String get examDone => 'Fertig';

  @override
  String get examAnswerHint => 'Antwort eingeben';
}
