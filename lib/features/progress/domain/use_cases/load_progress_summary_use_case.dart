import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_statistics_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_statistics_use_case.dart';

/// The summary determines the visible period. Its two supplements can arrive in either order.
typedef ProgressOverview = ({
  ProgressSummary summary,
  ProgressExercisePage? exercises,
  ProgressStatisticsData? statistics,
});

class LoadProgressSummaryUseCase {
  const LoadProgressSummaryUseCase(this._store, this._calculateStatisticsUseCase);
  final ProgressReadStore _store;
  final CalculateProgressStatisticsUseCase _calculateStatisticsUseCase;

  Future<void> execute(
    ProgressPeriod period, {
    bool force = false,
    required bool Function() isCurrent,
    required void Function(Either<LoadProgressSummaryFailure, ProgressOverview>) onSummary,
    required void Function(Either<ListProgressExercisesFailure, ProgressExercisePage>) onExercises,
    required void Function(Either<LoadStatisticsFailure, ProgressStatisticsData>) onStatistics,
  }) async {
    bool current() => !_store.closed && isCurrent();
    if (!current()) return;
    final policy = force ? ProgressReadPolicy.refresh : ProgressReadPolicy.ifStale;
    final exercises = _store.readExercises(period, policy: policy);
    final statistics = _store.readStatistics(policy: policy);
    final summary = _store.readSummary(period, policy: policy);

    ProgressSummary? displayed;
    StatisticsSource? source;
    void publish(ProgressSummary? data) {
      if (data == null || identical(data, displayed)) return;
      displayed = data;
      final cached = _store.cachedStatistics;
      source = cached;
      onSummary(
        right((
          summary: data,
          exercises: _store.cachedExercises(period),
          statistics: cached == null ? null : _calculateStatisticsUseCase.execute(cached, data),
        )),
      );
    }

    publish(_store.cachedSummary(period));
    final result = await summary;
    if (!current()) return;
    result.doOn(success: publish, fail: (failure) => onSummary(left(failure)));
    final data = displayed;
    await Future.wait([
      exercises.then((page) {
        if (current()) onExercises(page);
      }),
      statistics.then((history) {
        if (!current() || data == null) return;
        final updated = history.getSuccess();
        if (updated != null && updated != source) {
          onStatistics(right(_calculateStatisticsUseCase.execute(updated, data)));
        } else if (history.isFailure) {
          onStatistics(left(history.getFailure()!));
        }
      }),
    ]);
  }
}
