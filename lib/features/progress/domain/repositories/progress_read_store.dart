import 'package:dartz/dartz.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_statistics_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';

typedef ProgressExercisePage = ProgressPageData<ExerciseProgress>;

/// Drill-down screens reuse the overview snapshot, even after it becomes stale.
enum ProgressReadPolicy { preferCache, ifStale, refresh }

/// Cached data and pending reads belong to one signed-in session.
abstract interface class ProgressReadStore {
  bool get closed;
  Stream<void> get invalidations;
  Future<void> prefetchOtherPeriods(ProgressPeriod selected);

  ProgressSummary? cachedSummary(ProgressPeriod period);
  ProgressExercisePage? cachedExercises(ProgressPeriod period);
  StatisticsSource? get cachedStatistics;

  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> readSummary(
    ProgressPeriod period, {
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  });
  Future<Either<ListProgressExercisesFailure, ProgressExercisePage>> readExercises(
    ProgressPeriod period, {
    String? cursor,
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  });
  Future<Either<LoadStatisticsFailure, StatisticsSource>> readStatistics({
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  });
}
