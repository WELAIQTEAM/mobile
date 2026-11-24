import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/list/workout_journal_navigator.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';

class WorkoutJournalViewModel extends AppCubit<WorkoutJournalViewState> {
  WorkoutJournalViewModel(super.initialState, this._navigator, this._loadWorkoutHistoryUseCase);

  final WorkoutJournalNavigator _navigator;
  final LoadWorkoutHistoryUseCase _loadWorkoutHistoryUseCase;
  int _loadVersion = 0;
  WorkoutJournalPresentationViewState get _current => state as WorkoutJournalPresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    final version = ++_loadVersion;
    final end = DateTime.now();
    emit(_current.copyWith(today: end, hasError: false));
    try {
      await _loadWorkoutHistoryUseCase
          .loadRange(0, end.millisecondsSinceEpoch)
          .doOn(
            success: (workouts) {
              if (!isClosed && version == _loadVersion) {
                final sorted = [...workouts]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
                emit(
                  _current.copyWith(
                    workouts: List.unmodifiable(sorted),
                    personalRecords: ProgressStatistics.allTimeRecords(sorted, end),
                  ),
                );
              }
            },
            fail: (failure) {
              if (!isClosed && version == _loadVersion && failure.error.type != ApiErrorType.cancelled) {
                emit(_current.copyWith(hasError: true));
              }
            },
          )
          .observeStatusChanges(
            (status) {
              if (!isClosed && version == _loadVersion) {
                emit(_current.copyWith(loadStatus: status.mapResult<void>((_) {})));
              }
            },
          );
    } catch (_) {
      // observeStatusChanges recorded the rejected request. The page provides Retry.
      if (!isClosed && version == _loadVersion) emit(_current.copyWith(hasError: true));
    }
  }

  Future<void> openDetails(String id) async {
    await _navigator.openDetails(id);
    if (!isClosed) await load();
  }

  void selectDate(DateTime date) => emit(_current.copyWith(selectedDate: date));

  Future<void> selectYear() async {
    final selected = state.selectedDate;
    final years = {
      state.today.year,
      selected.year,
      for (final workout in state.workouts) workout.startedAt.toLocal().year,
    }.toList()..sort((a, b) => b.compareTo(a));
    final year = await _navigator.chooseYear(
      years: years,
      selected: selected.year,
      hasHistory: state.workouts.isNotEmpty,
    );
    if (year != null && !isClosed) selectDate(DateTime(year, selected.month));
  }

  void changeMonth(int offset) {
    final date = state.selectedDate;
    selectDate(DateTime(date.year, date.month + offset));
  }
}
