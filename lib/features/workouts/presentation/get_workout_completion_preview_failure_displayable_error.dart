import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_completion_preview_failure.dart';

extension GetWorkoutCompletionPreviewFailureDisplay on GetWorkoutCompletionPreviewFailure {
  DisplayableError displayableError() => switch (type) {
    GetWorkoutCompletionPreviewFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
