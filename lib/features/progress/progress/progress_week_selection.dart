import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_week_use_case.dart';
import 'package:fitai/features/progress/presentation/progress_failure_displayable_error.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';

mixin ProgressWeekSelection<S> on AppCubit<S> {
  LoadProgressWeekUseCase get loadWeekUseCase;
  ProgressReadStore get reads;
  ProgressWeek? get visibleWeek;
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
    await loadWeekUseCase
        .execute(start, force: force, isCurrent: current)
        .doOn(
          success: (data) {
            if (current()) displayWeek(ProgressWeek.fromData(data));
          },
          fail: (failure) {
            if (!current()) return;
            selectedWeek = visibleWeek?.start ?? previous;
            final error = failure.displayableError();
            if (!error.cancelled) showWeekError(error);
          },
        );
  }
}
