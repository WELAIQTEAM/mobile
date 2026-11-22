import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';

extension LoadWorkoutHistoryFailureDisplay on LoadWorkoutHistoryFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: error,
    message: switch (type) {
      LoadWorkoutHistoryFailureType.invalidQuery =>
        'Не удалось загрузить историю: неверный период или параметры запроса.',
      LoadWorkoutHistoryFailureType.unknown => 'Не удалось загрузить историю тренировок. Попробуйте ещё раз.',
    },
  );
}
