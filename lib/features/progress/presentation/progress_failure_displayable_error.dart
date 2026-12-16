import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/progress/domain/model/failures/list_exercise_progress_sets_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_exercise_progress_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_week_failure.dart';

extension LoadExerciseProgressFailureDisplay on LoadExerciseProgressFailure {
  DisplayableError displayableError() => switch (type) {
    LoadExerciseProgressFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось загрузить прогресс. Попробуйте ещё раз.',
    ),
  };
}

extension ListExerciseProgressSetsFailureDisplay on ListExerciseProgressSetsFailure {
  DisplayableError displayableError() => switch (type) {
    ListExerciseProgressSetsFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось загрузить прогресс. Попробуйте ещё раз.',
    ),
  };
}

extension LoadProgressSummaryFailureDisplay on LoadProgressSummaryFailure {
  DisplayableError displayableError() => switch (type) {
    LoadProgressSummaryFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось загрузить прогресс. Попробуйте ещё раз.',
    ),
  };
}

extension ListProgressExercisesFailureDisplay on ListProgressExercisesFailure {
  DisplayableError displayableError() => switch (type) {
    ListProgressExercisesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось загрузить упражнения.',
    ),
  };
}

extension LoadProgressWeekFailureDisplay on LoadProgressWeekFailure {
  DisplayableError displayableError() => switch (type) {
    LoadProgressWeekFailureType.history ||
    LoadProgressWeekFailureType.plans ||
    LoadProgressWeekFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: 'Не удалось загрузить прогресс за неделю.',
    ),
  };
}
