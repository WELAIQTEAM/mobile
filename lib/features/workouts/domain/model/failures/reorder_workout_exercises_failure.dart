import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/presentation/displayable_error.dart';

enum ReorderWorkoutExercisesFailureType { unknown }

class ReorderWorkoutExercisesFailure {
  const ReorderWorkoutExercisesFailure.unknown([this.cause]) : type = ReorderWorkoutExercisesFailureType.unknown;

  final ReorderWorkoutExercisesFailureType type;
  final Object? cause;

  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: switch (cause is RestApiErrorResponse ? (cause as RestApiErrorResponse).statusCode : null) {
      404 => 'Тренировка или её элемент не найдены.',
      409 => 'Действие недоступно в текущем состоянии тренировки.',
      422 => 'Проверьте введённые данные и состав тренировки.',
      _ => 'Не удалось сохранить порядок упражнений.',
    },
  );

  @override
  String toString() => 'ReorderWorkoutExercisesFailure{type: $type, cause: $cause}';
}
