import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';

extension ReorderWorkoutExercisesFailureDisplay on ReorderWorkoutExercisesFailure {
  DisplayableError displayableError() => switch (type) {
    ReorderWorkoutExercisesFailureType.unknown => DisplayableError.fromCause(
      cause: error,
      message: switch (error.statusCode) {
        404 => 'Тренировка или её элемент не найдены.',
        409 => 'Действие недоступно в текущем состоянии тренировки.',
        422 => 'Проверьте введённые данные и состав тренировки.',
        _ => 'Не удалось сохранить порядок упражнений.',
      },
    ),
  };
}
