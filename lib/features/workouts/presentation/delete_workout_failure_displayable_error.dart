import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';

extension DeleteWorkoutFailureDisplay on DeleteWorkoutFailure {
  DisplayableError displayableError() => switch (type) {
    DeleteWorkoutFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
