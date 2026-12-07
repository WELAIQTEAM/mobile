import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension DeleteWorkoutSetFailureDisplay on DeleteWorkoutSetFailure {
  DisplayableError displayableError() => switch (type) {
    DeleteWorkoutSetFailureType.workoutMissing => DisplayableError.fromCause(
      cause: error,
      message: 'Тренировка недоступна.',
    ),
    DeleteWorkoutSetFailureType.notRunning => DisplayableError.fromCause(
      cause: error,
      message: 'Тренировка больше не активна.',
    ),
    DeleteWorkoutSetFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось отменить подход.'),
  };
}
