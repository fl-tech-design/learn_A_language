// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uNameMeta = const VerificationMeta('uName');
  @override
  late final GeneratedColumn<String> uName = GeneratedColumn<String>(
      'u_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _mLangMeta = const VerificationMeta('mLang');
  @override
  late final GeneratedColumn<String> mLang = GeneratedColumn<String>(
      'm_lang', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('de'));
  static const VerificationMeta _progressJsonMeta =
      const VerificationMeta('progressJson');
  @override
  late final GeneratedColumn<String> progressJson = GeneratedColumn<String>(
      'progress_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _learnedLanguagesJsonMeta =
      const VerificationMeta('learnedLanguagesJson');
  @override
  late final GeneratedColumn<String> learnedLanguagesJson =
      GeneratedColumn<String>('learned_languages_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  static const VerificationMeta _selectedCoursesJsonMeta =
      const VerificationMeta('selectedCoursesJson');
  @override
  late final GeneratedColumn<String> selectedCoursesJson =
      GeneratedColumn<String>('selected_courses_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  static const VerificationMeta _legacyLanguageJsonMeta =
      const VerificationMeta('legacyLanguageJson');
  @override
  late final GeneratedColumn<String> legacyLanguageJson =
      GeneratedColumn<String>('legacy_language_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('{}'));
  static const VerificationMeta _gameHighscoreMeta =
      const VerificationMeta('gameHighscore');
  @override
  late final GeneratedColumn<int> gameHighscore = GeneratedColumn<int>(
      'game_highscore', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dayStreakCurrentMeta =
      const VerificationMeta('dayStreakCurrent');
  @override
  late final GeneratedColumn<int> dayStreakCurrent = GeneratedColumn<int>(
      'day_streak_current', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dayStreakLongestMeta =
      const VerificationMeta('dayStreakLongest');
  @override
  late final GeneratedColumn<int> dayStreakLongest = GeneratedColumn<int>(
      'day_streak_longest', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dayStreakLastDateMeta =
      const VerificationMeta('dayStreakLastDate');
  @override
  late final GeneratedColumn<String> dayStreakLastDate =
      GeneratedColumn<String>('day_streak_last_date', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceSha256Meta =
      const VerificationMeta('sourceSha256');
  @override
  late final GeneratedColumn<String> sourceSha256 = GeneratedColumn<String>(
      'source_sha256', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _migratedAtMeta =
      const VerificationMeta('migratedAt');
  @override
  late final GeneratedColumn<String> migratedAt = GeneratedColumn<String>(
      'migrated_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        uName,
        mLang,
        progressJson,
        learnedLanguagesJson,
        selectedCoursesJson,
        legacyLanguageJson,
        gameHighscore,
        dayStreakCurrent,
        dayStreakLongest,
        dayStreakLastDate,
        sourceSha256,
        migratedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<UserRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('u_name')) {
      context.handle(
          _uNameMeta, uName.isAcceptableOrUnknown(data['u_name']!, _uNameMeta));
    } else if (isInserting) {
      context.missing(_uNameMeta);
    }
    if (data.containsKey('m_lang')) {
      context.handle(
          _mLangMeta, mLang.isAcceptableOrUnknown(data['m_lang']!, _mLangMeta));
    }
    if (data.containsKey('progress_json')) {
      context.handle(
          _progressJsonMeta,
          progressJson.isAcceptableOrUnknown(
              data['progress_json']!, _progressJsonMeta));
    }
    if (data.containsKey('learned_languages_json')) {
      context.handle(
          _learnedLanguagesJsonMeta,
          learnedLanguagesJson.isAcceptableOrUnknown(
              data['learned_languages_json']!, _learnedLanguagesJsonMeta));
    }
    if (data.containsKey('selected_courses_json')) {
      context.handle(
          _selectedCoursesJsonMeta,
          selectedCoursesJson.isAcceptableOrUnknown(
              data['selected_courses_json']!, _selectedCoursesJsonMeta));
    }
    if (data.containsKey('legacy_language_json')) {
      context.handle(
          _legacyLanguageJsonMeta,
          legacyLanguageJson.isAcceptableOrUnknown(
              data['legacy_language_json']!, _legacyLanguageJsonMeta));
    }
    if (data.containsKey('game_highscore')) {
      context.handle(
          _gameHighscoreMeta,
          gameHighscore.isAcceptableOrUnknown(
              data['game_highscore']!, _gameHighscoreMeta));
    }
    if (data.containsKey('day_streak_current')) {
      context.handle(
          _dayStreakCurrentMeta,
          dayStreakCurrent.isAcceptableOrUnknown(
              data['day_streak_current']!, _dayStreakCurrentMeta));
    }
    if (data.containsKey('day_streak_longest')) {
      context.handle(
          _dayStreakLongestMeta,
          dayStreakLongest.isAcceptableOrUnknown(
              data['day_streak_longest']!, _dayStreakLongestMeta));
    }
    if (data.containsKey('day_streak_last_date')) {
      context.handle(
          _dayStreakLastDateMeta,
          dayStreakLastDate.isAcceptableOrUnknown(
              data['day_streak_last_date']!, _dayStreakLastDateMeta));
    }
    if (data.containsKey('source_sha256')) {
      context.handle(
          _sourceSha256Meta,
          sourceSha256.isAcceptableOrUnknown(
              data['source_sha256']!, _sourceSha256Meta));
    }
    if (data.containsKey('migrated_at')) {
      context.handle(
          _migratedAtMeta,
          migratedAt.isAcceptableOrUnknown(
              data['migrated_at']!, _migratedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uName};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      uName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}u_name'])!,
      mLang: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}m_lang'])!,
      progressJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}progress_json'])!,
      learnedLanguagesJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}learned_languages_json'])!,
      selectedCoursesJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}selected_courses_json'])!,
      legacyLanguageJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}legacy_language_json'])!,
      gameHighscore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}game_highscore'])!,
      dayStreakCurrent: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}day_streak_current'])!,
      dayStreakLongest: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}day_streak_longest'])!,
      dayStreakLastDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}day_streak_last_date']),
      sourceSha256: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_sha256']),
      migratedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}migrated_at']),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class UserRow extends DataClass implements Insertable<UserRow> {
  final String uName;
  final String mLang;

  /// `progress` als JSON-Objekt `{"A1":0,...}`.
  final String progressJson;

  /// `learned_languages` als JSON-Liste.
  final String learnedLanguagesJson;

  /// `selected_courses` als JSON-Liste.
  final String selectedCoursesJson;

  /// Altes, eingebettetes `language`-Feld (Altbestände) – unverändert
  /// übernommen, damit die Verifikation Zeichen für Zeichen vergleichen kann.
  final String legacyLanguageJson;
  final int gameHighscore;
  final int dayStreakCurrent;
  final int dayStreakLongest;

  /// `null` = kein Tagesstreak vorhanden (`DayStreak` war `null`).
  final String? dayStreakLastDate;

  /// SHA-256 der JSON-Quelldatei, aus der migriert wurde.
  final String? sourceSha256;

  /// Zeitpunkt der Migration (ISO-8601).
  final String? migratedAt;
  const UserRow(
      {required this.uName,
      required this.mLang,
      required this.progressJson,
      required this.learnedLanguagesJson,
      required this.selectedCoursesJson,
      required this.legacyLanguageJson,
      required this.gameHighscore,
      required this.dayStreakCurrent,
      required this.dayStreakLongest,
      this.dayStreakLastDate,
      this.sourceSha256,
      this.migratedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['u_name'] = Variable<String>(uName);
    map['m_lang'] = Variable<String>(mLang);
    map['progress_json'] = Variable<String>(progressJson);
    map['learned_languages_json'] = Variable<String>(learnedLanguagesJson);
    map['selected_courses_json'] = Variable<String>(selectedCoursesJson);
    map['legacy_language_json'] = Variable<String>(legacyLanguageJson);
    map['game_highscore'] = Variable<int>(gameHighscore);
    map['day_streak_current'] = Variable<int>(dayStreakCurrent);
    map['day_streak_longest'] = Variable<int>(dayStreakLongest);
    if (!nullToAbsent || dayStreakLastDate != null) {
      map['day_streak_last_date'] = Variable<String>(dayStreakLastDate);
    }
    if (!nullToAbsent || sourceSha256 != null) {
      map['source_sha256'] = Variable<String>(sourceSha256);
    }
    if (!nullToAbsent || migratedAt != null) {
      map['migrated_at'] = Variable<String>(migratedAt);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      uName: Value(uName),
      mLang: Value(mLang),
      progressJson: Value(progressJson),
      learnedLanguagesJson: Value(learnedLanguagesJson),
      selectedCoursesJson: Value(selectedCoursesJson),
      legacyLanguageJson: Value(legacyLanguageJson),
      gameHighscore: Value(gameHighscore),
      dayStreakCurrent: Value(dayStreakCurrent),
      dayStreakLongest: Value(dayStreakLongest),
      dayStreakLastDate: dayStreakLastDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dayStreakLastDate),
      sourceSha256: sourceSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceSha256),
      migratedAt: migratedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(migratedAt),
    );
  }

  factory UserRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      uName: serializer.fromJson<String>(json['uName']),
      mLang: serializer.fromJson<String>(json['mLang']),
      progressJson: serializer.fromJson<String>(json['progressJson']),
      learnedLanguagesJson:
          serializer.fromJson<String>(json['learnedLanguagesJson']),
      selectedCoursesJson:
          serializer.fromJson<String>(json['selectedCoursesJson']),
      legacyLanguageJson:
          serializer.fromJson<String>(json['legacyLanguageJson']),
      gameHighscore: serializer.fromJson<int>(json['gameHighscore']),
      dayStreakCurrent: serializer.fromJson<int>(json['dayStreakCurrent']),
      dayStreakLongest: serializer.fromJson<int>(json['dayStreakLongest']),
      dayStreakLastDate:
          serializer.fromJson<String?>(json['dayStreakLastDate']),
      sourceSha256: serializer.fromJson<String?>(json['sourceSha256']),
      migratedAt: serializer.fromJson<String?>(json['migratedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uName': serializer.toJson<String>(uName),
      'mLang': serializer.toJson<String>(mLang),
      'progressJson': serializer.toJson<String>(progressJson),
      'learnedLanguagesJson': serializer.toJson<String>(learnedLanguagesJson),
      'selectedCoursesJson': serializer.toJson<String>(selectedCoursesJson),
      'legacyLanguageJson': serializer.toJson<String>(legacyLanguageJson),
      'gameHighscore': serializer.toJson<int>(gameHighscore),
      'dayStreakCurrent': serializer.toJson<int>(dayStreakCurrent),
      'dayStreakLongest': serializer.toJson<int>(dayStreakLongest),
      'dayStreakLastDate': serializer.toJson<String?>(dayStreakLastDate),
      'sourceSha256': serializer.toJson<String?>(sourceSha256),
      'migratedAt': serializer.toJson<String?>(migratedAt),
    };
  }

  UserRow copyWith(
          {String? uName,
          String? mLang,
          String? progressJson,
          String? learnedLanguagesJson,
          String? selectedCoursesJson,
          String? legacyLanguageJson,
          int? gameHighscore,
          int? dayStreakCurrent,
          int? dayStreakLongest,
          Value<String?> dayStreakLastDate = const Value.absent(),
          Value<String?> sourceSha256 = const Value.absent(),
          Value<String?> migratedAt = const Value.absent()}) =>
      UserRow(
        uName: uName ?? this.uName,
        mLang: mLang ?? this.mLang,
        progressJson: progressJson ?? this.progressJson,
        learnedLanguagesJson: learnedLanguagesJson ?? this.learnedLanguagesJson,
        selectedCoursesJson: selectedCoursesJson ?? this.selectedCoursesJson,
        legacyLanguageJson: legacyLanguageJson ?? this.legacyLanguageJson,
        gameHighscore: gameHighscore ?? this.gameHighscore,
        dayStreakCurrent: dayStreakCurrent ?? this.dayStreakCurrent,
        dayStreakLongest: dayStreakLongest ?? this.dayStreakLongest,
        dayStreakLastDate: dayStreakLastDate.present
            ? dayStreakLastDate.value
            : this.dayStreakLastDate,
        sourceSha256:
            sourceSha256.present ? sourceSha256.value : this.sourceSha256,
        migratedAt: migratedAt.present ? migratedAt.value : this.migratedAt,
      );
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      uName: data.uName.present ? data.uName.value : this.uName,
      mLang: data.mLang.present ? data.mLang.value : this.mLang,
      progressJson: data.progressJson.present
          ? data.progressJson.value
          : this.progressJson,
      learnedLanguagesJson: data.learnedLanguagesJson.present
          ? data.learnedLanguagesJson.value
          : this.learnedLanguagesJson,
      selectedCoursesJson: data.selectedCoursesJson.present
          ? data.selectedCoursesJson.value
          : this.selectedCoursesJson,
      legacyLanguageJson: data.legacyLanguageJson.present
          ? data.legacyLanguageJson.value
          : this.legacyLanguageJson,
      gameHighscore: data.gameHighscore.present
          ? data.gameHighscore.value
          : this.gameHighscore,
      dayStreakCurrent: data.dayStreakCurrent.present
          ? data.dayStreakCurrent.value
          : this.dayStreakCurrent,
      dayStreakLongest: data.dayStreakLongest.present
          ? data.dayStreakLongest.value
          : this.dayStreakLongest,
      dayStreakLastDate: data.dayStreakLastDate.present
          ? data.dayStreakLastDate.value
          : this.dayStreakLastDate,
      sourceSha256: data.sourceSha256.present
          ? data.sourceSha256.value
          : this.sourceSha256,
      migratedAt:
          data.migratedAt.present ? data.migratedAt.value : this.migratedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('uName: $uName, ')
          ..write('mLang: $mLang, ')
          ..write('progressJson: $progressJson, ')
          ..write('learnedLanguagesJson: $learnedLanguagesJson, ')
          ..write('selectedCoursesJson: $selectedCoursesJson, ')
          ..write('legacyLanguageJson: $legacyLanguageJson, ')
          ..write('gameHighscore: $gameHighscore, ')
          ..write('dayStreakCurrent: $dayStreakCurrent, ')
          ..write('dayStreakLongest: $dayStreakLongest, ')
          ..write('dayStreakLastDate: $dayStreakLastDate, ')
          ..write('sourceSha256: $sourceSha256, ')
          ..write('migratedAt: $migratedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      uName,
      mLang,
      progressJson,
      learnedLanguagesJson,
      selectedCoursesJson,
      legacyLanguageJson,
      gameHighscore,
      dayStreakCurrent,
      dayStreakLongest,
      dayStreakLastDate,
      sourceSha256,
      migratedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.uName == this.uName &&
          other.mLang == this.mLang &&
          other.progressJson == this.progressJson &&
          other.learnedLanguagesJson == this.learnedLanguagesJson &&
          other.selectedCoursesJson == this.selectedCoursesJson &&
          other.legacyLanguageJson == this.legacyLanguageJson &&
          other.gameHighscore == this.gameHighscore &&
          other.dayStreakCurrent == this.dayStreakCurrent &&
          other.dayStreakLongest == this.dayStreakLongest &&
          other.dayStreakLastDate == this.dayStreakLastDate &&
          other.sourceSha256 == this.sourceSha256 &&
          other.migratedAt == this.migratedAt);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<String> uName;
  final Value<String> mLang;
  final Value<String> progressJson;
  final Value<String> learnedLanguagesJson;
  final Value<String> selectedCoursesJson;
  final Value<String> legacyLanguageJson;
  final Value<int> gameHighscore;
  final Value<int> dayStreakCurrent;
  final Value<int> dayStreakLongest;
  final Value<String?> dayStreakLastDate;
  final Value<String?> sourceSha256;
  final Value<String?> migratedAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.uName = const Value.absent(),
    this.mLang = const Value.absent(),
    this.progressJson = const Value.absent(),
    this.learnedLanguagesJson = const Value.absent(),
    this.selectedCoursesJson = const Value.absent(),
    this.legacyLanguageJson = const Value.absent(),
    this.gameHighscore = const Value.absent(),
    this.dayStreakCurrent = const Value.absent(),
    this.dayStreakLongest = const Value.absent(),
    this.dayStreakLastDate = const Value.absent(),
    this.sourceSha256 = const Value.absent(),
    this.migratedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String uName,
    this.mLang = const Value.absent(),
    this.progressJson = const Value.absent(),
    this.learnedLanguagesJson = const Value.absent(),
    this.selectedCoursesJson = const Value.absent(),
    this.legacyLanguageJson = const Value.absent(),
    this.gameHighscore = const Value.absent(),
    this.dayStreakCurrent = const Value.absent(),
    this.dayStreakLongest = const Value.absent(),
    this.dayStreakLastDate = const Value.absent(),
    this.sourceSha256 = const Value.absent(),
    this.migratedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uName = Value(uName);
  static Insertable<UserRow> custom({
    Expression<String>? uName,
    Expression<String>? mLang,
    Expression<String>? progressJson,
    Expression<String>? learnedLanguagesJson,
    Expression<String>? selectedCoursesJson,
    Expression<String>? legacyLanguageJson,
    Expression<int>? gameHighscore,
    Expression<int>? dayStreakCurrent,
    Expression<int>? dayStreakLongest,
    Expression<String>? dayStreakLastDate,
    Expression<String>? sourceSha256,
    Expression<String>? migratedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uName != null) 'u_name': uName,
      if (mLang != null) 'm_lang': mLang,
      if (progressJson != null) 'progress_json': progressJson,
      if (learnedLanguagesJson != null)
        'learned_languages_json': learnedLanguagesJson,
      if (selectedCoursesJson != null)
        'selected_courses_json': selectedCoursesJson,
      if (legacyLanguageJson != null)
        'legacy_language_json': legacyLanguageJson,
      if (gameHighscore != null) 'game_highscore': gameHighscore,
      if (dayStreakCurrent != null) 'day_streak_current': dayStreakCurrent,
      if (dayStreakLongest != null) 'day_streak_longest': dayStreakLongest,
      if (dayStreakLastDate != null) 'day_streak_last_date': dayStreakLastDate,
      if (sourceSha256 != null) 'source_sha256': sourceSha256,
      if (migratedAt != null) 'migrated_at': migratedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith(
      {Value<String>? uName,
      Value<String>? mLang,
      Value<String>? progressJson,
      Value<String>? learnedLanguagesJson,
      Value<String>? selectedCoursesJson,
      Value<String>? legacyLanguageJson,
      Value<int>? gameHighscore,
      Value<int>? dayStreakCurrent,
      Value<int>? dayStreakLongest,
      Value<String?>? dayStreakLastDate,
      Value<String?>? sourceSha256,
      Value<String?>? migratedAt,
      Value<int>? rowid}) {
    return UsersCompanion(
      uName: uName ?? this.uName,
      mLang: mLang ?? this.mLang,
      progressJson: progressJson ?? this.progressJson,
      learnedLanguagesJson: learnedLanguagesJson ?? this.learnedLanguagesJson,
      selectedCoursesJson: selectedCoursesJson ?? this.selectedCoursesJson,
      legacyLanguageJson: legacyLanguageJson ?? this.legacyLanguageJson,
      gameHighscore: gameHighscore ?? this.gameHighscore,
      dayStreakCurrent: dayStreakCurrent ?? this.dayStreakCurrent,
      dayStreakLongest: dayStreakLongest ?? this.dayStreakLongest,
      dayStreakLastDate: dayStreakLastDate ?? this.dayStreakLastDate,
      sourceSha256: sourceSha256 ?? this.sourceSha256,
      migratedAt: migratedAt ?? this.migratedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uName.present) {
      map['u_name'] = Variable<String>(uName.value);
    }
    if (mLang.present) {
      map['m_lang'] = Variable<String>(mLang.value);
    }
    if (progressJson.present) {
      map['progress_json'] = Variable<String>(progressJson.value);
    }
    if (learnedLanguagesJson.present) {
      map['learned_languages_json'] =
          Variable<String>(learnedLanguagesJson.value);
    }
    if (selectedCoursesJson.present) {
      map['selected_courses_json'] =
          Variable<String>(selectedCoursesJson.value);
    }
    if (legacyLanguageJson.present) {
      map['legacy_language_json'] = Variable<String>(legacyLanguageJson.value);
    }
    if (gameHighscore.present) {
      map['game_highscore'] = Variable<int>(gameHighscore.value);
    }
    if (dayStreakCurrent.present) {
      map['day_streak_current'] = Variable<int>(dayStreakCurrent.value);
    }
    if (dayStreakLongest.present) {
      map['day_streak_longest'] = Variable<int>(dayStreakLongest.value);
    }
    if (dayStreakLastDate.present) {
      map['day_streak_last_date'] = Variable<String>(dayStreakLastDate.value);
    }
    if (sourceSha256.present) {
      map['source_sha256'] = Variable<String>(sourceSha256.value);
    }
    if (migratedAt.present) {
      map['migrated_at'] = Variable<String>(migratedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('uName: $uName, ')
          ..write('mLang: $mLang, ')
          ..write('progressJson: $progressJson, ')
          ..write('learnedLanguagesJson: $learnedLanguagesJson, ')
          ..write('selectedCoursesJson: $selectedCoursesJson, ')
          ..write('legacyLanguageJson: $legacyLanguageJson, ')
          ..write('gameHighscore: $gameHighscore, ')
          ..write('dayStreakCurrent: $dayStreakCurrent, ')
          ..write('dayStreakLongest: $dayStreakLongest, ')
          ..write('dayStreakLastDate: $dayStreakLastDate, ')
          ..write('sourceSha256: $sourceSha256, ')
          ..write('migratedAt: $migratedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VocabEntriesTable extends VocabEntries
    with TableInfo<$VocabEntriesTable, VocabRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VocabEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uNameMeta = const VerificationMeta('uName');
  @override
  late final GeneratedColumn<String> uName = GeneratedColumn<String>(
      'u_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  @override
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
      'lang', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wordKeyMeta =
      const VerificationMeta('wordKey');
  @override
  late final GeneratedColumn<String> wordKey = GeneratedColumn<String>(
      'word_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
      'word', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _translationMeta =
      const VerificationMeta('translation');
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
      'translation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _examplesJsonMeta =
      const VerificationMeta('examplesJson');
  @override
  late final GeneratedColumn<String> examplesJson = GeneratedColumn<String>(
      'examples_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _examplesNativeJsonMeta =
      const VerificationMeta('examplesNativeJson');
  @override
  late final GeneratedColumn<String> examplesNativeJson =
      GeneratedColumn<String>('examples_native_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
      'level', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('new'));
  static const VerificationMeta _lastReviewedMeta =
      const VerificationMeta('lastReviewed');
  @override
  late final GeneratedColumn<String> lastReviewed = GeneratedColumn<String>(
      'last_reviewed', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reviewDueMeta =
      const VerificationMeta('reviewDue');
  @override
  late final GeneratedColumn<String> reviewDue = GeneratedColumn<String>(
      'review_due', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _pluralMeta = const VerificationMeta('plural');
  @override
  late final GeneratedColumn<String> plural = GeneratedColumn<String>(
      'plural', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        uName,
        lang,
        wordKey,
        word,
        translation,
        examplesJson,
        examplesNativeJson,
        level,
        status,
        lastReviewed,
        reviewDue,
        plural,
        note
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vocab_entries';
  @override
  VerificationContext validateIntegrity(Insertable<VocabRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('u_name')) {
      context.handle(
          _uNameMeta, uName.isAcceptableOrUnknown(data['u_name']!, _uNameMeta));
    } else if (isInserting) {
      context.missing(_uNameMeta);
    }
    if (data.containsKey('lang')) {
      context.handle(
          _langMeta, lang.isAcceptableOrUnknown(data['lang']!, _langMeta));
    } else if (isInserting) {
      context.missing(_langMeta);
    }
    if (data.containsKey('word_key')) {
      context.handle(_wordKeyMeta,
          wordKey.isAcceptableOrUnknown(data['word_key']!, _wordKeyMeta));
    } else if (isInserting) {
      context.missing(_wordKeyMeta);
    }
    if (data.containsKey('word')) {
      context.handle(
          _wordMeta, word.isAcceptableOrUnknown(data['word']!, _wordMeta));
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
          _translationMeta,
          translation.isAcceptableOrUnknown(
              data['translation']!, _translationMeta));
    } else if (isInserting) {
      context.missing(_translationMeta);
    }
    if (data.containsKey('examples_json')) {
      context.handle(
          _examplesJsonMeta,
          examplesJson.isAcceptableOrUnknown(
              data['examples_json']!, _examplesJsonMeta));
    }
    if (data.containsKey('examples_native_json')) {
      context.handle(
          _examplesNativeJsonMeta,
          examplesNativeJson.isAcceptableOrUnknown(
              data['examples_native_json']!, _examplesNativeJsonMeta));
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('last_reviewed')) {
      context.handle(
          _lastReviewedMeta,
          lastReviewed.isAcceptableOrUnknown(
              data['last_reviewed']!, _lastReviewedMeta));
    }
    if (data.containsKey('review_due')) {
      context.handle(_reviewDueMeta,
          reviewDue.isAcceptableOrUnknown(data['review_due']!, _reviewDueMeta));
    }
    if (data.containsKey('plural')) {
      context.handle(_pluralMeta,
          plural.isAcceptableOrUnknown(data['plural']!, _pluralMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uName, lang, wordKey};
  @override
  VocabRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabRow(
      uName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}u_name'])!,
      lang: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lang'])!,
      wordKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}word_key'])!,
      word: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}word'])!,
      translation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}translation'])!,
      examplesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}examples_json'])!,
      examplesNativeJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}examples_native_json'])!,
      level: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}level'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      lastReviewed: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_reviewed']),
      reviewDue: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}review_due']),
      plural: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}plural']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
    );
  }

  @override
  $VocabEntriesTable createAlias(String alias) {
    return $VocabEntriesTable(attachedDatabase, alias);
  }
}

