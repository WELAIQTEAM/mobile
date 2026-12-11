import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/presentation/reorder_workout_exercises_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';

class WorkoutReorderViewModel extends AppCubit<WorkoutReorderViewState> {
  WorkoutReorderViewModel(super.initialState, this._params, this._navigator, this._reorderUseCase);

  final WorkoutReorderInitialParams _params;
  final WorkoutReorderNavigator _navigator;
  final ReorderWorkoutExercisesUseCase _reorderUseCase;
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

  void splitSuperset(int groupIndex, int rowIndex) {
    final groups = [..._current.groups];
    if (_current.isSaving || groupIndex < 0 || groupIndex >= groups.length) return;
    final members = groups[groupIndex];
    if (members.length < 2 || rowIndex < 0 || rowIndex >= members.length) return;
    final number = groups.take(groupIndex + 1).where((g) => g.length > 1).length;
    final remaining = [...members];
    final detached = remaining.removeAt(rowIndex);
    groups.replaceRange(groupIndex, groupIndex + 1, [
      List.unmodifiable(remaining),
      [detached],
    ]);
    emit(
      _current.copyWith(
        groups: List.unmodifiable(groups),
        splits: [
          ..._current.splits,
          (number: number, members: members, detachedId: detached.planned.id),
        ],
      ),
    );
  }

  void undoSplit() {
    if (_current.isSaving || _current.splits.isEmpty) return;
    final split = _current.splits.last;
    final groups = [..._current.groups];
    final detached = groups.removeAt(groups.indexWhere((g) => g.singleOrNull?.planned.id == split.detachedId)).single;
    final index = split.members.indexWhere((e) => e.planned.id == split.detachedId);
    final anchor = split.members.firstWhere((e) => e.planned.id != split.detachedId).planned.id;
    final group = groups.indexWhere((g) => g.any((e) => e.planned.id == anchor));
    groups[group] = List.unmodifiable([...groups[group]]..insert(index, detached));
    emit(
      _current.copyWith(
        groups: List.unmodifiable(groups),
        splits: _current.splits.sublist(0, _current.splits.length - 1),
      ),
    );
  }

  Future<void> save() async {
    if (!_current.canSave) return;
    if (_params.template case final template?) {
      final detachRows = <String>{
        for (final split in _current.splits)
          if (split.members.length == 2) ...split.members.map((item) => item.planned.id) else split.detachedId,
      };
      _navigator.close(template.withRows(_current.orderedIds, detachRows: detachRows));
      return;
    }
    if (_params.workoutId.isEmpty) return;
    if (_current.splits.isNotEmpty) {
      _navigator.showError(
        const DisplayableError(
          message: 'Saving split supersets is not available yet. Use Undo to restore the superset before saving.',
        ),
      );
      return;
    }
    await _reorderUseCase
        .execute(workoutId: _params.workoutId, plannedExerciseIds: _current.orderedIds)
        .doOn(
          success: (workout) => safeCall(_navigator)?.close(workout),
          fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
        )
        .observeStatusChanges((status) => safeEmit(_current.copyWith(saveResult: status)));
  }

  void onTapClose() {
    if (!_current.isSaving) _navigator.close();
  }
}
