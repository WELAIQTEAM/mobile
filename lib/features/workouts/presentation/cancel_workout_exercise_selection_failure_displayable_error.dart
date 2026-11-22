import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/cancel_workout_exercise_selection_failure.dart';

extension CancelWorkoutExerciseSelectionFailureDisplay on CancelWorkoutExerciseSelectionFailure {
  DisplayableError displayableError() => switch (type) {
    CancelWorkoutExerciseSelectionFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
