import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/swap_superset_exercises_failure.dart';
import 'package:fitai/features/workouts/presentation/reorder_workout_exercises_failure_displayable_error.dart';

extension SwapSupersetExercisesFailureDisplay on SwapSupersetExercisesFailure {
  DisplayableError displayableError() => switch (type) {
    SwapSupersetExercisesFailureType.reorder => reorderFailure!.displayableError(),
    SwapSupersetExercisesFailureType.invalidContent => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось загрузить упражнения тренировки.',
    ),
    SwapSupersetExercisesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось сохранить порядок упражнений.',
    ),
  };
}
