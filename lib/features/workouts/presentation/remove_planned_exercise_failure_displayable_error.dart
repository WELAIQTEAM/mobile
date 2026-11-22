import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/remove_planned_exercise_failure.dart';

extension RemovePlannedExerciseFailureDisplay on RemovePlannedExerciseFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      RemovePlannedExerciseFailureType.notFound => 'Тренировка или упражнение не найдены.',
      RemovePlannedExerciseFailureType.hasPerformedSets => 'Нельзя удалить упражнение с выполненными подходами.',
      RemovePlannedExerciseFailureType.unknown => 'Не удалось удалить упражнение. Попробуйте ещё раз.',
    },
  );
}
