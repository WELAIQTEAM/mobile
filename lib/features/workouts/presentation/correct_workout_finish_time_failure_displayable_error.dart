import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/correct_workout_finish_time_failure.dart';

extension CorrectWorkoutFinishTimeFailureDisplay on CorrectWorkoutFinishTimeFailure {
  DisplayableError displayableError() => switch (type) {
    CorrectWorkoutFinishTimeFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
