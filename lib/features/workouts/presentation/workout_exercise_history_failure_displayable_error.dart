import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_previous_exercise_note_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_exercise_history_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension LoadWorkoutExerciseHistoryFailureDisplay on LoadWorkoutExerciseHistoryFailure {
  DisplayableError displayableError() => switch (type) {
    LoadWorkoutExerciseHistoryFailureType.invalidQuery => LoadWorkoutHistoryFailure.invalidQuery(
      error,
    ).displayableError(),
    LoadWorkoutExerciseHistoryFailureType.unknown => LoadWorkoutHistoryFailure.unknown(error).displayableError(),
  };
}

extension LoadPreviousExerciseNoteFailureDisplay on LoadPreviousExerciseNoteFailure {
  DisplayableError displayableError() => switch (type) {
    LoadPreviousExerciseNoteFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось загрузить тренировку.'),
  };
}
