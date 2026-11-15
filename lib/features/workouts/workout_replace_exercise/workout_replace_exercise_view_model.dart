import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_alternatives_use_case.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_exercise_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/select_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_selected_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_navigator.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';

class WorkoutReplaceExerciseViewModel extends AppCubit<WorkoutReplaceExerciseViewState> {
  WorkoutReplaceExerciseViewModel(super.initialState, this._params, this._navigator, this._alternatives,
      this._getExercise, this._select, this._change);

  final WorkoutReplaceExerciseInitialParams _params;
  final WorkoutReplaceExerciseNavigator _navigator;
  final GetCatalogExerciseAlternativesUseCase _alternatives;
  final GetExerciseByIdUseCase _getExercise;
  final SelectWorkoutExerciseUseCase _select;
  final ChangeSelectedWorkoutExerciseUseCase _change;
  WorkoutReplaceExercisePresentationViewState get _current => state as WorkoutReplaceExercisePresentationViewState;

  @override
  void onInit() { load(); }

  Future<void> load() async {
    final exercise = _params.exercise;
    if (exercise == null || _params.workoutId.isEmpty) {
      emit(_current.copyWith(isLoading: false, hasError: true));
      return;
    }
    emit(_current.copyWith(isLoading: true, hasError: false));
    final result = await _alternatives.execute(exercise.exercise.id);
    if (isClosed) return;
    await result.fold((failure) async {
      emit(_current.copyWith(isLoading: false, hasError: true));
    }, (items) async {
      final compatible = items.where((item) => item.measurementType == exercise.exercise.measurementType).toList();
      final results = await Future.wait(compatible.map((item) => _getExercise.execute(item.id)));
      if (isClosed) return;
      final details = <String, Exercise>{};
      for (final result in results) {
        result.fold((_) {}, (exercise) => details[exercise.id] = exercise);
      }
      emit(_current.copyWith(alternatives: List.unmodifiable(compatible), details: Map.unmodifiable(details), isLoading: false));
    });
  }

  void select(String id) { if (!_current.isSaving) emit(_current.copyWith(selectedId: id)); }

  Future<void> save() async {
    final id = _current.selectedId;
    final exercise = _params.exercise;
    if (id == null || exercise == null || _current.isSaving) return;
    emit(_current.copyWith(isSaving: true));
    final detailResult = _current.details[id] == null ? await _getExercise.execute(id) : null;
    if (isClosed) return;
    final detail = _current.details[id] ?? detailResult?.fold((_) => null, (value) => value);
    if (detail == null) {
      emit(_current.copyWith(isSaving: false));
      detailResult?.fold((failure) => _navigator.showError(failure.displayableError()), (_) {});
      return;
    }
    final execution = _params.execution;
    if (execution == null) {
      final result = await _select.execute(workoutId: _params.workoutId, plannedExerciseId: exercise.planned.id, actualExerciseId: id);
      if (isClosed) return;
      result.fold((failure) { emit(_current.copyWith(isSaving: false)); _navigator.showError(failure.displayableError()); }, (_) => _navigator.close(detail));
    } else {
      final result = await _change.execute(workoutId: _params.workoutId, executionId: execution.id, actualExerciseId: id, notes: execution.notes);
      if (isClosed) return;
      result.fold((failure) { emit(_current.copyWith(isSaving: false)); _navigator.showError(failure.displayableError()); }, (_) => _navigator.close(detail));
    }
  }

  void onTapClose() { if (!_current.isSaving) _navigator.close(); }
}
