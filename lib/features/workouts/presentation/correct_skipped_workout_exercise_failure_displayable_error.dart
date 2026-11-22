import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_skipped_workout_exercise_failure.dart';

extension CorrectSkippedWorkoutExerciseFailureDisplay on CorrectSkippedWorkoutExerciseFailure {
  DisplayableError displayableError() => switch (type) {
    CorrectSkippedWorkoutExerciseFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
