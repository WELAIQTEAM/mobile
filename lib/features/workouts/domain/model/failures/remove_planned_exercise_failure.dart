import 'package:fitai/core/presentation/displayable_error.dart';

enum RemovePlannedExerciseFailureType { notFound, hasPerformedSets, unknown }

class RemovePlannedExerciseFailure {
  const RemovePlannedExerciseFailure.notFound([this.cause]) : type = RemovePlannedExerciseFailureType.notFound;
  const RemovePlannedExerciseFailure.hasPerformedSets([this.cause]) : type = RemovePlannedExerciseFailureType.hasPerformedSets;
  const RemovePlannedExerciseFailure.unknown([this.cause]) : type = RemovePlannedExerciseFailureType.unknown;

  final RemovePlannedExerciseFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: switch (type) {
      RemovePlannedExerciseFailureType.notFound => 'Тренировка или упражнение не найдены.',
      RemovePlannedExerciseFailureType.hasPerformedSets => 'Нельзя удалить упражнение с выполненными подходами.',
      RemovePlannedExerciseFailureType.unknown => 'Не удалось удалить упражнение. Попробуйте ещё раз.',
    },
  );

  @override
  String toString() => 'RemovePlannedExerciseFailure{type: $type, cause: $cause}';
}
