// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WorkoutSetDraftsTableTable extends WorkoutSetDraftsTable
    with TableInfo<$WorkoutSetDraftsTableTable, WorkoutSetDraftsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetDraftsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedExerciseIdMeta = const VerificationMeta(
    'plannedExerciseId',
  );
  @override
  late final GeneratedColumn<String> plannedExerciseId =
      GeneratedColumn<String>(
        'planned_exercise_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _plannedSetIdMeta = const VerificationMeta(
    'plannedSetId',
  );
  @override
  late final GeneratedColumn<String> plannedSetId = GeneratedColumn<String>(
    'planned_set_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMsMeta = const VerificationMeta(
    'startedAtMs',
  );
  @override
  late final GeneratedColumn<int> startedAtMs = GeneratedColumn<int>(
    'started_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOpenedAtMsMeta = const VerificationMeta(
    'lastOpenedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastOpenedAtMs = GeneratedColumn<int>(
    'last_opened_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMsMeta = const VerificationMeta(
    'finishedAtMs',
  );
  @override
  late final GeneratedColumn<int> finishedAtMs = GeneratedColumn<int>(
    'finished_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<int> weightKg = GeneratedColumn<int>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _executionIdMeta = const VerificationMeta(
    'executionId',
  );
  @override
  late final GeneratedColumn<String> executionId = GeneratedColumn<String>(
    'execution_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    workoutId,
    plannedExerciseId,
    plannedSetId,
    startedAtMs,
    lastOpenedAtMs,
    finishedAtMs,
    repetitions,
    weightKg,
    executionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_set_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSetDraftsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('planned_exercise_id')) {
      context.handle(
        _plannedExerciseIdMeta,
        plannedExerciseId.isAcceptableOrUnknown(
          data['planned_exercise_id']!,
          _plannedExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedExerciseIdMeta);
    }
    if (data.containsKey('planned_set_id')) {
      context.handle(
        _plannedSetIdMeta,
        plannedSetId.isAcceptableOrUnknown(
          data['planned_set_id']!,
          _plannedSetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedSetIdMeta);
    }
    if (data.containsKey('started_at_ms')) {
      context.handle(
        _startedAtMsMeta,
        startedAtMs.isAcceptableOrUnknown(
          data['started_at_ms']!,
          _startedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMsMeta);
    }
    if (data.containsKey('last_opened_at_ms')) {
      context.handle(
        _lastOpenedAtMsMeta,
        lastOpenedAtMs.isAcceptableOrUnknown(
          data['last_opened_at_ms']!,
          _lastOpenedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastOpenedAtMsMeta);
    }
    if (data.containsKey('finished_at_ms')) {
      context.handle(
        _finishedAtMsMeta,
        finishedAtMs.isAcceptableOrUnknown(
          data['finished_at_ms']!,
          _finishedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('execution_id')) {
      context.handle(
        _executionIdMeta,
        executionId.isAcceptableOrUnknown(
          data['execution_id']!,
          _executionIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, workoutId, plannedSetId};
  @override
  WorkoutSetDraftsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSetDraftsTableData(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      plannedExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_exercise_id'],
      )!,
      plannedSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_set_id'],
      )!,
      startedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_ms'],
      )!,
      lastOpenedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_opened_at_ms'],
      )!,
      finishedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_at_ms'],
      ),
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_kg'],
      ),
      executionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}execution_id'],
      ),
    );
  }

  @override
  $WorkoutSetDraftsTableTable createAlias(String alias) {
    return $WorkoutSetDraftsTableTable(attachedDatabase, alias);
  }
}

