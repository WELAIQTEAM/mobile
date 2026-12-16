import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';

enum LoadWorkoutExerciseHistoryFailureType { invalidQuery, unknown }

class LoadWorkoutExerciseHistoryFailure {
  const LoadWorkoutExerciseHistoryFailure.invalidQuery(this.error)
    : type = LoadWorkoutExerciseHistoryFailureType.invalidQuery;
  const LoadWorkoutExerciseHistoryFailure.unknown(this.error) : type = LoadWorkoutExerciseHistoryFailureType.unknown;

  factory LoadWorkoutExerciseHistoryFailure.fromHistory(LoadWorkoutHistoryFailure failure) => switch (failure.type) {
    LoadWorkoutHistoryFailureType.invalidQuery => LoadWorkoutExerciseHistoryFailure.invalidQuery(failure.error),
    LoadWorkoutHistoryFailureType.unknown => LoadWorkoutExerciseHistoryFailure.unknown(failure.error),
  };

  final LoadWorkoutExerciseHistoryFailureType type;
  final ApiError error;
}
