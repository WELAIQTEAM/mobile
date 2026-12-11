import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercise_alternatives_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_exercise_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/replace_planned_exercise_use_case.dart';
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
  );

  final WorkoutReplaceExerciseInitialParams _params;
  final WorkoutReplaceExerciseNavigator _navigator;
  final GetCatalogExerciseAlternativesUseCase _alternativesUseCase;
  final GetExerciseByIdUseCase _getExerciseUseCase;
  final ReplacePlannedExerciseUseCase _replacePlannedExerciseUseCase;
  WorkoutReplaceExercisePresentationViewState get _current => state as WorkoutReplaceExercisePresentationViewState;

  @override
  void onInit() {
    load();
  }

  Future<void> load() async {
    final exercise = _params.exercise;
    if (exercise == null || _params.workoutId.isEmpty) {
      emit(_current.copyWith(isLoading: false, hasError: true));
      return;
    }
    emit(_current.copyWith(isLoading: true, hasError: false));
    final result = await _alternativesUseCase
        .execute(exercise.exercise.id)
        .doOn(
          fail: (failure) {
            safeEmit(_current.copyWith(isLoading: false, hasError: failure.error.type != ApiErrorType.cancelled));
          },
        );
    final items = safeCall(result)?.getSuccess();
    if (items == null) return;
    final results = await Future.wait(items.map((item) => _getExerciseUseCase.execute(item.id)));
    final details = {
      for (final result in results)
        if (result.getSuccess() case final detail?) detail.id: detail,
    };
    final alternatives = _params.template == null
        ? items
        : items.where((item) => details.containsKey(item.id) && exercise.planned.supportsTargets(item.measurementType));
    safeEmit(
      _current.copyWith(
        alternatives: List.unmodifiable(alternatives),
        details: Map.unmodifiable(details),
        isLoading: false,
      ),
    );
  }

  void select(String id) {
    if (!_current.isSaving) emit(_current.copyWith(selectedId: id));
  }

  Future<void> save() async {
    final id = _current.selectedId;
    final exercise = _params.exercise;
    if (id == null || exercise == null || _current.isSaving) return;
    if (_params.template case final template?) {
      final replacement = _current.details[id];
      if (replacement == null || !exercise.planned.supportsTargets(replacement.measurementType)) return;
      _navigator.close(
        template.withRows(
          template.plan.map((row) => row.id).toList(),
          replaceRow: exercise.planned.id,
          replacement: replacement,
        ),
      );
      return;
    }
    try {
      await _replacePlannedExerciseUseCase
          .execute(
            workoutId: _params.workoutId,
            plannedExerciseId: exercise.planned.id,
            exerciseId: id,
          )
          .doOn(
            fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
            success: (workout) {
              safeEmit(_current.copyWith(saveResult: const FutureResult<void>.empty()));
              safeCall(_navigator)?.close(workout);
            },
          )
          .observeStatusChanges((result) => safeEmit(_current.copyWith(saveResult: result.statusOnly)));
    } catch (_) {
      safeCall(_navigator)?.showError(const DisplayableError(message: 'Не удалось заменить упражнение.'));
    }
  }

  void onTapClose() {
    if (!_current.isSaving) _navigator.close();
  }
}
