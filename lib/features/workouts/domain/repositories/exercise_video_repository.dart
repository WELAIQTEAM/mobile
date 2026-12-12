import 'package:dartz/dartz.dart';

import 'package:fitai/features/workouts/domain/model/failures/open_exercise_video_url_failure.dart';

abstract interface class ExerciseVideoRepository {
  Future<Either<OpenExerciseVideoUrlFailure, Unit>> open(String url);
}
