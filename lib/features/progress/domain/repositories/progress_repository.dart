import 'package:dartz/dartz.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_exercise_progress_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/list_exercise_progress_sets_failure.dart';

abstract interface class ProgressRepository {
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> summary(ProgressPeriod period);
  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> exercises(
    ProgressPeriod period, {
    String? cursor,
  });
  Future<Either<LoadExerciseProgressFailure, ExerciseProgressDetails>> details(
    String exerciseId,
    ProgressPeriod period,
  );
  Future<Either<ListExerciseProgressSetsFailure, ProgressPageData<ProgressSet>>> sets(
    String exerciseId,
    ProgressPeriod period, {
    String? cursor,
  });
}
