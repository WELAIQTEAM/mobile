import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_alternatives_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_exercise_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/preview_replacement_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/replace_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/presentation/get_exercise_by_id_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/preview_replacement_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/replace_planned_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_navigator.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';

class WorkoutReplaceExerciseViewModel extends AppCubit<WorkoutReplaceExerciseViewState> {
  WorkoutReplaceExerciseViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._alternativesUseCase,
    this._getExerciseUseCase,
    this._replacePlannedExerciseUseCase,
    this._previewUseCase,
  );

  final WorkoutReplaceExerciseInitialParams _params;
  final WorkoutReplaceExerciseNavigator _navigator;
  final GetCatalogExerciseAlternativesUseCase _alternativesUseCase;
  final GetExerciseByIdUseCase _getExerciseUseCase;
  final ReplacePlannedExerciseUseCase _replacePlannedExerciseUseCase;
  final PreviewReplacementUseCase _previewUseCase;
  List<CatalogExerciseAlternative> _items = const [];
  bool _loading = false;

  WorkoutReplaceExercisePresentationViewState get _current => state as WorkoutReplaceExercisePresentationViewState;

  @override
  void onInit() {
    load();
  }

  Future<void> load() async {
    if (_loading || state.isSaving) return;
    final exercise = _params.exercise;
    if (exercise == null || _params.workoutId.isEmpty) {
      safeEmit(_current.copyWith(isLoading: false, hasError: true));
      return;
    }
    _loading = true;
    safeEmit(_current.copyWith(isLoading: true, hasError: false, clearSelection: true));
    try {
      await _alternativesUseCase
          .execute(exercise.exercise.id)
          .doOn(
            success: (items) {
              final sorted = [...items]..sort((a, b) => a.position.compareTo(b.position));
              final seen = {exercise.exercise.id};
              _items = sorted.where((item) => seen.add(item.id)).toList(growable: false);
              safeEmit(_current.copyWith(isLoading: false, alternatives: _filter(state.query)));
            },
            fail: (failure) =>
                safeEmit(_current.copyWith(isLoading: false, hasError: failure.error.type != ApiErrorType.cancelled)),
          );
    } catch (_) {
      safeEmit(_current.copyWith(isLoading: false, hasError: true));
    } finally {
      _loading = false;
    }
  }

  List<CatalogExerciseAlternative> _filter(String query) {
    final term = query.trim().toLowerCase();
    return List.unmodifiable(_items.where((item) => item.name.toLowerCase().contains(term)));
  }

  void search(String query) {
    if (state.isSaving) return;
    final items = _filter(query);
    safeEmit(
      _current.copyWith(
        query: query,
        alternatives: items,
        clearSelection: !items.any((item) => item.id == state.selectedId),
      ),
    );
  }

  void select(String id) {
    if (state.isSaving || state.isLoading || state.hasError || !state.alternatives.any((item) => item.id == id)) return;
    safeEmit(_current.copyWith(selectedId: id, clearSelection: id == state.selectedId));
  }

  void setFuture(bool value) {
    if (!state.isSaving) safeEmit(_current.copyWith(useInFutureWorkouts: value));
  }

  Future<void> save() async {
    final id = state.selectedId;
    final row = _params.exercise?.planned;
    if (id == null || row == null || state.isSaving || state.isLoading || state.hasError) return;
    try {
      final updated = await _replace(
        row.id,
        id,
        state.useInFutureWorkouts,
      ).observeStatusChanges((value) => safeEmit(_current.copyWith(saveResult: value.statusOnly)));
      if (updated != null) safeCall(_navigator)?.close(updated);
    } catch (_) {
      _error(const DisplayableError(message: 'Не удалось заменить упражнение.'));
    }
  }

  void _error(DisplayableError error) {
    if (!error.cancelled) safeCall(_navigator)?.showError(error);
  }

  Future<Workout?> _replace(String rowId, String id, bool future) async {
    final template = _params.template;
    if (template == null) {
      final result = await _replacePlannedExerciseUseCase
          .execute(workoutId: _params.workoutId, plannedExerciseId: rowId, exerciseId: id, useInFutureWorkouts: future)
          .doOn(fail: (failure) => _error(failure.displayableError()));
      return result.getSuccess();
    }
    final preview = await _previewUseCase
        .execute(templateId: template.id, rowId: rowId, exerciseId: id)
        .doOn(fail: (failure) => _error(failure.displayableError()));
    final row = safeCall(preview)?.getSuccess();
    if (row == null) return null;
    final existing = template.exercises.where((item) => item.id == id).firstOrNull;
    final detail =
        existing ??
        (await _getExerciseUseCase.execute(id).doOn(fail: (failure) => _error(failure.displayableError())))
            .getSuccess();
    if (detail == null) return null;
    return template.withRows(
      template.plan.map((item) => item.id).toList(),
      replaceRow: rowId,
      replacement: detail,
      preview: row,
      useInFutureWorkouts: future,
    );
  }

  void onTapClose() {
    if (!state.isSaving) safeCall(_navigator)?.close();
  }
}
