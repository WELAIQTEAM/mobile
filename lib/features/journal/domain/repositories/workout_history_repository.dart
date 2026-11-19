import 'package:dartz/dartz.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';

abstract class WorkoutHistoryRepository {
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> list({
    required int startedFromMs,
    required int startedToMs,
    int limit = 100,
    int offset = 0,
  });
}
