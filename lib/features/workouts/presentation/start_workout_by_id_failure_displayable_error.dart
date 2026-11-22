import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension StartWorkoutByIdFailureDisplay on StartWorkoutByIdFailure {
  DisplayableError displayableError() => switch (type) {
    StartWorkoutByIdFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось начать тренировку.'),
  };
}
