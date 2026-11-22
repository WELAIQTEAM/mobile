import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/finish_workout_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension FinishWorkoutFailureDisplay on FinishWorkoutFailure {
  DisplayableError displayableError() => switch (type) {
    FinishWorkoutFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось завершить тренировку.'),
  };
}
