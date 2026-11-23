import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/add_planned_exercise_failure.dart';

extension AddPlannedExerciseFailureDisplay on AddPlannedExerciseFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      AddPlannedExerciseFailureType.unknown => 'Не удалось добавить упражнение. Попробуйте ещё раз.',
    },
  );
}
