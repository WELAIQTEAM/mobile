import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/features/workouts/domain/model/workout_failure.dart';

extension WorkoutFailureDisplayableError on WorkoutFailure {
  DisplayableError displayableError() => DisplayableError.fromCause(
    cause: cause,
    message: switch (cause is RestApiErrorResponse ? (cause as RestApiErrorResponse).statusCode : null) {
      404 => 'Тренировка или её элемент не найдены.',
      409 => 'Действие недоступно в текущем состоянии тренировки.',
      422 => 'Проверьте введённые данные и состав тренировки.',
      _ => switch (type) {
        WorkoutFailureType.missingWorkoutId => 'Тренировка не выбрана.',
        WorkoutFailureType.listWorkouts => 'Не удалось загрузить тренировки.',
        WorkoutFailureType.loadWorkout => 'Не удалось загрузить тренировку.',
        WorkoutFailureType.createWorkout => 'Не удалось создать тренировку.',
        WorkoutFailureType.loadExercise => 'Не удалось загрузить упражнение.',
        WorkoutFailureType.loadExercises => 'Не удалось загрузить упражнения тренировки.',
        WorkoutFailureType.alreadyStarted => 'Эту тренировку уже нельзя начать.',
        WorkoutFailureType.startWorkout => 'Не удалось начать тренировку.',
        WorkoutFailureType.selectExercise => 'Не удалось выбрать упражнение.',
        WorkoutFailureType.recordSet => 'Не удалось записать подход.',
        WorkoutFailureType.addExercise => 'Не удалось добавить упражнение.',
        WorkoutFailureType.superset => 'Не удалось изменить суперсет.',
        WorkoutFailureType.updateSet => 'Не удалось изменить подход.',
        WorkoutFailureType.deleteSet => 'Не удалось отменить подход.',
        WorkoutFailureType.finishWorkout => 'Не удалось завершить тренировку.',
        WorkoutFailureType.invalidVideoUrl => 'Ссылка на видео недоступна.',
        WorkoutFailureType.openVideo => 'Не удалось открыть видео упражнения.',
      },
    },
  );
}
