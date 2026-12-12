import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/home/data/home_reads.dart';

mixin ProgressWeekSelection<S> on AppCubit<S> {
  ProgressReads get reads;
  HomeReads? get home;
  void displayWeek(ProgressWeek week);
  void showWeekError(DisplayableError error);
  DateTime selectedWeek = progressMonday(DateTime.now());
  int _weekRequest = 0;
  Future<void> changeWeek(int offset) => loadWeek(progressDay(selectedWeek, offset * 7));

  Future<void> loadWeek(DateTime start, {bool force = false}) async {
    if (start.isAfter(progressMonday(DateTime.now())) || reads.closed) return;
    final previous = selectedWeek;
    selectedWeek = start;
    final request = ++_weekRequest;
    bool current() => safeCall(_weekRequest) == request && !reads.closed;
    void fail(Object error) {
      if (!current()) return;
      selectedWeek = visibleWeek?.start ?? previous;
      showWeekError(DisplayableError.fromCause(cause: error, message: 'Не удалось загрузить прогресс за неделю.'));
    }

    final source = reads.source;
    if (force || source.data == null || source.failure != null) await source.read(force: force);
    if (!current()) return;
    if (source.failure case final failure?) {
      fail(failure.error);
      return;
    }
    final data = source.data;
    if (data == null) return;
    final workouts = <Workout>[];
    final homeReads = home;
    if (homeReads != null) {
      final end = progressDay(start, 6);
      final months = {DateTime(start.year, start.month), DateTime(end.year, end.month)};
      for (final month in months) {
        final result = await homeReads.loadMonth(month);
        if (!current()) return;
        final rows = result.fold<List<Workout>?>((failure) {
          fail(failure.error);
          return null;
        }, (data) => data.workouts);
        if (rows == null) return;
        workouts.addAll(rows.where((w) => !w.scheduledDate!.isBefore(start) && !w.scheduledDate!.isAfter(end)));
      }
    }
    displayWeek(ProgressWeek.fromSource(start, data, workouts));
  }

  ProgressWeek? get visibleWeek;
}
