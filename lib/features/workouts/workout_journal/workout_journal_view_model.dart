import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/list_workouts_use_case.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_navigator.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_presentation_view_state.dart';

class WorkoutJournalViewModel extends AppCubit<WorkoutJournalViewState> {
  WorkoutJournalViewModel(super.initialState, this._navigator, this._list, this._getWorkout);
  final WorkoutJournalNavigator _navigator;
  final ListWorkoutsUseCase _list;
  final GetWorkoutByIdUseCase _getWorkout;
  int _loadVersion = 0;
  WorkoutJournalPresentationViewState get _current => state as WorkoutJournalPresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    final version = ++_loadVersion;
    emit(_current.copyWith(isLoading: true, hasError: false));
    final workouts = <WorkoutSummary>[];
    while (true) {
      final result = await _list.execute(status: const ['finished'], limit: 100, offset: workouts.length);
      if (isClosed || version != _loadVersion) return;
      if (result.getFailure() != null) {
        emit(_current.copyWith(isLoading: false, hasError: true));
        return;
      }
      final page = result.getSuccess()!;
      workouts.addAll(page);
      if (page.length < 100) break;
    }
    workouts.sort((a, b) => (b.finishedAt ?? DateTime.utc(1970)).compareTo(a.finishedAt ?? DateTime.utc(1970)));
    emit(_current.copyWith(workouts: List.unmodifiable(workouts), details: const {}, isLoading: false));
    final details = <String, Workout>{};
    for (final workout in workouts) {
      final result = await _getWorkout.execute(workout.id);
      if (isClosed || version != _loadVersion) return;
      final value = result.getSuccess();
      if (value != null) {
        details[workout.id] = value;
        emit(_current.copyWith(details: Map.unmodifiable(details)));
      }
    }
  }

  Future<void> openDetails(String id) async {
    _navigator.openDetails(id);
  }
}
