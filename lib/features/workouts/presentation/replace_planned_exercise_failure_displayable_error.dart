import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_planned_exercise_failure.dart';

extension ReplacePlannedExerciseFailureDisplay on ReplacePlannedExerciseFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      ReplacePlannedExerciseFailureType.missingTemplate => 'Исходный шаблон недоступен.',
      ReplacePlannedExerciseFailureType.hasSets => 'По этому упражнению уже записаны подходы.',
      ReplacePlannedExerciseFailureType.incompatible => 'Цели подходов несовместимы с выбранным упражнением.',
      ReplacePlannedExerciseFailureType.unknown => 'Не удалось заменить упражнение.',
    },
  );
}
