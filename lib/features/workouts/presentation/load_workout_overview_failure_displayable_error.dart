import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_overview_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension LoadWorkoutOverviewFailureDisplay on LoadWorkoutOverviewFailure {
  DisplayableError displayableError() => switch (type) {
    LoadWorkoutOverviewFailureType.missingWorkoutId => const DisplayableError(message: 'Тренировка не выбрана.'),
    LoadWorkoutOverviewFailureType.loadExercises => const DisplayableError(
      message: 'Не удалось загрузить упражнения тренировки.',
    ),
    LoadWorkoutOverviewFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось загрузить тренировку.'),
  };
}
