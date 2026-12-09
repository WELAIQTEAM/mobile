import 'package:fitai/core/presentation/displayable_error.dart';
import '../domain/model/failures/save_workout_template_failure.dart';

extension SaveWorkoutTemplateFailureDisplay on SaveWorkoutTemplateFailure {
  DisplayableError displayableError() => switch (type) {
    SaveWorkoutTemplateFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Could not save the workout template.',
    ),
  };
}
