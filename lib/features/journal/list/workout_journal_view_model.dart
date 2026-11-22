import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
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
    final date = state.selectedDate;
    final fromDate = DateTime(date.year, date.month);
    final toDate = DateTime(date.year, date.month + 1, 0);
    emit(_current.copyWith(hasError: false));
    await _loadWorkoutHistoryUseCase
        .execute(fromDate: fromDate, toDate: toDate)
        .doOn(
          success: (workouts) {
            if (!isClosed && version == _loadVersion) {
              emit(_current.copyWith(workouts: workouts));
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
              emit(_current.copyWith(loadStatus: status.mapResult<void>((_) => null)));
            }
          },
        );
  }

  void openDetails(String id) => _navigator.openDetails(id);

  void selectDate(DateTime date) {
    final previous = state.selectedDate;
    final changedMonth = date.year != previous.year || date.month != previous.month;
    emit(
      _current.copyWith(
        selectedDate: date,
        workouts: changedMonth ? const [] : null,
        loadStatus: changedMonth ? const FutureResult.empty() : null,
        hasError: changedMonth ? false : null,
      ),
    );
    if (changedMonth) load();
  }

  void changeMonth(int offset) {
    final date = state.selectedDate;
    selectDate(DateTime(date.year, date.month + offset));
  }
}
