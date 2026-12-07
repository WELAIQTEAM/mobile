import 'dart:async';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/correct_skipped_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_execution_notes_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_set_use_case.dart';
import 'package:fitai/features/workouts/presentation/update_workout_set_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/correct_skipped_workout_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/update_workout_execution_notes_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/get_workout_by_id_failure_displayable_error.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_navigator.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';

class WorkoutJournalDetailsViewModel extends AppCubit<WorkoutJournalDetailsViewState> {
  WorkoutJournalDetailsViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._getWorkoutUseCase,
    this._updateSetUseCase,
    this._updateNotesUseCase,
    this._correctSkippedUseCase,
    this._progressUseCase, [
    this._historyChanged,
  ]);
  final void Function()? _historyChanged;
  final WorkoutJournalDetailsInitialParams _params;
  final WorkoutJournalDetailsNavigator _navigator;
  final GetWorkoutByIdUseCase _getWorkoutUseCase;
  final UpdateWorkoutSetUseCase _updateSetUseCase;
  final UpdateWorkoutExecutionNotesUseCase _updateNotesUseCase;
  final LoadExerciseProgressUseCase _progressUseCase;
  final CorrectSkippedWorkoutExerciseUseCase _correctSkippedUseCase;
  WorkoutJournalDetailsPresentationViewState get _current => state as WorkoutJournalDetailsPresentationViewState;
  @override
  void onInit() {
    if (state.workout == null) {
      unawaited(load());
    } else if (state.mode == JournalDetailsMode.share) {
      unawaited(_loadPersonalBests());
    }
  }

  Future<void> load() async {
    if (_params.workoutId.isEmpty) {
      emit(_current.copyWith(isLoading: false, hasError: true));
      return;
    }
    emit(_current.copyWith(isLoading: true, hasError: false));
    await _getWorkoutUseCase
        .execute(_params.workoutId)
        .doOn(
          success: (workout) {
            safeEmit(_current.copyWith(workout: workout, isLoading: false));
            if (state.mode == JournalDetailsMode.share) _loadPersonalBests();
          },
          fail: (_) => safeEmit(_current.copyWith(hasError: true, isLoading: false)),
        );
  }

  void navigateBack() {
    if (!state.saving) _navigator.close();
  }

  void showError(DisplayableError error) {
    if (!isClosed) _navigator.showError(error);
  }

  void changeNote(WorkoutExerciseExecution e, String value) {
    if (state.saving) return;
    final notes = {..._current.notes, e.id: value.trim()};
    if (notes[e.id] == (e.notes ?? '')) notes.remove(e.id);
    emit(_current.copyWith(notes: Map.unmodifiable(notes)));
  }

  void changeSet(WorkoutSetExecution s, JournalValues v) {
    if (state.saving) return;
    final edits = {..._current.edits, s.id: v};
    if (v == valuesOf(s) || v.outcome == WorkoutSetOutcome.skipped && s.outcome == v.outcome) edits.remove(s.id);
    emit(_current.copyWith(edits: Map.unmodifiable(edits)));
  }

  Future<void> save() async {
    if (state.saving || !state.showSave || state.workout == null) return;
    try {
      await _persist().observeStatusChanges((s) => safeEmit(_current.copyWith(saving: s.isPending)));
    } catch (_) {
      showError(const DisplayableError(message: 'Не удалось сохранить правки. Попробуйте ещё раз.'));
    }
  }

  Future<void> _persist() async {
    final snapshot = _current;
    final id = snapshot.workout!.id;
    if (snapshot.edits.isNotEmpty || snapshot.notes.isNotEmpty) {
      // Read before each attempt so a lost response or a partially saved batch can be retried.
      final result = await _getWorkoutUseCase.execute(id).doOn(fail: (f) => showError(f.displayableError()));
      final w = result.getSuccess();
      if (w == null || isClosed) return;
      final server = snapshot.copyWith(workout: w, edits: {}, notes: {});
      for (final group in server.groups) {
        for (final item in group.exercises) {
          if (isClosed) return;
          final e = server.executionFor(item);
          final sets = server.setsFor(item);
          final dirty = [
            for (final s in sets)
              if (snapshot.edits.containsKey(s.id) || snapshot.edits.containsKey(s.plannedSetId)) s,
          ];
          JournalValues desired(WorkoutSetExecution s) =>
              snapshot.edits[s.id] ?? snapshot.edits[s.plannedSetId] ?? valuesOf(s);
          if (dirty.isNotEmpty && e.outcome == 'skipped' && e.sets.isEmpty) {
            final r = await _correctSkippedUseCase
                .execute(
                  workoutId: id,
                  executionId: e.id,
                  actualExerciseId: item.exercise.id,
                  notes: snapshot.notes[e.id] ?? e.notes,
                  sets: [for (final s in sets) _input(item, s, desired(s))],
                )
                .doOn(fail: (f) => showError(f.displayableError()));
            if (r.isFailure || isClosed) {
              await _refreshDraft();
              return;
            }
          } else {
            // Promote performed sets before skipping others so an exercise always retains its last performed set.
            dirty.sort((a, b) => desired(a).outcome.index.compareTo(desired(b).outcome.index));
            for (final s in dirty) {
              final v = desired(s);
              if (v == valuesOf(s)) continue;
              final i = _input(item, s, v);
              final r = await _updateSetUseCase
                  .execute(
                    workoutId: id,
                    setId: s.id,
                    outcome: v.outcome,
                    kind: i.setKind!,
                    plannedSetId: s.plannedSetId,
                    repetitions: i.reps,
                    weightKg: i.weightKg,
                    durationSec: i.durationSec,
                    distanceM: i.distanceM,
                    startedAtMs: s.startedAtMs,
                    finishedAtMs: s.finishedAtMs,
                  )
                  .doOn(fail: (f) => showError(f.displayableError()));
              if (r.isFailure || isClosed) {
                await _refreshDraft();
                return;
              }
            }
            final note = snapshot.notes[e.id];
            if (note != null && note != (e.notes ?? '')) {
              final r = await _updateNotesUseCase
                  .execute(workoutId: id, executionId: e.id, notes: note)
                  .doOn(fail: (f) => showError(f.displayableError()));
              if (r.isFailure || isClosed) {
                await _refreshDraft();
                return;
              }
            }
          }
        }
      }
      _historyChanged?.call();
      final refreshed = await _getWorkoutUseCase.execute(id).doOn(fail: (f) => showError(f.displayableError()));
      if (isClosed || refreshed.isFailure) return;
      _saved(refreshed.getSuccess()!);
    } else {
      _saved(snapshot.workout!);
    }
  }

  // A batch uses separate API operations. Rebase remaining edits on the server after a partial save.
  Future<void> _refreshDraft() async {
    _historyChanged?.call();
    if (isClosed) return;
    final fresh = (await _getWorkoutUseCase.execute(_params.workoutId)).getSuccess();
    if (isClosed || fresh == null) return;
    final server = _current.copyWith(workout: fresh, notes: {}, edits: {});
    final edits = <String, JournalValues>{}, notes = <String, String>{};
    for (final group in server.groups) {
      for (final item in group.exercises) {
        final e = server.executionFor(item);
        final note = _current.notes[e.id];
        if (note != null && note != (e.notes ?? '')) notes[e.id] = note;
        for (final set in server.setsFor(item)) {
          final v = _current.edits[set.id] ?? _current.edits[set.plannedSetId];
          if (v != null &&
              v != valuesOf(set) &&
              !(v.outcome == WorkoutSetOutcome.skipped && set.outcome == v.outcome)) {
            edits[set.id] = v;
          }
        }
      }
    }
    emit(_current.copyWith(workout: fresh, edits: edits, notes: notes));
  }

  SetExecutionInput _input(WorkoutExercise item, WorkoutSetExecution set, JournalValues v) {
    final performed = v.outcome == WorkoutSetOutcome.performed;
    final planned = item.planned.sets.where((s) => s.id == set.plannedSetId).firstOrNull;
    return SetExecutionInput(
      outcome: v.outcome.name,
      plannedSetId: set.plannedSetId,
      setKind: set.kind ?? planned?.kind ?? 'working',
      reps: performed ? v.reps : null,
      weightKg: performed ? v.weight : null,
      durationSec: performed ? v.seconds : null,
      distanceM: performed ? v.distance : null,
      startedAtMs: set.startedAtMs,
      finishedAtMs: set.finishedAtMs,
    );
  }

  void _saved(Workout w) {
    emit(
      _current.copyWith(
        workout: w,
        edits: {},
        notes: {},
        mode: state.mode == JournalDetailsMode.review ? JournalDetailsMode.share : state.mode,
      ),
    );
    if (state.mode == JournalDetailsMode.share) _loadPersonalBests();
  }

  Future<void> _loadPersonalBests() async {
    final w = state.workout;
    if (w == null || isClosed) return;
    final performed = {
      for (final group in state.groups)
        for (final item in group.exercises)
          if (state.setsFor(item).any((s) => s.outcome == WorkoutSetOutcome.performed)) item.exercise.id,
    };
    var count = 0;
    for (final id in performed) {
      if (isClosed) return;
      final result = await _progressUseCase.execute(id, ProgressPeriod.allTime);
      if (result.getSuccess()?.personalBest?.workoutId == w.id) count++;
    }
    if (!isClosed) emit(_current.copyWith(personalBests: count));
  }

  void openShare() {
    if (!state.showSave && !state.saving) {
      emit(_current.copyWith(mode: JournalDetailsMode.share));
      unawaited(_loadPersonalBests());
    }
  }
}
