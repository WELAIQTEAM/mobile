import 'package:fitai/core/presentation/displayable_error.dart';
import '../domain/model/failures/load_workout_template_failure.dart';

extension LoadWorkoutTemplateFailureDisplay on LoadWorkoutTemplateFailure {
  DisplayableError displayableError() => switch (type) {
    LoadWorkoutTemplateFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Could not load the workout template.',
    ),
  };
}
