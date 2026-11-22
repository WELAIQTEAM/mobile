import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension GetWorkoutByIdFailureDisplay on GetWorkoutByIdFailure {
  DisplayableError displayableError() => switch (type) {
    GetWorkoutByIdFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось загрузить тренировку.'),
  };
}
