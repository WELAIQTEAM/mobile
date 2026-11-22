import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_metadata_failure.dart';

extension UpdateWorkoutMetadataFailureDisplay on UpdateWorkoutMetadataFailure {
  DisplayableError displayableError() => switch (type) {
    UpdateWorkoutMetadataFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
