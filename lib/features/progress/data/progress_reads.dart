import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/cached_read.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_progress_summary_failure.dart';
import 'package:fitai/features/progress/domain/model/failures/load_statistics_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';
import 'package:fitai/features/progress/domain/use_cases/load_statistics_use_case.dart';

class ProgressReads implements ProgressReadStore {
  ProgressReads(this._repository, this._statisticsUseCase);
  final ProgressRepository _repository;
  final LoadStatisticsUseCase _statisticsUseCase;
  final _summaries = <ProgressPeriod, CachedRead<LoadProgressSummaryFailure, ProgressSummary>>{};
  final _pages = <ProgressPeriod, CachedRead<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>>>{};
  int _revision = 0;
  final _invalidations = StreamController<void>.broadcast(sync: true);
  @override
  bool get closed => _invalidations.isClosed;
  @override
  Stream<void> get invalidations => _invalidations.stream;
  late var _source = _createSource();
  CachedRead<LoadStatisticsFailure, StatisticsSource> get source => _source;
  CachedRead<LoadStatisticsFailure, StatisticsSource> _createSource() =>
      _read('progress-history', _statisticsUseCase.execute, LoadStatisticsFailure.unknown);

  CachedRead<LoadProgressSummaryFailure, ProgressSummary> _summary(ProgressPeriod period) => _summaries.putIfAbsent(
    period,
    () => _read(
      [
        'progress-summary',
        period.apiValue,
      ],
      () => _repository.summary(period),
      LoadProgressSummaryFailure.unknown,
    ),
  );

  CachedRead<ListProgressExercisesFailure, ProgressPageData<ExerciseProgress>> _firstPage(ProgressPeriod period) =>
      _pages.putIfAbsent(
        period,
        () => _read(
          [
            'progress-exercises',
            period.apiValue,
          ],
          () => _repository.exercises(period),
          ListProgressExercisesFailure.unknown,
        ),
      );

  @override
  ProgressSummary? cachedSummary(ProgressPeriod period) => closed ? null : _summary(period).data;

  @override
  ProgressExercisePage? cachedExercises(ProgressPeriod period) => closed ? null : _firstPage(period).data;

  @override
  StatisticsSource? get cachedStatistics => closed ? null : source.data;

  @override
  Future<Either<LoadProgressSummaryFailure, ProgressSummary>> readSummary(
    ProgressPeriod period, {
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  }) => _result(_summary(period), LoadProgressSummaryFailure.unknown, policy);

  @override
  Future<Either<LoadStatisticsFailure, StatisticsSource>> readStatistics({
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  }) => _result(source, LoadStatisticsFailure.unknown, policy);

  @override
  Future<Either<ListProgressExercisesFailure, ProgressExercisePage>> readExercises(
    ProgressPeriod period, {
    String? cursor,
    ProgressReadPolicy policy = ProgressReadPolicy.ifStale,
  }) async {
    if (closed) return left(const ListProgressExercisesFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
    if (cursor == null) return _result(_firstPage(period), ListProgressExercisesFailure.unknown, policy);
    final revision = _revision;
    try {
      final result = await _repository.exercises(period, cursor: cursor);
      if (revision != _revision) {
        return left(const ListProgressExercisesFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
      }
      return result;
    } catch (_) {
      return left(const ListProgressExercisesFailure.unknown(ApiError(type: ApiErrorType.unknown)));
    }
  }

  Future<Either<F, T>> _result<F extends Object, T extends Object>(
    CachedRead<F, T> entry,
    F Function(ApiError) unknown,
    ProgressReadPolicy policy,
  ) async {
    if (closed) return left(unknown(const ApiError(type: ApiErrorType.cancelled)));
    if (policy == ProgressReadPolicy.preferCache && entry.failure == null) {
      if (entry.data case final cached?) return right(cached);
    }
    final revision = _revision;
    try {
      await entry.read(force: policy == ProgressReadPolicy.refresh);
    } catch (_) {
      return left(unknown(const ApiError(type: ApiErrorType.unknown)));
    }
    if (revision != _revision) return left(unknown(const ApiError(type: ApiErrorType.cancelled)));
    if (entry.failure case final failure?) return left(failure);
    if (entry.data case final value?) return right(value);
    return left(unknown(const ApiError(type: ApiErrorType.cancelled)));
  }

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
    unawaited(Future.wait([_summary(period).read(), _firstPage(period).read(), source.read()]));
  }

  @override
  Future<void> prefetchOtherPeriods(ProgressPeriod selected) async {
    if (closed) return;
    await Future.wait([
      for (final period in ProgressPeriod.values)
        if (period != selected) ...[_summary(period).read(), _firstPage(period).read()],
    ]);
  }

  void invalidate() {
    if (_invalidations.isClosed) return;
    _clear();
    _source = _createSource();
    _invalidations.add(null);
  }

  void close() {
    if (closed) return;
    _clear();
    _invalidations.close();
  }

  void _clear() {
    _revision++;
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
