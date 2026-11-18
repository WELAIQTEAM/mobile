import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/presentation/displayable_error.dart';

class UpdateRestSecondsFailure {
  const UpdateRestSecondsFailure.unknown([this.cause]);
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: switch (cause is RestApiErrorResponse ? (cause as RestApiErrorResponse).statusCode : null) {
      404 => 'Тренировка или упражнение не найдены.',
      409 => 'Нельзя изменить отдых в завершённой тренировке.',
      422 => 'Некорректная длительность отдыха.',
      _ => 'Не удалось сохранить длительность отдыха.',
    },
  );
}
