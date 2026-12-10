import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/presentation/workout_api_error_displayable_error.dart';

extension StartWorkoutFailureDisplay on StartWorkoutFailure {
  DisplayableError displayableError() => switch (type) {
    StartWorkoutFailureType.alreadyStarted => const DisplayableError(message: 'Эту тренировку уже нельзя начать.'),
    StartWorkoutFailureType.inProgress => const DisplayableError(message: 'Тренировка уже идёт.'),
    StartWorkoutFailureType.missingTemplate => const DisplayableError(message: 'Шаблон больше недоступен.'),
    StartWorkoutFailureType.programState => const DisplayableError(
      message: 'Начать тренировку можно в активной программе.',
    ),
    StartWorkoutFailureType.programDate => const DisplayableError(message: 'Сегодняшняя дата вне срока программы.'),
    StartWorkoutFailureType.invalidEdits => const DisplayableError(
      message: 'Проверьте замены, порядок упражнений и состав суперсетов в обновлённом плане.',
    ),
    StartWorkoutFailureType.keyConflict => const DisplayableError(
      message: 'Запрос старта отличается от сохранённого. Откройте превью снова.',
    ),
    StartWorkoutFailureType.unknown => workoutApiErrorDisplay(error, 'Не удалось начать тренировку.'),
  };
}
