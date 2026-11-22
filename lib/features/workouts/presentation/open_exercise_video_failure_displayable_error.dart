import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/open_exercise_video_failure.dart';

extension OpenExerciseVideoFailureDisplay on OpenExerciseVideoFailure {
  DisplayableError displayableError() => switch (type) {
    OpenExerciseVideoFailureType.invalidUrl => const DisplayableError(message: 'Ссылка на видео недоступна.'),
    OpenExerciseVideoFailureType.unknown => const DisplayableError(message: 'Не удалось открыть видео упражнения.'),
  };
}
