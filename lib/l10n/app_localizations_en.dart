// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get btnReadings => 'Reading texts';

  @override
  String get titPageReadings => 'Reading texts';

  @override
  String get readingNoContent =>
      'No reading texts available. Check whether the language pack is installed and up to date.';

  @override
  String get infReadings =>
      'Read short everyday texts and answer the comprehension questions. Each answer is checked immediately. Reading texts are available offline.';

  @override
  String get readingCorrect => 'Correct';

  @override
  String readingWrongAnswer(String answer) {
    return 'Not correct – the correct answer is: $answer';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get btnDialogues => 'Dialogues';

  @override
  String get titPageDialogues => 'Dialogues';

  @override
  String get dialogueNoContent =>
      'No dialogues available. Check whether the language pack is installed and up to date.';

  @override
  String get infDialogues =>
      'Listen to everyday conversations and read along. Tap the speaker icon to play a turn. Dialogues are available offline.';

  @override
  String get btnHome => 'Start screen';

  @override
  String get allDueDone => 'All due words completed!';

  @override
  String get back => 'Back';

  @override
  String get baseTitle => 'New App';

  @override
  String get btnAddUser => '+ New User';

  @override
  String get btnChangeUser => 'Change user';

  @override
  String get btnCheck => 'Check';

  @override
  String get btnContinue => 'Continue';

  @override
  String get btnCrossword => 'Crossword';

  @override
  String get btnDeleteUser => 'Delete user';

  @override
  String get btnEndSession => 'End session';

  @override
  String get btnGame => 'Game';

  @override
  String get btnGrammar => 'Grammar';

  @override
  String get btnLearn => 'Learn';

  @override
  String get btnNewWords => 'New words';

  @override
  String get btnNext => 'Next word';

  @override
  String get btnNextWord => 'Next word';

  @override
  String get btnPrev => 'Prev';

  @override
  String get btnRead => 'Read';

  @override
  String get btnReview => 'Review';

  @override
  String get btnTurbo => 'Turbo';

  @override
  String get btnWordSearch => 'Word Search';

  @override
  String get catDueWords => 'Due words';

  @override
  String get catInProgressWords => 'In progress';

  @override
  String get catVerbs => 'Verbs';

  @override
  String get catLearnedWords => 'Learned words';

  @override
  String get catMoreVerbs => 'More Verbs';

  @override
  String get catNewLang => 'Discover new languages';

  @override
  String get catNewWords => 'New words';

  @override
  String get catReadWords => 'Read words';

  @override
  String get catSelect => 'Select a category';

  @override
  String get catSelectSubcategory => 'Select a subcategory';

  @override
  String get chancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get confirm => 'Confirm';

  @override
  String get difficultyEasy => 'Easy (20s / +3s)';

  @override
  String get difficultyEasyShort => 'Easy';

  @override
  String get difficultyHard => 'Hard (10s / +1s)';

  @override
  String get difficultyHardShort => 'Hard';

  @override
  String get difficultyMedium => 'Medium (15s / +2s)';

  @override
  String get difficultyMediumShort => 'Medium';

  @override
  String get english => 'English';

  @override
  String get examplesTitle => 'Examples:';

  @override
  String get exit => 'Exit';

  @override
  String get feedbackCorrect => 'Correct!';

  @override
  String get feedbackCorrectWouldBe => 'Correct would be:';

  @override
  String get feedbackWrong => 'Wrong!';

  @override
  String get free => 'Free';

  @override
  String get grammarContrast => 'Contrast';

  @override
  String get grammarExamFocus => 'Exam tip';

  @override
  String get grammarExamples => 'Examples';

  @override
  String get grammarExplanation => 'Explanation';

  @override
  String get grammarNoTopics => 'No grammar topics available.';

  @override
  String get grammarPitfall => 'Common mistake';

  @override
  String get grammarQuickCheck => 'Quick check';

  @override
  String get grammarSolution => 'Solution';

  @override
  String get infGrammar =>
      'Choose a grammar topic to read its explanation in your mother tongue.';

  @override
  String get titPageGrammar => 'Grammar';

  @override
  String get gameBack => 'Back';

  @override
  String get gameLives => 'Lives';

  @override
  String get gameOver => 'Game Over!';

  @override
  String get gameRecordPrefix => 'R: ';

  @override
  String get gameRestart => 'Restart';

  @override
  String get gameScore => 'Pts';

  @override
  String get gameTime => 'Time';

  @override
  String get german => 'German';

  @override
  String get infDeleteUser => 'Enter the username to delete.';

  @override
  String get infLearning => 'Choose here which word group you want to learn.';

  @override
  String get infSettings =>
      'Here you can make various basic settings for the app, such as language and so on.';

  @override
  String get infStart =>
      'You are on the home page. From here, you can start exploring the entire app.';

  @override
  String get infUserReg => 'Please enter \na username.';

  @override
  String get infUsername => 'Enter at least 1 character.';

  @override
  String get infWord => 'Read the word and translation, then click \"Read\".';

  @override
  String get information => 'Information';

  @override
  String get inputHint => 'Read the word and click \"Read\"';

  @override
  String get inputHintDue => 'Type the translation';

  @override
  String labLevel(int level) {
    return 'Level: $level';
  }

  @override
  String get languages => 'Languages';

  @override
  String get limitReached => 'Daily limit reached!';

  @override
  String get loading => 'Loading';

  @override
  String get loadingComplete => 'Loading complete';

  @override
  String get mLang => 'Mother tongue';

  @override
  String get msgRemoveCourse =>
      'If you remove this course, all related learning progress will be deleted.\n\nContinue?';

  @override
  String get myCourses => 'My Languages';

  @override
  String get newRecord => 'New record!';

  @override
  String get noContentYet => 'No content available yet.';

  @override
  String get noCourses => 'No courses';

  @override
  String get noDueWords => 'No due words!';

  @override
  String get dueWordsDone => 'Great! You made it for today.';

  @override
  String get noLearnedWords => 'No words to play yet.\nLearn new words first!';

  @override
  String get noNewLang => 'No new languages available';

  @override
  String get noUReg => 'No user registered';

  @override
  String get noWords => 'No words available';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Record: $highscore $label';
  }

  @override
  String get register => 'Register';

  @override
  String get selectDifficulty => 'Select a difficulty:';

  @override
  String get settings => 'Settings';

  @override
  String get stayLoggedIn => 'Stay logged in';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Streak $current  |  Record: $longest';
  }

  @override
  String get titChooseGame => 'Choose Game';

  @override
  String get titPageLearning => 'Learning';

  @override
  String get titPageSett => 'Settings';

  @override
  String get titPageStart => 'Startpage';

  @override
  String get titRemoveCourse => 'Remove course';

  @override
  String get translationLabel => 'Translation:';

  @override
  String get uLogin => 'Login';

  @override
  String get uName => 'Username';

  @override
  String get uRegistration => 'User Registration';

  @override
  String get userDelete => 'Delete user';

  @override
  String get welcomeMessage => 'Welcome to our app!';

  @override
  String get words10 => '10 words';

  @override
  String get words3 => '3 words';

  @override
  String get words5 => '5 words';

  @override
  String get wordsPerSession => 'Words per session';

  @override
  String get wsHint => 'Find these words:';

  @override
  String get wsSolution => 'Show solution';

  @override
  String get wsAllFound => 'All words found!';

  @override
  String get wsAllCategories => 'All categories';

  @override
  String get wsEasy => 'Easy (3 words)';

  @override
  String get wsMedium => 'Medium (6 words)';

  @override
  String get wsHard => 'Hard (9 words)';

  @override
  String get crosswordBestTime => 'Best time';

  @override
  String get crosswordEasy => 'Easy (5 words)';

  @override
  String get crosswordHard => 'Hard (8 words)';

  @override
  String get crosswordMedium => 'Medium (12 words)';

  @override
  String get crosswordTime => 'Time (s)';

  @override
  String get btnProgress => 'Learning Progress';

  @override
  String get infProgress =>
      'Choose a category to view the progress of its words.';

  @override
  String get catFirstVerbs => 'First Verbs';

  @override
  String get catGrpAlltag => 'Everyday & Needs';

  @override
  String get catGrpMovement => 'Movement & Stay';

  @override
  String get catGrpLearning => 'Learning & Communication';

  @override
  String get catGrpWork => 'Action & Work';

  @override
  String get catGrpEnjoy => 'Enjoyment & Help';

  @override
  String get catAdjectives => 'Adjectives';

  @override
  String get catGrpSize => 'Size';

  @override
  String get catGrpQuality => 'Quality';

  @override
  String get catGrpState => 'State';

  @override
  String get catGrpSenses => 'Senses';

  @override
  String get catGrpFeelings => 'Feelings';

  @override
  String get catNouns => 'Nouns';

  @override
  String get catFunctions => 'Function words';

  @override
  String get catGrpNounPeople => 'People';

  @override
  String get catGrpNounHome => 'Home';

  @override
  String get catGrpNounFood => 'Food';

  @override
  String get catGrpNounWork => 'Work';

  @override
  String get catGrpNounLeisure => 'Leisure';

  @override
  String get catGrpFuncNumbers => 'Numbers';

  @override
  String get catGrpFuncTime => 'Time';

  @override
  String get catGrpFuncDays => 'Days';

  @override
  String get catGrpFuncMonths => 'Months';

  @override
  String get catGrpFuncSeasons => 'Seasons';

  @override
  String get catGrpFuncColors => 'Colors';

  @override
  String get catGrpFuncPrepositions => 'Prepositions';

  @override
  String get catGrpFuncQuestionWords => 'Question words';

  @override
  String get catGrpFuncPossessives => 'Possessives';

  @override
  String get tensePast => 'Past';

  @override
  String get tensePresent => 'Present';

  @override
  String get tenseFuture => 'Future';

  @override
  String get colWord => 'Word';

  @override
  String get colLevel => 'Level';

  @override
  String get labPlural => 'Plural';

  @override
  String get labBaseForm => 'Base form';

  @override
  String get labNewShort => 'New';

  @override
  String get labDueShort => 'Due';

  @override
  String get labLearnedShort => 'Learned';

  @override
  String get msgSaveFailed =>
      'Saving failed. The last progress could not be saved.';

  @override
  String get msgUserDataRecovered =>
      'Your user data was damaged and has been restored from a backup.';

  @override
  String get msgUserDataUnloadable => 'Your user data could not be loaded.';

  @override
  String get msgAppDataRecovered =>
      'App data was damaged. The user list was rebuilt from existing files.';

  @override
  String get msgAssetsCopyFailed =>
      'Not all dictionaries could be copied on startup. The app may be incomplete.';

  @override
  String get btnHangman => 'Hangman';

  @override
  String get hangmanEasy => 'Easy — Translation';

  @override
  String get hangmanMedium => 'Medium — Example (native)';

  @override
  String get hangmanHard => 'Hard — Example (target language)';

  @override
  String get hangmanLives => 'Lives';

  @override
  String get hangmanWrongLetters => 'Wrong letters:';

  @override
  String get hangmanRoundLost => 'Round lost!';

  @override
  String get hangmanRoundWon => 'Round won!';

  @override
  String get btnFillIn => 'Fill In';

  @override
  String get fillInEasy => 'Easy (25 sentences)';

  @override
  String get fillInHard => 'Hard (100 sentences)';

  @override
  String get fillInMedium => 'Medium (50 sentences)';

  @override
  String get fillInTime => 'Time';

  @override
  String get fillInBestTime => 'Best time';

  @override
  String get fillInPoints => 'Points';

  @override
  String get fillInSkip => 'Skip';

  @override
  String get spanish => 'Spanish';

  @override
  String get french => 'French';

  @override
  String get russian => 'Russian';

  @override
  String get greek => 'Greek';

  @override
  String get italian => 'Italian';

  @override
  String get portuguese => 'Portuguese';

  @override
  String get motherTongueHint =>
      'Sets the translation direction (word and translation) for all selected course languages.';

  @override
  String get packInstall => 'Install';

  @override
  String get packUpdate => 'Update';

  @override
  String get packUninstall => 'Uninstall';

  @override
  String get packAudio => 'Audio';

  @override
  String get packInstallHint =>
      'Please install a language pack first to start learning.';

  @override
  String get packStepDownloading => 'Downloading data...';

  @override
  String get packStepVerifying => 'Verifying data package...';

  @override
  String get packStepExtracting => 'Installing...';

  @override
  String packInstallFailed(String reason) {
    return 'Could not install language pack: $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'This language pack requires app version $version or higher. Please update the app.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'The downloaded language pack is incomplete: $expected bytes expected, but only $actual bytes received. Please try again.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'Not enough storage space: the language pack needs about $requiredMiB MiB, but only $availableMiB MiB are available. Free up space and try again.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'Could not uninstall language pack: $reason';
  }

  @override
  String get packUninstallTitle => 'Uninstall language pack';

  @override
  String packUninstallMsg(String language) {
    return 'Uninstall the language pack for $language? Your learning progress is kept.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'Database unavailable - the app keeps using the JSON files.';

  @override
  String get msgStorageDbShadowFailed =>
      'SQLite data differs from the JSON data. The JSON files are unchanged.';

  @override
  String get storage => 'Storage (user data)';

  @override
  String get storageModeJson => 'Storage: JSON files only';

  @override
  String get storageModeDb => 'Storage: SQLite';

  @override
  String get storageRevert => 'Stay on JSON';

  @override
  String get storageHint =>
      'On first start your JSON data is imported once. The JSON files are kept as a backup.';

  @override
  String get storageDbActive => 'Your data is stored in the database (SQLite).';

  @override
  String get storageUseDb => 'Use SQLite again';

  @override
  String get storageRevertConfirm =>
      'Switch back to JSON files? Changes from now on are only written to the JSON files; the database stays as it is.';

  @override
  String get msgAnswerCorrect => 'Correct! Well done.';

  @override
  String msgAnswerCorrectMastered(int level) {
    return 'Excellent! Word learned (level $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'Unfortunately wrong. The correct answer would be: $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Word not found.';

  @override
  String get msgAnswerInternalError => 'Internal error.';

  @override
  String get msgAnswerNotSaved => 'Progress could not be saved.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'User $name already exists.';
  }

  @override
  String msgUserCreated(String name) {
    return 'User $name was created successfully.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'User data for $name is damaged and could not be read.';
  }

  @override
  String get msgUserInvalidName => 'User could not be created (invalid name).';

  @override
  String get msgUserCreateStorageFailed =>
      'User could not be created (storage error).';

  @override
  String get msgUserLoginStateFailed =>
      'The user was created, but the login state could not be saved.';

  @override
  String get msgUserDeleteFailed =>
      'User could not be deleted (saving failed).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'The user was removed, but the user file could not be deleted.';

  @override
  String get msgStorageTakeoverFailed => 'Transfer to the database failed.';

  @override
  String get msgUserNotRegistered => 'The user is not registered.';

  @override
  String btnExam(String level) {
    return 'Exam $level';
  }

  @override
  String get titPageExam => 'Exam';

  @override
  String get infExam =>
      'The exam combines reading, grammar and vocabulary tasks from your course. It runs offline and without a time limit.';

  @override
  String get examIntroText =>
      'Time to check: the exam covers reading, grammar and vocabulary – similar to an official A1 exam, with a few extra tasks.';

  @override
  String examIntroFacts(int percent) {
    return '3 parts · 30 tasks · no time limit · $percent % to pass';
  }

  @override
  String get examStart => 'Start exam';

  @override
  String get examCancel => 'Cancel';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total green';
  }

  @override
  String get examTestStartTitle => 'Test run';

  @override
  String get examTestStartQuestion =>
      'The exam is not unlocked yet (not all words are green). Start it as a test run anyway?';

  @override
  String get examPreparing => 'Preparing the exam …';

  @override
  String get examNoData => 'No exam tasks are available for this course yet.';

  @override
  String get examPartReading => 'Reading';

  @override
  String get examPartGrammar => 'Grammar';

  @override
  String get examPartVocabulary => 'Vocabulary';

  @override
  String examCounter(int current, int total) {
    return 'Task $current of $total';
  }

  @override
  String examTranslate(String word) {
    return 'Translate: “$word”';
  }

  @override
  String get examNext => 'Next';

  @override
  String get examEvaluate => 'Evaluate';

  @override
  String get examResultTitle => 'Result';

  @override
  String examScore(int points, int total, int percent) {
    return '$points of $total points ($percent %)';
  }

  @override
  String get examPassed => 'Passed';

  @override
  String get examFailed => 'Not passed';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part: $points of $total';
  }

  @override
  String get examWrongTitle => 'These tasks were wrong:';

  @override
  String examSolution(String solution) {
    return 'Correct: $solution';
  }

  @override
  String get examAllCorrect => 'All tasks correct.';

  @override
  String get examRetry => 'Try again';

  @override
  String get examDone => 'Done';

  @override
  String get examAnswerHint => 'Enter answer';
}
