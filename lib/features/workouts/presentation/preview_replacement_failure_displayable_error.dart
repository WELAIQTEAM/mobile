import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/preview_replacement_failure.dart';

extension PreviewReplacementFailureDisplay on PreviewReplacementFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      PreviewReplacementFailureType.missingExercise => 'Выбранное упражнение больше недоступно.',
      PreviewReplacementFailureType.invalidReplacement => 'Замена недоступна. Выберите другое упражнение.',
      PreviewReplacementFailureType.missingTemplate => 'Исходный шаблон недоступен.',
      PreviewReplacementFailureType.incompatible => 'Цели подходов несовместимы с выбранным упражнением.',
      PreviewReplacementFailureType.unknown => 'Не удалось заменить упражнение.',
    },
  );
}
