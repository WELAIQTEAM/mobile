import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';

import 'package:fitai/features/workouts/domain/model/failures/open_exercise_video_url_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_video_repository.dart';

class OpenExerciseVideoUrlUseCase {
  const OpenExerciseVideoUrlUseCase(this._repository);

  final ExerciseVideoRepository _repository;

  Future<Either<OpenExerciseVideoUrlFailure, Unit>> execute(String url) =>
      _repository.open(url).mapFailure(OpenExerciseVideoUrlFailure.unknown);
}
