import 'package:drift/drift.dart';
import 'package:fitai/core/database/app_database.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_draft.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_set_draft_repository.dart';

class DriftWorkoutSetDraftRepository implements WorkoutSetDraftRepository {
  const DriftWorkoutSetDraftRepository(this._database, this._auth);

  final AppDatabase _database;
  final AuthRepository _auth;

  Future<String> _subject() async {
    final result = await _auth.currentSubject();
    return result.fold(
      (failure) => throw StateError('Unable to identify the current user.'),
      (subject) => subject ?? (throw StateError('No authenticated user.')),
    );
  }

  @override
  Future<List<WorkoutSetDraft>> list(String workoutId) async {
    final userId = await _subject();
    final rows = await (_database.select(
      _database.workoutSetDraftsTable,
    )..where((row) => row.userId.equals(userId) & row.workoutId.equals(workoutId))).get();
    return rows
        .map(
          (row) => WorkoutSetDraft(
            workoutId: row.workoutId,
            plannedExerciseId: row.plannedExerciseId,
            plannedSetId: row.plannedSetId,
            startedAtMs: row.startedAtMs,
            lastOpenedAtMs: row.lastOpenedAtMs,
            finishedAtMs: row.finishedAtMs,
            repetitions: row.repetitions,
            weightKg: row.weightKg,
            executionId: row.executionId,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> save(WorkoutSetDraft draft) async {
    final userId = await _subject();
    await _database
        .into(_database.workoutSetDraftsTable)
        .insertOnConflictUpdate(
          WorkoutSetDraftsTableCompanion.insert(
            userId: userId,
            workoutId: draft.workoutId,
            plannedExerciseId: draft.plannedExerciseId,
            plannedSetId: draft.plannedSetId,
            startedAtMs: draft.startedAtMs,
            lastOpenedAtMs: draft.lastOpenedAtMs,
            finishedAtMs: Value(draft.finishedAtMs),
            repetitions: Value(draft.repetitions),
            weightKg: Value(draft.weightKg),
            executionId: Value(draft.executionId),
          ),
        );
  }

  @override
  Future<void> delete(String workoutId, String plannedSetId) async {
    final userId = await _subject();
    await (_database.delete(_database.workoutSetDraftsTable)..where(
          (row) => row.userId.equals(userId) & row.workoutId.equals(workoutId) & row.plannedSetId.equals(plannedSetId),
        ))
        .go();
  }
}
