// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get btnReadings => 'Textos de leitura';

  @override
  String get titPageReadings => 'Textos de leitura';

  @override
  String get readingNoContent =>
      'Nenhum texto de leitura disponível. Verifica se o pacote de idioma está instalado e atualizado.';

  @override
  String get infReadings =>
      'Lê textos curtos do dia a dia e responde às perguntas de compreensão. Cada resposta é verificada de imediato. Os textos estão disponíveis offline.';

  @override
  String get readingCorrect => 'Correto';

  @override
  String readingWrongAnswer(String answer) {
    return 'Não está correto – a resposta correta é: $answer';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total corretas';
  }

  @override
  String get btnDialogues => 'Diálogos';

  @override
  String get titPageDialogues => 'Diálogos';

  @override
  String get dialogueNoContent =>
      'Nenhum diálogo disponível. Verifica se o pacote de idioma está instalado e atualizado.';

  @override
  String get infDialogues =>
      'Ouve conversas do dia a dia e acompanha a leitura. Toca no ícone do altifalante para reproduzir uma intervenção. Os diálogos estão disponíveis offline.';

  @override
  String get btnHome => 'Ecrã inicial';

  @override
  String get allDueDone => 'Todas as palavras pendentes concluídas!';

  @override
  String get back => 'Voltar';

  @override
  String get baseTitle => 'Nova App';

  @override
  String get btnAddUser => '+ Novo utilizador';

  @override
  String get btnChangeUser => 'Mudar de utilizador';

  @override
  String get btnCheck => 'Verificar';

  @override
  String get btnContinue => 'Continuar';

  @override
  String get btnCrossword => 'Palavras cruzadas';

  @override
  String get btnDeleteUser => 'Eliminar utilizador';

  @override
  String get btnEndSession => 'Terminar sessão';

  @override
  String get btnGame => 'Jogo';

  @override
  String get btnGrammar => 'Gramática';

  @override
  String get btnLearn => 'Aprender';

  @override
  String get btnNewWords => 'Palavras novas';

  @override
  String get btnNext => 'Próxima palavra';

  @override
  String get btnNextWord => 'Próxima palavra';

  @override
  String get btnPrev => 'Ant.';

  @override
  String get btnRead => 'Lido';

  @override
  String get btnReview => 'Rever';

  @override
  String get btnTurbo => 'Turbo';

  @override
  String get btnWordSearch => 'Sopa de letras';

  @override
  String get catDueWords => 'Palavras pendentes';

  @override
  String get catInProgressWords => 'Em curso';

  @override
  String get catVerbs => 'Verbos';

  @override
  String get catLearnedWords => 'Palavras aprendidas';

  @override
  String get catMoreVerbs => 'Mais verbos';

  @override
  String get catNewLang => 'Descobrir novos idiomas';

  @override
  String get catNewWords => 'Palavras novas';

  @override
  String get catReadWords => 'Palavras lidas';

  @override
  String get catSelect => 'Selecione uma categoria';

  @override
  String get catSelectSubcategory => 'Selecione uma subcategoria';

  @override
  String get chancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get difficultyEasy => 'Fácil (20s / +3s)';

  @override
  String get difficultyEasyShort => 'Fácil';

  @override
  String get difficultyHard => 'Difícil (10s / +1s)';

  @override
  String get difficultyHardShort => 'Difícil';

  @override
  String get difficultyMedium => 'Médio (15s / +2s)';

  @override
  String get difficultyMediumShort => 'Médio';

  @override
  String get english => 'Inglês';

  @override
  String get examplesTitle => 'Exemplos:';

  @override
  String get exit => 'Sair';

  @override
  String get feedbackCorrect => 'Correto!';

  @override
  String get feedbackCorrectWouldBe => 'O correto seria:';

  @override
  String get feedbackWrong => 'Errado!';

  @override
  String get free => 'Grátis';

  @override
  String get grammarContrast => 'Contraste';

  @override
  String get grammarExamFocus => 'Dica de exame';

  @override
  String get grammarExamples => 'Exemplos';

  @override
  String get grammarExplanation => 'Explicação';

  @override
  String get grammarNoTopics => 'Nenhum tópico de gramática disponível.';

  @override
  String get grammarPitfall => 'Erro comum';

  @override
  String get grammarQuickCheck => 'Verificação rápida';

  @override
  String get grammarSolution => 'Solução';

  @override
  String get infGrammar =>
      'Escolha um tópico de gramática para ler a explicação na sua língua materna.';

  @override
  String get titPageGrammar => 'Gramática';

  @override
  String get gameBack => 'Voltar';

  @override
  String get gameLives => 'Vidas';

  @override
  String get gameOver => 'Fim do jogo!';

  @override
  String get gameRecordPrefix => 'R: ';

  @override
  String get gameRestart => 'Reiniciar';

  @override
  String get gameScore => 'Pts';

  @override
  String get gameTime => 'Tempo';

  @override
  String get german => 'Alemão';

  @override
  String get infDeleteUser => 'Introduza o nome de utilizador a eliminar.';

  @override
  String get infLearning =>
      'Escolha aqui o grupo de palavras que quer aprender.';

  @override
  String get infSettings =>
      'Aqui pode fazer várias configurações básicas da app, como o idioma, etc.';

  @override
  String get infStart =>
      'Está na página inicial. A partir daqui, pode começar a explorar toda a app.';

  @override
  String get infUserReg => 'Por favor, introduza \num nome de utilizador.';

  @override
  String get infUsername => 'Introduza pelo menos 1 caráter.';

  @override
  String get infWord =>
      'Leia a palavra e a tradução e depois clique em \"Lido\".';

  @override
  String get information => 'Informação';

  @override
  String get inputHint => 'Leia a palavra e clique em \"Lido\"';

  @override
  String get inputHintDue => 'Escreva a tradução';

  @override
  String labLevel(int level) {
    return 'Nível: $level';
  }

  @override
  String get languages => 'Idiomas';

  @override
  String get limitReached => 'Limite diário atingido!';

  @override
  String get loading => 'A carregar';

  @override
  String get loadingComplete => 'Carregamento concluído';

  @override
  String get mLang => 'Língua materna';

  @override
  String get msgRemoveCourse =>
      'Se remover este curso, todo o progresso de aprendizagem associado será eliminado.\n\nContinuar?';

  @override
  String get myCourses => 'Os meus idiomas';

  @override
  String get newRecord => 'Novo recorde!';

  @override
  String get noContentYet => 'Ainda não há conteúdo disponível.';

  @override
  String get noCourses => 'Sem cursos';

  @override
  String get noDueWords => 'Sem palavras pendentes!';

  @override
  String get dueWordsDone => 'Ótimo! Você conseguiu por hoje.';

  @override
  String get noLearnedWords =>
      'Ainda não há palavras para jogar.\nAprenda primeiro palavras novas!';

  @override
  String get noNewLang => 'Nenhum idioma novo disponível';

  @override
  String get noUReg => 'Nenhum utilizador registado';

  @override
  String get noWords => 'Nenhuma palavra disponível';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Recorde: $highscore $label';
  }

  @override
  String get register => 'Registar';

  @override
  String get selectDifficulty => 'Selecione uma dificuldade:';

  @override
  String get settings => 'Definições';

  @override
  String get stayLoggedIn => 'Manter sessão iniciada';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Sequência $current  |  Recorde: $longest';
  }

  @override
  String get titChooseGame => 'Escolher jogo';

  @override
  String get titPageLearning => 'Aprendizagem';

  @override
  String get titPageSett => 'Definições';

  @override
  String get titPageStart => 'Página inicial';

  @override
  String get titRemoveCourse => 'Remover curso';

  @override
  String get translationLabel => 'Tradução:';

  @override
  String get uLogin => 'Iniciar sessão';

  @override
  String get uName => 'Nome de utilizador';

  @override
  String get uRegistration => 'Registo de utilizador';

  @override
  String get userDelete => 'Eliminar utilizador';

  @override
  String get welcomeMessage => 'Bem-vindo à nossa app!';

  @override
  String get words10 => '10 palavras';

  @override
  String get words3 => '3 palavras';

  @override
  String get words5 => '5 palavras';

  @override
  String get wordsPerSession => 'Palavras por sessão';

  @override
  String get wsHint => 'Encontre estas palavras:';

  @override
  String get wsSolution => 'Mostrar solução';

  @override
  String get wsAllFound => 'Todas as palavras encontradas!';

  @override
  String get wsAllCategories => 'Todas as categorias';

  @override
  String get wsEasy => 'Fácil (3 palavras)';

  @override
  String get wsMedium => 'Médio (6 palavras)';

  @override
  String get wsHard => 'Difícil (9 palavras)';

  @override
  String get crosswordBestTime => 'Melhor tempo';

  @override
  String get crosswordEasy => 'Fácil (5 palavras)';

  @override
  String get crosswordHard => 'Difícil (8 palavras)';

  @override
  String get crosswordMedium => 'Médio (12 palavras)';

  @override
  String get crosswordTime => 'Tempo (s)';

  @override
  String get btnProgress => 'Progresso de aprendizagem';

  @override
  String get infProgress =>
      'Escolha uma categoria para ver o progresso das suas palavras.';

  @override
  String get catFirstVerbs => 'Primeiros verbos';

  @override
  String get catGrpAlltag => 'Dia a dia & necessidades';

  @override
  String get catGrpMovement => 'Movimento & permanência';

  @override
  String get catGrpLearning => 'Aprendizagem & comunicação';

  @override
  String get catGrpWork => 'Ação & trabalho';

  @override
  String get catGrpEnjoy => 'Prazer & ajuda';

  @override
  String get catAdjectives => 'Adjetivos';

  @override
  String get catGrpSize => 'Tamanho';

  @override
  String get catGrpQuality => 'Qualidade';

  @override
  String get catGrpState => 'Estado';

  @override
  String get catGrpSenses => 'Sentidos';

  @override
  String get catGrpFeelings => 'Sentimentos';

  @override
  String get catNouns => 'Substantivos';

  @override
  String get catFunctions => 'Palavras funcionais';

  @override
  String get catGrpNounPeople => 'Pessoas';

  @override
  String get catGrpNounHome => 'Casa';

  @override
  String get catGrpNounFood => 'Comida';

  @override
  String get catGrpNounWork => 'Trabalho';

  @override
  String get catGrpNounLeisure => 'Lazer';

  @override
  String get catGrpFuncNumbers => 'Números';

  @override
  String get catGrpFuncTime => 'Tempo';

  @override
  String get catGrpFuncDays => 'Dias';

  @override
  String get catGrpFuncMonths => 'Meses';

  @override
  String get catGrpFuncSeasons => 'Estações';

  @override
  String get catGrpFuncColors => 'Cores';

  @override
  String get catGrpFuncPrepositions => 'Preposições';

  @override
  String get catGrpFuncQuestionWords => 'Palavras interrogativas';

  @override
  String get catGrpFuncPossessives => 'Possessivos';

  @override
  String get tensePast => 'Passado';

  @override
  String get tensePresent => 'Presente';

  @override
  String get tenseFuture => 'Futuro';

  @override
  String get colWord => 'Palavra';

  @override
  String get colLevel => 'Nível';

  @override
  String get labPlural => 'Plural';

  @override
  String get labBaseForm => 'Forma base';

  @override
  String get labNewShort => 'Nova';

  @override
  String get labDueShort => 'Pendente';

  @override
  String get labLearnedShort => 'Aprendida';

  @override
  String get msgSaveFailed =>
      'Falha ao guardar. O último progresso não pôde ser guardado.';

  @override
  String get msgUserDataRecovered =>
      'Os seus dados de utilizador estavam danificados e foram restaurados a partir de uma cópia de segurança.';

  @override
  String get msgUserDataUnloadable =>
      'Não foi possível carregar os seus dados de utilizador.';

  @override
  String get msgAppDataRecovered =>
      'Os dados da app estavam danificados. A lista de utilizadores foi reconstruída a partir dos ficheiros existentes.';

  @override
  String get msgAssetsCopyFailed =>
      'Não foi possível copiar todos os dicionários no arranque. A aplicação pode estar incompleta.';

  @override
  String get btnHangman => 'Forca';

  @override
  String get hangmanEasy => 'Fácil — Tradução';

  @override
  String get hangmanMedium => 'Médio — Exemplo (língua materna)';

  @override
  String get hangmanHard => 'Difícil — Exemplo (língua de destino)';

  @override
  String get hangmanLives => 'Vidas';

  @override
  String get hangmanWrongLetters => 'Letras erradas:';

  @override
  String get hangmanRoundLost => 'Ronda perdida!';

  @override
  String get hangmanRoundWon => 'Ronda ganha!';

  @override
  String get btnFillIn => 'Preencher';

  @override
  String get fillInEasy => 'Fácil (25 frases)';

  @override
  String get fillInHard => 'Difícil (100 frases)';

  @override
  String get fillInMedium => 'Médio (50 frases)';

  @override
  String get fillInTime => 'Tempo';

  @override
  String get fillInBestTime => 'Melhor tempo';

  @override
  String get fillInPoints => 'Pontos';

  @override
  String get fillInSkip => 'Saltar';

  @override
  String get spanish => 'Espanhol';

  @override
  String get french => 'Francês';

  @override
  String get russian => 'Russo';

  @override
  String get greek => 'Grego';

  @override
  String get italian => 'Italiano';

  @override
  String get portuguese => 'Português';

  @override
  String get motherTongueHint =>
      'Define a direção da tradução (palavra e tradução) para todos os idiomas de curso selecionados.';

  @override
  String get packInstall => 'Instalar';

  @override
  String get packUpdate => 'Atualizar';

  @override
  String get packUninstall => 'Desinstalar';

  @override
  String get packAudio => 'Áudio';

  @override
  String get packInstallHint =>
      'Instale primeiro um pacote de idiomas para começar a aprender.';

  @override
  String get packStepDownloading => 'A descarregar dados...';

  @override
  String get packStepVerifying => 'A verificar o pacote de dados...';

  @override
  String get packStepExtracting => 'A instalar...';

  @override
  String packInstallFailed(String reason) {
    return 'Não foi possível instalar o pacote de idiomas: $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'Este pacote de idiomas requer a versão $version da app ou superior. Atualize a app.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'O pacote de idiomas transferido está incompleto: esperavam-se $expected bytes, mas foram recebidos apenas $actual. Tente novamente.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'Espaço de armazenamento insuficiente: o pacote de idiomas precisa de cerca de $requiredMiB MiB, mas só há $availableMiB MiB disponíveis. Liberte espaço e tente novamente.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'Não foi possível desinstalar o pacote de idiomas: $reason';
  }

  @override
  String get packUninstallTitle => 'Desinstalar pacote de idiomas';

  @override
  String packUninstallMsg(String language) {
    return 'Desinstalar o pacote de idiomas de $language? O seu progresso de aprendizagem será mantido.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'Base de dados indisponível – a aplicação continua com os ficheiros JSON.';

  @override
  String get msgStorageDbShadowFailed =>
      'Os dados SQLite diferem dos dados JSON. Os ficheiros JSON permanecem inalterados.';

  @override
  String get storage => 'Armazenamento (dados do utilizador)';

  @override
  String get storageModeJson => 'Armazenamento: apenas ficheiros JSON';

  @override
  String get storageModeDb => 'Armazenamento: SQLite';

  @override
  String get storageRevert => 'Manter JSON';

  @override
  String get storageHint =>
      'No primeiro arranque os teus dados JSON são importados uma vez. Os ficheiros JSON ficam como cópia de segurança.';

  @override
  String get storageDbActive =>
      'Os teus dados estão na base de dados (SQLite).';

  @override
  String get storageUseDb => 'Voltar a usar SQLite';

  @override
  String get storageRevertConfirm =>
      'Voltar aos ficheiros JSON? As alterações a partir de agora são guardadas apenas nos ficheiros JSON; a base de dados permanece como está.';

  @override
  String get msgAnswerCorrect => 'Correto! Muito bem.';

  @override
  String msgAnswerCorrectMastered(int level) {
    return 'Excelente! Palavra aprendida (nível $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'Infelizmente errado. A resposta correta seria: $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Palavra não encontrada.';

  @override
  String get msgAnswerInternalError => 'Erro interno.';

  @override
  String get msgAnswerNotSaved => 'Não foi possível guardar o progresso.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'O utilizador $name já existe.';
  }

  @override
  String msgUserCreated(String name) {
    return 'O utilizador $name foi criado com sucesso.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'Os dados do utilizador $name estão danificados e não foi possível lê-los.';
  }

  @override
  String get msgUserInvalidName =>
      'Não foi possível criar o utilizador (nome inválido).';

  @override
  String get msgUserCreateStorageFailed =>
      'Não foi possível criar o utilizador (erro de armazenamento).';

  @override
  String get msgUserLoginStateFailed =>
      'O utilizador foi criado, mas o início de sessão não foi guardado.';

  @override
  String get msgUserDeleteFailed =>
      'Não foi possível eliminar o utilizador (falha ao guardar).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'O utilizador foi removido, mas o ficheiro do utilizador não foi eliminado.';

  @override
  String get msgStorageTakeoverFailed =>
      'A transferência para a base de dados falhou.';

  @override
  String get msgUserNotRegistered => 'O utilizador não está registado.';

  @override
  String btnExam(String level) {
    return 'Exame $level';
  }

  @override
  String get titPageExam => 'Exame';

  @override
  String get infExam =>
      'O exame reúne tarefas de compreensão de leitura, gramática e vocabulário do teu curso. Funciona offline e sem limite de tempo.';

  @override
  String get examIntroText =>
      'É agora: o exame avalia a compreensão de leitura, a gramática e o vocabulário – semelhante a um exame oficial A1, com algumas tarefas extra.';

  @override
  String examIntroFacts(int percent) {
    return '3 partes · 30 tarefas · sem limite de tempo · $percent % para passar';
  }

  @override
  String get examStart => 'Começar o exame';

  @override
  String get examCancel => 'Cancelar';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total verdes';
  }

  @override
  String get examTestStartTitle => 'Teste';

  @override
  String get examTestStartQuestion =>
      'O exame ainda não está desbloqueado (nem todas as palavras estão verdes). Começar mesmo assim como teste?';

  @override
  String get examPreparing => 'A preparar o exame …';

  @override
  String get examNoData => 'Ainda não há tarefas de exame para este curso.';

  @override
  String get examPartReading => 'Compreensão de leitura';

  @override
  String get examPartGrammar => 'Gramática';

  @override
  String get examPartVocabulary => 'Vocabulário';

  @override
  String examCounter(int current, int total) {
    return 'Tarefa $current de $total';
  }

  @override
  String examTranslate(String word) {
    return 'Traduz: «$word»';
  }

  @override
  String get examNext => 'Seguinte';

  @override
  String get examEvaluate => 'Avaliar';

  @override
  String get examResultTitle => 'Resultado';

  @override
  String examScore(int points, int total, int percent) {
    return '$points de $total pontos ($percent %)';
  }

  @override
  String get examPassed => 'Aprovado';

  @override
  String get examFailed => 'Não aprovado';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part: $points de $total';
  }

  @override
  String get examWrongTitle => 'Estas tarefas estavam erradas:';

  @override
  String examSolution(String solution) {
    return 'Correto: $solution';
  }

  @override
  String get examAllCorrect => 'Todas as tarefas corretas.';

  @override
  String get examRetry => 'Repetir';

  @override
  String get examDone => 'Concluir';

  @override
  String get examAnswerHint => 'Introduz a resposta';
}
