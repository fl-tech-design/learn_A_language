// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get btnReadings => 'Κείμενα ανάγνωσης';

  @override
  String get titPageReadings => 'Κείμενα ανάγνωσης';

  @override
  String get readingNoContent =>
      'Δεν υπάρχουν κείμενα ανάγνωσης. Ελέγξτε αν το γλωσσικό πακέτο είναι εγκατεστημένο και ενημερωμένο.';

  @override
  String get infReadings =>
      'Διαβάστε σύντομα καθημερινά κείμενα και απαντήστε στις ερωτήσεις κατανόησης. Κάθε απάντηση ελέγχεται αμέσως. Τα κείμενα είναι διαθέσιμα χωρίς σύνδεση.';

  @override
  String get readingCorrect => 'Σωστό';

  @override
  String readingWrongAnswer(String answer) {
    return 'Λάθος – η σωστή απάντηση είναι: $answer';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total σωστά';
  }

  @override
  String get btnDialogues => 'Διάλογοι';

  @override
  String get titPageDialogues => 'Διάλογοι';

  @override
  String get dialogueNoContent =>
      'Δεν υπάρχουν διάλογοι. Ελέγξτε αν το γλωσσικό πακέτο είναι εγκατεστημένο και ενημερωμένο.';

  @override
  String get infDialogues =>
      'Ακούστε καθημερινές συζητήσεις και διαβάστε μαζί. Πατήστε το εικονίδιο του ηχείου για να αναπαράγετε μια φράση. Οι διάλογοι είναι διαθέσιμοι χωρίς σύνδεση.';

  @override
  String get btnHome => 'Αρχική οθόνη';

  @override
  String get allDueDone => 'Όλες οι εκκρεμείς λέξεις ολοκληρώθηκαν!';

  @override
  String get back => 'Πίσω';

  @override
  String get baseTitle => 'Νέα εφαρμογή';

  @override
  String get btnAddUser => '+ Νέος χρήστης';

  @override
  String get btnChangeUser => 'Αλλαγή χρήστη';

  @override
  String get btnCheck => 'Έλεγχος';

  @override
  String get btnContinue => 'Συνέχεια';

  @override
  String get btnCrossword => 'Σταυρόλεξο';

  @override
  String get btnDeleteUser => 'Διαγραφή χρήστη';

  @override
  String get btnEndSession => 'Τερματισμός συνεδρίας';

  @override
  String get btnGame => 'Παιχνίδι';

  @override
  String get btnGrammar => 'Γραμματική';

  @override
  String get btnLearn => 'Μάθηση';

  @override
  String get btnNewWords => 'Νέες λέξεις';

  @override
  String get btnNext => 'Επόμενη λέξη';

  @override
  String get btnNextWord => 'Επόμενη λέξη';

  @override
  String get btnPrev => 'Προηγ.';

  @override
  String get btnRead => 'Διαβάστηκε';

  @override
  String get btnReview => 'Επανάληψη';

  @override
  String get btnTurbo => 'Turbo';

  @override
  String get btnWordSearch => 'Αναζήτηση λέξεων';

  @override
  String get catDueWords => 'Εκκρεμείς λέξεις';

  @override
  String get catInProgressWords => 'Σε εξέλιξη';

  @override
  String get catVerbs => 'Ρήματα';

  @override
  String get catLearnedWords => 'Μαθημένες λέξεις';

  @override
  String get catMoreVerbs => 'Περισσότερα ρήματα';

  @override
  String get catNewLang => 'Ανακαλύψτε νέες γλώσσες';

  @override
  String get catNewWords => 'Νέες λέξεις';

  @override
  String get catReadWords => 'Διαβασμένες λέξεις';

  @override
  String get catSelect => 'Επιλέξτε κατηγορία';

  @override
  String get catSelectSubcategory => 'Επιλέξτε υποκατηγορία';

  @override
  String get chancel => 'Ακύρωση';

  @override
  String get close => 'Κλείσιμο';

  @override
  String get confirm => 'Επιβεβαίωση';

  @override
  String get difficultyEasy => 'Εύκολο (20δ / +3δ)';

  @override
  String get difficultyEasyShort => 'Εύκολο';

  @override
  String get difficultyHard => 'Δύσκολο (10δ / +1δ)';

  @override
  String get difficultyHardShort => 'Δύσκολο';

  @override
  String get difficultyMedium => 'Μέτριο (15δ / +2δ)';

  @override
  String get difficultyMediumShort => 'Μέτριο';

  @override
  String get english => 'Αγγλικά';

  @override
  String get examplesTitle => 'Παραδείγματα:';

  @override
  String get exit => 'Έξοδος';

  @override
  String get feedbackCorrect => 'Σωστό!';

  @override
  String get feedbackCorrectWouldBe => 'Το σωστό θα ήταν:';

  @override
  String get feedbackWrong => 'Λάθος!';

  @override
  String get free => 'Δωρεάν';

  @override
  String get grammarContrast => 'Αντίθεση';

  @override
  String get grammarExamFocus => 'Συμβουλή εξετάσεων';

  @override
  String get grammarExamples => 'Παραδείγματα';

  @override
  String get grammarExplanation => 'Εξήγηση';

  @override
  String get grammarNoTopics => 'Δεν υπάρχουν διαθέσιμα θέματα γραμματικής.';

  @override
  String get grammarPitfall => 'Συχνό λάθος';

  @override
  String get grammarQuickCheck => 'Γρήγορος έλεγχος';

  @override
  String get grammarSolution => 'Λύση';

  @override
  String get infGrammar =>
      'Επιλέξτε ένα θέμα γραμματικής για να διαβάσετε την εξήγηση στη μητρική σας γλώσσα.';

  @override
  String get titPageGrammar => 'Γραμματική';

  @override
  String get gameBack => 'Πίσω';

  @override
  String get gameLives => 'Ζωές';

  @override
  String get gameOver => 'Τέλος παιχνιδιού!';

  @override
  String get gameRecordPrefix => 'Ρ: ';

  @override
  String get gameRestart => 'Επανεκκίνηση';

  @override
  String get gameScore => 'Βαθ.';

  @override
  String get gameTime => 'Χρόνος';

  @override
  String get german => 'Γερμανικά';

  @override
  String get infDeleteUser => 'Εισαγάγετε το όνομα χρήστη προς διαγραφή.';

  @override
  String get infLearning => 'Επιλέξτε εδώ ποια ομάδα λέξεων θέλετε να μάθετε.';

  @override
  String get infSettings =>
      'Εδώ μπορείτε να κάνετε διάφορες βασικές ρυθμίσεις για την εφαρμογή, όπως γλώσσα κ.λπ.';

  @override
  String get infStart =>
      'Βρίσκεστε στην αρχική σελίδα. Από εδώ μπορείτε να αρχίσετε να εξερευνάτε ολόκληρη την εφαρμογή.';

  @override
  String get infUserReg => 'Παρακαλώ εισαγάγετε \nένα όνομα χρήστη.';

  @override
  String get infUsername => 'Εισαγάγετε τουλάχιστον 1 χαρακτήρα.';

  @override
  String get infWord =>
      'Διαβάστε τη λέξη και τη μετάφραση και μετά πατήστε «Διαβάστηκε».';

  @override
  String get information => 'Πληροφορίες';

  @override
  String get inputHint => 'Διαβάστε τη λέξη και πατήστε «Διαβάστηκε»';

  @override
  String get inputHintDue => 'Πληκτρολογήστε τη μετάφραση';

  @override
  String labLevel(int level) {
    return 'Επίπεδο: $level';
  }

  @override
  String get languages => 'Γλώσσες';

  @override
  String get limitReached => 'Το ημερήσιο όριο επιτεύχθηκε!';

  @override
  String get loading => 'Φόρτωση';

  @override
  String get loadingComplete => 'Η φόρτωση ολοκληρώθηκε';

  @override
  String get mLang => 'Μητρική γλώσσα';

  @override
  String get msgRemoveCourse =>
      'Εάν αφαιρέσετε αυτό το μάθημα, όλη η σχετική πρόοδος μάθησης θα διαγραφεί.\n\nΣυνέχεια;';

  @override
  String get myCourses => 'Οι γλώσσες μου';

  @override
  String get newRecord => 'Νέο ρεκόρ!';

  @override
  String get noContentYet => 'Δεν υπάρχει ακόμα διαθέσιμο περιεχόμενο.';

  @override
  String get noCourses => 'Δεν υπάρχουν μαθήματα';

  @override
  String get noDueWords => 'Δεν υπάρχουν εκκρεμείς λέξεις!';

  @override
  String get dueWordsDone => 'Τέλεια! Τα κατάφερες για σήμερα.';

  @override
  String get noLearnedWords =>
      'Δεν υπάρχουν ακόμα λέξεις για παιχνίδι.\nΜάθετε πρώτα νέες λέξεις!';

  @override
  String get noNewLang => 'Δεν υπάρχουν νέες διαθέσιμες γλώσσες';

  @override
  String get noUReg => 'Δεν έχει καταχωριστεί κανένας χρήστης';

  @override
  String get noWords => 'Δεν υπάρχουν διαθέσιμες λέξεις';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Ρεκόρ: $highscore $label';
  }

  @override
  String get register => 'Εγγραφή';

  @override
  String get selectDifficulty => 'Επιλέξτε δυσκολία:';

  @override
  String get settings => 'Ρυθμίσεις';

  @override
  String get stayLoggedIn => 'Παραμονή συνδεδεμένου';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Σειρά $current  |  Ρεκόρ: $longest';
  }

  @override
  String get titChooseGame => 'Επιλέξτε παιχνίδι';

  @override
  String get titPageLearning => 'Μάθηση';

  @override
  String get titPageSett => 'Ρυθμίσεις';

  @override
  String get titPageStart => 'Αρχική σελίδα';

  @override
  String get titRemoveCourse => 'Αφαίρεση μαθήματος';

  @override
  String get translationLabel => 'Μετάφραση:';

  @override
  String get uLogin => 'Σύνδεση';

  @override
  String get uName => 'Όνομα χρήστη';

  @override
  String get uRegistration => 'Εγγραφή χρήστη';

  @override
  String get userDelete => 'Διαγραφή χρήστη';

  @override
  String get welcomeMessage => 'Καλώς ήρθατε στην εφαρμογή μας!';

  @override
  String get words10 => '10 λέξεις';

  @override
  String get words3 => '3 λέξεις';

  @override
  String get words5 => '5 λέξεις';

  @override
  String get wordsPerSession => 'Λέξεις ανά συνεδρία';

  @override
  String get wsHint => 'Βρείτε αυτές τις λέξεις:';

  @override
  String get wsSolution => 'Εμφάνιση λύσης';

  @override
  String get wsAllFound => 'Όλες οι λέξεις βρέθηκαν!';

  @override
  String get wsAllCategories => 'Όλες οι κατηγορίες';

  @override
  String get wsEasy => 'Εύκολο (3 λέξεις)';

  @override
  String get wsMedium => 'Μέτριο (6 λέξεις)';

  @override
  String get wsHard => 'Δύσκολο (9 λέξεις)';

  @override
  String get crosswordBestTime => 'Καλύτερος χρόνος';

  @override
  String get crosswordEasy => 'Εύκολο (5 λέξεις)';

  @override
  String get crosswordHard => 'Δύσκολο (8 λέξεις)';

  @override
  String get crosswordMedium => 'Μέτριο (12 λέξεις)';

  @override
  String get crosswordTime => 'Χρόνος (δ)';

  @override
  String get btnProgress => 'Πρόοδος μάθησης';

  @override
  String get infProgress =>
      'Επιλέξτε μια κατηγορία για να δείτε την πρόοδο των λέξεών της.';

  @override
  String get catFirstVerbs => 'Πρώτα ρήματα';

  @override
  String get catGrpAlltag => 'Καθημερινότητα & ανάγκες';

  @override
  String get catGrpMovement => 'Κίνηση & παραμονή';

  @override
  String get catGrpLearning => 'Μάθηση & επικοινωνία';

  @override
  String get catGrpWork => 'Δράση & εργασία';

  @override
  String get catGrpEnjoy => 'Απόλαυση & βοήθεια';

  @override
  String get catAdjectives => 'Επίθετα';

  @override
  String get catGrpSize => 'Μέγεθος';

  @override
  String get catGrpQuality => 'Ποιότητα';

  @override
  String get catGrpState => 'Κατάσταση';

  @override
  String get catGrpSenses => 'Αισθήσεις';

  @override
  String get catGrpFeelings => 'Συναισθήματα';

  @override
  String get catNouns => 'Ουσιαστικά';

  @override
  String get catFunctions => 'Λειτουργικές λέξεις';

  @override
  String get catGrpNounPeople => 'Άνθρωποι';

  @override
  String get catGrpNounHome => 'Σπίτι';

  @override
  String get catGrpNounFood => 'Φαγητό';

  @override
  String get catGrpNounWork => 'Εργασία';

  @override
  String get catGrpNounLeisure => 'Ελεύθερος χρόνος';

  @override
  String get catGrpFuncNumbers => 'Αριθμοί';

  @override
  String get catGrpFuncTime => 'Ώρα';

  @override
  String get catGrpFuncDays => 'Ημέρες';

  @override
  String get catGrpFuncMonths => 'Μήνες';

  @override
  String get catGrpFuncSeasons => 'Εποχές';

  @override
  String get catGrpFuncColors => 'Χρώματα';

  @override
  String get catGrpFuncPrepositions => 'Προθέσεις';

  @override
  String get catGrpFuncQuestionWords => 'Ερωτηματικές λέξεις';

  @override
  String get catGrpFuncPossessives => 'Κτητικές λέξεις';

  @override
  String get tensePast => 'Παρελθόν';

  @override
  String get tensePresent => 'Παρόν';

  @override
  String get tenseFuture => 'Μέλλον';

  @override
  String get colWord => 'Λέξη';

  @override
  String get colLevel => 'Επίπεδο';

  @override
  String get labPlural => 'Πληθυντικός';

  @override
  String get labBaseForm => 'Βασικός τύπος';

  @override
  String get labNewShort => 'Νέα';

  @override
  String get labDueShort => 'Εκκρεμής';

  @override
  String get labLearnedShort => 'Μαθημένη';

  @override
  String get msgSaveFailed =>
      'Η αποθήκευση απέτυχε. Η τελευταία πρόοδος δεν μπόρεσε να αποθηκευτεί.';

  @override
  String get msgUserDataRecovered =>
      'Τα δεδομένα χρήστη σας ήταν κατεστραμμένα και επαναφέρθηκαν από αντίγραφο ασφαλείας.';

  @override
  String get msgUserDataUnloadable =>
      'Δεν ήταν δυνατή η φόρτωση των δεδομένων χρήστη σας.';

  @override
  String get msgAppDataRecovered =>
      'Τα δεδομένα της εφαρμογής ήταν κατεστραμμένα. Η λίστα χρηστών ανακατασκευάστηκε από τα υπάρχοντα αρχεία.';

  @override
  String get msgAssetsCopyFailed =>
      'Δεν ήταν δυνατή η αντιγραφή όλων των λεξικών κατά την εκκίνηση. Η εφαρμογή μπορεί να είναι ελλιπής.';

  @override
  String get btnHangman => 'Κρεμάλα';

  @override
  String get hangmanEasy => 'Εύκολο — Μετάφραση';

  @override
  String get hangmanMedium => 'Μέτριο — Παράδειγμα (μητρική γλώσσα)';

  @override
  String get hangmanHard => 'Δύσκολο — Παράδειγμα (γλώσσα-στόχος)';

  @override
  String get hangmanLives => 'Ζωές';

  @override
  String get hangmanWrongLetters => 'Λάθος γράμματα:';

  @override
  String get hangmanRoundLost => 'Χάσατε τον γύρο!';

  @override
  String get hangmanRoundWon => 'Κερδίσατε τον γύρο!';

  @override
  String get btnFillIn => 'Συμπλήρωση';

  @override
  String get fillInEasy => 'Εύκολο (25 προτάσεις)';

  @override
  String get fillInHard => 'Δύσκολο (100 προτάσεις)';

  @override
  String get fillInMedium => 'Μέτριο (50 προτάσεις)';

  @override
  String get fillInTime => 'Χρόνος';

  @override
  String get fillInBestTime => 'Καλύτερος χρόνος';

  @override
  String get fillInPoints => 'Πόντοι';

  @override
  String get fillInSkip => 'Παράλειψη';

  @override
  String get spanish => 'Ισπανικά';

  @override
  String get french => 'Γαλλικά';

  @override
  String get russian => 'Ρωσικά';

  @override
  String get greek => 'Ελληνικά';

  @override
  String get italian => 'Ιταλικά';

  @override
  String get portuguese => 'Πορτογαλικά';

  @override
  String get motherTongueHint =>
      'Καθορίζει την κατεύθυνση μετάφρασης (λέξη και μετάφραση) για όλες τις επιλεγμένες γλώσσες μαθημάτων.';

  @override
  String get packInstall => 'Εγκατάσταση';

  @override
  String get packUpdate => 'Ενημέρωση';

  @override
  String get packUninstall => 'Απεγκατάσταση';

  @override
  String get packAudio => 'Ήχος';

  @override
  String get packInstallHint =>
      'Εγκαταστήστε πρώτα ένα γλωσσικό πακέτο για να ξεκινήσετε την εκμάθηση.';

  @override
  String get packStepDownloading => 'Γίνεται λήψη δεδομένων...';

  @override
  String get packStepVerifying => 'Γίνεται έλεγχος του πακέτου δεδομένων...';

  @override
  String get packStepExtracting => 'Γίνεται εγκατάσταση...';

  @override
  String packInstallFailed(String reason) {
    return 'Δεν ήταν δυνατή η εγκατάσταση του γλωσσικού πακέτου: $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'Αυτό το γλωσσικό πακέτο απαιτεί έκδοση εφαρμογής $version ή νεότερη. Ενημερώστε την εφαρμογή.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'Το κατέβασμα του γλωσσικού πακέτου είναι ελλιπές: αναμένονταν $expected byte, αλλά λήφθηκαν μόνο $actual byte. Δοκιμάστε ξανά.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'Δεν υπάρχει αρκετός χώρος αποθήκευσης: το γλωσσικό πακέτο χρειάζεται περίπου $requiredMiB MiB, αλλά διατίθενται μόνο $availableMiB MiB. Ελευθερώστε χώρο και δοκιμάστε ξανά.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'Δεν ήταν δυνατή η απεγκατάσταση του γλωσσικού πακέτου: $reason';
  }

  @override
  String get packUninstallTitle => 'Απεγκατάσταση γλωσσικού πακέτου';

  @override
  String packUninstallMsg(String language) {
    return 'Να γίνει απεγκατάσταση του γλωσσικού πακέτου για $language; Η πρόοδός σας διατηρείται.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'Η βάση δεδομένων δεν είναι διαθέσιμη – η εφαρμογή συνεχίζει με τα αρχεία JSON.';

  @override
  String get msgStorageDbShadowFailed =>
      'Τα δεδομένα SQLite αποκλίνουν από τα δεδομένα JSON. Τα αρχεία JSON παραμένουν αμετάβλητα.';

  @override
  String get storage => 'Αποθήκευση (δεδομένα χρήστη)';

  @override
  String get storageModeJson => 'Αποθήκευση: μόνο αρχεία JSON';

  @override
  String get storageModeDb => 'Αποθήκευση: SQLite';

  @override
  String get storageRevert => 'Παραμονή σε JSON';

  @override
  String get storageHint =>
      'Κατά την πρώτη εκκίνηση τα δεδομένα JSON μεταφέρονται μία φορά. Τα αρχεία JSON διατηρούνται ως αντίγραφο ασφαλείας.';

  @override
  String get storageDbActive =>
      'Τα δεδομένα σου βρίσκονται στη βάση δεδομένων (SQLite).';

  @override
  String get storageUseDb => 'Χρήση SQLite ξανά';

  @override
  String get storageRevertConfirm =>
      'Επιστροφή στα αρχεία JSON; Οι αλλαγές από τώρα γράφονται μόνο στα αρχεία JSON, η βάση δεδομένων μένει ως έχει.';

  @override
  String get msgAnswerCorrect => 'Σωστά! Μπράβο.';

  @override
  String msgAnswerCorrectMastered(int level) {
    return 'Εξαιρετικά! Η λέξη έχει μαθευτεί (επίπεδο $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'Δυστυχώς λάθος. Το σωστό θα ήταν: $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Η λέξη δεν βρέθηκε.';

  @override
  String get msgAnswerInternalError => 'Εσωτερικό σφάλμα.';

  @override
  String get msgAnswerNotSaved => 'Η πρόοδος δεν μπόρεσε να αποθηκευτεί.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'Ο χρήστης $name υπάρχει ήδη.';
  }

  @override
  String msgUserCreated(String name) {
    return 'Ο χρήστης $name δημιουργήθηκε με επιτυχία.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'Τα δεδομένα του χρήστη $name είναι κατεστραμμένα και δεν ήταν δυνατή η ανάγνωσή τους.';
  }

  @override
  String get msgUserInvalidName =>
      'Ο χρήστης δεν μπόρεσε να δημιουργηθεί (μη έγκυρο όνομα).';

  @override
  String get msgUserCreateStorageFailed =>
      'Ο χρήστης δεν μπόρεσε να δημιουργηθεί (σφάλμα αποθήκευσης).';

  @override
  String get msgUserLoginStateFailed =>
      'Ο χρήστης δημιουργήθηκε, αλλά η σύνδεση δεν μπόρεσε να αποθηκευτεί.';

  @override
  String get msgUserDeleteFailed =>
      'Ο χρήστης δεν μπόρεσε να διαγραφεί (αποτυχία αποθήκευσης).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'Ο χρήστης αφαιρέθηκε, αλλά το αρχείο χρήστη δεν μπόρεσε να διαγραφεί.';

  @override
  String get msgStorageTakeoverFailed =>
      'Η μεταφορά στη βάση δεδομένων απέτυχε.';

  @override
  String get msgUserNotRegistered => 'Ο χρήστης δεν είναι εγγεγραμμένος.';

  @override
  String btnExam(String level) {
    return 'Εξέταση $level';
  }

  @override
  String get titPageExam => 'Εξέταση';

  @override
  String get infExam =>
      'Η εξέταση συνδυάζει ασκήσεις κατανόησης κειμένου, γραμματικής και λεξιλογίου από το μάθημά σου. Λειτουργεί offline και χωρίς χρονικό όριο.';

  @override
  String get examIntroText =>
      'Ήρθε η ώρα: η εξέταση ελέγχει την κατανόηση κειμένου, τη γραμματική και το λεξιλόγιο – παρόμοια με επίσημη εξέταση A1, με μερικές επιπλέον ασκήσεις.';

  @override
  String examIntroFacts(int percent) {
    return '3 μέρη · 30 ασκήσεις · χωρίς χρονικό όριο · $percent % για επιτυχία';
  }

  @override
  String get examStart => 'Έναρξη εξέτασης';

  @override
  String get examCancel => 'Άκυρο';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total πράσινα';
  }

  @override
  String get examTestStartTitle => 'Δοκιμαστική εκτέλεση';

  @override
  String get examTestStartQuestion =>
      'Η εξέταση δεν είναι ακόμη διαθέσιμη (δεν είναι όλες οι λέξεις πράσινες). Να ξεκινήσει παρόλα αυτά ως δοκιμή;';

  @override
  String get examPreparing => 'Η εξέταση προετοιμάζεται …';

  @override
  String get examNoData =>
      'Δεν υπάρχουν ακόμη ασκήσεις εξέτασης για αυτό το μάθημα.';

  @override
  String get examPartReading => 'Κατανόηση κειμένου';

  @override
  String get examPartGrammar => 'Γραμματική';

  @override
  String get examPartVocabulary => 'Λεξιλόγιο';

  @override
  String examCounter(int current, int total) {
    return 'Άσκηση $current από $total';
  }

  @override
  String examTranslate(String word) {
    return 'Μετάφρασε: «$word»';
  }

  @override
  String get examNext => 'Επόμενο';

  @override
  String get examEvaluate => 'Αξιολόγηση';

  @override
  String get examResultTitle => 'Αποτέλεσμα';

  @override
  String examScore(int points, int total, int percent) {
    return '$points από $total βαθμούς ($percent %)';
  }

  @override
  String get examPassed => 'Επιτυχία';

  @override
  String get examFailed => 'Αποτυχία';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part: $points από $total';
  }

  @override
  String get examWrongTitle => 'Αυτές οι ασκήσεις ήταν λανθασμένες:';

  @override
  String examSolution(String solution) {
    return 'Σωστό: $solution';
  }

  @override
  String get examAllCorrect => 'Όλες οι ασκήσεις σωστές.';

  @override
  String get examRetry => 'Ξανά';

  @override
  String get examDone => 'Τέλος';

  @override
  String get examAnswerHint => 'Γράψε την απάντηση';
}
