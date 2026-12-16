import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension LogWorkoutSetFailureDisplay on LogWorkoutSetFailure {
  DisplayableError displayableError() => switch (type) {
    LogWorkoutSetFailureType.unavailable => const DisplayableError(message: 'Этот подход уже недоступен для записи.'),
    LogWorkoutSetFailureType.invalidMeasurements => const DisplayableError(
      message: 'Не удалось записать подход. Проверьте показатели упражнения.',
    ),
    LogWorkoutSetFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось записать подход.'),
  };
}
