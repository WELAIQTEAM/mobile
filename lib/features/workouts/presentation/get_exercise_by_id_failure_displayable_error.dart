import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_exercise_by_id_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension GetExerciseByIdFailureDisplay on GetExerciseByIdFailure {
  DisplayableError displayableError() => switch (type) {
    GetExerciseByIdFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось загрузить упражнение.'),
  };
}
