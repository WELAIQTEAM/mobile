import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/select_workout_exercise_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension SelectWorkoutExerciseFailureDisplay on SelectWorkoutExerciseFailure {
  DisplayableError displayableError() => switch (type) {
    SelectWorkoutExerciseFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось выбрать упражнение.'),
  };
}
