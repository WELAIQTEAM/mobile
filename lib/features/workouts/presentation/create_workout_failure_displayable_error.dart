import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/create_workout_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension CreateWorkoutFailureDisplay on CreateWorkoutFailure {
  DisplayableError displayableError() => switch (type) {
    CreateWorkoutFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось создать тренировку.'),
  };
}
