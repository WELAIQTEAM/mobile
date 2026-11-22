import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension StartWorkoutFailureDisplay on StartWorkoutFailure {
  DisplayableError displayableError() => switch (type) {
    StartWorkoutFailureType.alreadyStarted => const DisplayableError(message: 'Эту тренировку уже нельзя начать.'),
    StartWorkoutFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось начать тренировку.'),
  };
}
