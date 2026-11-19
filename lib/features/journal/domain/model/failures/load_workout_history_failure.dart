import 'package:fitai/core/presentation/displayable_error.dart';

enum LoadWorkoutHistoryFailureType { invalidQuery, unknown }

class LoadWorkoutHistoryFailure {
  const LoadWorkoutHistoryFailure.invalidQuery([this.cause]) : type = LoadWorkoutHistoryFailureType.invalidQuery;
  const LoadWorkoutHistoryFailure.unknown([this.cause]) : type = LoadWorkoutHistoryFailureType.unknown;

  final LoadWorkoutHistoryFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      LoadWorkoutHistoryFailureType.invalidQuery => 'Не удалось загрузить историю: неверный период или параметры запроса.',
      LoadWorkoutHistoryFailureType.unknown => 'Не удалось загрузить историю тренировок. Попробуйте ещё раз.',
    },
  );

  @override
  String toString() => 'LoadWorkoutHistoryFailure{type: $type, cause: $cause}';
}
