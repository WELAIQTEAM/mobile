import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_rest_seconds_failure.dart';

extension UpdateRestSecondsFailureDisplay on UpdateRestSecondsFailure {
  DisplayableError displayableError() => switch (type) {
    UpdateRestSecondsFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: switch (error.statusCode) {
        404 => 'Тренировка или упражнение не найдены.',
        409 => 'Нельзя изменить отдых в завершённой тренировке.',
        422 => 'Некорректная длительность отдыха.',
        _ => 'Не удалось сохранить длительность отдыха.',
      },
    ),
  };
}
