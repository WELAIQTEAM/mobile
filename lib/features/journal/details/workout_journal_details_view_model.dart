import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_navigator.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_inputs.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/use_cases/correct_skipped_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_execution_notes_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_set_use_case.dart';
import 'package:fitai/features/workouts/presentation/correct_skipped_workout_exercise_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/get_workout_by_id_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/update_workout_execution_notes_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/update_workout_set_failure_displayable_error.dart';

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
    safeCall(_navigator)?.showError(error);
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
    if (!v.changes(s)) edits.remove(s.id);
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
    final draft = _current;
    final workout = draft.workout!;
    if (draft.edits.isEmpty && draft.notes.isEmpty) {
      _saved(workout);
      return;
    }

    // Read before each attempt so retrying a partially saved draft uses current set IDs.
    final fresh = await _readForSave(workout.id);
    if (fresh == null) return;
    final server = draft.copyWith(workout: fresh, edits: const {}, notes: const {});
    for (final item in server.groups.expand((group) => group.exercises)) {
      if (!await _saveExercise(draft, server, item)) {
        await _refreshDraft();
        return;
      }
    }
    _historyChanged?.call();
    final saved = await _readForSave(workout.id);
    if (saved != null) safeCall(this)?._saved(saved);
  }

  Future<Workout?> _readForSave(String id) async {
    final result = await safeCall(
      _getWorkoutUseCase,
    )?.execute(id).doOn(fail: (failure) => showError(failure.displayableError()));
    return safeCall(result)?.getSuccess();
  }

  Future<bool> _saveExercise(
    WorkoutJournalDetailsPresentationViewState draft,
    WorkoutJournalDetailsPresentationViewState server,
    WorkoutExercise item,
  ) async {
    final workoutId = server.workout!.id;
    final execution = server.executionFor(item);
    final sets = server.setsFor(item);
    final edited = sets.where((set) => draft.editFor(set) != null).toList();
    final note = draft.notes[execution.id];

    if (edited.isNotEmpty && execution.outcome == 'skipped' && execution.sets.isEmpty) {
      final result = await safeCall(_correctSkippedUseCase)
          ?.execute(
            workoutId: workoutId,
            executionId: execution.id,
            actualExerciseId: item.exercise.id,
            notes: note ?? execution.notes,
            sets: [for (final set in sets) _input(item, set, draft.values(set))],
          )
          .doOn(fail: (failure) => showError(failure.displayableError()));
      return safeCall(result)?.isSuccess == true;
    }

    // Save performed sets first so an exercise retains its last performed set during editing.
    edited.sort((a, b) => draft.values(a).outcome.index.compareTo(draft.values(b).outcome.index));
    for (final set in edited) {
      final values = draft.values(set);
      if (!values.changes(set)) continue;
      final input = _input(item, set, values);
      final result = await safeCall(_updateSetUseCase)
          ?.execute(
            workoutId: workoutId,
            setId: set.id,
            outcome: values.outcome,
            kind: input.setKind!,
            plannedSetId: set.plannedSetId,
            repetitions: input.reps,
            weightKg: input.weightKg,
            durationSec: input.durationSec,
            distanceM: input.distanceM,
            startedAtMs: set.startedAtMs,
            finishedAtMs: set.finishedAtMs,
          )
          .doOn(fail: (failure) => showError(failure.displayableError()));
      if (safeCall(result)?.isSuccess != true) return false;
    }

    if (note == null || note == (execution.notes ?? '')) return true;
    final result = await safeCall(_updateNotesUseCase)
        ?.execute(
          workoutId: workoutId,
          executionId: execution.id,
          notes: note,
        )
        .doOn(fail: (failure) => showError(failure.displayableError()));
    return safeCall(result)?.isSuccess == true;
  }

  Future<void> _refreshDraft() async {
    _historyChanged?.call();
    final result = await safeCall(_getWorkoutUseCase)?.execute(_params.workoutId);
    final fresh = safeCall(result)?.getSuccess();
    if (fresh != null) safeEmit(_current.rebaseEditsOn(fresh));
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
    final w = safeCall(state)?.workout;
    if (w == null) return;
    final performed = {
      for (final group in state.groups)
        for (final item in group.exercises)
          if (state.setsFor(item).any((s) => s.outcome == WorkoutSetOutcome.performed)) item.exercise.id,
    };
    var count = 0;
    for (final id in performed) {
      final result = await safeCall(_progressUseCase)?.execute(id, ProgressPeriod.allTime);
      if (result == null) return;
      if (result.getSuccess()?.personalBest?.workoutId == w.id) count++;
    }
    safeEmit(_current.copyWith(personalBests: count));
  }

  void openShare() {
    if (!state.showSave && !state.saving) {
      emit(_current.copyWith(mode: JournalDetailsMode.share));
      unawaited(_loadPersonalBests());
    }
  }
}
