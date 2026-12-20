// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get btnReadings => 'Textes de lecture';

  @override
  String get titPageReadings => 'Textes de lecture';

  @override
  String get readingNoContent =>
      'Aucun texte de lecture disponible. Vérifie que le paquet de langue est installé et à jour.';

  @override
  String get infReadings =>
      'Lis de courts textes du quotidien et réponds aux questions de compréhension. Chaque réponse est vérifiée immédiatement. Les textes sont disponibles hors ligne.';

  @override
  String get readingCorrect => 'Correct';

  @override
  String readingWrongAnswer(String answer) {
    return 'Incorrect – la bonne réponse est : $answer';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total correctes';
  }

  @override
  String get btnDialogues => 'Dialogues';

  @override
  String get titPageDialogues => 'Dialogues';

  @override
  String get dialogueNoContent =>
      'Aucun dialogue disponible. Vérifie que le paquet de langue est installé et à jour.';

  @override
  String get infDialogues =>
      'Écoute des conversations du quotidien et lis en même temps. Touche l\'icône du haut-parleur pour écouter une réplique. Les dialogues sont disponibles hors ligne.';

  @override
  String get btnHome => 'Écran d\'accueil';

  @override
  String get allDueDone => 'Tous les mots à réviser sont terminés !';

  @override
  String get back => 'Retour';

  @override
  String get baseTitle => 'Nouvelle App';

  @override
  String get btnAddUser => '+ Nouvel utilisateur';

  @override
  String get btnChangeUser => 'Changer d\'utilisateur';

  @override
  String get btnCheck => 'Vérifier';

  @override
  String get btnContinue => 'Continuer';

  @override
  String get btnCrossword => 'Mots croisés';

  @override
  String get btnDeleteUser => 'Supprimer l\'utilisateur';

  @override
  String get btnEndSession => 'Terminer la session';

  @override
  String get btnGame => 'Jeu';

  @override
  String get btnGrammar => 'Grammaire';

  @override
  String get btnLearn => 'Apprendre';

  @override
  String get btnNewWords => 'Nouveaux mots';

  @override
  String get btnNext => 'Mot suivant';

  @override
  String get btnNextWord => 'Mot suivant';

  @override
  String get btnPrev => 'Préc.';

  @override
  String get btnRead => 'Lu';

  @override
  String get btnReview => 'Réviser';

  @override
  String get btnTurbo => 'Turbo';

  @override
  String get btnWordSearch => 'Mots mêlés';

  @override
  String get catDueWords => 'Mots à réviser';

  @override
  String get catInProgressWords => 'En cours';

  @override
  String get catVerbs => 'Verbes';

  @override
  String get catLearnedWords => 'Mots appris';

  @override
  String get catMoreVerbs => 'Plus de verbes';

  @override
  String get catNewLang => 'Découvrir de nouvelles langues';

  @override
  String get catNewWords => 'Nouveaux mots';

  @override
  String get catReadWords => 'Mots lus';

  @override
  String get catSelect => 'Sélectionner une catégorie';

  @override
  String get catSelectSubcategory => 'Sélectionner une sous-catégorie';

  @override
  String get chancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get confirm => 'Confirmer';

  @override
  String get difficultyEasy => 'Facile (20s / +3s)';

  @override
  String get difficultyEasyShort => 'Facile';

  @override
  String get difficultyHard => 'Difficile (10s / +1s)';

  @override
  String get difficultyHardShort => 'Difficile';

  @override
  String get difficultyMedium => 'Moyen (15s / +2s)';

  @override
  String get difficultyMediumShort => 'Moyen';

  @override
  String get english => 'Anglais';

  @override
  String get examplesTitle => 'Exemples :';

  @override
  String get exit => 'Quitter';

  @override
  String get feedbackCorrect => 'Correct !';

  @override
  String get feedbackCorrectWouldBe => 'La bonne réponse serait :';

  @override
  String get feedbackWrong => 'Faux !';

  @override
  String get free => 'Gratuit';

  @override
  String get grammarContrast => 'Contraste';

  @override
  String get grammarExamFocus => 'Conseil d\'examen';

  @override
  String get grammarExamples => 'Exemples';

  @override
  String get grammarExplanation => 'Explication';

  @override
  String get grammarNoTopics => 'Aucun sujet de grammaire disponible.';

  @override
  String get grammarPitfall => 'Erreur fréquente';

  @override
  String get grammarQuickCheck => 'Vérification rapide';

  @override
  String get grammarSolution => 'Solution';

  @override
  String get infGrammar =>
      'Choisissez un sujet de grammaire pour lire son explication dans votre langue maternelle.';

  @override
  String get titPageGrammar => 'Grammaire';

  @override
  String get gameBack => 'Retour';

  @override
  String get gameLives => 'Vies';

  @override
  String get gameOver => 'Game Over !';

  @override
  String get gameRecordPrefix => 'R : ';

  @override
  String get gameRestart => 'Redémarrer';

  @override
  String get gameScore => 'Pts';

  @override
  String get gameTime => 'Temps';

  @override
  String get german => 'Allemand';

  @override
  String get infDeleteUser => 'Entrez le nom d\'utilisateur à supprimer.';

  @override
  String get infLearning =>
      'Choisissez ici le groupe de mots que vous souhaitez apprendre.';

  @override
  String get infSettings =>
      'Ici, vous pouvez effectuer divers réglages de base de l\'application, comme la langue, etc.';

  @override
  String get infStart =>
      'Vous êtes sur la page d\'accueil. À partir d\'ici, vous pouvez commencer à explorer toute l\'application.';

  @override
  String get infUserReg => 'Veuillez saisir \nun nom d\'utilisateur.';

  @override
  String get infUsername => 'Saisissez au moins 1 caractère.';

  @override
  String get infWord =>
      'Lisez le mot et la traduction, puis cliquez sur « Lu ».';

  @override
  String get information => 'Informations';

  @override
  String get inputHint => 'Lisez le mot et cliquez sur « Lu »';

  @override
  String get inputHintDue => 'Saisissez la traduction';

  @override
  String labLevel(int level) {
    return 'Niveau : $level';
  }

  @override
  String get languages => 'Langues';

  @override
  String get limitReached => 'Limite quotidienne atteinte !';

  @override
  String get loading => 'Chargement';

  @override
  String get loadingComplete => 'Chargement terminé';

  @override
  String get mLang => 'Langue maternelle';

  @override
  String get msgRemoveCourse =>
      'Si vous supprimez ce cours, toute la progression d\'apprentissage associée sera supprimée.\n\nContinuer ?';

  @override
  String get myCourses => 'Mes langues';

  @override
  String get newRecord => 'Nouveau record !';

  @override
  String get noContentYet => 'Aucun contenu disponible pour le moment.';

  @override
  String get noCourses => 'Aucun cours';

  @override
  String get noDueWords => 'Aucun mot à réviser !';

  @override
  String get dueWordsDone => 'Bravo ! Tu as terminé pour aujourd\'hui.';

  @override
  String get noLearnedWords =>
      'Aucun mot à jouer pour le moment.\nApprenez d\'abord de nouveaux mots !';

  @override
  String get noNewLang => 'Aucune nouvelle langue disponible';

  @override
  String get noUReg => 'Aucun utilisateur enregistré';

  @override
  String get noWords => 'Aucun mot disponible';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Record : $highscore $label';
  }

  @override
  String get register => 'S\'inscrire';

  @override
  String get selectDifficulty => 'Sélectionnez une difficulté :';

  @override
  String get settings => 'Paramètres';

  @override
  String get stayLoggedIn => 'Rester connecté';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Série $current  |  Record : $longest';
  }

  @override
  String get titChooseGame => 'Choisir un jeu';

  @override
  String get titPageLearning => 'Apprentissage';

  @override
  String get titPageSett => 'Paramètres';

  @override
  String get titPageStart => 'Page d\'accueil';

  @override
  String get titRemoveCourse => 'Supprimer le cours';

  @override
  String get translationLabel => 'Traduction :';

  @override
  String get uLogin => 'Connexion';

  @override
  String get uName => 'Nom d\'utilisateur';

  @override
  String get uRegistration => 'Inscription de l\'utilisateur';

  @override
  String get userDelete => 'Supprimer l\'utilisateur';

  @override
  String get welcomeMessage => 'Bienvenue dans notre application !';

  @override
  String get words10 => '10 mots';

  @override
  String get words3 => '3 mots';

  @override
  String get words5 => '5 mots';

  @override
  String get wordsPerSession => 'Mots par session';

  @override
  String get wsHint => 'Trouvez ces mots :';

  @override
  String get wsSolution => 'Afficher la solution';

  @override
  String get wsAllFound => 'Tous les mots trouvés !';

  @override
  String get wsAllCategories => 'Toutes les catégories';

  @override
  String get wsEasy => 'Facile (3 mots)';

  @override
  String get wsMedium => 'Moyen (6 mots)';

  @override
  String get wsHard => 'Difficile (9 mots)';

  @override
  String get crosswordBestTime => 'Meilleur temps';

  @override
  String get crosswordEasy => 'Facile (5 mots)';

  @override
  String get crosswordHard => 'Difficile (8 mots)';

  @override
  String get crosswordMedium => 'Moyen (12 mots)';

  @override
  String get crosswordTime => 'Temps (s)';

  @override
  String get btnProgress => 'Progression de l\'apprentissage';

  @override
  String get infProgress =>
      'Choisissez une catégorie pour voir la progression de ses mots.';

  @override
  String get catFirstVerbs => 'Premiers verbes';

  @override
  String get catGrpAlltag => 'Quotidien et besoins';

  @override
  String get catGrpMovement => 'Mouvement et séjour';

  @override
  String get catGrpLearning => 'Apprentissage et communication';

  @override
  String get catGrpWork => 'Action et travail';

  @override
  String get catGrpEnjoy => 'Plaisir et aide';

  @override
  String get catAdjectives => 'Adjectifs';

  @override
  String get catGrpSize => 'Taille';

  @override
  String get catGrpQuality => 'Qualité';

  @override
  String get catGrpState => 'État';

  @override
  String get catGrpSenses => 'Sens';

  @override
  String get catGrpFeelings => 'Sentiments';

  @override
  String get catNouns => 'Noms';

  @override
  String get catFunctions => 'Mots fonctionnels';

  @override
  String get catGrpNounPeople => 'Personnes';

  @override
  String get catGrpNounHome => 'Maison';

  @override
  String get catGrpNounFood => 'Nourriture';

  @override
  String get catGrpNounWork => 'Travail';

  @override
  String get catGrpNounLeisure => 'Loisirs';

  @override
  String get catGrpFuncNumbers => 'Nombres';

  @override
  String get catGrpFuncTime => 'Temps';

  @override
  String get catGrpFuncDays => 'Jours';

  @override
  String get catGrpFuncMonths => 'Mois';

  @override
  String get catGrpFuncSeasons => 'Saisons';

  @override
  String get catGrpFuncColors => 'Couleurs';

  @override
  String get catGrpFuncPrepositions => 'Prépositions';

  @override
  String get catGrpFuncQuestionWords => 'Mots interrogatifs';

  @override
  String get catGrpFuncPossessives => 'Possessifs';

  @override
  String get tensePast => 'Passé';

  @override
  String get tensePresent => 'Présent';

  @override
  String get tenseFuture => 'Futur';

  @override
  String get colWord => 'Mot';

  @override
  String get colLevel => 'Niveau';

  @override
  String get labPlural => 'Pluriel';

  @override
  String get labBaseForm => 'Forme de base';

  @override
  String get labNewShort => 'Nouveau';

  @override
  String get labDueShort => 'À réviser';

  @override
  String get labLearnedShort => 'Appris';

  @override
  String get msgSaveFailed =>
      'Échec de l\'enregistrement. La dernière progression n\'a pas pu être sauvegardée.';

  @override
  String get msgUserDataRecovered =>
      'Vos données utilisateur étaient endommagées et ont été restaurées à partir d\'une sauvegarde.';

  @override
  String get msgUserDataUnloadable =>
      'Vos données utilisateur n\'ont pas pu être chargées.';

  @override
  String get msgAppDataRecovered =>
      'Les données de l\'application étaient endommagées. La liste des utilisateurs a été reconstruite à partir des fichiers existants.';

  @override
  String get msgAssetsCopyFailed =>
      'Tous les dictionnaires n\'ont pas pu être copiés au démarrage. L\'application peut être incomplète.';

  @override
  String get btnHangman => 'Pendu';

  @override
  String get hangmanEasy => 'Facile — Traduction';

  @override
  String get hangmanMedium => 'Moyen — Exemple (langue maternelle)';

  @override
  String get hangmanHard => 'Difficile — Exemple (langue cible)';

  @override
  String get hangmanLives => 'Vies';

  @override
  String get hangmanWrongLetters => 'Lettres incorrectes :';

  @override
  String get hangmanRoundLost => 'Manche perdue !';

  @override
  String get hangmanRoundWon => 'Manche gagnée !';

  @override
  String get btnFillIn => 'Compléter';

  @override
  String get fillInEasy => 'Facile (25 phrases)';

  @override
  String get fillInHard => 'Difficile (100 phrases)';

  @override
  String get fillInMedium => 'Moyen (50 phrases)';

  @override
  String get fillInTime => 'Temps';

  @override
  String get fillInBestTime => 'Meilleur temps';

  @override
  String get fillInPoints => 'Points';

  @override
  String get fillInSkip => 'Passer';

  @override
  String get spanish => 'Espagnol';

  @override
  String get french => 'Français';

  @override
  String get russian => 'Russe';

  @override
  String get greek => 'Grec';

  @override
  String get italian => 'Italien';

  @override
  String get portuguese => 'Portugais';

  @override
  String get motherTongueHint =>
      'Définit la direction de traduction (mot et traduction) pour toutes les langues de cours sélectionnées.';

  @override
  String get packInstall => 'Installer';

  @override
  String get packUpdate => 'Mettre à jour';

  @override
  String get packUninstall => 'Désinstaller';

  @override
  String get packAudio => 'Audio';

  @override
  String get packInstallHint =>
      'Installez d\'abord un pack de langue pour commencer à apprendre.';

  @override
  String get packStepDownloading => 'Téléchargement des données...';

  @override
  String get packStepVerifying => 'Vérification du pack de données...';

  @override
  String get packStepExtracting => 'Installation...';

  @override
  String packInstallFailed(String reason) {
    return 'Impossible d\'installer le pack de langue : $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'Ce pack de langue nécessite la version $version de l\'application ou une version ultérieure. Veuillez mettre à jour l\'application.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'Le pack de langue téléchargé est incomplet : $expected octets attendus, mais seulement $actual reçus. Veuillez réessayer.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'Espace de stockage insuffisant : le pack de langue nécessite environ $requiredMiB MiB, mais seulement $availableMiB MiB sont disponibles. Libérez de l\'espace et réessayez.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'Impossible de désinstaller le pack de langue : $reason';
  }

  @override
  String get packUninstallTitle => 'Désinstaller le pack de langue';

  @override
  String packUninstallMsg(String language) {
    return 'Désinstaller le pack de langue pour $language ? Votre progression est conservée.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'Base de données indisponible – l\'application continue avec les fichiers JSON.';

  @override
  String get msgStorageDbShadowFailed =>
      'Les données SQLite diffèrent des données JSON. Les fichiers JSON restent inchangés.';

  @override
  String get storage => 'Stockage (données utilisateur)';

  @override
  String get storageModeJson => 'Stockage : fichiers JSON uniquement';

  @override
  String get storageModeDb => 'Stockage : SQLite';

  @override
  String get storageRevert => 'Rester sur JSON';

  @override
  String get storageHint =>
      'Au premier démarrage, vos données JSON sont reprises une seule fois. Les fichiers JSON sont conservés comme sauvegarde.';

  @override
  String get storageDbActive =>
      'Vos données se trouvent dans la base de données (SQLite).';

  @override
  String get storageUseDb => 'Réutiliser SQLite';

  @override
  String get storageRevertConfirm =>
      'Revenir aux fichiers JSON ? Les modifications à partir de maintenant ne seront enregistrées que dans les fichiers JSON ; la base de données reste inchangée.';

  @override
  String get msgAnswerCorrect => 'Correct ! Bien joué.';

  @override
  String msgAnswerCorrectMastered(int level) {
    return 'Excellent ! Mot appris (niveau $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'Malheureusement faux. La bonne réponse serait : $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Mot introuvable.';

  @override
  String get msgAnswerInternalError => 'Erreur interne.';

  @override
  String get msgAnswerNotSaved =>
      'La progression n\'a pas pu être enregistrée.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'L\'utilisateur $name existe déjà.';
  }

  @override
  String msgUserCreated(String name) {
    return 'L\'utilisateur $name a été créé avec succès.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'Les données de l\'utilisateur $name sont endommagées et n\'ont pas pu être lues.';
  }

  @override
  String get msgUserInvalidName =>
      'L\'utilisateur n\'a pas pu être créé (nom invalide).';

  @override
  String get msgUserCreateStorageFailed =>
      'L\'utilisateur n\'a pas pu être créé (erreur de stockage).';

  @override
  String get msgUserLoginStateFailed =>
      'L\'utilisateur a été créé, mais la connexion n\'a pas pu être enregistrée.';

  @override
  String get msgUserDeleteFailed =>
      'L\'utilisateur n\'a pas pu être supprimé (échec de l\'enregistrement).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'L\'utilisateur a été supprimé, mais le fichier utilisateur n\'a pas pu être effacé.';

  @override
  String get msgStorageTakeoverFailed =>
      'Le transfert vers la base de données a échoué.';

  @override
  String get msgUserNotRegistered => 'L\'utilisateur n\'est pas enregistré.';

  @override
  String btnExam(String level) {
    return 'Examen $level';
  }

  @override
  String get titPageExam => 'Examen';

  @override
  String get infExam =>
      'L\'examen regroupe des exercices de compréhension écrite, de grammaire et de vocabulaire de ton cours. Il fonctionne hors ligne et sans limite de temps.';

  @override
  String get examIntroText =>
      'C\'est le moment : l\'examen évalue ta compréhension écrite, ta grammaire et ton vocabulaire – comme un examen officiel A1, avec quelques exercices en plus.';

  @override
  String examIntroFacts(int percent) {
    return '3 parties · 30 exercices · pas de limite de temps · $percent % pour réussir';
  }

  @override
  String get examStart => 'Commencer l\'examen';

  @override
  String get examCancel => 'Annuler';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total en vert';
  }

  @override
  String get examTestStartTitle => 'Test';

  @override
  String get examTestStartQuestion =>
      'L\'examen n\'est pas encore débloqué (tous les mots ne sont pas en vert). Le lancer quand même comme test ?';

  @override
  String get examPreparing => 'Préparation de l\'examen …';

  @override
  String get examNoData =>
      'Aucun exercice d\'examen n\'est disponible pour ce cours.';

  @override
  String get examPartReading => 'Compréhension écrite';

  @override
  String get examPartGrammar => 'Grammaire';

  @override
  String get examPartVocabulary => 'Vocabulaire';

  @override
  String examCounter(int current, int total) {
    return 'Exercice $current sur $total';
  }

  @override
  String examTranslate(String word) {
    return 'Traduis : « $word »';
  }

  @override
  String get examNext => 'Suivant';

  @override
  String get examEvaluate => 'Évaluer';

  @override
  String get examResultTitle => 'Résultat';

  @override
  String examScore(int points, int total, int percent) {
    return '$points sur $total points ($percent %)';
  }

  @override
  String get examPassed => 'Réussi';

  @override
  String get examFailed => 'Non réussi';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part : $points sur $total';
  }

  @override
  String get examWrongTitle => 'Ces exercices étaient faux :';

  @override
  String examSolution(String solution) {
    return 'Correct : $solution';
  }

  @override
  String get examAllCorrect => 'Tous les exercices sont corrects.';

  @override
  String get examRetry => 'Recommencer';

  @override
  String get examDone => 'Terminer';

  @override
  String get examAnswerHint => 'Saisis la réponse';
}
