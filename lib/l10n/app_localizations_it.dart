// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get btnReadings => 'Testi di lettura';

  @override
  String get titPageReadings => 'Testi di lettura';

  @override
  String get readingNoContent =>
      'Nessun testo di lettura disponibile. Verifica che il pacchetto linguistico sia installato e aggiornato.';

  @override
  String get infReadings =>
      'Leggi brevi testi quotidiani e rispondi alle domande di comprensione. Ogni risposta viene verificata subito. I testi sono disponibili offline.';

  @override
  String get readingCorrect => 'Corretto';

  @override
  String readingWrongAnswer(String answer) {
    return 'Non corretto – la risposta corretta è: $answer';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total corrette';
  }

  @override
  String get btnDialogues => 'Dialoghi';

  @override
  String get titPageDialogues => 'Dialoghi';

  @override
  String get dialogueNoContent =>
      'Nessun dialogo disponibile. Verifica che il pacchetto linguistico sia installato e aggiornato.';

  @override
  String get infDialogues =>
      'Ascolta conversazioni quotidiane e leggi insieme. Tocca l\'icona dell\'altoparlante per riprodurre un intervento. I dialoghi sono disponibili offline.';

  @override
  String get btnHome => 'Schermata iniziale';

  @override
  String get allDueDone => 'Tutte le parole in scadenza completate!';

  @override
  String get back => 'Indietro';

  @override
  String get baseTitle => 'Nuova App';

  @override
  String get btnAddUser => '+ Nuovo Utente';

  @override
  String get btnChangeUser => 'Cambia utente';

  @override
  String get btnCheck => 'Controlla';

  @override
  String get btnContinue => 'Continua';

  @override
  String get btnCrossword => 'Cruciverba';

  @override
  String get btnDeleteUser => 'Elimina utente';

  @override
  String get btnEndSession => 'Termina sessione';

  @override
  String get btnGame => 'Gioco';

  @override
  String get btnGrammar => 'Grammatica';

  @override
  String get btnLearn => 'Impara';

  @override
  String get btnNewWords => 'Nuove parole';

  @override
  String get btnNext => 'Parola successiva';

  @override
  String get btnNextWord => 'Parola successiva';

  @override
  String get btnPrev => 'Prec';

  @override
  String get btnRead => 'Leggi';

  @override
  String get btnReview => 'Ripassa';

  @override
  String get btnTurbo => 'Turbo';

  @override
  String get btnWordSearch => 'Cerca Parola';

  @override
  String get catDueWords => 'Parole in scadenza';

  @override
  String get catInProgressWords => 'In corso';

  @override
  String get catVerbs => 'Verbi';

  @override
  String get catLearnedWords => 'Parole apprese';

  @override
  String get catMoreVerbs => 'Altri verbi';

  @override
  String get catNewLang => 'Scopri nuove lingue';

  @override
  String get catNewWords => 'Nuove parole';

  @override
  String get catReadWords => 'Leggi parole';

  @override
  String get catSelect => 'Seleziona una categoria';

  @override
  String get catSelectSubcategory => 'Seleziona una sottocategoria';

  @override
  String get chancel => 'Annulla';

  @override
  String get close => 'Chiudi';

  @override
  String get confirm => 'Conferma';

  @override
  String get difficultyEasy => 'Facile (20s / +3s)';

  @override
  String get difficultyEasyShort => 'Facile';

  @override
  String get difficultyHard => 'Difficile (10s / +1s)';

  @override
  String get difficultyHardShort => 'Difficile';

  @override
  String get difficultyMedium => 'Medio (15s / +2s)';

  @override
  String get difficultyMediumShort => 'Medio';

  @override
  String get english => 'Inglese';

  @override
  String get examplesTitle => 'Esempi:';

  @override
  String get exit => 'Uscita';

  @override
  String get feedbackCorrect => 'Corretto!';

  @override
  String get feedbackCorrectWouldBe => 'Il corretto sarebbe:';

  @override
  String get feedbackWrong => 'Sbagliato!';

  @override
  String get free => 'Gratuito';

  @override
  String get grammarContrast => 'Contrasto';

  @override
  String get grammarExamFocus => 'Suggerimento per l\'esame';

  @override
  String get grammarExamples => 'Esempi';

  @override
  String get grammarExplanation => 'Spiegazione';

  @override
  String get grammarNoTopics => 'Nessun argomento grammaticale disponibile.';

  @override
  String get grammarPitfall => 'Errore comune';

  @override
  String get grammarQuickCheck => 'Verifica rapida';

  @override
  String get grammarSolution => 'Soluzione';

  @override
  String get infGrammar =>
      'Scegli un argomento grammaticale per leggere la sua spiegazione nella tua lingua madre.';

  @override
  String get titPageGrammar => 'Grammatica';

  @override
  String get gameBack => 'Indietro';

  @override
  String get gameLives => 'Vite';

  @override
  String get gameOver => 'Game Over!';

  @override
  String get gameRecordPrefix => 'R: ';

  @override
  String get gameRestart => 'Ricomincia';

  @override
  String get gameScore => 'Punti';

  @override
  String get gameTime => 'Tempo';

  @override
  String get german => 'Tedesco';

  @override
  String get infDeleteUser => 'Inserisci il nome utente da eliminare.';

  @override
  String get infLearning => 'Scegli qui quale gruppo di parole vuoi imparare.';

  @override
  String get infSettings =>
      'Qui puoi effettuare varie impostazioni di base per l\'app, come la lingua e così via.';

  @override
  String get infStart =>
      'Sei nella pagina iniziale. Da qui puoi iniziare a esplorare l\'intera app.';

  @override
  String get infUserReg => 'Inserisci un nome utente.';

  @override
  String get infUsername => 'Inserisci almeno 1 carattere.';

  @override
  String get infWord =>
      'Leggi la parola e la traduzione, poi clicca \"Leggi\".';

  @override
  String get information => 'Informazione';

  @override
  String get inputHint => 'Leggi la parola e clicca \"Leggi\"';

  @override
  String get inputHintDue => 'Digita la traduzione';

  @override
  String labLevel(int level) {
    return 'Livello: $level';
  }

  @override
  String get languages => 'Lingue';

  @override
  String get limitReached => 'Limite giornaliero raggiunto!';

  @override
  String get loading => 'Caricamento';

  @override
  String get loadingComplete => 'Caricamento completato';

  @override
  String get mLang => 'Lingua madre';

  @override
  String get msgRemoveCourse =>
      'Se rimuovi questo corso, tutti i progressi di apprendimento correlati verranno eliminati.\n\nContinuare?';

  @override
  String get myCourses => 'Le mie lingue';

  @override
  String get newRecord => 'Nuovo record!';

  @override
  String get noContentYet => 'Nessun contenuto disponibile ancora.';

  @override
  String get noCourses => 'Nessun corso';

  @override
  String get noDueWords => 'Nessuna parola in scadenza!';

  @override
  String get dueWordsDone => 'Ottimo! Ce l\'hai fatta per oggi.';

  @override
  String get noLearnedWords =>
      'Nessuna parola con cui giocare ancora.\nImpara prima nuove parole!';

  @override
  String get noNewLang => 'Nessuna nuova lingua disponibile';

  @override
  String get noUReg => 'Nessun utente registrato';

  @override
  String get noWords => 'Nessuna parola disponibile';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Record: $highscore $label';
  }

  @override
  String get register => 'Registrati';

  @override
  String get selectDifficulty => 'Seleziona una difficoltà:';

  @override
  String get settings => 'Impostazioni';

  @override
  String get stayLoggedIn => 'Rimani connesso';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Serie $current  |  Record: $longest';
  }

  @override
  String get titChooseGame => 'Scegli Gioco';

  @override
  String get titPageLearning => 'Apprendimento';

  @override
  String get titPageSett => 'Impostazioni';

  @override
  String get titPageStart => 'Pagina iniziale';

  @override
  String get titRemoveCourse => 'Rimuovi corso';

  @override
  String get translationLabel => 'Traduzione:';

  @override
  String get uLogin => 'Accesso';

  @override
  String get uName => 'Nome utente';

  @override
  String get uRegistration => 'Registrazione utente';

  @override
  String get userDelete => 'Elimina utente';

  @override
  String get welcomeMessage => 'Benvenuto nella nostra app!';

  @override
  String get words10 => '10 parole';

  @override
  String get words3 => '3 parole';

  @override
  String get words5 => '5 parole';

  @override
  String get wordsPerSession => 'Parole per sessione';

  @override
  String get wsHint => 'Trova queste parole:';

  @override
  String get wsSolution => 'Mostra soluzione';

  @override
  String get wsAllFound => 'Tutte le parole trovate!';

  @override
  String get wsAllCategories => 'Tutte le categorie';

  @override
  String get wsEasy => 'Facile (3 parole)';

  @override
  String get wsMedium => 'Medio (6 parole)';

  @override
  String get wsHard => 'Difficile (9 parole)';

  @override
  String get crosswordBestTime => 'Miglior tempo';

  @override
  String get crosswordEasy => 'Facile (5 parole)';

  @override
  String get crosswordHard => 'Difficile (8 parole)';

  @override
  String get crosswordMedium => 'Medio (12 parole)';

  @override
  String get crosswordTime => 'Tempo (s)';

  @override
  String get btnProgress => 'Progressi di apprendimento';

  @override
  String get infProgress =>
      'Scegli una categoria per visualizzare i progressi delle sue parole.';

  @override
  String get catFirstVerbs => 'Primi verbi';

  @override
  String get catGrpAlltag => 'Quotidiano & Bisogni';

  @override
  String get catGrpMovement => 'Movimento & Soggiorno';

  @override
  String get catGrpLearning => 'Apprendimento & Comunicazione';

  @override
  String get catGrpWork => 'Azione & Lavoro';

  @override
  String get catGrpEnjoy => 'Divertimento & Aiuto';

  @override
  String get catAdjectives => 'Aggettivi';

  @override
  String get catGrpSize => 'Dimensione';

  @override
  String get catGrpQuality => 'Qualità';

  @override
  String get catGrpState => 'Stato';

  @override
  String get catGrpSenses => 'Sensi';

  @override
  String get catGrpFeelings => 'Sentimenti';

  @override
  String get catNouns => 'Sostantivi';

  @override
  String get catFunctions => 'Parole funzionali';

  @override
  String get catGrpNounPeople => 'Persone';

  @override
  String get catGrpNounHome => 'Casa';

  @override
  String get catGrpNounFood => 'Cibo';

  @override
  String get catGrpNounWork => 'Lavoro';

  @override
  String get catGrpNounLeisure => 'Tempo libero';

  @override
  String get catGrpFuncNumbers => 'Numeri';

  @override
  String get catGrpFuncTime => 'Tempo';

  @override
  String get catGrpFuncDays => 'Giorni';

  @override
  String get catGrpFuncMonths => 'Mesi';

  @override
  String get catGrpFuncSeasons => 'Stagioni';

  @override
  String get catGrpFuncColors => 'Colori';

  @override
  String get catGrpFuncPrepositions => 'Preposizioni';

  @override
  String get catGrpFuncQuestionWords => 'Parole interrogative';

  @override
  String get catGrpFuncPossessives => 'Possessivi';

  @override
  String get tensePast => 'Passato';

  @override
  String get tensePresent => 'Presente';

  @override
  String get tenseFuture => 'Futuro';

  @override
  String get colWord => 'Parola';

  @override
  String get colLevel => 'Livello';

  @override
  String get labPlural => 'Plurale';

  @override
  String get labBaseForm => 'Forma base';

  @override
  String get labNewShort => 'Nuova';

  @override
  String get labDueShort => 'In scadenza';

  @override
  String get labLearnedShort => 'Appresa';

  @override
  String get msgSaveFailed =>
      'Salvataggio fallito. L\'ultimo progresso non è stato salvato.';

  @override
  String get msgUserDataRecovered =>
      'I tuoi dati utente erano danneggiati e sono stati ripristinati da un backup.';

  @override
  String get msgUserDataUnloadable =>
      'I tuoi dati utente non sono stati caricati.';

  @override
  String get msgAppDataRecovered =>
      'I dati dell\'app erano danneggiati. L\'elenco utenti è stato ricostruito dai file esistenti.';

  @override
  String get msgAssetsCopyFailed =>
      'Non è stato possibile copiare tutti i dizionari all\'avvio. L\'app potrebbe essere incompleta.';

  @override
  String get btnHangman => 'Impiccato';

  @override
  String get hangmanEasy => 'Facile — Traduzione';

  @override
  String get hangmanMedium => 'Medio — Esempio (madrelingua)';

  @override
  String get hangmanHard => 'Difficile — Esempio (lingua target)';

  @override
  String get hangmanLives => 'Vite';

  @override
  String get hangmanWrongLetters => 'Lettere sbagliate:';

  @override
  String get hangmanRoundLost => 'Round perso!';

  @override
  String get hangmanRoundWon => 'Round vinto!';

  @override
  String get btnFillIn => 'Completa';

  @override
  String get fillInEasy => 'Facile (25 frasi)';

  @override
  String get fillInHard => 'Difficile (100 frasi)';

  @override
  String get fillInMedium => 'Medio (50 frasi)';

  @override
  String get fillInTime => 'Tempo';

  @override
  String get fillInBestTime => 'Miglior tempo';

  @override
  String get fillInPoints => 'Punti';

  @override
  String get fillInSkip => 'Salta';

  @override
  String get spanish => 'Spagnolo';

  @override
  String get french => 'Francese';

  @override
  String get russian => 'Russo';

  @override
  String get greek => 'Greco';

  @override
  String get italian => 'Italiano';

  @override
  String get portuguese => 'Portoghese';

  @override
  String get motherTongueHint =>
      'Imposta la direzione della traduzione (parola e traduzione) per tutte le lingue del corso selezionate.';

  @override
  String get packInstall => 'Installa';

  @override
  String get packUpdate => 'Aggiorna';

  @override
  String get packUninstall => 'Disinstalla';

  @override
  String get packAudio => 'Audio';

  @override
  String get packInstallHint =>
      'Installa prima un pacchetto linguistico per iniziare a imparare.';

  @override
  String get packStepDownloading => 'Download dei dati in corso...';

  @override
  String get packStepVerifying => 'Verifica del pacchetto dati...';

  @override
  String get packStepExtracting => 'Installazione...';

  @override
  String packInstallFailed(String reason) {
    return 'Impossibile installare il pacchetto linguistico: $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'Questo pacchetto linguistico richiede la versione $version dell\'app o successiva. Aggiorna l\'app.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'Il pacchetto linguistico scaricato è incompleto: previsti $expected byte, ma ricevuti solo $actual. Riprova.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'Spazio di archiviazione insufficiente: il pacchetto linguistico richiede circa $requiredMiB MiB, ma sono disponibili solo $availableMiB MiB. Libera spazio e riprova.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'Impossibile disinstallare il pacchetto linguistico: $reason';
  }

  @override
  String get packUninstallTitle => 'Disinstalla pacchetto linguistico';

  @override
  String packUninstallMsg(String language) {
    return 'Disinstallare il pacchetto linguistico per $language? I tuoi progressi di apprendimento verranno mantenuti.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'Database non disponibile – l\'app continua con i file JSON.';

  @override
  String get msgStorageDbShadowFailed =>
      'I dati SQLite differiscono dai dati JSON. I file JSON restano invariati.';

  @override
  String get storage => 'Archiviazione (dati utente)';

  @override
  String get storageModeJson => 'Archiviazione: solo file JSON';

  @override
  String get storageModeDb => 'Archiviazione: SQLite';

  @override
  String get storageRevert => 'Resta su JSON';

  @override
  String get storageHint =>
      'Al primo avvio i tuoi dati JSON vengono importati una volta. I file JSON restano come backup.';

  @override
  String get storageDbActive => 'I tuoi dati si trovano nel database (SQLite).';

  @override
  String get storageUseDb => 'Usa di nuovo SQLite';

  @override
  String get storageRevertConfirm =>
      'Tornare ai file JSON? Le modifiche da ora vengono salvate solo nei file JSON; il database resta invariato.';

  @override
  String get msgAnswerCorrect => 'Giusto! Bravo.';

  @override
  String msgAnswerCorrectMastered(int level) {
    return 'Eccellente! Parola appresa (livello $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'Purtroppo sbagliato. La risposta corretta sarebbe: $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Parola non trovata.';

  @override
  String get msgAnswerInternalError => 'Errore interno.';

  @override
  String get msgAnswerNotSaved => 'Non è stato possibile salvare i progressi.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'L\'utente $name esiste già.';
  }

  @override
  String msgUserCreated(String name) {
    return 'L\'utente $name è stato creato con successo.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'I dati dell\'utente $name sono danneggiati e non è stato possibile leggerli.';
  }

  @override
  String get msgUserInvalidName =>
      'Non è stato possibile creare l\'utente (nome non valido).';

  @override
  String get msgUserCreateStorageFailed =>
      'Non è stato possibile creare l\'utente (errore di archiviazione).';

  @override
  String get msgUserLoginStateFailed =>
      'L\'utente è stato creato, ma l\'accesso non è stato salvato.';

  @override
  String get msgUserDeleteFailed =>
      'Non è stato possibile eliminare l\'utente (salvataggio non riuscito).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'L\'utente è stato rimosso, ma il file utente non è stato eliminato.';

  @override
  String get msgStorageTakeoverFailed =>
      'Trasferimento nel database non riuscito.';

  @override
  String get msgUserNotRegistered => 'L\'utente non è registrato.';

  @override
  String btnExam(String level) {
    return 'Esame $level';
  }

  @override
  String get titPageExam => 'Esame';

  @override
  String get infExam =>
      'L\'esame combina esercizi di comprensione scritta, grammatica e vocabolario del tuo corso. Funziona offline e senza limite di tempo.';

  @override
  String get examIntroText =>
      'È il momento: l\'esame valuta la comprensione scritta, la grammatica e il vocabolario – simile a un esame ufficiale A1, con qualche esercizio in più.';

  @override
  String examIntroFacts(int percent) {
    return '3 parti · 30 esercizi · nessun limite di tempo · $percent % per superare';
  }

  @override
  String get examStart => 'Inizia l\'esame';

  @override
  String get examCancel => 'Annulla';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total in verde';
  }

  @override
  String get examTestStartTitle => 'Prova';

  @override
  String get examTestStartQuestion =>
      'L\'esame non è ancora sbloccato (non tutte le parole sono verdi). Avviarlo comunque come prova?';

  @override
  String get examPreparing => 'Preparazione dell\'esame …';

  @override
  String get examNoData =>
      'Non ci sono ancora esercizi d\'esame per questo corso.';

  @override
  String get examPartReading => 'Comprensione scritta';

  @override
  String get examPartGrammar => 'Grammatica';

  @override
  String get examPartVocabulary => 'Vocabolario';

  @override
  String examCounter(int current, int total) {
    return 'Esercizio $current di $total';
  }

  @override
  String examTranslate(String word) {
    return 'Traduci: «$word»';
  }

  @override
  String get examNext => 'Avanti';

  @override
  String get examEvaluate => 'Valuta';

  @override
  String get examResultTitle => 'Risultato';

  @override
  String examScore(int points, int total, int percent) {
    return '$points di $total punti ($percent %)';
  }

  @override
  String get examPassed => 'Superato';

  @override
  String get examFailed => 'Non superato';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part: $points di $total';
  }

  @override
  String get examWrongTitle => 'Questi esercizi erano sbagliati:';

  @override
  String examSolution(String solution) {
    return 'Corretto: $solution';
  }

  @override
  String get examAllCorrect => 'Tutti gli esercizi sono corretti.';

  @override
  String get examRetry => 'Riprova';

  @override
  String get examDone => 'Fine';

  @override
  String get examAnswerHint => 'Inserisci la risposta';
}
