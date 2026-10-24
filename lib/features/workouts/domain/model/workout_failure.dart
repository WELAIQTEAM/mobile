import 'package:fitai/core/domain/model/displayable_error.dart';

enum WorkoutFailureType {
  missingWorkoutId,
  listWorkouts,
  loadWorkout,
  createWorkout,
  loadExercise,
  loadExercises,
  alreadyStarted,
  startWorkout,
  invalidVideoUrl,
  openVideo,
}

class WorkoutFailure implements HasDisplayableError {
  const WorkoutFailure(this.type, [this.cause]);

  final WorkoutFailureType type;
  final Object? cause;

  @override
  DisplayableError displayableError() => DisplayableError(
    message: switch (type) {
      WorkoutFailureType.missingWorkoutId => 'Тренировка не выбрана.',
      WorkoutFailureType.listWorkouts => 'Не удалось загрузить тренировки.',
      WorkoutFailureType.loadWorkout => 'Не удалось загрузить тренировку.',
      WorkoutFailureType.createWorkout => 'Не удалось создать тренировку.',
      WorkoutFailureType.loadExercise => 'Не удалось загрузить упражнение.',
      WorkoutFailureType.loadExercises =>
        'Не удалось загрузить упражнения тренировки.',
      WorkoutFailureType.alreadyStarted => 'Эту тренировку уже нельзя начать.',
      WorkoutFailureType.startWorkout => 'Не удалось начать тренировку.',
      WorkoutFailureType.invalidVideoUrl => 'Ссылка на видео недоступна.',
      WorkoutFailureType.openVideo => 'Не удалось открыть видео упражнения.',
    },
  );
}
