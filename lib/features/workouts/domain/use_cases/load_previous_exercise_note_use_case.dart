import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_previous_exercise_note_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_history.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class LoadPreviousExerciseNoteUseCase {
  const LoadPreviousExerciseNoteUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<LoadPreviousExerciseNoteFailure, String>> execute(String exerciseId, JournalHistory history) async {
    final previous = history.sessions.firstOrNull;
    if (previous == null) return right('');
    final result = await _repository.getById(previous.id);
    return result.fold(
      (failure) => left(LoadPreviousExerciseNoteFailure.unknown(failure.error)),
      (workout) =>
          right(workout.executions.where((row) => row.actualExerciseId == exerciseId).firstOrNull?.notes ?? ''),
    );
  }
}
