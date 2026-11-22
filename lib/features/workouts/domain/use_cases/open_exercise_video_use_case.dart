import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/failures/open_exercise_video_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_video_repository.dart';

class OpenExerciseVideoUseCase {
  const OpenExerciseVideoUseCase(this._videos);

  final ExerciseVideoRepository _videos;

  Future<Either<OpenExerciseVideoFailure, Unit>> execute(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !{'http', 'https'}.contains(uri.scheme)) {
      return Future.value(
        failure(const OpenExerciseVideoFailure.invalidUrl()),
      );
    }
    return _videos.open(url).mapFailure((_) => const OpenExerciseVideoFailure.unknown());
  }
}
