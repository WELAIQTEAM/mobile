import 'package:dartz/dartz.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/failures/load_exercise_progress_failure.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';

class LoadExerciseProgressUseCase {
  const LoadExerciseProgressUseCase(this._repository);
  final ProgressRepository _repository;
  Future<Either<LoadExerciseProgressFailure, ExerciseProgressDetails>> execute(
    String exerciseId,
    ProgressPeriod period,
  ) => _repository.details(exerciseId, period);
}
