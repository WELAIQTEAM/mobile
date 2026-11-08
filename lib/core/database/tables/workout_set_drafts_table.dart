import 'package:drift/drift.dart';

class WorkoutSetDraftsTable extends Table {
  @override
  String get tableName => 'workout_set_drafts';

  TextColumn get userId => text()();
  TextColumn get workoutId => text()();
  TextColumn get plannedExerciseId => text()();
  TextColumn get plannedSetId => text()();
  IntColumn get startedAtMs => integer()();
  IntColumn get lastOpenedAtMs => integer()();
  IntColumn get finishedAtMs => integer().nullable()();
  IntColumn get repetitions => integer().nullable()();
  IntColumn get weightKg => integer().nullable()();
  TextColumn get executionId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {userId, workoutId, plannedSetId};
}
