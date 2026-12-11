import 'dart:async';
import 'dart:ui' show Rect;

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/catalog/presentation/catalog_failure_displayable_error.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/presentation/progress_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/presentation/delete_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/get_workout_by_id_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_navigator.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';

class WorkoutCompletionViewModel extends AppCubit<WorkoutCompletionViewState> {
  WorkoutCompletionViewModel(
    super.initialState,
    this._navigator,
    this._getWorkoutUseCase,
    this._musclesUseCase,
    this._progressUseCase,
    this._deleteWorkoutUseCase,
  );
  final WorkoutCompletionNavigator _navigator;
  final GetWorkoutByIdUseCase _getWorkoutUseCase;
  final GetCatalogMusclesUseCase _musclesUseCase;
  final LoadExerciseProgressUseCase _progressUseCase;
  final DeleteWorkoutUseCase _deleteWorkoutUseCase;

  bool _exitSheetOpen = false;
  bool _closing = false;
  bool _reviewOpen = false;

  WorkoutCompletionPresentationViewState get _current => state as WorkoutCompletionPresentationViewState;
  @override
  void onInit() {
    unawaited(
      _loadHighlights().catchError((Object error) {
        safeCall(_navigator)?.showError(const DisplayableError(message: 'Не удалось загрузить показатели тренировки.'));
      }),
    );
  }

  Future<void> _loadHighlights() async {
    final workout = _current.params.workout;
    if (workout == null) return;
    final performed = _performedSets(workout);
    if (performed.isEmpty) return;
    DisplayableError? highlightsError;
    final weights = _muscleWeights(workout, performed);
    if (weights.isNotEmpty) {
      await _musclesUseCase.execute().doOn(
        fail: (failure) => highlightsError = failure.displayableError(),
        success: (catalog) {
          final sum = weights.values.fold<double>(0, (a, b) => a + b);
          final muscles = [
            for (final m in catalog)
              if (weights.containsKey(m.id)) (id: m.id, name: m.name, fraction: weights[m.id]! / sum),
          ]..sort((a, b) => b.fraction.compareTo(a.fraction));
          safeEmit(_current.copyWith(muscles: List.unmodifiable(muscles)));
        },
      );
    }
    final bests = <CompletionBest>[];
    for (final entry in performed.entries) {
      final progress = safeCall(_progressUseCase);
      if (progress == null) return;
      await progress
          .execute(entry.key, ProgressPeriod.allTime)
          .doOn(
            fail: (failure) => highlightsError ??= failure.displayableError(),
            success: (details) {
              final best = _sessionBest(workout.id, details, entry.value);
              if (best != null) bests.add(best);
            },
          );
    }
    safeEmit(_current.copyWith(bests: List.unmodifiable(bests)));
    if (highlightsError case final error?) safeCall(_navigator)?.showError(error);
  }

  Map<String, List<WorkoutSetExecution>> _performedSets(Workout workout) {
    final performed = <String, List<WorkoutSetExecution>>{};
    final plans = {for (final plan in workout.plan) plan.id: plan.exerciseId};
    for (final execution in workout.executions) {
      final id = execution.actualExerciseId ?? plans[execution.plannedExerciseId];
      final sets = execution.sets.where((s) => s.outcome == WorkoutSetOutcome.performed);
      if (id != null && sets.isNotEmpty) (performed[id] ??= []).addAll(sets);
    }
    return performed;
  }

  Map<int, double> _muscleWeights(Workout workout, Map<String, List<WorkoutSetExecution>> performed) {
    final weights = <int, double>{};
    for (final exercise in workout.exercises) {
      final count = performed[exercise.id]?.length ?? 0;
      if (count == 0) continue;
      for (final muscle in exercise.muscles) {
        if (muscle.displayPercentage <= 0) continue;
        weights[muscle.muscleId] = (weights[muscle.muscleId] ?? 0.0) + muscle.displayPercentage * count;
      }
    }
    return weights;
  }

  CompletionBest? _sessionBest(String workoutId, ExerciseProgressDetails details, List<WorkoutSetExecution> sets) {
    if (details.personalBest?.workoutId != workoutId) return null;
    final metric = details.exercise.metric;
    num value(WorkoutSetExecution set) => switch (metric.type) {
      'weight' => set.weightKg ?? 0,
      'duration' => set.durationSec ?? 0,
      'distance' => set.distanceM ?? 0,
      'reps' => set.repetitions ?? 0,
      _ => 0,
    };
    final candidates = sets.where((set) => value(set) > 0).toList()..sort((a, b) => value(b).compareTo(value(a)));
    final best = candidates.firstOrNull;
    if (best == null) return null;
    final number = value(best);
    final formatted = number == number.round() ? number.round().toString() : number.toString();
    final reps = metric.type == 'weight' && best.repetitions != null ? ' × ${best.repetitions}' : '';
    return (title: '${details.exercise.name} · $formatted ${metric.unit}$reps', detail: 'Personal best this session');
  }

  void setCountInStats(bool value) {
    if (!state.saving) emit(_current.copyWith(countInStats: value));
  }

  Future<void> share(Rect origin) async {
    if (state.saving || !state.canSave) return;
    final text = [
      state.subtitle,
      '${state.done}/${state.total} sets',
      state.time,
      '${state.volume} kg',
    ].where((s) => s.isNotEmpty).join(' · ');
    try {
      await _navigator.share(text, origin);
    } catch (_) {
      safeCall(_navigator)?.showError(const DisplayableError(message: 'Не удалось поделиться результатом тренировки.'));
    }
  }

  Future<void> discard() async {
    if (_exitSheetOpen || _closing || state.saving) return;
    _exitSheetOpen = true;
    try {
      final choice = await _navigator.confirmDiscard(_current.params.workout?.title ?? 'Workout');
      final workout = safeCall(_current)?.params.workout;
      if (workout == null || state.saving || choice != WorkoutPromptChoice.discard) return;
      await _deleteWorkoutUseCase
          .execute(workoutId: workout.id)
          .doOn(
            success: (_) => safeCall(this)?._close(),
            fail: (failure) => safeCall(_navigator)?.showError(failure.displayableError()),
          )
          .observeStatusChanges((status) => safeEmit(_current.copyWith(saveStatus: status.statusOnly)));
    } finally {
      _exitSheetOpen = false;
    }
  }

  void dismiss() {
    if (state.saving || _closing) return;
    _close();
  }

  void _close() {
    _closing = true;
    _navigator.close();
  }

  Future<void> review() async {
    final workout = _current.params.workout;
    if (_reviewOpen || workout == null || state.saving) return;
    _reviewOpen = true;
    try {
      await _navigator.review(workout);
      final result = await safeCall(_getWorkoutUseCase)?.execute(workout.id);
      safeCall(result)?.doOn(
        success: (updated) => emit(
          _current.copyWith(
            params: WorkoutCompletionInitialParams(workout: updated, endedAt: _current.end),
          ),
        ),
        fail: (failure) => _navigator.showError(failure.displayableError()),
      );
      if (result?.isRight() == true) await safeCall(this)?._loadHighlights();
    } finally {
      _reviewOpen = false;
    }
  }
}
