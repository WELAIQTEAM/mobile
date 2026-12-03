import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

mixin ProgressWeekSelection<S> on AppCubit<S> {
  ProgressReads get reads;
  WorkoutRepository? get workoutRepository;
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
    bool current() => !isClosed && !reads.closed && request == _weekRequest;
    void fail(Object error) {
      if (!current()) return;
      selectedWeek = visibleWeek?.start ?? previous;
      showWeekError(DisplayableError.fromCause(cause: error, message: 'Не удалось загрузить прогресс за неделю.'));
    }

    final source = reads.source;
    if (force || source.data == null || source.failure != null) await source.read(force: force);
    if (!current()) return;
    if (source.failure case final error?) {
      fail(error);
      return;
    }
    final data = source.data;
    if (data == null) return;
    final workouts = <Workout>[];
    final repository = workoutRepository;
    if (repository != null) {
      while (true) {
        final result = await repository.list(
          scheduledFrom: start,
          scheduledTo: progressDay(start, 6),
          limit: 100,
          offset: workouts.length,
        );
        if (!current()) return;
        final rows = result.fold<List<Workout>?>((error) {
          fail(error);
          return null;
        }, (v) => v);
        if (rows == null) return;
        workouts.addAll(rows);
        if (rows.length < 100) break;
      }
    }
    displayWeek(ProgressWeek.fromSource(start, data, workouts));
  }

  ProgressWeek? get visibleWeek;
}
