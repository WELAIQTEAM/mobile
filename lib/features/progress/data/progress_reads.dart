import 'dart:async';

import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/cached_read.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_statistics_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';

typedef StatisticsSource = ({List<WorkoutHistory> history, List<CatalogMuscle> muscles});

class ProgressReads {
  ProgressReads(this._summary, this._exercisesUseCase, this._history, this._muscles);
  final LoadProgressSummaryUseCase _summary;
  final ListProgressExercisesUseCase _exercisesUseCase;
  final LoadWorkoutHistoryUseCase _history;
  final GetCatalogMusclesUseCase _muscles;
  final _summaries = <ProgressPeriod, CachedRead<LoadProgressSummaryFailure, ProgressSummary>>{};
  final _pages = <ProgressPeriod, CachedRead<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>>{};
  final _invalidations = StreamController<void>.broadcast(sync: true);
  bool get closed => _invalidations.isClosed;
  Stream<void> get invalidations => _invalidations.stream;
  late var source = _createSource();
  CachedRead<LoadStatisticsFailure, StatisticsSource> _createSource() => _read('progress-history', () async {
    final (history, muscles) = await (
      _history.loadRange(0, DateTime.now().millisecondsSinceEpoch),
      _muscles.execute(),
    ).wait;
    return history.fold<Either<LoadStatisticsFailure, StatisticsSource>>(
      (f) => left(LoadStatisticsFailure.unknown(f.error)),
      (rows) => muscles.fold(
        (f) => left(LoadStatisticsFailure.unknown(f.error)),
        (names) => right((history: rows, muscles: names)),
      ),
    );
  }, LoadStatisticsFailure.unknown);

  CachedRead<LoadProgressSummaryFailure, ProgressSummary> summary(ProgressPeriod period) => _summaries.putIfAbsent(
    period,
    () => _read(
      [
        'progress-summary',
        period.apiValue,
      ],
      () => _summary.execute(period),
      LoadProgressSummaryFailure.unknown,
    ),
  );

  CachedRead<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>> firstPage(ProgressPeriod period) =>
      _pages.putIfAbsent(
        period,
        () => _read(
          [
            'progress-exercises',
            period.apiValue,
          ],
          () => loadPage(period),
          ListProgressExercisesFailure.unknown,
        ),
      );

  Future<Either<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>> loadPage(
    ProgressPeriod period, {
    String? cursor,
  }) => _exercisesUseCase.execute(period, cursor: cursor);

  CachedRead<F, T> _read<F extends Object, T extends Object>(
    Object key,
    Future<Either<F, T>> Function() load,
    F Function(ApiError) unknown,
  ) => CachedRead(
    key: key,
    load: load,
    changed: () {},
    unknown: (_) => unknown(const ApiError(type: ApiErrorType.unknown)),
  );

  void prefetch() {
    if (closed) return;
    const period = ProgressPeriod.month;
    unawaited(Future.wait([summary(period).read(), firstPage(period).read(), source.read()]));
  }

  Future<void> prefetchOtherPeriods(ProgressPeriod selected) async {
    if (closed) return;
    await Future.wait([
      for (final period in ProgressPeriod.values)
        if (period != selected) ...[summary(period).read(), firstPage(period).read()],
    ]);
  }

  void invalidate() {
    if (_invalidations.isClosed) return;
    _clear();
    source = _createSource();
    _invalidations.add(null);
  }

  void close() {
    _clear();
    _invalidations.close();
  }

  void _clear() {
    for (final entry in _summaries.values) {
      entry.close();
    }
    for (final entry in _pages.values) {
      entry.close();
    }
    _summaries.clear();
    _pages.clear();
    source.close();
  }
}

class ProgressReadSession {
  ProgressReadSession(this._create);
  final ProgressReads Function() _create;
  late ProgressReads reads = _create();
  String? _subject;
  void select(String? subject) {
    if (subject == _subject) return;
    _subject = subject;
    reads.close();
    reads = _create();
  }
}
