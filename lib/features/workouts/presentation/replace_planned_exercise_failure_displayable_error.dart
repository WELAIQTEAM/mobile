import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/replace_planned_exercise_failure.dart';

extension ReplacePlannedExerciseFailureDisplay on ReplacePlannedExerciseFailure {
  DisplayableError displayableError() => switch (type) {
    ReplacePlannedExerciseFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: switch (error.statusCode) {
        404 => 'Тренировка или упражнение не найдены.',
        409 => 'Нельзя заменить упражнение после записи подходов или завершения тренировки.',
        422 => 'Цели подходов несовместимы с выбранным упражнением.',
        _ => 'Не удалось заменить упражнение.',
      },
    ),
  };
}
