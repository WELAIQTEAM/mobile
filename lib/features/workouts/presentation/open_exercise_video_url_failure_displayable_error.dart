import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/open_exercise_video_url_failure.dart';

extension OpenExerciseVideoUrlFailureDisplay on OpenExerciseVideoUrlFailure {
  DisplayableError displayableError() => switch (type) {
    OpenExerciseVideoUrlFailureType.unknown => const DisplayableError(
      message: 'Не удалось выполнить операцию. Попробуйте ещё раз.',
    ),
  };
}