class VocabRow extends DataClass implements Insertable<VocabRow> {
  final String uName;
  final String lang;
  final String wordKey;
  final String word;
  final String translation;

  /// `examples` als JSON-Liste.
  final String examplesJson;

  /// `examples_native` als JSON-Liste.
  final String examplesNativeJson;
  final int level;
  final String status;
  final String? lastReviewed;
  final String? reviewDue;
  final String? plural;
  final String? note;
  const VocabRow(
      {required this.uName,
      required this.lang,
      required this.wordKey,
      required this.word,
      required this.translation,
      required this.examplesJson,
      required this.examplesNativeJson,
      required this.level,
      required this.status,
      this.lastReviewed,
      this.reviewDue,
      this.plural,
      this.note});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['u_name'] = Variable<String>(uName);
    map['lang'] = Variable<String>(lang);
    map['word_key'] = Variable<String>(wordKey);
    map['word'] = Variable<String>(word);
    map['translation'] = Variable<String>(translation);
    map['examples_json'] = Variable<String>(examplesJson);
    map['examples_native_json'] = Variable<String>(examplesNativeJson);
    map['level'] = Variable<int>(level);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastReviewed != null) {
      map['last_reviewed'] = Variable<String>(lastReviewed);
    }
    if (!nullToAbsent || reviewDue != null) {
      map['review_due'] = Variable<String>(reviewDue);
    }
    if (!nullToAbsent || plural != null) {
      map['plural'] = Variable<String>(plural);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  VocabEntriesCompanion toCompanion(bool nullToAbsent) {
    return VocabEntriesCompanion(
      uName: Value(uName),
      lang: Value(lang),
      wordKey: Value(wordKey),
      word: Value(word),
      translation: Value(translation),
      examplesJson: Value(examplesJson),
      examplesNativeJson: Value(examplesNativeJson),
      level: Value(level),
      status: Value(status),
      lastReviewed: lastReviewed == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewed),
      reviewDue: reviewDue == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewDue),
      plural:
          plural == null && nullToAbsent ? const Value.absent() : Value(plural),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory VocabRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabRow(
      uName: serializer.fromJson<String>(json['uName']),
      lang: serializer.fromJson<String>(json['lang']),
      wordKey: serializer.fromJson<String>(json['wordKey']),
      word: serializer.fromJson<String>(json['word']),
      translation: serializer.fromJson<String>(json['translation']),
      examplesJson: serializer.fromJson<String>(json['examplesJson']),
      examplesNativeJson:
          serializer.fromJson<String>(json['examplesNativeJson']),
      level: serializer.fromJson<int>(json['level']),
      status: serializer.fromJson<String>(json['status']),
      lastReviewed: serializer.fromJson<String?>(json['lastReviewed']),
      reviewDue: serializer.fromJson<String?>(json['reviewDue']),
      plural: serializer.fromJson<String?>(json['plural']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uName': serializer.toJson<String>(uName),
      'lang': serializer.toJson<String>(lang),
      'wordKey': serializer.toJson<String>(wordKey),
      'word': serializer.toJson<String>(word),
      'translation': serializer.toJson<String>(translation),
      'examplesJson': serializer.toJson<String>(examplesJson),
      'examplesNativeJson': serializer.toJson<String>(examplesNativeJson),
      'level': serializer.toJson<int>(level),
      'status': serializer.toJson<String>(status),
      'lastReviewed': serializer.toJson<String?>(lastReviewed),
      'reviewDue': serializer.toJson<String?>(reviewDue),
      'plural': serializer.toJson<String?>(plural),
      'note': serializer.toJson<String?>(note),
    };
  }

  VocabRow copyWith(
          {String? uName,
          String? lang,
          String? wordKey,
          String? word,
          String? translation,
          String? examplesJson,
          String? examplesNativeJson,
          int? level,
          String? status,
          Value<String?> lastReviewed = const Value.absent(),
          Value<String?> reviewDue = const Value.absent(),
          Value<String?> plural = const Value.absent(),
          Value<String?> note = const Value.absent()}) =>
      VocabRow(
        uName: uName ?? this.uName,
        lang: lang ?? this.lang,
        wordKey: wordKey ?? this.wordKey,
        word: word ?? this.word,
        translation: translation ?? this.translation,
        examplesJson: examplesJson ?? this.examplesJson,
        examplesNativeJson: examplesNativeJson ?? this.examplesNativeJson,
        level: level ?? this.level,
        status: status ?? this.status,
        lastReviewed:
            lastReviewed.present ? lastReviewed.value : this.lastReviewed,
        reviewDue: reviewDue.present ? reviewDue.value : this.reviewDue,
        plural: plural.present ? plural.value : this.plural,
        note: note.present ? note.value : this.note,
      );
  VocabRow copyWithCompanion(VocabEntriesCompanion data) {
    return VocabRow(
      uName: data.uName.present ? data.uName.value : this.uName,
      lang: data.lang.present ? data.lang.value : this.lang,
      wordKey: data.wordKey.present ? data.wordKey.value : this.wordKey,
      word: data.word.present ? data.word.value : this.word,
      translation:
          data.translation.present ? data.translation.value : this.translation,
      examplesJson: data.examplesJson.present
          ? data.examplesJson.value
          : this.examplesJson,
      examplesNativeJson: data.examplesNativeJson.present
          ? data.examplesNativeJson.value
          : this.examplesNativeJson,
      level: data.level.present ? data.level.value : this.level,
      status: data.status.present ? data.status.value : this.status,
      lastReviewed: data.lastReviewed.present
          ? data.lastReviewed.value
          : this.lastReviewed,
      reviewDue: data.reviewDue.present ? data.reviewDue.value : this.reviewDue,
      plural: data.plural.present ? data.plural.value : this.plural,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabRow(')
          ..write('uName: $uName, ')
          ..write('lang: $lang, ')
          ..write('wordKey: $wordKey, ')
          ..write('word: $word, ')
          ..write('translation: $translation, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('examplesNativeJson: $examplesNativeJson, ')
          ..write('level: $level, ')
          ..write('status: $status, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('reviewDue: $reviewDue, ')
          ..write('plural: $plural, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      uName,
      lang,
      wordKey,
      word,
      translation,
      examplesJson,
      examplesNativeJson,
      level,
      status,
      lastReviewed,
      reviewDue,
      plural,
      note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabRow &&
          other.uName == this.uName &&
          other.lang == this.lang &&
          other.wordKey == this.wordKey &&
          other.word == this.word &&
          other.translation == this.translation &&
          other.examplesJson == this.examplesJson &&
          other.examplesNativeJson == this.examplesNativeJson &&
          other.level == this.level &&
          other.status == this.status &&
          other.lastReviewed == this.lastReviewed &&
          other.reviewDue == this.reviewDue &&
          other.plural == this.plural &&
          other.note == this.note);
}

class VocabEntriesCompanion extends UpdateCompanion<VocabRow> {
  final Value<String> uName;
  final Value<String> lang;
  final Value<String> wordKey;
  final Value<String> word;
  final Value<String> translation;
  final Value<String> examplesJson;
  final Value<String> examplesNativeJson;
  final Value<int> level;
  final Value<String> status;
  final Value<String?> lastReviewed;
  final Value<String?> reviewDue;
  final Value<String?> plural;
  final Value<String?> note;
  final Value<int> rowid;
  const VocabEntriesCompanion({
    this.uName = const Value.absent(),
    this.lang = const Value.absent(),
    this.wordKey = const Value.absent(),
    this.word = const Value.absent(),
    this.translation = const Value.absent(),
    this.examplesJson = const Value.absent(),
    this.examplesNativeJson = const Value.absent(),
    this.level = const Value.absent(),
    this.status = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    this.reviewDue = const Value.absent(),
    this.plural = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VocabEntriesCompanion.insert({
    required String uName,
    required String lang,
    required String wordKey,
    required String word,
    required String translation,
    this.examplesJson = const Value.absent(),
    this.examplesNativeJson = const Value.absent(),
    this.level = const Value.absent(),
    this.status = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    this.reviewDue = const Value.absent(),
    this.plural = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : uName = Value(uName),
        lang = Value(lang),
        wordKey = Value(wordKey),
        word = Value(word),
        translation = Value(translation);
  static Insertable<VocabRow> custom({
    Expression<String>? uName,
    Expression<String>? lang,
    Expression<String>? wordKey,
    Expression<String>? word,
    Expression<String>? translation,
    Expression<String>? examplesJson,
    Expression<String>? examplesNativeJson,
    Expression<int>? level,
    Expression<String>? status,
    Expression<String>? lastReviewed,
    Expression<String>? reviewDue,
    Expression<String>? plural,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uName != null) 'u_name': uName,
      if (lang != null) 'lang': lang,
      if (wordKey != null) 'word_key': wordKey,
      if (word != null) 'word': word,
      if (translation != null) 'translation': translation,
      if (examplesJson != null) 'examples_json': examplesJson,
      if (examplesNativeJson != null)
        'examples_native_json': examplesNativeJson,
      if (level != null) 'level': level,
      if (status != null) 'status': status,
      if (lastReviewed != null) 'last_reviewed': lastReviewed,
      if (reviewDue != null) 'review_due': reviewDue,
      if (plural != null) 'plural': plural,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VocabEntriesCompanion copyWith(
      {Value<String>? uName,
      Value<String>? lang,
      Value<String>? wordKey,
      Value<String>? word,
      Value<String>? translation,
      Value<String>? examplesJson,
      Value<String>? examplesNativeJson,
      Value<int>? level,
      Value<String>? status,
      Value<String?>? lastReviewed,
      Value<String?>? reviewDue,
      Value<String?>? plural,
      Value<String?>? note,
      Value<int>? rowid}) {
    return VocabEntriesCompanion(
      uName: uName ?? this.uName,
      lang: lang ?? this.lang,
      wordKey: wordKey ?? this.wordKey,
      word: word ?? this.word,
      translation: translation ?? this.translation,
      examplesJson: examplesJson ?? this.examplesJson,
      examplesNativeJson: examplesNativeJson ?? this.examplesNativeJson,
      level: level ?? this.level,
      status: status ?? this.status,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      reviewDue: reviewDue ?? this.reviewDue,
      plural: plural ?? this.plural,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uName.present) {
      map['u_name'] = Variable<String>(uName.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (wordKey.present) {
      map['word_key'] = Variable<String>(wordKey.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (examplesJson.present) {
      map['examples_json'] = Variable<String>(examplesJson.value);
    }
    if (examplesNativeJson.present) {
      map['examples_native_json'] = Variable<String>(examplesNativeJson.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastReviewed.present) {
      map['last_reviewed'] = Variable<String>(lastReviewed.value);
    }
    if (reviewDue.present) {
      map['review_due'] = Variable<String>(reviewDue.value);
    }
    if (plural.present) {
      map['plural'] = Variable<String>(plural.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VocabEntriesCompanion(')
          ..write('uName: $uName, ')
          ..write('lang: $lang, ')
          ..write('wordKey: $wordKey, ')
          ..write('word: $word, ')
          ..write('translation: $translation, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('examplesNativeJson: $examplesNativeJson, ')
          ..write('level: $level, ')
          ..write('status: $status, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('reviewDue: $reviewDue, ')
          ..write('plural: $plural, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GameRecordsTable extends GameRecords
    with TableInfo<$GameRecordsTable, GameRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uNameMeta = const VerificationMeta('uName');
  @override
  late final GeneratedColumn<String> uName = GeneratedColumn<String>(
      'u_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _gameMeta = const VerificationMeta('game');
  @override
  late final GeneratedColumn<String> game = GeneratedColumn<String>(
      'game', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recordKeyMeta =
      const VerificationMeta('recordKey');
  @override
  late final GeneratedColumn<String> recordKey = GeneratedColumn<String>(
      'record_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
      'value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [uName, game, recordKey, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_records';
  @override
  VerificationContext validateIntegrity(Insertable<GameRecordRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('u_name')) {
      context.handle(
          _uNameMeta, uName.isAcceptableOrUnknown(data['u_name']!, _uNameMeta));
    } else if (isInserting) {
      context.missing(_uNameMeta);
    }
    if (data.containsKey('game')) {
      context.handle(
          _gameMeta, game.isAcceptableOrUnknown(data['game']!, _gameMeta));
    } else if (isInserting) {
      context.missing(_gameMeta);
    }
    if (data.containsKey('record_key')) {
      context.handle(_recordKeyMeta,
          recordKey.isAcceptableOrUnknown(data['record_key']!, _recordKeyMeta));
    } else if (isInserting) {
      context.missing(_recordKeyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uName, game, recordKey};
  @override
  GameRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameRecordRow(
      uName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}u_name'])!,
      game: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}game'])!,
      recordKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}record_key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $GameRecordsTable createAlias(String alias) {
    return $GameRecordsTable(attachedDatabase, alias);
  }
}

class GameRecordRow extends DataClass implements Insertable<GameRecordRow> {
  final String uName;
  final String game;
  final String recordKey;
  final int value;
  const GameRecordRow(
      {required this.uName,
      required this.game,
      required this.recordKey,
      required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['u_name'] = Variable<String>(uName);
    map['game'] = Variable<String>(game);
    map['record_key'] = Variable<String>(recordKey);
    map['value'] = Variable<int>(value);
    return map;
  }

  GameRecordsCompanion toCompanion(bool nullToAbsent) {
    return GameRecordsCompanion(
      uName: Value(uName),
      game: Value(game),
      recordKey: Value(recordKey),
      value: Value(value),
    );
  }

  factory GameRecordRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameRecordRow(
      uName: serializer.fromJson<String>(json['uName']),
      game: serializer.fromJson<String>(json['game']),
      recordKey: serializer.fromJson<String>(json['recordKey']),
      value: serializer.fromJson<int>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uName': serializer.toJson<String>(uName),
      'game': serializer.toJson<String>(game),
      'recordKey': serializer.toJson<String>(recordKey),
      'value': serializer.toJson<int>(value),
    };
  }

  GameRecordRow copyWith(
          {String? uName, String? game, String? recordKey, int? value}) =>
      GameRecordRow(
        uName: uName ?? this.uName,
        game: game ?? this.game,
        recordKey: recordKey ?? this.recordKey,
        value: value ?? this.value,
      );
  GameRecordRow copyWithCompanion(GameRecordsCompanion data) {
    return GameRecordRow(
      uName: data.uName.present ? data.uName.value : this.uName,
      game: data.game.present ? data.game.value : this.game,
      recordKey: data.recordKey.present ? data.recordKey.value : this.recordKey,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameRecordRow(')
          ..write('uName: $uName, ')
          ..write('game: $game, ')
          ..write('recordKey: $recordKey, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uName, game, recordKey, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameRecordRow &&
          other.uName == this.uName &&
          other.game == this.game &&
          other.recordKey == this.recordKey &&
          other.value == this.value);
}

class GameRecordsCompanion extends UpdateCompanion<GameRecordRow> {
  final Value<String> uName;
  final Value<String> game;
  final Value<String> recordKey;
  final Value<int> value;
  final Value<int> rowid;
  const GameRecordsCompanion({
    this.uName = const Value.absent(),
    this.game = const Value.absent(),
    this.recordKey = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameRecordsCompanion.insert({
    required String uName,
    required String game,
    required String recordKey,
    required int value,
    this.rowid = const Value.absent(),
  })  : uName = Value(uName),
        game = Value(game),
        recordKey = Value(recordKey),
        value = Value(value);
  static Insertable<GameRecordRow> custom({
    Expression<String>? uName,
    Expression<String>? game,
    Expression<String>? recordKey,
    Expression<int>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uName != null) 'u_name': uName,
      if (game != null) 'game': game,
      if (recordKey != null) 'record_key': recordKey,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameRecordsCompanion copyWith(
      {Value<String>? uName,
      Value<String>? game,
      Value<String>? recordKey,
      Value<int>? value,
      Value<int>? rowid}) {
    return GameRecordsCompanion(
      uName: uName ?? this.uName,
      game: game ?? this.game,
      recordKey: recordKey ?? this.recordKey,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uName.present) {
      map['u_name'] = Variable<String>(uName.value);
    }
    if (game.present) {
      map['game'] = Variable<String>(game.value);
    }
    if (recordKey.present) {
      map['record_key'] = Variable<String>(recordKey.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameRecordsCompanion(')
          ..write('uName: $uName, ')
          ..write('game: $game, ')
          ..write('recordKey: $recordKey, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DbMetaTable extends DbMeta with TableInfo<$DbMetaTable, MetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DbMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _metaKeyMeta =
      const VerificationMeta('metaKey');
  @override
  late final GeneratedColumn<String> metaKey = GeneratedColumn<String>(
      'meta_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _metaValueMeta =
      const VerificationMeta('metaValue');
  @override
  late final GeneratedColumn<String> metaValue = GeneratedColumn<String>(
      'meta_value', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [metaKey, metaValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'db_meta';
  @override
  VerificationContext validateIntegrity(Insertable<MetaRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('meta_key')) {
      context.handle(_metaKeyMeta,
          metaKey.isAcceptableOrUnknown(data['meta_key']!, _metaKeyMeta));
    } else if (isInserting) {
      context.missing(_metaKeyMeta);
    }
    if (data.containsKey('meta_value')) {
      context.handle(_metaValueMeta,
          metaValue.isAcceptableOrUnknown(data['meta_value']!, _metaValueMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {metaKey};
  @override
  MetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaRow(
      metaKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}meta_key'])!,
      metaValue: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}meta_value']),
    );
  }

  @override
  $DbMetaTable createAlias(String alias) {
    return $DbMetaTable(attachedDatabase, alias);
  }
}

class MetaRow extends DataClass implements Insertable<MetaRow> {
  final String metaKey;
  final String? metaValue;
  const MetaRow({required this.metaKey, this.metaValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['meta_key'] = Variable<String>(metaKey);
    if (!nullToAbsent || metaValue != null) {
      map['meta_value'] = Variable<String>(metaValue);
    }
    return map;
  }

  DbMetaCompanion toCompanion(bool nullToAbsent) {
    return DbMetaCompanion(
      metaKey: Value(metaKey),
      metaValue: metaValue == null && nullToAbsent
          ? const Value.absent()
          : Value(metaValue),
    );
  }

  factory MetaRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaRow(
      metaKey: serializer.fromJson<String>(json['metaKey']),
      metaValue: serializer.fromJson<String?>(json['metaValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'metaKey': serializer.toJson<String>(metaKey),
      'metaValue': serializer.toJson<String?>(metaValue),
    };
  }

  MetaRow copyWith(
          {String? metaKey, Value<String?> metaValue = const Value.absent()}) =>
      MetaRow(
        metaKey: metaKey ?? this.metaKey,
        metaValue: metaValue.present ? metaValue.value : this.metaValue,
      );
  MetaRow copyWithCompanion(DbMetaCompanion data) {
    return MetaRow(
      metaKey: data.metaKey.present ? data.metaKey.value : this.metaKey,
      metaValue: data.metaValue.present ? data.metaValue.value : this.metaValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaRow(')
          ..write('metaKey: $metaKey, ')
          ..write('metaValue: $metaValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(metaKey, metaValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaRow &&
          other.metaKey == this.metaKey &&
          other.metaValue == this.metaValue);
}

class DbMetaCompanion extends UpdateCompanion<MetaRow> {
  final Value<String> metaKey;
  final Value<String?> metaValue;
  final Value<int> rowid;
  const DbMetaCompanion({
    this.metaKey = const Value.absent(),
    this.metaValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DbMetaCompanion.insert({
    required String metaKey,
    this.metaValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : metaKey = Value(metaKey);
  static Insertable<MetaRow> custom({
    Expression<String>? metaKey,
    Expression<String>? metaValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (metaKey != null) 'meta_key': metaKey,
      if (metaValue != null) 'meta_value': metaValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DbMetaCompanion copyWith(
      {Value<String>? metaKey, Value<String?>? metaValue, Value<int>? rowid}) {
    return DbMetaCompanion(
      metaKey: metaKey ?? this.metaKey,
      metaValue: metaValue ?? this.metaValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (metaKey.present) {
      map['meta_key'] = Variable<String>(metaKey.value);
    }
    if (metaValue.present) {
      map['meta_value'] = Variable<String>(metaValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DbMetaCompanion(')
          ..write('metaKey: $metaKey, ')
          ..write('metaValue: $metaValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $VocabEntriesTable vocabEntries = $VocabEntriesTable(this);
  late final $GameRecordsTable gameRecords = $GameRecordsTable(this);
  late final $DbMetaTable dbMeta = $DbMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [users, vocabEntries, gameRecords, dbMeta];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String uName,
  Value<String> mLang,
  Value<String> progressJson,
  Value<String> learnedLanguagesJson,
  Value<String> selectedCoursesJson,
  Value<String> legacyLanguageJson,
  Value<int> gameHighscore,
  Value<int> dayStreakCurrent,
  Value<int> dayStreakLongest,
  Value<String?> dayStreakLastDate,
  Value<String?> sourceSha256,
  Value<String?> migratedAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> uName,
  Value<String> mLang,
  Value<String> progressJson,
  Value<String> learnedLanguagesJson,
  Value<String> selectedCoursesJson,
  Value<String> legacyLanguageJson,
  Value<int> gameHighscore,
  Value<int> dayStreakCurrent,
  Value<int> dayStreakLongest,
  Value<String?> dayStreakLastDate,
  Value<String?> sourceSha256,
  Value<String?> migratedAt,
  Value<int> rowid,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uName => $composableBuilder(
      column: $table.uName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mLang => $composableBuilder(
      column: $table.mLang, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get progressJson => $composableBuilder(
      column: $table.progressJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get learnedLanguagesJson => $composableBuilder(
      column: $table.learnedLanguagesJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get selectedCoursesJson => $composableBuilder(
      column: $table.selectedCoursesJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get legacyLanguageJson => $composableBuilder(
      column: $table.legacyLanguageJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get gameHighscore => $composableBuilder(
      column: $table.gameHighscore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayStreakCurrent => $composableBuilder(
      column: $table.dayStreakCurrent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayStreakLongest => $composableBuilder(
      column: $table.dayStreakLongest,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dayStreakLastDate => $composableBuilder(
      column: $table.dayStreakLastDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceSha256 => $composableBuilder(
      column: $table.sourceSha256, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get migratedAt => $composableBuilder(
      column: $table.migratedAt, builder: (column) => ColumnFilters(column));
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uName => $composableBuilder(
      column: $table.uName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mLang => $composableBuilder(
      column: $table.mLang, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get progressJson => $composableBuilder(
      column: $table.progressJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get learnedLanguagesJson => $composableBuilder(
      column: $table.learnedLanguagesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get selectedCoursesJson => $composableBuilder(
      column: $table.selectedCoursesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get legacyLanguageJson => $composableBuilder(
      column: $table.legacyLanguageJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get gameHighscore => $composableBuilder(
      column: $table.gameHighscore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayStreakCurrent => $composableBuilder(
      column: $table.dayStreakCurrent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayStreakLongest => $composableBuilder(
      column: $table.dayStreakLongest,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dayStreakLastDate => $composableBuilder(
      column: $table.dayStreakLastDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceSha256 => $composableBuilder(
      column: $table.sourceSha256,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get migratedAt => $composableBuilder(
      column: $table.migratedAt, builder: (column) => ColumnOrderings(column));
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uName =>
      $composableBuilder(column: $table.uName, builder: (column) => column);

  GeneratedColumn<String> get mLang =>
      $composableBuilder(column: $table.mLang, builder: (column) => column);

  GeneratedColumn<String> get progressJson => $composableBuilder(
      column: $table.progressJson, builder: (column) => column);

  GeneratedColumn<String> get learnedLanguagesJson => $composableBuilder(
      column: $table.learnedLanguagesJson, builder: (column) => column);

  GeneratedColumn<String> get selectedCoursesJson => $composableBuilder(
      column: $table.selectedCoursesJson, builder: (column) => column);

  GeneratedColumn<String> get legacyLanguageJson => $composableBuilder(
      column: $table.legacyLanguageJson, builder: (column) => column);

  GeneratedColumn<int> get gameHighscore => $composableBuilder(
      column: $table.gameHighscore, builder: (column) => column);

  GeneratedColumn<int> get dayStreakCurrent => $composableBuilder(
      column: $table.dayStreakCurrent, builder: (column) => column);

  GeneratedColumn<int> get dayStreakLongest => $composableBuilder(
      column: $table.dayStreakLongest, builder: (column) => column);

  GeneratedColumn<String> get dayStreakLastDate => $composableBuilder(
      column: $table.dayStreakLastDate, builder: (column) => column);

  GeneratedColumn<String> get sourceSha256 => $composableBuilder(
      column: $table.sourceSha256, builder: (column) => column);

  GeneratedColumn<String> get migratedAt => $composableBuilder(
      column: $table.migratedAt, builder: (column) => column);
}

class $$UsersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UsersTable,
    UserRow,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (UserRow, BaseReferences<_$AppDatabase, $UsersTable, UserRow>),
    UserRow,
    PrefetchHooks Function()> {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> uName = const Value.absent(),
            Value<String> mLang = const Value.absent(),
            Value<String> progressJson = const Value.absent(),
            Value<String> learnedLanguagesJson = const Value.absent(),
            Value<String> selectedCoursesJson = const Value.absent(),
            Value<String> legacyLanguageJson = const Value.absent(),
            Value<int> gameHighscore = const Value.absent(),
            Value<int> dayStreakCurrent = const Value.absent(),
            Value<int> dayStreakLongest = const Value.absent(),
            Value<String?> dayStreakLastDate = const Value.absent(),
            Value<String?> sourceSha256 = const Value.absent(),
            Value<String?> migratedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion(
            uName: uName,
            mLang: mLang,
            progressJson: progressJson,
            learnedLanguagesJson: learnedLanguagesJson,
            selectedCoursesJson: selectedCoursesJson,
            legacyLanguageJson: legacyLanguageJson,
            gameHighscore: gameHighscore,
            dayStreakCurrent: dayStreakCurrent,
            dayStreakLongest: dayStreakLongest,
            dayStreakLastDate: dayStreakLastDate,
            sourceSha256: sourceSha256,
            migratedAt: migratedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String uName,
            Value<String> mLang = const Value.absent(),
            Value<String> progressJson = const Value.absent(),
            Value<String> learnedLanguagesJson = const Value.absent(),
            Value<String> selectedCoursesJson = const Value.absent(),
            Value<String> legacyLanguageJson = const Value.absent(),
            Value<int> gameHighscore = const Value.absent(),
            Value<int> dayStreakCurrent = const Value.absent(),
            Value<int> dayStreakLongest = const Value.absent(),
            Value<String?> dayStreakLastDate = const Value.absent(),
            Value<String?> sourceSha256 = const Value.absent(),
            Value<String?> migratedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion.insert(
            uName: uName,
            mLang: mLang,
            progressJson: progressJson,
            learnedLanguagesJson: learnedLanguagesJson,
            selectedCoursesJson: selectedCoursesJson,
            legacyLanguageJson: legacyLanguageJson,
            gameHighscore: gameHighscore,
            dayStreakCurrent: dayStreakCurrent,
            dayStreakLongest: dayStreakLongest,
            dayStreakLastDate: dayStreakLastDate,
            sourceSha256: sourceSha256,
            migratedAt: migratedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$UsersTable, UserRow>(table),
                    BaseReferences<_$AppDatabase, $UsersTable, UserRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UsersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UsersTable,
    UserRow,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (UserRow, BaseReferences<_$AppDatabase, $UsersTable, UserRow>),
    UserRow,
    PrefetchHooks Function()>;
typedef $$VocabEntriesTableCreateCompanionBuilder = VocabEntriesCompanion
    Function({
  required String uName,
  required String lang,
  required String wordKey,
  required String word,
  required String translation,
  Value<String> examplesJson,
  Value<String> examplesNativeJson,
  Value<int> level,
  Value<String> status,
  Value<String?> lastReviewed,
  Value<String?> reviewDue,
  Value<String?> plural,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$VocabEntriesTableUpdateCompanionBuilder = VocabEntriesCompanion
    Function({
  Value<String> uName,
  Value<String> lang,
  Value<String> wordKey,
  Value<String> word,
  Value<String> translation,
  Value<String> examplesJson,
  Value<String> examplesNativeJson,
  Value<int> level,
  Value<String> status,
  Value<String?> lastReviewed,
  Value<String?> reviewDue,
  Value<String?> plural,
  Value<String?> note,
  Value<int> rowid,
});

class $$VocabEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $VocabEntriesTable> {
  $$VocabEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uName => $composableBuilder(
      column: $table.uName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lang => $composableBuilder(
      column: $table.lang, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wordKey => $composableBuilder(
      column: $table.wordKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get word => $composableBuilder(
      column: $table.word, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get translation => $composableBuilder(
      column: $table.translation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get examplesJson => $composableBuilder(
      column: $table.examplesJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get examplesNativeJson => $composableBuilder(
      column: $table.examplesNativeJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastReviewed => $composableBuilder(
      column: $table.lastReviewed, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reviewDue => $composableBuilder(
      column: $table.reviewDue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get plural => $composableBuilder(
      column: $table.plural, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));
}

class $$VocabEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $VocabEntriesTable> {
  $$VocabEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uName => $composableBuilder(
      column: $table.uName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lang => $composableBuilder(
      column: $table.lang, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wordKey => $composableBuilder(
      column: $table.wordKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get word => $composableBuilder(
      column: $table.word, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get translation => $composableBuilder(
      column: $table.translation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get examplesJson => $composableBuilder(
      column: $table.examplesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get examplesNativeJson => $composableBuilder(
      column: $table.examplesNativeJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastReviewed => $composableBuilder(
      column: $table.lastReviewed,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reviewDue => $composableBuilder(
      column: $table.reviewDue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get plural => $composableBuilder(
      column: $table.plural, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));
}

class $$VocabEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VocabEntriesTable> {
  $$VocabEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uName =>
      $composableBuilder(column: $table.uName, builder: (column) => column);

  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<String> get wordKey =>
      $composableBuilder(column: $table.wordKey, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get translation => $composableBuilder(
      column: $table.translation, builder: (column) => column);

  GeneratedColumn<String> get examplesJson => $composableBuilder(
      column: $table.examplesJson, builder: (column) => column);

  GeneratedColumn<String> get examplesNativeJson => $composableBuilder(
      column: $table.examplesNativeJson, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastReviewed => $composableBuilder(
      column: $table.lastReviewed, builder: (column) => column);

  GeneratedColumn<String> get reviewDue =>
      $composableBuilder(column: $table.reviewDue, builder: (column) => column);

  GeneratedColumn<String> get plural =>
      $composableBuilder(column: $table.plural, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$VocabEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VocabEntriesTable,
    VocabRow,
    $$VocabEntriesTableFilterComposer,
    $$VocabEntriesTableOrderingComposer,
    $$VocabEntriesTableAnnotationComposer,
    $$VocabEntriesTableCreateCompanionBuilder,
    $$VocabEntriesTableUpdateCompanionBuilder,
    (VocabRow, BaseReferences<_$AppDatabase, $VocabEntriesTable, VocabRow>),
    VocabRow,
    PrefetchHooks Function()> {
  $$VocabEntriesTableTableManager(_$AppDatabase db, $VocabEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VocabEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VocabEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VocabEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> uName = const Value.absent(),
            Value<String> lang = const Value.absent(),
            Value<String> wordKey = const Value.absent(),
            Value<String> word = const Value.absent(),
            Value<String> translation = const Value.absent(),
            Value<String> examplesJson = const Value.absent(),
            Value<String> examplesNativeJson = const Value.absent(),
            Value<int> level = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> lastReviewed = const Value.absent(),
            Value<String?> reviewDue = const Value.absent(),
            Value<String?> plural = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VocabEntriesCompanion(
            uName: uName,
            lang: lang,
            wordKey: wordKey,
            word: word,
            translation: translation,
            examplesJson: examplesJson,
            examplesNativeJson: examplesNativeJson,
            level: level,
            status: status,
            lastReviewed: lastReviewed,
            reviewDue: reviewDue,
            plural: plural,
            note: note,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String uName,
            required String lang,
            required String wordKey,
            required String word,
            required String translation,
            Value<String> examplesJson = const Value.absent(),
            Value<String> examplesNativeJson = const Value.absent(),
            Value<int> level = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> lastReviewed = const Value.absent(),
            Value<String?> reviewDue = const Value.absent(),
            Value<String?> plural = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VocabEntriesCompanion.insert(
            uName: uName,
            lang: lang,
            wordKey: wordKey,
            word: word,
            translation: translation,
            examplesJson: examplesJson,
            examplesNativeJson: examplesNativeJson,
            level: level,
            status: status,
            lastReviewed: lastReviewed,
            reviewDue: reviewDue,
            plural: plural,
            note: note,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$VocabEntriesTable, VocabRow>(table),
                    BaseReferences<_$AppDatabase, $VocabEntriesTable, VocabRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$VocabEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VocabEntriesTable,
    VocabRow,
    $$VocabEntriesTableFilterComposer,
    $$VocabEntriesTableOrderingComposer,
    $$VocabEntriesTableAnnotationComposer,
    $$VocabEntriesTableCreateCompanionBuilder,
    $$VocabEntriesTableUpdateCompanionBuilder,
    (VocabRow, BaseReferences<_$AppDatabase, $VocabEntriesTable, VocabRow>),
    VocabRow,
    PrefetchHooks Function()>;
typedef $$GameRecordsTableCreateCompanionBuilder = GameRecordsCompanion
    Function({
  required String uName,
  required String game,
  required String recordKey,
  required int value,
  Value<int> rowid,
});
typedef $$GameRecordsTableUpdateCompanionBuilder = GameRecordsCompanion
    Function({
  Value<String> uName,
  Value<String> game,
  Value<String> recordKey,
  Value<int> value,
  Value<int> rowid,
});

class $$GameRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $GameRecordsTable> {
  $$GameRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uName => $composableBuilder(
      column: $table.uName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get game => $composableBuilder(
      column: $table.game, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordKey => $composableBuilder(
      column: $table.recordKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$GameRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameRecordsTable> {
  $$GameRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uName => $composableBuilder(
      column: $table.uName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get game => $composableBuilder(
      column: $table.game, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordKey => $composableBuilder(
      column: $table.recordKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$GameRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameRecordsTable> {
  $$GameRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uName =>
      $composableBuilder(column: $table.uName, builder: (column) => column);

  GeneratedColumn<String> get game =>
      $composableBuilder(column: $table.game, builder: (column) => column);

  GeneratedColumn<String> get recordKey =>
      $composableBuilder(column: $table.recordKey, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$GameRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GameRecordsTable,
    GameRecordRow,
    $$GameRecordsTableFilterComposer,
    $$GameRecordsTableOrderingComposer,
    $$GameRecordsTableAnnotationComposer,
    $$GameRecordsTableCreateCompanionBuilder,
    $$GameRecordsTableUpdateCompanionBuilder,
    (
      GameRecordRow,
      BaseReferences<_$AppDatabase, $GameRecordsTable, GameRecordRow>
    ),
    GameRecordRow,
    PrefetchHooks Function()> {
  $$GameRecordsTableTableManager(_$AppDatabase db, $GameRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> uName = const Value.absent(),
            Value<String> game = const Value.absent(),
            Value<String> recordKey = const Value.absent(),
            Value<int> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GameRecordsCompanion(
            uName: uName,
            game: game,
            recordKey: recordKey,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String uName,
            required String game,
            required String recordKey,
            required int value,
            Value<int> rowid = const Value.absent(),
          }) =>
              GameRecordsCompanion.insert(
            uName: uName,
            game: game,
            recordKey: recordKey,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$GameRecordsTable, GameRecordRow>(table),
                    BaseReferences<_$AppDatabase, $GameRecordsTable,
                        GameRecordRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GameRecordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GameRecordsTable,
    GameRecordRow,
    $$GameRecordsTableFilterComposer,
    $$GameRecordsTableOrderingComposer,
    $$GameRecordsTableAnnotationComposer,
    $$GameRecordsTableCreateCompanionBuilder,
    $$GameRecordsTableUpdateCompanionBuilder,
    (
      GameRecordRow,
      BaseReferences<_$AppDatabase, $GameRecordsTable, GameRecordRow>
    ),
    GameRecordRow,
    PrefetchHooks Function()>;
typedef $$DbMetaTableCreateCompanionBuilder = DbMetaCompanion Function({
  required String metaKey,
  Value<String?> metaValue,
  Value<int> rowid,
});
typedef $$DbMetaTableUpdateCompanionBuilder = DbMetaCompanion Function({
  Value<String> metaKey,
  Value<String?> metaValue,
  Value<int> rowid,
});

class $$DbMetaTableFilterComposer
    extends Composer<_$AppDatabase, $DbMetaTable> {
  $$DbMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get metaKey => $composableBuilder(
      column: $table.metaKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metaValue => $composableBuilder(
      column: $table.metaValue, builder: (column) => ColumnFilters(column));
}

class $$DbMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $DbMetaTable> {
  $$DbMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get metaKey => $composableBuilder(
      column: $table.metaKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metaValue => $composableBuilder(
      column: $table.metaValue, builder: (column) => ColumnOrderings(column));
}

class $$DbMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $DbMetaTable> {
  $$DbMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get metaKey =>
      $composableBuilder(column: $table.metaKey, builder: (column) => column);

  GeneratedColumn<String> get metaValue =>
      $composableBuilder(column: $table.metaValue, builder: (column) => column);
}

class $$DbMetaTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DbMetaTable,
    MetaRow,
    $$DbMetaTableFilterComposer,
    $$DbMetaTableOrderingComposer,
    $$DbMetaTableAnnotationComposer,
    $$DbMetaTableCreateCompanionBuilder,
    $$DbMetaTableUpdateCompanionBuilder,
    (MetaRow, BaseReferences<_$AppDatabase, $DbMetaTable, MetaRow>),
    MetaRow,
    PrefetchHooks Function()> {
  $$DbMetaTableTableManager(_$AppDatabase db, $DbMetaTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DbMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DbMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DbMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> metaKey = const Value.absent(),
            Value<String?> metaValue = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DbMetaCompanion(
            metaKey: metaKey,
            metaValue: metaValue,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String metaKey,
            Value<String?> metaValue = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DbMetaCompanion.insert(
            metaKey: metaKey,
            metaValue: metaValue,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DbMetaTable, MetaRow>(table),
                    BaseReferences<_$AppDatabase, $DbMetaTable, MetaRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DbMetaTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DbMetaTable,
    MetaRow,
    $$DbMetaTableFilterComposer,
    $$DbMetaTableOrderingComposer,
    $$DbMetaTableAnnotationComposer,
    $$DbMetaTableCreateCompanionBuilder,
    $$DbMetaTableUpdateCompanionBuilder,
    (MetaRow, BaseReferences<_$AppDatabase, $DbMetaTable, MetaRow>),
    MetaRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$VocabEntriesTableTableManager get vocabEntries =>
      $$VocabEntriesTableTableManager(_db, _db.vocabEntries);
  $$GameRecordsTableTableManager get gameRecords =>
      $$GameRecordsTableTableManager(_db, _db.gameRecords);
  $$DbMetaTableTableManager get dbMeta =>
      $$DbMetaTableTableManager(_db, _db.dbMeta);
}
