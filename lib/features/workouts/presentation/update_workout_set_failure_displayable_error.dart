import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_set_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension UpdateWorkoutSetFailureDisplay on UpdateWorkoutSetFailure {
  DisplayableError displayableError() => switch (type) {
    UpdateWorkoutSetFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось изменить подход.'),
  };
}
