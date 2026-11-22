import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_workout_plan_failure.dart';

extension ReplaceWorkoutPlanFailureDisplay on ReplaceWorkoutPlanFailure {
  DisplayableError displayableError() => switch (type) {
    ReplaceWorkoutPlanFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
