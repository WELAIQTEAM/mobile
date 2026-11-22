import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/skip_workout_exercise_failure.dart';

extension SkipWorkoutExerciseFailureDisplay on SkipWorkoutExerciseFailure {
  DisplayableError displayableError() => switch (type) {
    SkipWorkoutExerciseFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
