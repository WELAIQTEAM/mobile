import 'package:fitai/core/domain/model/api_error.dart';

enum LoadWorkoutOverviewFailureType { missingWorkoutId, loadExercises, unknown }

class LoadWorkoutOverviewFailure {
  const LoadWorkoutOverviewFailure.missingWorkoutId()
    : type = LoadWorkoutOverviewFailureType.missingWorkoutId,
      error = const ApiError(type: ApiErrorType.unknown);
  const LoadWorkoutOverviewFailure.loadExercises()
    : type = LoadWorkoutOverviewFailureType.loadExercises,
      error = const ApiError(type: ApiErrorType.invalidResponse);
  const LoadWorkoutOverviewFailure.unknown(this.error) : type = LoadWorkoutOverviewFailureType.unknown;

  final LoadWorkoutOverviewFailureType type;
  final ApiError error;
}
