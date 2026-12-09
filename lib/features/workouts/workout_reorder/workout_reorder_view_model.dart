import 'package:fitai/features/workouts/presentation/reorder_workout_exercises_failure_displayable_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';

class WorkoutReorderViewModel extends AppCubit<WorkoutReorderViewState> {
  WorkoutReorderViewModel(super.initialState, this._params, this._navigator, this._reorder);

  final WorkoutReorderInitialParams _params;
  final WorkoutReorderNavigator _navigator;
  final ReorderWorkoutExercisesUseCase _reorder;
  WorkoutReorderPresentationViewState get _current => state as WorkoutReorderPresentationViewState;

  void reorder(int oldIndex, int newIndex) {
    if (_current.isSaving) return;
    final groups = [..._current.groups];
    groups.insert(newIndex, groups.removeAt(oldIndex));
    emit(_current.copyWith(groups: List.unmodifiable(groups)));
  }

  void moveWithinSuperset(int groupIndex, int from, int to) {
    if (_current.isSaving || groupIndex < 0 || groupIndex >= _current.groups.length) return;
    final group = _current.groups[groupIndex];
    if (from == to || from < 0 || to < 0 || from >= group.length || to >= group.length) return;
    final swapped = [...group];
    swapped.insert(to, swapped.removeAt(from));
    final groups = [..._current.groups];
    groups[groupIndex] = List.unmodifiable(swapped);
    emit(_current.copyWith(groups: List.unmodifiable(groups)));
  }

  Future<void> save() async {
    if (!_current.canSave || _params.workoutId.isEmpty) return;
    if (_params.template case final template?) {
      _navigator.close(template.withRows(_current.orderedIds));
      return;
    }
    final result = await _reorder
        .execute(workoutId: _params.workoutId, plannedExerciseIds: _current.orderedIds)
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(saveResult: result));
        });
    if (isClosed) return;
    result.fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (workout) => _navigator.close(workout),
    );
  }

  void onTapClose() {
    if (!_current.isSaving) _navigator.close();
  }
}
