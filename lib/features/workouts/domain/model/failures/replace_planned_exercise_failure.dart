import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/presentation/displayable_error.dart';

class ReplacePlannedExerciseFailure {
  const ReplacePlannedExerciseFailure.unknown([this.cause]);

  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: switch (cause is RestApiErrorResponse ? (cause as RestApiErrorResponse).statusCode : null) {
      404 => 'Тренировка или упражнение не найдены.',
      409 => 'Нельзя заменить упражнение после записи подходов или завершения тренировки.',
      422 => 'Цели подходов несовместимы с выбранным упражнением.',
      _ => 'Не удалось заменить упражнение.',
    },
  );
}
