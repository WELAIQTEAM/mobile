import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_order_draft.dart';
import 'package:fitai/features/workouts/domain/use_cases/edit_workout_order_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/presentation/reorder_workout_exercises_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';

class WorkoutReorderViewModel extends AppCubit<WorkoutReorderViewState> {
  WorkoutReorderViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._reorderUseCase, [
    this._editOrderUseCase = const EditWorkoutOrderUseCase(),
  ]);

  final WorkoutReorderInitialParams _params;
  final WorkoutReorderNavigator _navigator;
  final ReorderWorkoutExercisesUseCase _reorderUseCase;
  final EditWorkoutOrderUseCase _editOrderUseCase;
  WorkoutReorderPresentationViewState get _current => state as WorkoutReorderPresentationViewState;

  void reorder(int oldIndex, int newIndex) => _edit((draft) => _editOrderUseCase.moveGroup(draft, oldIndex, newIndex));

  void moveWithinSuperset(int groupIndex, int from, int to) =>
      _edit((draft) => _editOrderUseCase.moveWithinSuperset(draft, groupIndex, from, to));

  void splitSuperset(int groupIndex, int rowIndex) =>
      _edit((draft) => _editOrderUseCase.split(draft, groupIndex, rowIndex));

  void undoSplit() => _edit(_editOrderUseCase.undoSplit);

  void _edit(WorkoutOrderDraft Function(WorkoutOrderDraft) change) {
    if (state.isSaving) return;
    final draft = change(_current.draft);
    if (!identical(draft, _current.draft)) safeEmit(_current.copyWith(draft: draft));
  }

  Future<void> save() async {
    if (!state.canSave) return;
    final decision = _editOrderUseCase.prepareSave(
      _current.draft,
      workoutId: _params.workoutId,
      template: _params.template,
    );
    switch (decision) {
      case null:
        return;
      case WorkoutTemplateOrder(:final template):
        safeCall(_navigator)?.close(template);
      case WorkoutOrderNeedsUndo():
        safeCall(_navigator)?.showError(
          const DisplayableError(
            message: 'Saving split supersets is not available yet. Use Undo to restore the superset before saving.',
          ),
        );
      case WorkoutSessionOrder(:final workoutId, :final plannedExerciseIds):
        await _reorderUseCase
            .execute(workoutId: workoutId, plannedExerciseIds: plannedExerciseIds)
            .doOn(
              success: (workout) => safeCall(_navigator)?.close(workout),
              fail: (failure) {
                final error = failure.displayableError();
                if (!error.cancelled) safeCall(_navigator)?.showError(error);
              },
            )
            .observeStatusChanges((status) => safeEmit(_current.copyWith(saveResult: status.statusOnly)));
    }
  }

  void onTapClose() {
    if (!state.isSaving) safeCall(_navigator)?.close();
  }
}
