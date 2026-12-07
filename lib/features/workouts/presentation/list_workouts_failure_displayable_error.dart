import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/list_workouts_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension ListWorkoutsFailureDisplay on ListWorkoutsFailure {
  DisplayableError displayableError() => switch (type) {
    ListWorkoutsFailureType.invalidSort => DisplayableError.fromCause(
      cause: error,
      message: 'Этот порядок сортировки тренировок недоступен.',
    ),
    ListWorkoutsFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось загрузить тренировки.'),
  };
}
