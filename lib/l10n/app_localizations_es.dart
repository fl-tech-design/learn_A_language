// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get btnReadings => 'Textos de lectura';

  @override
  String get titPageReadings => 'Textos de lectura';

  @override
  String get readingNoContent =>
      'No hay textos de lectura disponibles. Comprueba si el paquete de idioma está instalado y actualizado.';

  @override
  String get infReadings =>
      'Lee textos cotidianos breves y responde a las preguntas de comprensión. Cada respuesta se comprueba al instante. Los textos están disponibles sin conexión.';

  @override
  String get readingCorrect => 'Correcto';

  @override
  String readingWrongAnswer(String answer) {
    return 'No es correcto: la respuesta correcta es «$answer»';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total correctas';
  }

  @override
  String get btnDialogues => 'Diálogos';

  @override
  String get titPageDialogues => 'Diálogos';

  @override
  String get dialogueNoContent =>
      'No hay diálogos disponibles. Comprueba si el paquete de idioma está instalado y actualizado.';

  @override
  String get infDialogues =>
      'Escucha conversaciones cotidianas y lee al mismo tiempo. Toca el icono del altavoz para reproducir una intervención. Los diálogos están disponibles sin conexión.';

  @override
  String get btnHome => 'Pantalla de inicio';

  @override
  String get allDueDone => '¡Todas las palabras pendientes completadas!';

  @override
  String get back => 'Atrás';

  @override
  String get baseTitle => 'Nueva App';

  @override
  String get btnAddUser => '+ Nuevo usuario';

  @override
  String get btnChangeUser => 'Cambiar usuario';

  @override
  String get btnCheck => 'Comprobar';

  @override
  String get btnContinue => 'Continuar';

  @override
  String get btnCrossword => 'Crucigrama';

  @override
  String get btnDeleteUser => 'Eliminar usuario';

  @override
  String get btnEndSession => 'Finalizar sesión';

  @override
  String get btnGame => 'Juego';

  @override
  String get btnGrammar => 'Gramática';

  @override
  String get btnLearn => 'Aprender';

  @override
  String get btnNewWords => 'Nuevas palabras';

  @override
  String get btnNext => 'Siguiente palabra';

  @override
  String get btnNextWord => 'Siguiente palabra';

  @override
  String get btnPrev => 'Ant.';

  @override
  String get btnRead => 'Leído';

  @override
  String get btnReview => 'Repasar';

  @override
  String get btnTurbo => 'Turbo';

  @override
  String get btnWordSearch => 'Sopa de letras';

  @override
  String get catDueWords => 'Palabras pendientes';

  @override
  String get catInProgressWords => 'En curso';

  @override
  String get catVerbs => 'Verbos';

  @override
  String get catLearnedWords => 'Palabras aprendidas';

  @override
  String get catMoreVerbs => 'Más verbos';

  @override
  String get catNewLang => 'Descubrir nuevos idiomas';

  @override
  String get catNewWords => 'Nuevas palabras';

  @override
  String get catReadWords => 'Palabras leídas';

  @override
  String get catSelect => 'Seleccionar una categoría';

  @override
  String get catSelectSubcategory => 'Seleccionar una subcategoría';

  @override
  String get chancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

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
  String get difficultyMedium => 'Medio (15s / +2s)';

  @override
  String get difficultyMediumShort => 'Medio';

  @override
  String get english => 'Inglés';

  @override
  String get examplesTitle => 'Ejemplos:';

  @override
  String get exit => 'Salir';

  @override
  String get feedbackCorrect => '¡Correcto!';

  @override
  String get feedbackCorrectWouldBe => 'Lo correcto sería:';

  @override
  String get feedbackWrong => '¡Incorrecto!';

  @override
  String get free => 'Gratis';

  @override
  String get grammarContrast => 'Contraste';

  @override
  String get grammarExamFocus => 'Consejo de examen';

  @override
  String get grammarExamples => 'Ejemplos';

  @override
  String get grammarExplanation => 'Explicación';

  @override
  String get grammarNoTopics => 'No hay temas de gramática disponibles.';

  @override
  String get grammarPitfall => 'Error común';

  @override
  String get grammarQuickCheck => 'Comprobación rápida';

  @override
  String get grammarSolution => 'Solución';

  @override
  String get infGrammar =>
      'Elige un tema de gramática para leer su explicación en tu lengua materna.';

  @override
  String get titPageGrammar => 'Gramática';

  @override
  String get gameBack => 'Atrás';

  @override
  String get gameLives => 'Vidas';

  @override
  String get gameOver => '¡Fin del juego!';

  @override
  String get gameRecordPrefix => 'R: ';

  @override
  String get gameRestart => 'Reiniciar';

  @override
  String get gameScore => 'Pts';

  @override
  String get gameTime => 'Tiempo';

  @override
  String get german => 'Alemán';

  @override
  String get infDeleteUser => 'Introduce el nombre de usuario a eliminar.';

  @override
  String get infLearning =>
      'Elige aquí qué grupo de palabras quieres aprender.';

  @override
  String get infSettings =>
      'Aquí puedes hacer varios ajustes básicos de la app, como el idioma, etc.';

  @override
  String get infStart =>
      'Estás en la página de inicio. Desde aquí puedes empezar a explorar toda la app.';

  @override
  String get infUserReg => 'Por favor, introduce \nun nombre de usuario.';

  @override
  String get infUsername => 'Introduce al menos 1 carácter.';

  @override
  String get infWord =>
      'Lee la palabra y la traducción, luego haz clic en \"Leído\".';

  @override
  String get information => 'Información';

  @override
  String get inputHint => 'Lee la palabra y haz clic en \"Leído\"';

  @override
  String get inputHintDue => 'Escribe la traducción';

  @override
  String labLevel(int level) {
    return 'Nivel: $level';
  }

  @override
  String get languages => 'Idiomas';

  @override
  String get limitReached => '¡Límite diario alcanzado!';

  @override
  String get loading => 'Cargando';

  @override
  String get loadingComplete => 'Carga completada';

  @override
  String get mLang => 'Lengua materna';

  @override
  String get msgRemoveCourse =>
      'Si eliminas este curso, se borrará todo el progreso de aprendizaje relacionado.\n\n¿Continuar?';

  @override
  String get myCourses => 'Mis idiomas';

  @override
  String get newRecord => '¡Nuevo récord!';

  @override
  String get noContentYet => 'Aún no hay contenido disponible.';

  @override
  String get noCourses => 'Sin cursos';

  @override
  String get noDueWords => '¡No hay palabras pendientes!';

  @override
  String get dueWordsDone => '¡Genial! Lo lograste por hoy.';

  @override
  String get noLearnedWords =>
      'Aún no hay palabras para jugar.\n¡Aprende nuevas palabras primero!';

  @override
  String get noNewLang => 'No hay nuevos idiomas disponibles';

  @override
  String get noUReg => 'Ningún usuario registrado';

  @override
  String get noWords => 'No hay palabras disponibles';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Récord: $highscore $label';
  }

  @override
  String get register => 'Registrarse';

  @override
  String get selectDifficulty => 'Selecciona una dificultad:';

  @override
  String get settings => 'Ajustes';

  @override
  String get stayLoggedIn => 'Mantener sesión iniciada';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Racha $current  |  Récord: $longest';
  }

  @override
  String get titChooseGame => 'Elegir juego';

  @override
  String get titPageLearning => 'Aprendizaje';

  @override
  String get titPageSett => 'Ajustes';

  @override
  String get titPageStart => 'Página de inicio';

  @override
  String get titRemoveCourse => 'Eliminar curso';

  @override
  String get translationLabel => 'Traducción:';

  @override
  String get uLogin => 'Iniciar sesión';

  @override
  String get uName => 'Nombre de usuario';

  @override
  String get uRegistration => 'Registro de usuario';

  @override
  String get userDelete => 'Eliminar usuario';

  @override
  String get welcomeMessage => '¡Bienvenido a nuestra app!';

  @override
  String get words10 => '10 palabras';

  @override
  String get words3 => '3 palabras';

  @override
  String get words5 => '5 palabras';

  @override
  String get wordsPerSession => 'Palabras por sesión';

  @override
  String get wsHint => 'Encuentra estas palabras:';

  @override
  String get wsSolution => 'Mostrar solución';

  @override
  String get wsAllFound => '¡Todas las palabras encontradas!';

  @override
  String get wsAllCategories => 'Todas las categorías';

  @override
  String get wsEasy => 'Fácil (3 palabras)';

  @override
  String get wsMedium => 'Medio (6 palabras)';

  @override
  String get wsHard => 'Difícil (9 palabras)';

  @override
  String get crosswordBestTime => 'Mejor tiempo';

  @override
  String get crosswordEasy => 'Fácil (5 palabras)';

  @override
  String get crosswordHard => 'Difícil (8 palabras)';

  @override
  String get crosswordMedium => 'Medio (12 palabras)';

  @override
  String get crosswordTime => 'Tiempo (s)';

  @override
  String get btnProgress => 'Progreso de aprendizaje';

  @override
  String get infProgress =>
      'Elige una categoría para ver el progreso de sus palabras.';

  @override
  String get catFirstVerbs => 'Primeros verbos';

  @override
  String get catGrpAlltag => 'Vida diaria y necesidades';

  @override
  String get catGrpMovement => 'Movimiento y estancia';

  @override
  String get catGrpLearning => 'Aprendizaje y comunicación';

  @override
  String get catGrpWork => 'Acción y trabajo';

  @override
  String get catGrpEnjoy => 'Disfrute y ayuda';

  @override
  String get catAdjectives => 'Adjetivos';

  @override
  String get catGrpSize => 'Tamaño';

  @override
  String get catGrpQuality => 'Calidad';

  @override
  String get catGrpState => 'Estado';

  @override
  String get catGrpSenses => 'Sentidos';

  @override
  String get catGrpFeelings => 'Sentimientos';

  @override
  String get catNouns => 'Sustantivos';

  @override
  String get catFunctions => 'Palabras funcionales';

  @override
  String get catGrpNounPeople => 'Personas';

  @override
  String get catGrpNounHome => 'Hogar';

  @override
  String get catGrpNounFood => 'Comida';

  @override
  String get catGrpNounWork => 'Trabajo';

  @override
  String get catGrpNounLeisure => 'Ocio';

  @override
  String get catGrpFuncNumbers => 'Números';

  @override
  String get catGrpFuncTime => 'Tiempo';

  @override
  String get catGrpFuncDays => 'Días';

  @override
  String get catGrpFuncMonths => 'Meses';

  @override
  String get catGrpFuncSeasons => 'Estaciones';

  @override
  String get catGrpFuncColors => 'Colores';

  @override
  String get catGrpFuncPrepositions => 'Preposiciones';

  @override
  String get catGrpFuncQuestionWords => 'Palabras interrogativas';

  @override
  String get catGrpFuncPossessives => 'Posesivos';

  @override
  String get tensePast => 'Pasado';

  @override
  String get tensePresent => 'Presente';

  @override
  String get tenseFuture => 'Futuro';

  @override
  String get colWord => 'Palabra';

  @override
  String get colLevel => 'Nivel';

  @override
  String get labPlural => 'Plural';

  @override
  String get labBaseForm => 'Forma base';

  @override
  String get labNewShort => 'Nuevo';

  @override
  String get labDueShort => 'Pendiente';

  @override
  String get labLearnedShort => 'Aprendido';

  @override
  String get msgSaveFailed =>
      'Error al guardar. No se pudo guardar el último progreso.';

  @override
  String get msgUserDataRecovered =>
      'Tus datos de usuario estaban dañados y se han restaurado desde una copia de seguridad.';

  @override
  String get msgUserDataUnloadable =>
      'No se pudieron cargar tus datos de usuario.';

  @override
  String get msgAppDataRecovered =>
      'Los datos de la app estaban dañados. La lista de usuarios se reconstruyó a partir de los archivos existentes.';

  @override
  String get msgAssetsCopyFailed =>
      'No se pudieron copiar todos los diccionarios al iniciar. La aplicación puede estar incompleta.';

  @override
  String get btnHangman => 'Ahorcado';

  @override
  String get hangmanEasy => 'Fácil — Traducción';

  @override
  String get hangmanMedium => 'Medio — Ejemplo (lengua materna)';

  @override
  String get hangmanHard => 'Difícil — Ejemplo (idioma objetivo)';

  @override
  String get hangmanLives => 'Vidas';

  @override
  String get hangmanWrongLetters => 'Letras incorrectas:';

  @override
  String get hangmanRoundLost => '¡Ronda perdida!';

  @override
  String get hangmanRoundWon => '¡Ronda ganada!';

  @override
  String get btnFillIn => 'Completar';

  @override
  String get fillInEasy => 'Fácil (25 frases)';

  @override
  String get fillInHard => 'Difícil (100 frases)';

  @override
  String get fillInMedium => 'Medio (50 frases)';

  @override
  String get fillInTime => 'Tiempo';

  @override
  String get fillInBestTime => 'Mejor tiempo';

  @override
  String get fillInPoints => 'Puntos';

  @override
  String get fillInSkip => 'Omitir';

  @override
  String get spanish => 'Español';

  @override
  String get french => 'Francés';

  @override
  String get russian => 'Ruso';

  @override
  String get greek => 'Griego';

  @override
  String get italian => 'Italiano';

  @override
  String get portuguese => 'Portugués';

  @override
  String get motherTongueHint =>
      'Establece la dirección de traducción (palabra y traducción) para todos los idiomas de curso seleccionados.';

  @override
  String get packInstall => 'Instalar';

  @override
  String get packUpdate => 'Actualizar';

  @override
  String get packUninstall => 'Desinstalar';

  @override
  String get packAudio => 'Audio';

  @override
  String get packInstallHint =>
      'Instala primero un paquete de idiomas para empezar a aprender.';

  @override
  String get packStepDownloading => 'Descargando datos...';

  @override
  String get packStepVerifying => 'Verificando el paquete de datos...';

  @override
  String get packStepExtracting => 'Instalando...';

  @override
  String packInstallFailed(String reason) {
    return 'No se pudo instalar el paquete de idiomas: $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'Este paquete de idiomas requiere la versión $version de la aplicación o superior. Por favor, actualiza la aplicación.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'El paquete de idiomas descargado está incompleto: se esperaban $expected bytes, pero solo se recibieron $actual. Inténtalo de nuevo.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'No hay suficiente espacio de almacenamiento: el paquete de idiomas necesita unos $requiredMiB MiB, pero solo hay $availableMiB MiB disponibles. Libera espacio e inténtalo de nuevo.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'No se pudo desinstalar el paquete de idiomas: $reason';
  }

  @override
  String get packUninstallTitle => 'Desinstalar paquete de idiomas';

  @override
  String packUninstallMsg(String language) {
    return '¿Desinstalar el paquete de idiomas de $language? Tu progreso se conserva.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'Base de datos no disponible: la aplicación sigue usando los archivos JSON.';

  @override
  String get msgStorageDbShadowFailed =>
      'Los datos SQLite difieren de los datos JSON. Los archivos JSON no han cambiado.';

  @override
  String get storage => 'Almacenamiento (datos de usuario)';

  @override
  String get storageModeJson => 'Almacenamiento: solo archivos JSON';

  @override
  String get storageModeDb => 'Almacenamiento: SQLite';

  @override
  String get storageRevert => 'Seguir con JSON';

  @override
  String get storageHint =>
      'En el primer inicio tus datos JSON se importan una vez. Los archivos JSON se conservan como copia de seguridad.';

  @override
  String get storageDbActive => 'Tus datos están en la base de datos (SQLite).';

  @override
  String get storageUseDb => 'Volver a usar SQLite';

  @override
  String get storageRevertConfirm =>
      '¿Volver a los archivos JSON? Los cambios desde ahora solo se guardan en los archivos JSON; la base de datos queda como está.';

  @override
  String get msgAnswerCorrect => '¡Correcto! ¡Bien hecho!';

  @override
  String msgAnswerCorrectMastered(int level) {
    return '¡Excelente! Palabra aprendida (nivel $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'Por desgracia, incorrecto. La respuesta correcta sería: $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Palabra no encontrada.';

  @override
  String get msgAnswerInternalError => 'Error interno.';

  @override
  String get msgAnswerNotSaved => 'No se pudo guardar el progreso.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'El usuario $name ya existe.';
  }

  @override
  String msgUserCreated(String name) {
    return 'El usuario $name se creó correctamente.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'Los datos del usuario $name están dañados y no se pudieron leer.';
  }

  @override
  String get msgUserInvalidName =>
      'No se pudo crear el usuario (nombre no válido).';

  @override
  String get msgUserCreateStorageFailed =>
      'No se pudo crear el usuario (error de almacenamiento).';

  @override
  String get msgUserLoginStateFailed =>
      'El usuario se creó, pero no se pudo guardar el inicio de sesión.';

  @override
  String get msgUserDeleteFailed =>
      'No se pudo eliminar el usuario (error al guardar).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'El usuario se eliminó, pero el archivo de usuario no se pudo borrar.';

  @override
  String get msgStorageTakeoverFailed =>
      'No se pudo transferir los datos a la base de datos.';

  @override
  String get msgUserNotRegistered => 'El usuario no está registrado.';

  @override
  String btnExam(String level) {
    return 'Examen $level';
  }

  @override
  String get titPageExam => 'Examen';

  @override
  String get infExam =>
      'El examen reúne tareas de comprensión lectora, gramática y vocabulario de tu curso. Funciona sin conexión y sin límite de tiempo.';

  @override
  String get examIntroText =>
      'Es el momento: el examen evalúa tu comprensión lectora, tu gramática y tu vocabulario, similar a un examen oficial A1, con algunas tareas más.';

  @override
  String examIntroFacts(int percent) {
    return '3 partes · 30 tareas · sin límite de tiempo · $percent % para aprobar';
  }

  @override
  String get examStart => 'Empezar el examen';

  @override
  String get examCancel => 'Cancelar';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total en verde';
  }

  @override
  String get examTestStartTitle => 'Prueba';

  @override
  String get examTestStartQuestion =>
      'El examen aún no está desbloqueado (no todas las palabras están en verde). ¿Empezarlo igualmente como prueba?';

  @override
  String get examPreparing => 'Preparando el examen …';

  @override
  String get examNoData => 'Todavía no hay tareas de examen para este curso.';

  @override
  String get examPartReading => 'Comprensión lectora';

  @override
  String get examPartGrammar => 'Gramática';

  @override
  String get examPartVocabulary => 'Vocabulario';

  @override
  String examCounter(int current, int total) {
    return 'Tarea $current de $total';
  }

  @override
  String examTranslate(String word) {
    return 'Traduce: «$word»';
  }

  @override
  String get examNext => 'Siguiente';

  @override
  String get examEvaluate => 'Evaluar';

  @override
  String get examResultTitle => 'Resultado';

  @override
  String examScore(int points, int total, int percent) {
    return '$points de $total puntos ($percent %)';
  }

  @override
  String get examPassed => 'Aprobado';

  @override
  String get examFailed => 'No aprobado';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part: $points de $total';
  }

  @override
  String get examWrongTitle => 'Estas tareas estaban mal:';

  @override
  String examSolution(String solution) {
    return 'Correcto: $solution';
  }

  @override
  String get examAllCorrect => 'Todas las tareas correctas.';

  @override
  String get examRetry => 'Otra vez';

  @override
  String get examDone => 'Terminar';

  @override
  String get examAnswerHint => 'Escribe la respuesta';
}
