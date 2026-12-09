import 'package:fitai/features/workouts/presentation/delete_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'dart:async';
import 'dart:ui' show Rect;
import 'package:fitai/features/catalog/presentation/catalog_failure_displayable_error.dart';
import 'package:fitai/features/progress/presentation/progress_failure_displayable_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_muscles_use_case.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/presentation/finish_workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/get_workout_by_id_failure_displayable_error.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_navigator.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';

class WorkoutCompletionViewModel extends AppCubit<WorkoutCompletionViewState> {
  WorkoutCompletionViewModel(
    super.initialState,
    this._navigator,
    this._finishUseCase,
    this._getWorkoutUseCase,
    this._musclesUseCase,
    this._progressUseCase,
    this._deleteWorkoutUseCase,
  );
  final DeleteWorkoutUseCase _deleteWorkoutUseCase;
  final WorkoutCompletionNavigator _navigator;
  final FinishWorkoutUseCase _finishUseCase;
  final GetWorkoutByIdUseCase _getWorkoutUseCase;
  final GetCatalogMusclesUseCase _musclesUseCase;
  final LoadExerciseProgressUseCase _progressUseCase;
  WorkoutCompletionPresentationViewState get _current => state as WorkoutCompletionPresentationViewState;
  @override
  void onInit() {
    unawaited(
      _loadHighlights().catchError((Object error) {
        if (!isClosed) {
          _navigator.showError(const DisplayableError(message: 'Не удалось загрузить показатели тренировки.'));
        }
      }),
    );
  }

  Future<void> _loadHighlights() async {
    final workout = _current.params.workout;
    if (workout == null) return;
    final performed = <String, List<WorkoutSetExecution>>{};
    final plans = {for (final plan in workout.plan) plan.id: plan.exerciseId};
    for (final execution in workout.executions) {
      final id = execution.actualExerciseId ?? plans[execution.plannedExerciseId];
      final sets = execution.sets.where((s) => s.outcome == WorkoutSetOutcome.performed);
      if (id != null && sets.isNotEmpty) (performed[id] ??= []).addAll(sets);
    }
    if (performed.isEmpty) return;
    DisplayableError? highlightsError;
    final weights = <int, double>{};
    for (final exercise in workout.exercises) {
      final count = performed[exercise.id]?.length ?? 0;
      if (count == 0) continue;
      for (final m in exercise.muscles) {
        if (m.displayPercentage > 0) {
          weights.update(
            m.muscleId,
            (v) => v + m.displayPercentage * count,
            ifAbsent: () => m.displayPercentage.toDouble() * count,
          );
        }
      }
    }
    if (weights.isNotEmpty) {
      await _musclesUseCase.execute().doOn(
        fail: (failure) => highlightsError = failure.displayableError(),
        success: (catalog) {
          final sum = weights.values.fold<double>(0, (a, b) => a + b);
          final muscles = [
            for (final m in catalog)
              if (weights.containsKey(m.id)) (id: m.id, name: m.name, fraction: weights[m.id]! / sum),
          ]..sort((a, b) => b.fraction.compareTo(a.fraction));
          if (!isClosed) emit(_current.copyWith(muscles: List.unmodifiable(muscles)));
        },
      );
    }
    final bests = <CompletionBest>[];
    for (final entry in performed.entries) {
      if (isClosed) return;
      await _progressUseCase
          .execute(entry.key, ProgressPeriod.allTime)
          .doOn(
            fail: (failure) => highlightsError ??= failure.displayableError(),
            success: (details) {
              final type = details.exercise.metric.type;
              num? metric(WorkoutSetExecution s) => switch (type) {
                'weight' => s.weightKg,
                'duration' => s.durationSec,
                'distance' => s.distanceM,
                'reps' => s.repetitions,
                _ => null,
              };
              final candidates = entry.value.where((s) => (metric(s) ?? 0) > 0).toList()
                ..sort((a, b) => metric(b)!.compareTo(metric(a)!));
              if (candidates.isEmpty) return;
              final set = candidates.first;
              final value = metric(set)!;
              final prior = details.personalBest?.metricValue;
              if (prior != null && prior >= value || details.personalBest?.workoutId == workout.id) return;
              final unit = details.exercise.metric.unit;
              String number(num n) => n == n.round() ? n.round().toString() : n.toString();
              final label =
                  '${number(value)} $unit${type == 'weight' && set.repetitions != null ? ' × ${set.repetitions}' : ''}';
              bests.add((
                title: '${details.exercise.name} · $label',
                detail: prior == null ? 'First recorded best' : '+${number(value - prior)} $unit vs previous best',
              ));
            },
          );
    }
    if (!isClosed) {
      emit(_current.copyWith(bests: List.unmodifiable(bests)));
      if (highlightsError case final error?) _navigator.showError(error);
    }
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
      if (!isClosed) {
        _navigator.showError(const DisplayableError(message: 'Не удалось поделиться результатом тренировки.'));
      }
    }
  }

  bool _exitSheetOpen = false;
  Future<void> requestExit() async {
    if (_exitSheetOpen || state.saving || _finished != null) return;
    _exitSheetOpen = true;
    try {
      final choice = await _navigator.confirmExit();
      if (isClosed || state.saving || _finished != null) return;
      if (choice == WorkoutPromptChoice.confirm) await save();
      final workout = _current.params.workout;
      if (choice == WorkoutPromptChoice.discard && workout != null) {
        await _deleteWorkoutUseCase
            .execute(workoutId: workout.id)
            .doOn(
              success: (_) {
                if (!isClosed) _navigator.openHome();
              },
              fail: (failure) {
                if (!isClosed) _navigator.showError(failure.displayableError());
              },
            )
            .observeStatusChanges((result) {
              if (!isClosed) emit(_current.copyWith(saveStatus: result.mapResult<void>((_) {})));
            });
      }
    } finally {
      _exitSheetOpen = false;
    }
  }

  void dismiss() {
    if (!state.saving) _navigator.close();
  }

  Future<void> review() => _finishAndClose(WorkoutCompletionDestination.review);

  Workout? _finished;
  Future<void> save() => _finishAndClose(WorkoutCompletionDestination.saved);

  Future<void> _finishAndClose(WorkoutCompletionDestination destination) async {
    if (!state.canSave || _finished != null) return;
    try {
      await _save().observeStatusChanges((status) {
        if (!isClosed) emit(_current.copyWith(saveStatus: status));
      });
      final workout = _finished;
      if (workout != null && !isClosed) _navigator.close((destination: destination, workout: workout));
    } catch (_) {
      if (!isClosed) _navigator.showError(const DisplayableError(message: 'Не удалось сохранить тренировку.'));
    }
  }

  Future<void> _save() async {
    // Reconcile a retry if the server committed the previous finish before the response was lost.
    final result = await _getWorkoutUseCase
        .execute(_current.params.workout!.id)
        .doOn(
          fail: (f) {
            if (!isClosed) _navigator.showError(f.displayableError());
          },
        );
    final fresh = result.getSuccess();
    if (fresh == null || isClosed) return;
    await _finishUseCase
        .execute(workout: fresh)
        .doOn(
          success: (workout) => _finished = workout,
          fail: (f) {
            if (!isClosed) _navigator.showError(f.displayableError());
          },
        );
  }
}
