import 'package:fitai/features/home/data/home_reads.dart';
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/cached_read.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/list/calendar_month.dart';
import 'package:fitai/features/journal/presentation/load_workout_history_failure_displayable_error.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';

class CalendarReads {
  CalendarReads(this._history, this._plans, this._muscles, this._availableSource);
  final LoadWorkoutHistoryUseCase _history;
  final HomeReads Function() _plans;
  final GetCatalogMusclesUseCase _muscles;
  final Future<StatisticsSource?> Function() _availableSource;
  final _months = <DateTime, CachedRead<DisplayableError, CalendarMonth>>{};
  DateTime? _today;
  String? _subject;
  (String?, int)? _programId;
  int _generation = 0;

  void select(String? subject) {
    if (subject == _subject) return;
    _subject = subject;
    invalidate();
  }

  void invalidate() {
    _generation++;
    for (final month in _months.values) {
      month.close();
    }
    _months.clear();
  }

  void prefetchToday() {
    final now = DateTime.now();
    unawaited(month(DateTime(now.year, now.month), DateTime(now.year, now.month, now.day)).read());
  }

  CachedRead<DisplayableError, CalendarMonth> month(DateTime first, DateTime today, {bool refresh = false}) {
    final home = _plans();
    final programId = (home.program?.id, home.templateRevision);
    if (programId != _programId) invalidate();
    _programId = programId;
    if (today != _today || refresh) invalidate();
    _today = today;
    final previous = _months.remove(first);
    if (previous == null && _months.length >= 3) _months.remove(_months.keys.first)?.close();
    final generation = _generation;
    var bypassShared = refresh;
    return _months[first] =
        previous ??
        CachedRead(
          key: ['calendar', first.millisecondsSinceEpoch, today.millisecondsSinceEpoch],
          load: () async {
            final fresh = bypassShared;
            bypassShared = false;
            final (plans, records) = await (
              first.isBefore(DateTime(today.year, today.month))
                  ? Future.value(const HomeContent(workouts: []))
                  : _plans().loadMonth(first).then((r) => r.fold((e) => throw e.displayableError(), (v) => v)),
              _records(first, today, fresh, generation),
            ).wait;
            return right(
              CalendarMonth.fromWorkouts(
                first: first,
                today: today,
                history: records.history
                    .where((w) => home.program == null || w.programId == home.program?.id || w.programId == null)
                    .toList(),
                week: records.week
                    .where((w) => home.program == null || w.programId == home.program?.id || w.programId == null)
                    .toList(),
                plans: plans.workouts,
                names: records.names,
              ),
            );
          },
          unknown: _error,
          changed: () {},
        );
  }

  Future<({List<WorkoutHistory> history, List<WorkoutHistory> week, Map<int, String> names})> _records(
    DateTime first,
    DateTime today,
    bool refresh,
    int generation,
  ) async {
    final shared = refresh ? null : await _availableSource();
    if (generation != _generation) throw const DisplayableError(message: '', cancelled: true);
    if (shared != null) {
      return (
        history: shared.history,
        week: shared.history,
        names: <int, String>{for (final m in shared.muscles) m.id: m.name},
      );
    }
    final monday = DateTime(today.year, today.month, today.day - today.weekday + 1);
    final current = first == DateTime(today.year, today.month);
    final (result, week, muscles) = await (
      _history.execute(
        fromDate: current && monday.isBefore(first) ? monday : first,
        toDate: DateTime(first.year, first.month + 1, 0),
      ),
      current ? Future.value(null) : _history.execute(fromDate: monday, toDate: today),
      _muscles.execute(),
    ).wait;
    final rows = result.fold((e) => throw e.displayableError(), (v) => v);
    return (
      history: rows,
      week: week?.fold<List<WorkoutHistory>>((e) => throw e.displayableError(), (v) => v) ?? rows,
      names: <int, String>{for (final m in muscles.getSuccess() ?? []) m.id: m.name},
    );
  }

  DisplayableError _error(Object error) {
    if (error is DisplayableError) return error;
    if (error case ParallelWaitError(errors: (AsyncError? a, AsyncError? b))) {
      final cause = a ?? b;
      if (cause != null) return _error(cause.error);
    }
    return const DisplayableError(message: 'Не удалось загрузить календарь.');
  }
}
