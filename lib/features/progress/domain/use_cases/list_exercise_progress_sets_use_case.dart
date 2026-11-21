import 'package:dartz/dartz.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/failures/list_exercise_progress_sets_failure.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';

class ListExerciseProgressSetsUseCase {
  const ListExerciseProgressSetsUseCase(this._repository);
  final ProgressRepository _repository;
  Future<Either<ListExerciseProgressSetsFailure, ProgressPageData<ProgressSet>>> execute(
    String exerciseId,
    ProgressPeriod period, {
    String? cursor,
  }) => _repository.sets(exerciseId, period, cursor: cursor);
}
