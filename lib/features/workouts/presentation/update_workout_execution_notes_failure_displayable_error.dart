import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_execution_notes_failure.dart';

extension UpdateWorkoutExecutionNotesFailureDisplay on UpdateWorkoutExecutionNotesFailure {
  DisplayableError displayableError() => switch (type) {
    UpdateWorkoutExecutionNotesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
