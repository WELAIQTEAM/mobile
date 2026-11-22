import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/change_selected_workout_exercise_failure.dart';

extension ChangeSelectedWorkoutExerciseFailureDisplay on ChangeSelectedWorkoutExerciseFailure {
  DisplayableError displayableError() => switch (type) {
    ChangeSelectedWorkoutExerciseFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