class WorkoutSetDraftsTableData extends DataClass
    implements Insertable<WorkoutSetDraftsTableData> {
  final String userId;
  final String workoutId;
  final String plannedExerciseId;
  final String plannedSetId;
  final int startedAtMs;
  final int lastOpenedAtMs;
  final int? finishedAtMs;
  final int? repetitions;
  final int? weightKg;
  final String? executionId;
  const WorkoutSetDraftsTableData({
    required this.userId,
    required this.workoutId,
    required this.plannedExerciseId,
    required this.plannedSetId,
    required this.startedAtMs,
    required this.lastOpenedAtMs,
    this.finishedAtMs,
    this.repetitions,
    this.weightKg,
    this.executionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['workout_id'] = Variable<String>(workoutId);
    map['planned_exercise_id'] = Variable<String>(plannedExerciseId);
    map['planned_set_id'] = Variable<String>(plannedSetId);
    map['started_at_ms'] = Variable<int>(startedAtMs);
    map['last_opened_at_ms'] = Variable<int>(lastOpenedAtMs);
    if (!nullToAbsent || finishedAtMs != null) {
      map['finished_at_ms'] = Variable<int>(finishedAtMs);
    }
    if (!nullToAbsent || repetitions != null) {
      map['repetitions'] = Variable<int>(repetitions);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<int>(weightKg);
    }
    if (!nullToAbsent || executionId != null) {
      map['execution_id'] = Variable<String>(executionId);
    }
    return map;
  }

  WorkoutSetDraftsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetDraftsTableCompanion(
      userId: Value(userId),
      workoutId: Value(workoutId),
      plannedExerciseId: Value(plannedExerciseId),
      plannedSetId: Value(plannedSetId),
      startedAtMs: Value(startedAtMs),
      lastOpenedAtMs: Value(lastOpenedAtMs),
      finishedAtMs: finishedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAtMs),
      repetitions: repetitions == null && nullToAbsent
          ? const Value.absent()
          : Value(repetitions),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      executionId: executionId == null && nullToAbsent
          ? const Value.absent()
          : Value(executionId),
    );
  }

  factory WorkoutSetDraftsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSetDraftsTableData(
      userId: serializer.fromJson<String>(json['userId']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      plannedExerciseId: serializer.fromJson<String>(json['plannedExerciseId']),
      plannedSetId: serializer.fromJson<String>(json['plannedSetId']),
      startedAtMs: serializer.fromJson<int>(json['startedAtMs']),
      lastOpenedAtMs: serializer.fromJson<int>(json['lastOpenedAtMs']),
      finishedAtMs: serializer.fromJson<int?>(json['finishedAtMs']),
      repetitions: serializer.fromJson<int?>(json['repetitions']),
      weightKg: serializer.fromJson<int?>(json['weightKg']),
      executionId: serializer.fromJson<String?>(json['executionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'workoutId': serializer.toJson<String>(workoutId),
      'plannedExerciseId': serializer.toJson<String>(plannedExerciseId),
      'plannedSetId': serializer.toJson<String>(plannedSetId),
      'startedAtMs': serializer.toJson<int>(startedAtMs),
      'lastOpenedAtMs': serializer.toJson<int>(lastOpenedAtMs),
      'finishedAtMs': serializer.toJson<int?>(finishedAtMs),
      'repetitions': serializer.toJson<int?>(repetitions),
      'weightKg': serializer.toJson<int?>(weightKg),
      'executionId': serializer.toJson<String?>(executionId),
    };
  }

  WorkoutSetDraftsTableData copyWith({
    String? userId,
    String? workoutId,
    String? plannedExerciseId,
    String? plannedSetId,
    int? startedAtMs,
    int? lastOpenedAtMs,
    Value<int?> finishedAtMs = const Value.absent(),
    Value<int?> repetitions = const Value.absent(),
    Value<int?> weightKg = const Value.absent(),
    Value<String?> executionId = const Value.absent(),
  }) => WorkoutSetDraftsTableData(
    userId: userId ?? this.userId,
    workoutId: workoutId ?? this.workoutId,
    plannedExerciseId: plannedExerciseId ?? this.plannedExerciseId,
    plannedSetId: plannedSetId ?? this.plannedSetId,
    startedAtMs: startedAtMs ?? this.startedAtMs,
    lastOpenedAtMs: lastOpenedAtMs ?? this.lastOpenedAtMs,
    finishedAtMs: finishedAtMs.present ? finishedAtMs.value : this.finishedAtMs,
    repetitions: repetitions.present ? repetitions.value : this.repetitions,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    executionId: executionId.present ? executionId.value : this.executionId,
  );
  WorkoutSetDraftsTableData copyWithCompanion(
    WorkoutSetDraftsTableCompanion data,
  ) {
    return WorkoutSetDraftsTableData(
      userId: data.userId.present ? data.userId.value : this.userId,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      plannedExerciseId: data.plannedExerciseId.present
          ? data.plannedExerciseId.value
          : this.plannedExerciseId,
      plannedSetId: data.plannedSetId.present
          ? data.plannedSetId.value
          : this.plannedSetId,
      startedAtMs: data.startedAtMs.present
          ? data.startedAtMs.value
          : this.startedAtMs,
      lastOpenedAtMs: data.lastOpenedAtMs.present
          ? data.lastOpenedAtMs.value
          : this.lastOpenedAtMs,
      finishedAtMs: data.finishedAtMs.present
          ? data.finishedAtMs.value
          : this.finishedAtMs,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      executionId: data.executionId.present
          ? data.executionId.value
          : this.executionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetDraftsTableData(')
          ..write('userId: $userId, ')
          ..write('workoutId: $workoutId, ')
          ..write('plannedExerciseId: $plannedExerciseId, ')
          ..write('plannedSetId: $plannedSetId, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('lastOpenedAtMs: $lastOpenedAtMs, ')
          ..write('finishedAtMs: $finishedAtMs, ')
          ..write('repetitions: $repetitions, ')
          ..write('weightKg: $weightKg, ')
          ..write('executionId: $executionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    workoutId,
    plannedExerciseId,
    plannedSetId,
    startedAtMs,
    lastOpenedAtMs,
    finishedAtMs,
    repetitions,
    weightKg,
    executionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSetDraftsTableData &&
          other.userId == this.userId &&
          other.workoutId == this.workoutId &&
          other.plannedExerciseId == this.plannedExerciseId &&
          other.plannedSetId == this.plannedSetId &&
          other.startedAtMs == this.startedAtMs &&
          other.lastOpenedAtMs == this.lastOpenedAtMs &&
          other.finishedAtMs == this.finishedAtMs &&
          other.repetitions == this.repetitions &&
          other.weightKg == this.weightKg &&
          other.executionId == this.executionId);
}

class WorkoutSetDraftsTableCompanion
    extends UpdateCompanion<WorkoutSetDraftsTableData> {
  final Value<String> userId;
  final Value<String> workoutId;
  final Value<String> plannedExerciseId;
  final Value<String> plannedSetId;
  final Value<int> startedAtMs;
  final Value<int> lastOpenedAtMs;
  final Value<int?> finishedAtMs;
  final Value<int?> repetitions;
  final Value<int?> weightKg;
  final Value<String?> executionId;
  final Value<int> rowid;
  const WorkoutSetDraftsTableCompanion({
    this.userId = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.plannedExerciseId = const Value.absent(),
    this.plannedSetId = const Value.absent(),
    this.startedAtMs = const Value.absent(),
    this.lastOpenedAtMs = const Value.absent(),
    this.finishedAtMs = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.executionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetDraftsTableCompanion.insert({
    required String userId,
    required String workoutId,
    required String plannedExerciseId,
    required String plannedSetId,
    required int startedAtMs,
    required int lastOpenedAtMs,
    this.finishedAtMs = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.executionId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       workoutId = Value(workoutId),
       plannedExerciseId = Value(plannedExerciseId),
       plannedSetId = Value(plannedSetId),
       startedAtMs = Value(startedAtMs),
       lastOpenedAtMs = Value(lastOpenedAtMs);
  static Insertable<WorkoutSetDraftsTableData> custom({
    Expression<String>? userId,
    Expression<String>? workoutId,
    Expression<String>? plannedExerciseId,
    Expression<String>? plannedSetId,
    Expression<int>? startedAtMs,
    Expression<int>? lastOpenedAtMs,
    Expression<int>? finishedAtMs,
    Expression<int>? repetitions,
    Expression<int>? weightKg,
    Expression<String>? executionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (workoutId != null) 'workout_id': workoutId,
      if (plannedExerciseId != null) 'planned_exercise_id': plannedExerciseId,
      if (plannedSetId != null) 'planned_set_id': plannedSetId,
      if (startedAtMs != null) 'started_at_ms': startedAtMs,
      if (lastOpenedAtMs != null) 'last_opened_at_ms': lastOpenedAtMs,
      if (finishedAtMs != null) 'finished_at_ms': finishedAtMs,
      if (repetitions != null) 'repetitions': repetitions,
      if (weightKg != null) 'weight_kg': weightKg,
      if (executionId != null) 'execution_id': executionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetDraftsTableCompanion copyWith({
    Value<String>? userId,
    Value<String>? workoutId,
    Value<String>? plannedExerciseId,
    Value<String>? plannedSetId,
    Value<int>? startedAtMs,
    Value<int>? lastOpenedAtMs,
    Value<int?>? finishedAtMs,
    Value<int?>? repetitions,
    Value<int?>? weightKg,
    Value<String?>? executionId,
    Value<int>? rowid,
  }) {
    return WorkoutSetDraftsTableCompanion(
      userId: userId ?? this.userId,
      workoutId: workoutId ?? this.workoutId,
      plannedExerciseId: plannedExerciseId ?? this.plannedExerciseId,
      plannedSetId: plannedSetId ?? this.plannedSetId,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      lastOpenedAtMs: lastOpenedAtMs ?? this.lastOpenedAtMs,
      finishedAtMs: finishedAtMs ?? this.finishedAtMs,
      repetitions: repetitions ?? this.repetitions,
      weightKg: weightKg ?? this.weightKg,
      executionId: executionId ?? this.executionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (plannedExerciseId.present) {
      map['planned_exercise_id'] = Variable<String>(plannedExerciseId.value);
    }
    if (plannedSetId.present) {
      map['planned_set_id'] = Variable<String>(plannedSetId.value);
    }
    if (startedAtMs.present) {
      map['started_at_ms'] = Variable<int>(startedAtMs.value);
    }
    if (lastOpenedAtMs.present) {
      map['last_opened_at_ms'] = Variable<int>(lastOpenedAtMs.value);
    }
    if (finishedAtMs.present) {
      map['finished_at_ms'] = Variable<int>(finishedAtMs.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<int>(weightKg.value);
    }
    if (executionId.present) {
      map['execution_id'] = Variable<String>(executionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetDraftsTableCompanion(')
          ..write('userId: $userId, ')
          ..write('workoutId: $workoutId, ')
          ..write('plannedExerciseId: $plannedExerciseId, ')
          ..write('plannedSetId: $plannedSetId, ')
          ..write('startedAtMs: $startedAtMs, ')
          ..write('lastOpenedAtMs: $lastOpenedAtMs, ')
          ..write('finishedAtMs: $finishedAtMs, ')
          ..write('repetitions: $repetitions, ')
          ..write('weightKg: $weightKg, ')
          ..write('executionId: $executionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WorkoutSetDraftsTableTable workoutSetDraftsTable =
      $WorkoutSetDraftsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [workoutSetDraftsTable];
}

typedef $$WorkoutSetDraftsTableTableCreateCompanionBuilder =
    WorkoutSetDraftsTableCompanion Function({
      required String userId,
      required String workoutId,
      required String plannedExerciseId,
      required String plannedSetId,
      required int startedAtMs,
      required int lastOpenedAtMs,
      Value<int?> finishedAtMs,
      Value<int?> repetitions,
      Value<int?> weightKg,
      Value<String?> executionId,
      Value<int> rowid,
    });
typedef $$WorkoutSetDraftsTableTableUpdateCompanionBuilder =
    WorkoutSetDraftsTableCompanion Function({
      Value<String> userId,
      Value<String> workoutId,
      Value<String> plannedExerciseId,
      Value<String> plannedSetId,
      Value<int> startedAtMs,
      Value<int> lastOpenedAtMs,
      Value<int?> finishedAtMs,
      Value<int?> repetitions,
      Value<int?> weightKg,
      Value<String?> executionId,
      Value<int> rowid,
    });

class $$WorkoutSetDraftsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSetDraftsTableTable> {
  $$WorkoutSetDraftsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plannedExerciseId => $composableBuilder(
    column: $table.plannedExerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plannedSetId => $composableBuilder(
    column: $table.plannedSetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastOpenedAtMs => $composableBuilder(
    column: $table.lastOpenedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get executionId => $composableBuilder(
    column: $table.executionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkoutSetDraftsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSetDraftsTableTable> {
  $$WorkoutSetDraftsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedExerciseId => $composableBuilder(
    column: $table.plannedExerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plannedSetId => $composableBuilder(
    column: $table.plannedSetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastOpenedAtMs => $composableBuilder(
    column: $table.lastOpenedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get executionId => $composableBuilder(
    column: $table.executionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutSetDraftsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSetDraftsTableTable> {
  $$WorkoutSetDraftsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<String> get plannedExerciseId => $composableBuilder(
    column: $table.plannedExerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plannedSetId => $composableBuilder(
    column: $table.plannedSetId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAtMs => $composableBuilder(
    column: $table.startedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastOpenedAtMs => $composableBuilder(
    column: $table.lastOpenedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get finishedAtMs => $composableBuilder(
    column: $table.finishedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get executionId => $composableBuilder(
    column: $table.executionId,
    builder: (column) => column,
  );
}

class $$WorkoutSetDraftsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSetDraftsTableTable,
          WorkoutSetDraftsTableData,
          $$WorkoutSetDraftsTableTableFilterComposer,
          $$WorkoutSetDraftsTableTableOrderingComposer,
          $$WorkoutSetDraftsTableTableAnnotationComposer,
          $$WorkoutSetDraftsTableTableCreateCompanionBuilder,
          $$WorkoutSetDraftsTableTableUpdateCompanionBuilder,
          (
            WorkoutSetDraftsTableData,
            BaseReferences<
              _$AppDatabase,
              $WorkoutSetDraftsTableTable,
              WorkoutSetDraftsTableData
            >,
          ),
          WorkoutSetDraftsTableData,
          PrefetchHooks Function()
        > {
  $$WorkoutSetDraftsTableTableTableManager(
    _$AppDatabase db,
    $WorkoutSetDraftsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSetDraftsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WorkoutSetDraftsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutSetDraftsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> workoutId = const Value.absent(),
                Value<String> plannedExerciseId = const Value.absent(),
                Value<String> plannedSetId = const Value.absent(),
                Value<int> startedAtMs = const Value.absent(),
                Value<int> lastOpenedAtMs = const Value.absent(),
                Value<int?> finishedAtMs = const Value.absent(),
                Value<int?> repetitions = const Value.absent(),
                Value<int?> weightKg = const Value.absent(),
                Value<String?> executionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetDraftsTableCompanion(
                userId: userId,
                workoutId: workoutId,
                plannedExerciseId: plannedExerciseId,
                plannedSetId: plannedSetId,
                startedAtMs: startedAtMs,
                lastOpenedAtMs: lastOpenedAtMs,
                finishedAtMs: finishedAtMs,
                repetitions: repetitions,
                weightKg: weightKg,
                executionId: executionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String workoutId,
                required String plannedExerciseId,
                required String plannedSetId,
                required int startedAtMs,
                required int lastOpenedAtMs,
                Value<int?> finishedAtMs = const Value.absent(),
                Value<int?> repetitions = const Value.absent(),
                Value<int?> weightKg = const Value.absent(),
                Value<String?> executionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetDraftsTableCompanion.insert(
                userId: userId,
                workoutId: workoutId,
                plannedExerciseId: plannedExerciseId,
                plannedSetId: plannedSetId,
                startedAtMs: startedAtMs,
                lastOpenedAtMs: lastOpenedAtMs,
                finishedAtMs: finishedAtMs,
                repetitions: repetitions,
                weightKg: weightKg,
                executionId: executionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutSetDraftsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSetDraftsTableTable,
      WorkoutSetDraftsTableData,
      $$WorkoutSetDraftsTableTableFilterComposer,
      $$WorkoutSetDraftsTableTableOrderingComposer,
      $$WorkoutSetDraftsTableTableAnnotationComposer,
      $$WorkoutSetDraftsTableTableCreateCompanionBuilder,
      $$WorkoutSetDraftsTableTableUpdateCompanionBuilder,
      (
        WorkoutSetDraftsTableData,
        BaseReferences<
          _$AppDatabase,
          $WorkoutSetDraftsTableTable,
          WorkoutSetDraftsTableData
        >,
      ),
      WorkoutSetDraftsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WorkoutSetDraftsTableTableTableManager get workoutSetDraftsTable =>
      $$WorkoutSetDraftsTableTableTableManager(_db, _db.workoutSetDraftsTable);
}
