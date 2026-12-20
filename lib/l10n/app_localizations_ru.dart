// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get btnReadings => 'Тексты для чтения';

  @override
  String get titPageReadings => 'Тексты для чтения';

  @override
  String get readingNoContent =>
      'Тексты для чтения отсутствуют. Проверьте, установлен ли языковой пакет и актуальна ли его версия.';

  @override
  String get infReadings =>
      'Читайте короткие тексты на повседневные темы и отвечайте на вопросы на понимание. Каждый ответ проверяется сразу. Тексты доступны без подключения к сети.';

  @override
  String get readingCorrect => 'Верно';

  @override
  String readingWrongAnswer(String answer) {
    return 'Неверно — правильный ответ: $answer';
  }

  @override
  String readingResult(int correct, int total) {
    return '$correct / $total верно';
  }

  @override
  String get btnDialogues => 'Диалоги';

  @override
  String get titPageDialogues => 'Диалоги';

  @override
  String get dialogueNoContent =>
      'Диалоги отсутствуют. Проверьте, установлен ли языковой пакет и актуальна ли его версия.';

  @override
  String get infDialogues =>
      'Слушайте повседневные разговоры и читайте текст. Нажмите на значок динамика, чтобы воспроизвести реплику. Диалоги доступны без подключения к сети.';

  @override
  String get btnHome => 'Главный экран';

  @override
  String get allDueDone => 'Все запланированные слова выполнены!';

  @override
  String get back => 'Назад';

  @override
  String get baseTitle => 'Новое приложение';

  @override
  String get btnAddUser => '+ Новый пользователь';

  @override
  String get btnChangeUser => 'Сменить пользователя';

  @override
  String get btnCheck => 'Проверить';

  @override
  String get btnContinue => 'Продолжить';

  @override
  String get btnCrossword => 'Кроссворд';

  @override
  String get btnDeleteUser => 'Удалить пользователя';

  @override
  String get btnEndSession => 'Завершить сеанс';

  @override
  String get btnGame => 'Игра';

  @override
  String get btnGrammar => 'Грамматика';

  @override
  String get btnLearn => 'Учить';

  @override
  String get btnNewWords => 'Новые слова';

  @override
  String get btnNext => 'Следующее слово';

  @override
  String get btnNextWord => 'Следующее слово';

  @override
  String get btnPrev => 'Пред.';

  @override
  String get btnRead => 'Прочитано';

  @override
  String get btnReview => 'Повторить';

  @override
  String get btnTurbo => 'Турбо';

  @override
  String get btnWordSearch => 'Поиск слов';

  @override
  String get catDueWords => 'Запланированные слова';

  @override
  String get catInProgressWords => 'В работе';

  @override
  String get catVerbs => 'Глаголы';

  @override
  String get catLearnedWords => 'Изученные слова';

  @override
  String get catMoreVerbs => 'Больше глаголов';

  @override
  String get catNewLang => 'Открыть новые языки';

  @override
  String get catNewWords => 'Новые слова';

  @override
  String get catReadWords => 'Прочитанные слова';

  @override
  String get catSelect => 'Выберите категорию';

  @override
  String get catSelectSubcategory => 'Выберите подкатегорию';

  @override
  String get chancel => 'Отмена';

  @override
  String get close => 'Закрыть';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get difficultyEasy => 'Лёгкий (20с / +3с)';

  @override
  String get difficultyEasyShort => 'Лёгкий';

  @override
  String get difficultyHard => 'Сложный (10с / +1с)';

  @override
  String get difficultyHardShort => 'Сложный';

  @override
  String get difficultyMedium => 'Средний (15с / +2с)';

  @override
  String get difficultyMediumShort => 'Средний';

  @override
  String get english => 'Английский';

  @override
  String get examplesTitle => 'Примеры:';

  @override
  String get exit => 'Выход';

  @override
  String get feedbackCorrect => 'Правильно!';

  @override
  String get feedbackCorrectWouldBe => 'Правильный ответ:';

  @override
  String get feedbackWrong => 'Неправильно!';

  @override
  String get free => 'Бесплатно';

  @override
  String get grammarContrast => 'Сравнение';

  @override
  String get grammarExamFocus => 'Совет для экзамена';

  @override
  String get grammarExamples => 'Примеры';

  @override
  String get grammarExplanation => 'Объяснение';

  @override
  String get grammarNoTopics => 'Темы грамматики недоступны.';

  @override
  String get grammarPitfall => 'Частая ошибка';

  @override
  String get grammarQuickCheck => 'Быстрая проверка';

  @override
  String get grammarSolution => 'Решение';

  @override
  String get infGrammar =>
      'Выберите тему грамматики, чтобы прочитать её объяснение на вашем родном языке.';

  @override
  String get titPageGrammar => 'Грамматика';

  @override
  String get gameBack => 'Назад';

  @override
  String get gameLives => 'Жизни';

  @override
  String get gameOver => 'Игра окончена!';

  @override
  String get gameRecordPrefix => 'Р: ';

  @override
  String get gameRestart => 'Перезапустить';

  @override
  String get gameScore => 'Очк.';

  @override
  String get gameTime => 'Время';

  @override
  String get german => 'Немецкий';

  @override
  String get infDeleteUser => 'Введите имя пользователя для удаления.';

  @override
  String get infLearning =>
      'Выберите здесь, какую группу слов вы хотите изучать.';

  @override
  String get infSettings =>
      'Здесь вы можете настроить основные параметры приложения, такие как язык и т. д.';

  @override
  String get infStart =>
      'Вы на главной странице. Отсюда вы можете начать изучать всё приложение.';

  @override
  String get infUserReg => 'Пожалуйста, введите \nимя пользователя.';

  @override
  String get infUsername => 'Введите хотя бы 1 символ.';

  @override
  String get infWord =>
      'Прочитайте слово и перевод, затем нажмите «Прочитано».';

  @override
  String get information => 'Информация';

  @override
  String get inputHint => 'Прочитайте слово и нажмите «Прочитано»';

  @override
  String get inputHintDue => 'Введите перевод';

  @override
  String labLevel(int level) {
    return 'Уровень: $level';
  }

  @override
  String get languages => 'Языки';

  @override
  String get limitReached => 'Достигнут дневной лимит!';

  @override
  String get loading => 'Загрузка';

  @override
  String get loadingComplete => 'Загрузка завершена';

  @override
  String get mLang => 'Родной язык';

  @override
  String get msgRemoveCourse =>
      'Если вы удалите этот курс, весь связанный прогресс обучения будет удалён.\n\nПродолжить?';

  @override
  String get myCourses => 'Мои языки';

  @override
  String get newRecord => 'Новый рекорд!';

  @override
  String get noContentYet => 'Пока нет доступного контента.';

  @override
  String get noCourses => 'Нет курсов';

  @override
  String get noDueWords => 'Нет запланированных слов!';

  @override
  String get dueWordsDone => 'Отлично! Ты справился на сегодня.';

  @override
  String get noLearnedWords =>
      'Пока нет слов для игры.\nСначала изучите новые слова!';

  @override
  String get noNewLang => 'Нет новых доступных языков';

  @override
  String get noUReg => 'Нет зарегистрированных пользователей';

  @override
  String get noWords => 'Нет доступных слов';

  @override
  String recordWithHighscore(int highscore, String label) {
    return 'Рекорд: $highscore $label';
  }

  @override
  String get register => 'Регистрация';

  @override
  String get selectDifficulty => 'Выберите сложность:';

  @override
  String get settings => 'Настройки';

  @override
  String get stayLoggedIn => 'Оставаться в системе';

  @override
  String streakAndRecord(int current, int longest) {
    return 'Серия $current  |  Рекорд: $longest';
  }

  @override
  String get titChooseGame => 'Выбрать игру';

  @override
  String get titPageLearning => 'Обучение';

  @override
  String get titPageSett => 'Настройки';

  @override
  String get titPageStart => 'Главная страница';

  @override
  String get titRemoveCourse => 'Удалить курс';

  @override
  String get translationLabel => 'Перевод:';

  @override
  String get uLogin => 'Вход';

  @override
  String get uName => 'Имя пользователя';

  @override
  String get uRegistration => 'Регистрация пользователя';

  @override
  String get userDelete => 'Удалить пользователя';

  @override
  String get welcomeMessage => 'Добро пожаловать в наше приложение!';

  @override
  String get words10 => '10 слов';

  @override
  String get words3 => '3 слова';

  @override
  String get words5 => '5 слов';

  @override
  String get wordsPerSession => 'Слов за сеанс';

  @override
  String get wsHint => 'Найдите эти слова:';

  @override
  String get wsSolution => 'Показать решение';

  @override
  String get wsAllFound => 'Все слова найдены!';

  @override
  String get wsAllCategories => 'Все категории';

  @override
  String get wsEasy => 'Лёгкий (3 слова)';

  @override
  String get wsMedium => 'Средний (6 слов)';

  @override
  String get wsHard => 'Сложный (9 слов)';

  @override
  String get crosswordBestTime => 'Лучшее время';

  @override
  String get crosswordEasy => 'Лёгкий (5 слов)';

  @override
  String get crosswordHard => 'Сложный (8 слов)';

  @override
  String get crosswordMedium => 'Средний (12 слов)';

  @override
  String get crosswordTime => 'Время (с)';

  @override
  String get btnProgress => 'Прогресс обучения';

  @override
  String get infProgress =>
      'Выберите категорию, чтобы просмотреть прогресс её слов.';

  @override
  String get catFirstVerbs => 'Первые глаголы';

  @override
  String get catGrpAlltag => 'Повседневность и потребности';

  @override
  String get catGrpMovement => 'Движение и пребывание';

  @override
  String get catGrpLearning => 'Обучение и общение';

  @override
  String get catGrpWork => 'Действие и работа';

  @override
  String get catGrpEnjoy => 'Удовольствие и помощь';

  @override
  String get catAdjectives => 'Прилагательные';

  @override
  String get catGrpSize => 'Размер';

  @override
  String get catGrpQuality => 'Качество';

  @override
  String get catGrpState => 'Состояние';

  @override
  String get catGrpSenses => 'Ощущения';

  @override
  String get catGrpFeelings => 'Чувства';

  @override
  String get catNouns => 'Существительные';

  @override
  String get catFunctions => 'Служебные слова';

  @override
  String get catGrpNounPeople => 'Люди';

  @override
  String get catGrpNounHome => 'Дом';

  @override
  String get catGrpNounFood => 'Еда';

  @override
  String get catGrpNounWork => 'Работа';

  @override
  String get catGrpNounLeisure => 'Досуг';

  @override
  String get catGrpFuncNumbers => 'Числа';

  @override
  String get catGrpFuncTime => 'Время';

  @override
  String get catGrpFuncDays => 'Дни';

  @override
  String get catGrpFuncMonths => 'Месяцы';

  @override
  String get catGrpFuncSeasons => 'Времена года';

  @override
  String get catGrpFuncColors => 'Цвета';

  @override
  String get catGrpFuncPrepositions => 'Предлоги';

  @override
  String get catGrpFuncQuestionWords => 'Вопросительные слова';

  @override
  String get catGrpFuncPossessives => 'Притяжательные местоимения';

  @override
  String get tensePast => 'Прошедшее';

  @override
  String get tensePresent => 'Настоящее';

  @override
  String get tenseFuture => 'Будущее';

  @override
  String get colWord => 'Слово';

  @override
  String get colLevel => 'Уровень';

  @override
  String get labPlural => 'Множественное число';

  @override
  String get labBaseForm => 'Начальная форма';

  @override
  String get labNewShort => 'Новое';

  @override
  String get labDueShort => 'Запланировано';

  @override
  String get labLearnedShort => 'Изучено';

  @override
  String get msgSaveFailed =>
      'Не удалось сохранить. Последний прогресс не был сохранён.';

  @override
  String get msgUserDataRecovered =>
      'Ваши данные пользователя были повреждены и восстановлены из резервной копии.';

  @override
  String get msgUserDataUnloadable =>
      'Не удалось загрузить ваши данные пользователя.';

  @override
  String get msgAppDataRecovered =>
      'Данные приложения были повреждены. Список пользователей был восстановлен из существующих файлов.';

  @override
  String get msgAssetsCopyFailed =>
      'Не удалось скопировать все словари при запуске. Приложение может быть неполным.';

  @override
  String get btnHangman => 'Виселица';

  @override
  String get hangmanEasy => 'Лёгкий — Перевод';

  @override
  String get hangmanMedium => 'Средний — Пример (родной язык)';

  @override
  String get hangmanHard => 'Сложный — Пример (изучаемый язык)';

  @override
  String get hangmanLives => 'Жизни';

  @override
  String get hangmanWrongLetters => 'Неправильные буквы:';

  @override
  String get hangmanRoundLost => 'Раунд проигран!';

  @override
  String get hangmanRoundWon => 'Раунд выигран!';

  @override
  String get btnFillIn => 'Заполнить';

  @override
  String get fillInEasy => 'Лёгкий (25 предложений)';

  @override
  String get fillInHard => 'Сложный (100 предложений)';

  @override
  String get fillInMedium => 'Средний (50 предложений)';

  @override
  String get fillInTime => 'Время';

  @override
  String get fillInBestTime => 'Лучшее время';

  @override
  String get fillInPoints => 'Очки';

  @override
  String get fillInSkip => 'Пропустить';

  @override
  String get spanish => 'Испанский';

  @override
  String get french => 'Французский';

  @override
  String get russian => 'Русский';

  @override
  String get greek => 'Греческий';

  @override
  String get italian => 'Итальянский';

  @override
  String get portuguese => 'Португальский';

  @override
  String get motherTongueHint =>
      'Задаёт направление перевода (слово и перевод) для всех выбранных языков курса.';

  @override
  String get packInstall => 'Установить';

  @override
  String get packUpdate => 'Обновить';

  @override
  String get packUninstall => 'Удалить';

  @override
  String get packAudio => 'Аудио';

  @override
  String get packInstallHint =>
      'Сначала установите языковой пакет, чтобы начать обучение.';

  @override
  String get packStepDownloading => 'Загрузка данных...';

  @override
  String get packStepVerifying => 'Проверка пакета данных...';

  @override
  String get packStepExtracting => 'Установка...';

  @override
  String packInstallFailed(String reason) {
    return 'Не удалось установить языковой пакет: $reason';
  }

  @override
  String packInstallVersionTooLow(String version) {
    return 'Этот языковой пакет требует версию приложения $version или новее. Обновите приложение.';
  }

  @override
  String packInstallSizeMismatch(int expected, int actual) {
    return 'Загруженный языковой пакет неполный: ожидалось $expected байт, но получено только $actual. Попробуйте ещё раз.';
  }

  @override
  String packInstallInsufficientSpace(int requiredMiB, int availableMiB) {
    return 'Недостаточно места для хранения: языковому пакету требуется около $requiredMiB МиБ, а доступно только $availableMiB МиБ. Освободите место и повторите попытку.';
  }

  @override
  String packUninstallFailed(String reason) {
    return 'Не удалось удалить языковой пакет: $reason';
  }

  @override
  String get packUninstallTitle => 'Удалить языковой пакет';

  @override
  String packUninstallMsg(String language) {
    return 'Удалить языковой пакет для $language? Ваш прогресс сохранится.';
  }

  @override
  String get msgStorageDbUnavailable =>
      'База данных недоступна – приложение продолжает использовать файлы JSON.';

  @override
  String get msgStorageDbShadowFailed =>
      'Данные SQLite отличаются от данных JSON. Файлы JSON не изменены.';

  @override
  String get storage => 'Хранилище (данные пользователя)';

  @override
  String get storageModeJson => 'Хранилище: только файлы JSON';

  @override
  String get storageModeDb => 'Хранилище: SQLite';

  @override
  String get storageRevert => 'Остаться на JSON';

  @override
  String get storageHint =>
      'При первом запуске данные JSON переносятся один раз. Файлы JSON сохраняются как резервная копия.';

  @override
  String get storageDbActive => 'Ваши данные хранятся в базе данных (SQLite).';

  @override
  String get storageUseDb => 'Снова использовать SQLite';

  @override
  String get storageRevertConfirm =>
      'Вернуться к файлам JSON? Изменения с этого момента сохраняются только в файлах JSON; база данных остаётся как есть.';

  @override
  String get msgAnswerCorrect => 'Правильно! Молодец.';

  @override
  String msgAnswerCorrectMastered(int level) {
    return 'Отлично! Слово выучено (уровень $level).';
  }

  @override
  String msgAnswerWrong(String word) {
    return 'К сожалению, неправильно. Правильный ответ: $word';
  }

  @override
  String get msgAnswerWordNotFound => 'Слово не найдено.';

  @override
  String get msgAnswerInternalError => 'Внутренняя ошибка.';

  @override
  String get msgAnswerNotSaved => 'Не удалось сохранить прогресс.';

  @override
  String msgUserAlreadyExists(String name) {
    return 'Пользователь $name уже существует.';
  }

  @override
  String msgUserCreated(String name) {
    return 'Пользователь $name успешно создан.';
  }

  @override
  String msgUserDataCorrupt(String name) {
    return 'Данные пользователя $name повреждены и не могут быть прочитаны.';
  }

  @override
  String get msgUserInvalidName =>
      'Не удалось создать пользователя (недопустимое имя).';

  @override
  String get msgUserCreateStorageFailed =>
      'Не удалось создать пользователя (ошибка сохранения).';

  @override
  String get msgUserLoginStateFailed =>
      'Пользователь создан, но вход в систему не удалось сохранить.';

  @override
  String get msgUserDeleteFailed =>
      'Не удалось удалить пользователя (ошибка сохранения).';

  @override
  String get msgUserDeleteFileNotRemoved =>
      'Пользователь удалён, но файл пользователя удалить не удалось.';

  @override
  String get msgStorageTakeoverFailed =>
      'Не удалось перенести данные в базу данных.';

  @override
  String get msgUserNotRegistered => 'Пользователь не зарегистрирован.';

  @override
  String btnExam(String level) {
    return 'Экзамен $level';
  }

  @override
  String get titPageExam => 'Экзамен';

  @override
  String get infExam =>
      'Экзамен объединяет задания на понимание текста, грамматику и словарный запас из твоего курса. Работает офлайн и без ограничения времени.';

  @override
  String get examIntroText =>
      'Пора проверить: экзамен проверяет понимание текста, грамматику и словарный запас – похоже на официальный экзамен A1, с несколькими дополнительными заданиями.';

  @override
  String examIntroFacts(int percent) {
    return '3 части · 30 заданий · без ограничения времени · $percent % для сдачи';
  }

  @override
  String get examStart => 'Начать экзамен';

  @override
  String get examCancel => 'Отмена';

  @override
  String examProgressShort(int green, int total) {
    return '$green / $total зелёных';
  }

  @override
  String get examTestStartTitle => 'Пробный запуск';

  @override
  String get examTestStartQuestion =>
      'Экзамен ещё не открыт (не все слова зелёные). Запустить его всё равно как пробный?';

  @override
  String get examPreparing => 'Экзамен готовится …';

  @override
  String get examNoData => 'Для этого курса пока нет экзаменационных заданий.';

  @override
  String get examPartReading => 'Понимание текста';

  @override
  String get examPartGrammar => 'Грамматика';

  @override
  String get examPartVocabulary => 'Словарный запас';

  @override
  String examCounter(int current, int total) {
    return 'Задание $current из $total';
  }

  @override
  String examTranslate(String word) {
    return 'Переведи: «$word»';
  }

  @override
  String get examNext => 'Далее';

  @override
  String get examEvaluate => 'Оценить';

  @override
  String get examResultTitle => 'Результат';

  @override
  String examScore(int points, int total, int percent) {
    return '$points из $total баллов ($percent %)';
  }

  @override
  String get examPassed => 'Сдано';

  @override
  String get examFailed => 'Не сдано';

  @override
  String examPartScore(String part, int points, int total) {
    return '$part: $points из $total';
  }

  @override
  String get examWrongTitle => 'Эти задания были неверными:';

  @override
  String examSolution(String solution) {
    return 'Правильно: $solution';
  }

  @override
  String get examAllCorrect => 'Все задания верны.';

  @override
  String get examRetry => 'Ещё раз';

  @override
  String get examDone => 'Готово';

  @override
  String get examAnswerHint => 'Введи ответ';
}
