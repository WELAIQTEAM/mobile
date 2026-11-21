import 'package:dartz/dartz.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';

class ListProgressExercisesUseCase {
  const ListProgressExercisesUseCase(this._repository);
  final ProgressRepository _repository;
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> execute(
    ProgressPeriod period, {
    String? cursor,
  }) => _repository.exercises(period, cursor: cursor);
}
