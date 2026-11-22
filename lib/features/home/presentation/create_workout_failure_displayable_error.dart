import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/home/domain/model/failures/create_workout_failure.dart';

extension CreateWorkoutFailureDisplayableError on CreateWorkoutFailure {
  DisplayableError displayableError() => switch (type) {
    CreateWorkoutFailureType.unknown => DisplayableError(
      message: 'Не удалось создать тренировку.',
      code: error.code,
    ),
  };
}
