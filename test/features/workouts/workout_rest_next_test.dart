import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/workout_page.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/workouts/domain/model/failures/finish_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/log_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/use_cases/finish_workout_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_prompt_choice.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_extra_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_input_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/delete_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/model/failures/delete_workout_failure.dart';
import 'package:fitai/features/workouts/domain/use_cases/prepare_workout_finish_use_case.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_exercise_history_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_history.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_exercise_history_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_previous_exercise_note_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/recall_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/skip_workout_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_execution_notes_use_case.dart';
import 'package:fitai/features/workouts/workout/video/workout_settings_sheet.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';
import 'package:fitai/features/catalog/domain/use_cases/get_catalog_exercises_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_planned_exercise_use_case.dart';
import 'dart:async';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/remove_planned_exercise_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_rest_seconds_use_case.dart';
import 'package:fitai/features/workouts/data/exercise_video_cache.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/resolve_workout_transition_use_case.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

class _Catalog extends Fake implements GetCatalogExercisesUseCase {}

class _Add extends Fake implements AddPlannedExerciseUseCase {}

class _Navigator extends Fake implements WorkoutNavigator {
  final opened = Completer<WorkoutCompletionInitialParams>();
  String? historical;
  final errors = <DisplayableError>[];
  @override
  void showError(DisplayableError error) => errors.add(error);
  WorkoutPromptChoice finishChoice = WorkoutPromptChoice.confirm;
  bool homeOpened = false;
  @override
  void openHome() => homeOpened = true;
  int? unloggedSets;
  @override
  Future<WorkoutPromptChoice?> confirmFinish(int unloggedSets) async {
    this.unloggedSets = unloggedSets;
    return finishChoice;
  }

  @override
  void openCompletion(WorkoutCompletionInitialParams params) {
    opened.complete(params);
  }

  @override
  void openCompletedWorkout(Workout workout, {JournalDetailsMode mode = JournalDetailsMode.history}) {
    historical = workout.id;
  }
}

class _LeaveNavigator extends _Navigator {
  final answer = Completer<WorkoutPromptChoice?>();
  int prompts = 0;
  String? leftWorkout;

  @override
  Future<WorkoutPromptChoice?> confirmLeave(String elapsed, Stream<String> ticks) {
    prompts++;
    return answer.future;
  }

  @override
  void openWorkoutDetails(String workoutId) => leftWorkout = workoutId;
}

class _HistoryMenuNavigator extends _Navigator {
  final openedNotes = <String>[];
  @override
  Future<String?> editExerciseNote(String initial, WorkoutExercise item, String? label) async {
    openedNotes.add(initial);
    return null;
  }

  JournalHistory? initial;
  Future<JournalHistory>? pending;

  @override
  Future<JournalExerciseAction?> showJournalActions(
    WorkoutExercise exercise,
    String? label, {
    required bool hasNote,
    JournalHistory? history,
    Future<JournalHistory>? pendingHistory,
  }) async {
    initial = history;
    pending = pendingHistory;
    return null;
  }
}

class _SettingsNavigator extends _Navigator {
  final initialSound = <bool>[];
  RestDurationInitialParams? restParams;

  @override
  Future<WorkoutSettingsAction?> showSettings(
    int seconds,
    bool soundEnabled,
    void Function(bool) onSoundChanged,
  ) async {
    initialSound.add(soundEnabled);
    onSoundChanged(false);
    return WorkoutSettingsAction.rest;
  }

  @override
  Future<Duration?> chooseRestDuration(RestDurationInitialParams params) async {
    restParams = params;
    return null;
  }
}

class _Remove extends Fake implements RemovePlannedExerciseUseCase {}

class _Update extends Fake implements UpdateRestSecondsUseCase {}

class _Cache extends Fake implements ExerciseVideoCache {
  @override
  void prefetch(String? url) {}
}

void main() {
  test('The active timer advances from the server start even when device time is behind', () {
    final start = DateTime.utc(2040);
    var now = start;
    final state = WorkoutPresentationViewState.initial(WorkoutInitialParams(), now: () => now).copyWith(
      workout: Workout(
        templateId: 't',
        id: 'w',
        title: 'Workout',
        status: 'in_progress',
        plan: const [],
        startedAt: start,
      ),
    );
    expect(state.elapsedLabel(), '0:00');
    now = start.add(const Duration(seconds: 1));
    expect(state.copyWith(seconds: 1).elapsedLabel(), '0:01');
    now = start.add(const Duration(minutes: 2, seconds: 5));
    expect(state.elapsedLabel(), '2:05');
  });

  final exercises = [
    for (final (i, name) in ['Squat', 'Press', 'Cable kickback', 'Abductor'].indexed)
      WorkoutExercise(
        PlannedExercise(
          id: name,
          exerciseId: name,
          position: i,
          supersetId: i >= 2 ? 'pair' : null,
          sets: [
            for (var j = 0; j < 2; j++)
              PlannedSet(id: '$i-$j', position: j, kind: 'working', reps: 15, targetWeightKg: 60),
          ],
        ),
        Exercise(id: name, name: name, measurementType: 'reps', categoryId: 0, muscles: []),
      ),
  ];
  Workout snapshot(int i, int j, {List<int>? recordedCounts}) => Workout(
    templateId: 't',
    id: 'test',
    title: 'Test',
    status: 'in_progress',
    plan: [for (final e in exercises) e.planned],
    exercises: [for (final e in exercises) e.exercise],
    executions: [
      for (var e = 0; e <= i; e++)
        WorkoutExerciseExecution(
          id: '$e',
          plannedExerciseId: exercises[e].planned.id,
          actualExerciseId: exercises[e].planned.exerciseId,
          outcome: 'performed',
          sets: [
            for (var s = 0; s < (recordedCounts?[e] ?? (e < i ? 2 : j)); s++)
              WorkoutSetExecution(
                id: 'log-$e-$s',
                plannedSetId: '$e-$s',
                kind: 'working',
                outcome: WorkoutSetOutcome.performed,
              ),
          ],
        ),
    ],
  );

  WorkoutViewModel resting(
    int i,
    int j, {
    _Navigator? navigator,
    LoadWorkoutExerciseHistoryUseCase? history,
    List<int>? recordedCounts,
    bool resumeFromHome = false,
    _SetRepository? setRepository,
  }) {
    final workout = snapshot(i, j, recordedCounts: recordedCounts);
    final state =
        WorkoutPresentationViewState.initial(
          WorkoutInitialParams(exercises: exercises, workoutId: workout.id),
        ).copyWith(
          workout: workout,
          exerciseIndex: i,
          setIndex: j,
          phase: WorkoutPhase.rest,
          seconds: 20,
          restDuration: 60,
          showsRecordedSet: history == null,
        );
    final repository = setRepository ?? _SetRepository();
    repository.snapshot = workout;
    final vm = WorkoutViewModel(
      resumeFromHome ? WorkoutPresentationViewState.initial(WorkoutInitialParams.fromWorkout(workout)) : state,
      navigator ?? _Navigator(),
      GetWorkoutByIdUseCase(repository),
      const ResolveWorkoutProgressUseCase(),
      const ResolveWorkoutTransitionUseCase(ResolveWorkoutProgressUseCase()),
      _Cache(),
      LoadWorkoutOverviewUseCase(repository),
      _Remove(),
      _Update(),
      _Catalog(),
      _Add(),
      history ?? _FakeLoadWorkoutExerciseHistoryUseCase(),
      LoadPreviousExerciseNoteUseCase(repository),
      _FakeSkipWorkoutExerciseUseCase(),
      _FakeUpdateWorkoutExecutionNotesUseCase(),
      DeleteWorkoutSetUseCase(repository),
      DeleteWorkoutUseCase(repository),
      const PrepareWorkoutFinishUseCase(ResolveWorkoutProgressUseCase()),
      FinishWorkoutUseCase(repository, repository.notifications.add),
    );
    addTearDown(() async {
      if (!vm.isClosed) await vm.close();
    });
    return vm;
  }

  test('Uncheck a restored set once, log it again, and undo using the POST id before GET returns it', () async {
    final repository = _SetRepository();
    final vm = resting(0, 0, recordedCounts: [1], setRepository: repository);
    final sets = ExerciseSetsViewModel(
      ExerciseSetsPresentationViewState.initial('Squat', vm.state),
      vm,
      LogWorkoutSetUseCase(repository),
      const AddExtraWorkoutSetUseCase(),
      const ChangeWorkoutSetInputUseCase(),
      const RecallWorkoutSetUseCase(),
    )..initialize();
    addTearDown(sets.close);
    const plannedId = '0-0';
    await Future.wait([
      sets.removeSet('log-0-0', plannedSetId: plannedId),
      sets.removeSet('log-0-0', plannedSetId: plannedId),
    ]);
    expect(repository.deleted, ['log-0-0']);
    expect(vm.state.listSetOutcomes.containsKey(plannedId), isFalse);
    expect(vm.state.showsRecordedSet, isFalse);
    expect(vm.state.workout!.plan.first.sets.first.id, plannedId);
    sets.changeSetInput(const PlannedWorkoutSetInputTarget('Squat', plannedId), weight: 37, repetitions: 13);
    await sets.logSet(0);
    expect(sets.state.postedExecution('Squat', plannedId)?.id, 'posted-1');
    final posted = sets.state.postedExecution('Squat', plannedId)!;
    expect((posted.weightKg, posted.repetitions), (37, 13));
    await sets.removeSet('posted-1', plannedSetId: plannedId);
    await sets.logSet(0);
    expect(repository.deleted, ['log-0-0', 'posted-1']);
    expect(repository.recorded, [plannedId, plannedId]);
    expect(sets.state.postedExecution('Squat', plannedId)?.id, 'posted-2');
  });

  for (final choice in [true, false, null]) {
    test('List back opens one prompt and handles choice $choice', () async {
      final nav = _LeaveNavigator();
      final vm = resting(0, 0, navigator: nav);
      final back = vm.returnToWorkoutDetails();
      await vm.returnToWorkoutDetails();
      expect(nav.prompts, 1);
      nav.answer.complete(
        choice == null
            ? null
            : choice
            ? WorkoutPromptChoice.confirm
            : WorkoutPromptChoice.cancel,
      );
      await back;
      expect(nav.leftWorkout, choice == true ? 'test' : null);
    });
  }

  test('Resume from Home restores the exercise and set before the first frame', () {
    final vm = resting(1, 1, resumeFromHome: true);
    vm.initialize();
    expect(vm.state.workout?.id, 'test');
    expect(vm.state.exercises.map((e) => e.planned), exercises.map((e) => e.planned));
    expect(vm.state.exerciseIndex, 1);
    expect(vm.state.setNumber, 2);
    expect(vm.state.isBusy, isFalse);
  });

  test('Resume preloads every exercise, list opens from cache, video menu omits history', () async {
    final nav = _HistoryMenuNavigator();
    final history = _FakeLoadWorkoutExerciseHistoryUseCase();
    final vm = resting(0, 0, navigator: nav, history: history, resumeFromHome: true);
    vm.initialize();
    await Future<void>.delayed(Duration.zero);
    expect(history.requests, exercises.map((item) => item.exercise.id));
    for (final (index, item) in exercises.indexed) {
      await vm.showExerciseActions(index);
      expect(nav.initial, vm.state.exerciseHistory[item.exercise.id]);
      expect(nav.initial, isNotNull);
      expect(nav.pending, isNull);
    }
    await vm.showJournalExerciseActions(0, null);
    expect(nav.initial, isNull);
    expect(nav.pending, isNull);
    expect(history.requests.length, exercises.length);
  });
  test('List retries a failed preload once and reuses the result on reopening', () async {
    final id = exercises.first.exercise.id;
    final history = _FakeLoadWorkoutExerciseHistoryUseCase()..failOnceFor = id;
    final nav = _HistoryMenuNavigator();
    final vm = resting(0, 0, navigator: nav, history: history);
    vm.initialize();
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.exerciseHistory.containsKey(id), isFalse);
    await vm.showExerciseActions(0);
    expect(nav.pending, isNotNull);
    await nav.pending;
    await vm.showExerciseActions(0);
    expect(nav.initial, isNotNull);
    expect(nav.pending, isNull);
    expect(history.requests.where((requested) => requested == id), hasLength(2));
  });

  test('History preloads once per exercise and recall changes only the current draft', () async {
    final history = _FakeLoadWorkoutExerciseHistoryUseCase();
    final vm = resting(0, 0, history: history);
    vm.initialize();
    expect(history.requests, exercises.map((e) => e.exercise.id));
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.exerciseHistory.length, exercises.length);
    final id = vm.state.exercises[vm.state.exerciseIndex].planned.id;
    final sets = ExerciseSetsViewModel(
      ExerciseSetsPresentationViewState.initial(id, vm.state),
      vm,
      _Log(),
      const AddExtraWorkoutSetUseCase(),
      const ChangeWorkoutSetInputUseCase(),
      const RecallWorkoutSetUseCase(),
    );
    sets.initialize();
    addTearDown(sets.close);
    final executions = vm.state.workout!.executions;
    final current = vm.state.exercises[vm.state.exerciseIndex].planned.sessionSets[vm.state.setNumber - 1].id;
    expect(sets.state.canRecallSet, isTrue);
    sets.recallSet(
      const WorkoutHistorySet(id: 'past', outcome: WorkoutSetOutcome.performed, weightKg: 62.5, repetitions: 8),
    );
    expect(vm.state.drafts.planned[current]?.weightKg, 62.5);
    expect(vm.state.drafts.planned[current]?.repetitions, 8);
    expect(vm.state.recallVersions.keys, [current]);
    sets.changeSetInput(PlannedWorkoutSetInputTarget(id, current), repetitions: 7);
    sets.recallSet(const WorkoutHistorySet(id: 'skip', outcome: WorkoutSetOutcome.skipped));
    final draft = vm.state.drafts.planned[current]!;
    expect((draft.weightKg, draft.repetitions), (62.5, 7));
    expect(vm.state.recallVersions[current], 1);
    expect(vm.state.workout!.executions, same(executions));
    expect(history.requests.length, exercises.length);
  });

  test('Recall copies time and fractional distance only to an available planned set', () {
    const source = WorkoutHistorySet(
      id: 'past',
      outcome: WorkoutSetOutcome.performed,
      durationSec: 83,
      distanceM: 400.5,
    );
    final workout = snapshot(0, 1);
    final row = workout.plan.first;
    const useCase = RecallWorkoutSetUseCase();
    final recall = useCase.execute(
      workout: workout,
      exerciseId: row.id,
      currentExercise: row,
      currentSetIndex: 1,
      source: source,
    )!;
    expect(recall.target.setId, '0-1');
    expect((recall.draft.durationSec, recall.draft.distanceM), (83, 400.5));
    for (final (id, index) in [(row.id, 0), (row.id, 2), ('Press', 1)]) {
      expect(
        useCase.execute(workout: workout, exerciseId: id, currentExercise: row, currentSetIndex: index, source: source),
        isNull,
      );
    }
  });

  test('Recall is blocked during rest, a pending write and a successful POST before refresh', () async {
    final vm = resting(0, 0, history: _FakeLoadWorkoutExerciseHistoryUseCase());
    const target = PlannedWorkoutSetInputTarget('Squat', '0-0');
    const source = WorkoutHistorySet(id: 'past', outcome: WorkoutSetOutcome.performed, repetitions: 12);
    void recall(FutureResult<Either<LogWorkoutSetFailure, WorkoutSetExecution>> status) {
      final sets = ExerciseSetsViewModel(
        ExerciseSetsPresentationViewState(
          workout: vm.state,
          exerciseId: target.exerciseId,
          logResults: {target.statusKey: status},
        ),
        vm,
        _Log(),
        const AddExtraWorkoutSetUseCase(),
        const ChangeWorkoutSetInputUseCase(),
        const RecallWorkoutSetUseCase(),
      );
      addTearDown(sets.close);
      expect(sets.state.canRecallSet, isFalse);
      sets.recallSet(source);
      expect(vm.state.recallVersions, isEmpty);
    }

    recall(const FutureResult.empty());
    vm.initialize();
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.phase, WorkoutPhase.set);
    expect(vm.state.showsRecordedSet, isFalse);
    recall(const FutureResult.pending());
    recall(
      FutureResult.success(
        right(
          const WorkoutSetExecution(
            id: 'posted',
            plannedSetId: '0-0',
            kind: 'working',
            outcome: WorkoutSetOutcome.performed,
          ),
        ),
      ),
    );
  });

  test('An explicitly cleared note suppresses both planned and previous notes', () {
    final item = WorkoutExercise(
      const PlannedExercise(id: 'row', exerciseId: 'Squat', position: 0, sets: [], notes: 'Plan'),
      exercises.first.exercise,
    );
    expect(item.noteIn(null).text, 'Plan');
    const workout = Workout(
      templateId: 't',
      id: 'w',
      title: 'Test',
      status: 'in_progress',
      plan: [],
      executions: [
        WorkoutExerciseExecution(
          id: 'done',
          plannedExerciseId: 'row',
          actualExerciseId: 'Squat',
          outcome: 'performed',
          sets: [],
          notes: '',
        ),
        WorkoutExerciseExecution(
          id: 'other',
          plannedExerciseId: 'row',
          actualExerciseId: 'Squat',
          outcome: 'performed',
          sets: [],
          notes: 'Other execution',
        ),
      ],
    );
    expect(item.noteIn(workout), (executionId: 'done', text: ''));
  });

  test('Note uses the most recent session and matches the actual exercise after replacement', () async {
    final nav = _HistoryMenuNavigator();
    final history = _FakeLoadWorkoutExerciseHistoryUseCase()
      ..sessions = [
        ExerciseSession('recent', DateTime(2026, 12, 1), 'Recent', const []),
        ExerciseSession('older', DateTime(2026, 11, 1), 'Older', const []),
      ];
    final repository = _SetRepository();
    final vm = resting(0, 1, history: history, navigator: nav, setRepository: repository);
    repository.snapshot = const Workout(
      id: 'recent',
      title: 'Recent',
      templateId: 't',
      status: 'finished',
      plan: [],
      executions: [
        WorkoutExerciseExecution(
          id: 'a',
          plannedExerciseId: 'Squat',
          actualExerciseId: 'Press',
          outcome: 'performed',
          sets: [],
          notes: 'Other',
        ),
        WorkoutExerciseExecution(
          id: 'b',
          plannedExerciseId: 'Other',
          actualExerciseId: 'Squat',
          outcome: 'performed',
          sets: [],
          notes: 'Keep heels down',
        ),
      ],
    );
    await vm.editJournalExerciseNote(0, null);
    expect(nav.openedNotes, ['Keep heels down']);
    expect(repository.readIds, ['recent']);
    repository.failRead = true;
    await vm.editJournalExerciseNote(0, null);
    expect(nav.openedNotes, hasLength(1));
    expect(nav.errors, hasLength(1));
  });

  test('Missing optional history still allows composing a note without a detail request', () async {
    final nav = _HistoryMenuNavigator();
    final repository = _SetRepository();
    final history = _FakeLoadWorkoutExerciseHistoryUseCase()..failOnceFor = 'Squat';
    final vm = resting(0, 1, history: history, navigator: nav, setRepository: repository);
    await vm.editJournalExerciseNote(0, null);
    await vm.editJournalExerciseNote(0, null);
    expect(nav.openedNotes, ['', '']);
    expect(nav.errors, isEmpty);
    expect(repository.reads, 0);
    expect(history.requests, ['Squat', 'Squat']);
  });

  test('Skipping an exercise marks each unlogged set as skipped', () {
    final workout = Workout(
      templateId: 't',
      id: 'test',
      title: 'Test',
      status: 'in_progress',
      plan: [for (final item in exercises) item.planned],
      executions: [
        WorkoutExerciseExecution(
          id: 'skip',
          plannedExerciseId: exercises.first.planned.id,
          actualExerciseId: exercises.first.exercise.id,
          outcome: 'skipped',
          sets: const [],
        ),
      ],
    );
    final state = WorkoutPresentationViewState.initial(
      WorkoutInitialParams(exercises: exercises, workoutId: workout.id),
    ).copyWith(workout: workout);
    expect(state.listSetOutcomes, {'0-0': WorkoutSetOutcome.skipped, '0-1': WorkoutSetOutcome.skipped});
    expect(
      const RecallWorkoutSetUseCase().execute(
        workout: workout,
        exerciseId: workout.plan.first.id,
        currentExercise: workout.plan.first,
        currentSetIndex: 0,
        source: const WorkoutHistorySet(id: 'past', outcome: WorkoutSetOutcome.performed, repetitions: 8),
      ),
      isNull,
    );
  });

  test('Video settings remember sound and open rest for the selected exercise', () async {
    final nav = _SettingsNavigator();
    final vm = resting(1, 0, navigator: nav);
    await vm.showWorkoutSettings();
    expect(nav.restParams?.exerciseName, 'Press');
    expect(vm.state.soundEnabled, false);
    await vm.showWorkoutSettings();
    expect(nav.initialSound, [true, false]);
  });

  for (final (i, j, label, title, nextI, nextJ) in [
    (0, 0, 'Up next · Set 2 of 2', 'Squat', 0, 1),
    (0, 1, 'Up next · Exercise', 'Press', 1, 0),
    (1, 1, 'Up next · Superset 1', 'Cable kickback + Abductor', 2, 0),
  ]) {
    test('Rest previews $label before the recorded set refreshes', () async {
      final vm = resting(i, j);
      expect(vm.restNext?.label, label);
      expect(vm.restNext?.nextRoundNumber, isNull);
      expect(vm.restNext?.title, title);
      await vm.startNextSet();
      expect(vm.state.phase, WorkoutPhase.set);
      expect(vm.state.exerciseIndex, nextI);
      expect(vm.state.setNumber, nextJ + 1);
    });
  }
  test('Resume follows plan order after the first set of a superset', () {
    final vm = resting(2, 0, recordedCounts: [2, 2, 1, 0], resumeFromHome: true);
    vm.initialize();
    expect(vm.state.exerciseIndex, 2);
    expect(vm.state.setNumber, 2);
  });

  for (final recorded in [0, 1]) {
    test('Rest continues the current superset round with $recorded sets in the server snapshot', () async {
      final vm = resting(2, 0, recordedCounts: [2, 2, recorded, 0]);
      expect(vm.nextAfterRest?.exerciseIndex, 3);
      expect(vm.nextAfterRest?.setIndex, 0);
      await vm.startNextSet();
      expect(vm.state.exerciseIndex, 3);
      expect(vm.state.setNumber, 1);
    });
  }

  test('A completed superset wraps back to earlier unfinished exercises', () async {
    final vm = resting(3, 1, recordedCounts: [2, 1, 2, 1]);
    await vm.startNextSet();
    expect(vm.state.exerciseIndex, 1);
    expect(vm.state.setNumber, 2);
  });

  test('Rest after the last member previews and opens the first exercise of the next round', () async {
    final vm = resting(3, 0, recordedCounts: [2, 2, 1, 0]);
    expect(vm.restNext?.label, 'Up next · Superset 1 · round 2');
    expect(vm.restNext?.nextRoundNumber, 2);
    expect(vm.restNext?.title, 'Cable kickback + Abductor');
    expect(vm.restNext?.detail, '60 kg × 15 · 60 kg × 15');
    await vm.startNextSet();
    expect(vm.state.exerciseIndex, 2);
    expect(vm.state.setNumber, 2);
  });

  testWidgets('Active video pages exercises only, resets on re-entry and logs the preserved set', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _SetRepository();
    final vm = resting(0, 1, recordedCounts: [1], resumeFromHome: true, setRepository: repository);
    getIt.registerFactoryParam<WorkoutViewModel, WorkoutInitialParams, dynamic>((_, _) => vm);
    getIt.registerSingleton<ExerciseVideoWarmup>(ExerciseVideoWarmup(_Cache()));
    final models = <String, ExerciseSetsViewModel>{};
    getIt.registerFactoryParam<ExerciseSetsViewModel, String, WorkoutViewModel>(
      (id, workout) => models[id] = ExerciseSetsViewModel(
        ExerciseSetsPresentationViewState.initial(id, workout.state),
        workout,
        LogWorkoutSetUseCase(repository),
        const AddExtraWorkoutSetUseCase(),
        const ChangeWorkoutSetInputUseCase(),
        const RecallWorkoutSetUseCase(),
      ),
    );
    addTearDown(getIt.reset);
    await tester.pumpWidget(MaterialApp(home: WorkoutPage(initialParams: vm.sessionState.params)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder.hitTestable());
      await tester.pumpAndSettle();
    }

    bool technique() => tester.widget<WorkoutVideoModeSelector>(find.byType(WorkoutVideoModeSelector)).technique;
    await tap(find.text('Squat'));
    expect(vm.state.setNumber, 2);
    models['Squat']!.changeSetInput(const PlannedWorkoutSetInputTarget('Squat', '0-1'), weight: 37, repetitions: 13);
    await tester.pumpAndSettle();
    await tap(find.text('Technique'));
    await tap(find.text('Technique tips'));
    expect(find.text('Technique tips are unavailable for this exercise.'), findsOneWidget);
    await tap(find.byTooltip('Collapse to video'));
    expect(technique(), isTrue);
    await tester.flingFrom(const Offset(80, 410), const Offset(260, 0), 900);
    await tester.pumpAndSettle();
    expect(technique(), isTrue);
    expect(vm.state.exerciseIndex, 0);
    await tap(find.byTooltip('Back to exercises'));
    await tap(find.text('Squat'));
    expect(technique(), isFalse);
    expect(find.text('Set 2 · 37 kg × 13'), findsOneWidget);
    await tester.flingFrom(const Offset(350, 410), const Offset(-290, 0), 900);
    await tester.pumpAndSettle();
    expect(vm.state.exerciseIndex, 1);
    expect(find.text('PRESS'), findsOneWidget);
    expect(technique(), isFalse);
    await tap(find.text('Technique'));
    await tester.flingFrom(const Offset(80, 410), const Offset(290, 0), 900);
    await tester.pumpAndSettle();
    expect(vm.state.exerciseIndex, 0);
    expect(technique(), isFalse);
    expect(vm.state.setNumber, 2);
    await tester.tap(find.text('LOG SET'));
    await tester.pump();
    expect(repository.recorded, ['0-1']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('List rest bar extends the countdown and skips to the next round', (tester) async {
    final vm = resting(3, 0, recordedCounts: [2, 2, 1, 0]);
    final models = {
      for (final item in exercises)
        item.planned.id: ExerciseSetsViewModel(
          ExerciseSetsPresentationViewState.initial(item.planned.id, vm.state),
          vm,
          _Log(),
          const AddExtraWorkoutSetUseCase(),
          const ChangeWorkoutSetInputUseCase(),
          const RecallWorkoutSetUseCase(),
        ),
    };
    for (final model in models.values) {
      addTearDown(model.close);
    }
    await tester.pumpWidget(
      MaterialApp(
        home: BlocBuilder<WorkoutViewModel, WorkoutViewState>(
          bloc: vm,
          buildWhen: workoutContentChanged,
          builder: (_, state) => WorkoutListView(
            state: state,
            viewModel: vm,
            onOpenExercise: (_) {},
            setsForExercise: (id) => models[id]!,
          ),
        ),
      ),
    );
    expect(find.text('Rest · round 2 next'), findsOneWidget);
    await tester.tap(find.text('+15s'));
    await tester.pumpAndSettle();
    expect(find.text('0:35'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('+15s'), findsNothing);
    expect(vm.state.phase, WorkoutPhase.set);
    expect(vm.state.setNumber, 2);
  });

  test('Clock changes stay local while workout content changes rebuild the scene', () {
    final state = resting(0, 0).sessionState;
    final tick = state.copyWith(seconds: state.seconds - 1);
    expect(workoutContentChanged(state, tick), isFalse);
    expect(workoutContentChanged(tick, tick.copyWith(seconds: 35, restDuration: 75)), isFalse);
    expect(workoutContentChanged(tick, tick.copyWith(seconds: 0, phase: WorkoutPhase.set)), isTrue);
    expect(workoutContentChanged(tick, tick.copyWith(setIndex: 1)), isTrue);
    expect(workoutContentChanged(tick, tick.copyWith(exerciseIndex: 1)), isTrue);
  });

  test('Adjustments keep elapsed rest and advance at zero', () {
    final vm = resting(0, 0);
    vm.adjustRestTime(15);
    expect(vm.state.seconds, 35);
    expect(vm.state.restDuration, 75);
    for (var i = 0; i < 3; i++) {
      vm.adjustRestTime(-15);
    }
    expect(vm.state.phase, WorkoutPhase.set);
    expect(vm.state.setNumber, 2);
  });
  test(
    'Manual Finish waits for pending writes, finishes the session before opening results',
    () async {
      final nav = _Navigator();
      final repository = _SetRepository();
      final vm = resting(0, 0, navigator: nav, setRepository: repository);
      final write = Completer<void>();
      final tracked = vm.trackSetWrite(write.future);
      final end = vm.finishFromMenu();
      await Future<void>.delayed(Duration.zero);
      expect(nav.opened.isCompleted, isFalse);
      expect(repository.reads, 0);
      await vm.finishFromMenu();
      write.complete();
      await tracked;
      await end;
      expect(repository.reads, 1);
      expect(repository.finishRequests, 1);
      expect(nav.opened.isCompleted, isTrue);
      expect((await nav.opened.future).workout?.status, 'finished');
      expect(vm.state.isBusy, isFalse);
      expect(nav.historical, isNull);
    },
  );
  test('Finish uses the refreshed plan to resume a newly discovered exercise', () async {
    final nav = _Navigator();
    final repository = _SetRepository();
    final vm = resting(3, 1, recordedCounts: [2, 2, 2, 2], setRepository: repository, navigator: nav);
    final old = repository.snapshot;
    repository.snapshot = Workout(
      templateId: old.templateId,
      id: old.id,
      title: old.title,
      status: old.status,
      exercises: old.exercises,
      executions: old.executions,
      plan: [
        ...old.plan,
        const PlannedExercise(
          id: 'new-row',
          exerciseId: 'Press',
          position: 4,
          sets: [PlannedSet(id: 'new-set', position: 0, kind: 'working', reps: 12)],
        ),
      ],
    );
    await vm.finishLoggedWorkout();
    expect(vm.state.exercises[vm.state.exerciseIndex].planned.id, 'new-row');
    expect(vm.state.drafts.planned['new-set']?.repetitions, 12);
    expect(vm.state.showsRecordedSet, isFalse);
    expect(vm.state.isBusy, isFalse);
    expect(nav.unloggedSets, isNull);
    expect(repository.finishRequests, 0);
  });

  test('Retry after a failed read reloads the plan and confirms only the remaining skips', () async {
    final nav = _Navigator();
    final repository = _SetRepository()..failRead = true;
    final vm = resting(1, 1, setRepository: repository, navigator: nav);
    await vm.finishFromMenu();
    expect(nav.errors, hasLength(1));
    expect(vm.state.canRetryFinish, isTrue);
    expect(repository.finishRequests, 0);
    repository.failRead = false;
    await vm.retryFinish();
    expect(repository.reads, 2);
    expect(nav.unloggedSets, 5);
    expect(repository.skippedExercises, ['Cable kickback', 'Abductor']);
    expect(repository.skippedSets, ['1-1']);
    expect(repository.finishRequests, 1);
    expect(repository.notifications, [repository.committed]);
    expect(vm.state.canRetryFinish, isFalse);
  });

  test('Retry recalculates the confirmation when the server rejects outdated skips', () async {
    final nav = _Navigator();
    final repository = _SetRepository()..rejectSkips = true;
    final vm = resting(1, 1, setRepository: repository, navigator: nav);
    await vm.finishFromMenu();
    expect(nav.unloggedSets, 5);
    expect(nav.errors, hasLength(1));
    expect(repository.notifications, isEmpty);
    repository.rejectSkips = false;
    repository.deleted.add('log-1-0');
    await vm.retryFinish();
    expect(nav.unloggedSets, 6);
    expect(repository.skippedExercises, ['Press', 'Cable kickback', 'Abductor']);
    expect(repository.skippedSets, isEmpty);
    expect(repository.notifications, [repository.committed]);
    expect(repository.finishRequests, 2);
  });

  test('Discard from Finish deletes without submitting skips or opening results', () async {
    final nav = _Navigator()..finishChoice = WorkoutPromptChoice.discard;
    final repository = _SetRepository();
    final vm = resting(0, 0, setRepository: repository, navigator: nav);
    await vm.finishFromMenu();
    expect(repository.deletedWorkouts, ['test']);
    expect(repository.finishRequests, 0);
    expect(nav.homeOpened, isTrue);
    expect(nav.opened.isCompleted, isFalse);
  });

  test('After a lost Finish response a retry opens the committed result without another POST', () async {
    final nav = _Navigator();
    final repository = _SetRepository()..loseFinishResponse = true;
    final vm = resting(0, 0, navigator: nav, setRepository: repository);
    await vm.finishFromMenu();
    expect(nav.opened.isCompleted, isFalse);
    expect(vm.state.canRetryFinish, isTrue);
    expect(nav.errors, hasLength(1));
    await vm.retryFinish();
    expect((await nav.opened.future).workout, same(repository.committed));
    expect(repository.notifications, [repository.committed]);
    expect(repository.reads, 2);
    expect(repository.finishRequests, 1);
  });
  test('Keep training keeps the session open with its unlogged sets', () async {
    final nav = _Navigator()..finishChoice = WorkoutPromptChoice.cancel;
    final vm = resting(0, 1, navigator: nav);
    await vm.finishFromMenu();
    expect(nav.unloggedSets, 7);
    expect(nav.opened.isCompleted, isFalse);
    expect(vm.state.isBusy, isFalse);
    expect(vm.state.canRetryFinish, isFalse);
  });

  test('Fully logged list waits for the Finish button even when reopened', () async {
    final nav = _Navigator();
    final vm = resting(3, 1, recordedCounts: [2, 2, 2, 2], navigator: nav, resumeFromHome: true);
    vm.initialize();
    await Future<void>.delayed(Duration.zero);
    expect(nav.opened.isCompleted, isFalse);
    expect(vm.state.phase, WorkoutPhase.set);
    final finish = vm.finishLoggedWorkout();
    await nav.opened.future;
    expect(nav.unloggedSets, isNull);
    await finish;
  });

  testWidgets('The timer opens the previewed set after the configured rest', (tester) async {
    final repo = _SetRepository();
    final vm = resting(0, 0, setRepository: repo);
    final first = exercises.first.planned;
    repo.snapshot = Workout(
      templateId: 't',
      id: 'test',
      title: 'Test',
      status: 'in_progress',
      exercises: [exercises.first.exercise],
      plan: [
        PlannedExercise(
          id: first.id,
          exerciseId: first.exerciseId,
          position: 0,
          sets: first.sets,
          restSeconds: 2,
        ),
      ],
    );
    vm.initialize();
    await tester.pump();
    vm.onSetRecorded(const PlannedWorkoutSetInputTarget('Squat', '0-0'), null);
    await tester.pump();
    expect(vm.state.restDuration, 2);
    final next = vm.nextAfterRest!;
    expect(next.setIndex, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(vm.state.phase, WorkoutPhase.rest);
    expect(vm.state.seconds, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(vm.state.phase, WorkoutPhase.set);
    expect(vm.state.exerciseIndex, next.exerciseIndex);
    expect(vm.state.setNumber, next.setIndex + 1);
    await vm.close();
  });

  test('Manual selection during rest keeps the selected set and its draft when the timer ends', () async {
    final vm = resting(0, 0);
    await vm.selectExercise(1);
    expect(vm.state.phase, WorkoutPhase.rest);
    expect(vm.state.seconds, 20);
    final drafts = vm.state.drafts;
    expect(vm.nextAfterRest?.exerciseIndex, 1);
    expect(vm.nextAfterRest?.setIndex, 0);
    await vm.startNextSet();
    expect(vm.state.phase, WorkoutPhase.set);
    expect(vm.state.exerciseIndex, 1);
    expect(vm.state.setNumber, 1);
    expect(vm.state.drafts, same(drafts));
  });

  test('Undoing a different row does not interrupt the current rest', () async {
    final vm = resting(1, 0, recordedCounts: [2, 1]);
    expect(await vm.removeSetExecution('log-0-0', plannedSetId: '0-0'), isTrue);
    expect(vm.state.phase, WorkoutPhase.rest);
    expect(vm.state.seconds, 20);
    expect(vm.state.showsRecordedSet, isTrue);
    expect(vm.state.exerciseIndex, 1);
    expect(vm.state.listSetOutcomes.containsKey('0-0'), isFalse);
  });

  test('Undo after reaching the end of the list reopens the unmarked row', () async {
    final vm = resting(3, 1, recordedCounts: [2, 2, 2, 2]);
    await vm.startNextSet();
    expect(vm.state.showsRecordedSet, isTrue);
    await vm.removeSetExecution('log-1-1', plannedSetId: '1-1');
    expect(vm.state.phase, WorkoutPhase.set);
    expect(vm.state.showsRecordedSet, isFalse);
    expect(vm.state.exerciseIndex, 1);
    expect(vm.state.setNumber, 2);
    expect(vm.state.restDuration, 0);
  });

  for (final video in [false, true]) {
    test('Last plan refresh in ${video ? "video" : "list"} uses the current completion mode', () async {
      final nav = _Navigator();
      final repo = _SetRepository();
      final vm = resting(3, 1, recordedCounts: [2, 2, 2, 1], navigator: nav, setRepository: repo, resumeFromHome: true);
      vm.initialize();
      if (video) await vm.openExerciseVideo(3);
      repo.snapshot = snapshot(3, 1, recordedCounts: [2, 2, 2, 2]);
      vm.onSetRecorded(const PlannedWorkoutSetInputTarget('Abductor', '3-1'), null);
      await Future<void>.delayed(Duration.zero);
      expect(repo.finishRequests, video ? 1 : 0);
      expect(nav.opened.isCompleted, video);
      expect(nav.errors, isEmpty);
      if (!video) {
        expect(vm.state.phase, WorkoutPhase.set);
        expect(vm.state.showsRecordedSet, isTrue);
        await vm.finishLoggedWorkout();
        expect(repo.finishRequests, 1);
      }
    });
  }

  test('An extra set alone does not trigger automatic completion in video', () async {
    final repo = _SetRepository();
    final vm = resting(3, 1, recordedCounts: [2, 2, 2, 2], setRepository: repo, resumeFromHome: true);
    vm.initialize();
    await vm.openExerciseVideo(3);
    vm.onSetRecorded(const ExtraWorkoutSetInputTarget('Abductor', 0), null);
    await Future<void>.delayed(Duration.zero);
    expect(repo.finishRequests, 0);
    expect(vm.state.phase, WorkoutPhase.set);
  });

  for (final staleFirst in [true, false]) {
    test('Zero rest advances once from the latest concurrent refresh, staleFirst=$staleFirst', () async {
      final repo = _DelayedSetRepository();
      final vm = resting(0, 0, setRepository: repo, resumeFromHome: true);
      vm.initialize();
      vm.onSetRecorded(const PlannedWorkoutSetInputTarget('Squat', '0-0'), null);
      vm.onSetRecorded(const PlannedWorkoutSetInputTarget('Squat', '0-1'), null);
      expect(repo.requests, hasLength(2));
      await vm.startNextSet();
      expect(vm.state.phase, WorkoutPhase.rest);
      if (staleFirst) {
        repo.requests.first.complete(snapshot(0, 0, recordedCounts: [1]));
        await Future<void>.delayed(Duration.zero);
        expect(vm.state.phase, WorkoutPhase.rest);
        expect(vm.state.setNumber, 1);
      }
      repo.requests.last.complete(snapshot(0, 0, recordedCounts: [2]));
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.phase, WorkoutPhase.set);
      expect(vm.state.exerciseIndex, 1);
      expect(vm.state.setNumber, 1);
      if (!staleFirst) {
        repo.requests.first.complete(snapshot(0, 0, recordedCounts: [1]));
        await Future<void>.delayed(Duration.zero);
      }
      expect(vm.state.exerciseIndex, 1);
      expect(vm.state.listSetOutcomes.keys, containsAll(['0-0', '0-1']));
    });
  }

  test('No upcoming exercise remains after the final set', () {
    expect(resting(3, 1).restNext, isNull);
  });
}

class _SetRepository extends Fake implements WorkoutRepository {
  final deleted = <String>[];
  final recorded = <String?>[];
  bool loseFinishResponse = false;
  bool rejectSkips = false;
  int finishRequests = 0;
  Workout? committed;
  late Workout snapshot;
  bool failRead = false;
  final readIds = <String>[];
  int get reads => readIds.length;
  final notifications = <Workout>[];
  final deletedWorkouts = <String>[];
  List<String>? skippedExercises;
  List<String>? skippedSets;

  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id) async {
    readIds.add(id);
    if (failRead) return left(const GetWorkoutByIdFailure.unknown(ApiError(type: ApiErrorType.timeout)));
    return right(deleted.fold<Workout>(committed ?? snapshot, (w, setId) => w.withoutSetExecution(setId)));
  }

  @override
  Future<Either<DeleteWorkoutFailure, Unit>> delete({required String workoutId}) async {
    deletedWorkouts.add(workoutId);
    return right(unit);
  }

  @override
  Future<Either<FinishWorkoutFailure, Workout>> finish({
    required String workoutId,
    required List<String> skippedPlannedExerciseIds,
    required List<String> skippedPlannedSetIds,
  }) async {
    finishRequests++;
    skippedExercises = skippedPlannedExerciseIds;
    skippedSets = skippedPlannedSetIds;
    if (rejectSkips) return left(const FinishWorkoutFailure.unknown(ApiError(type: ApiErrorType.unknown)));
    committed = Workout(templateId: 't', id: workoutId, title: 'Saved', status: 'finished', plan: const []);
    return loseFinishResponse
        ? left(const FinishWorkoutFailure.unknown(ApiError(type: ApiErrorType.timeout)))
        : right(committed!);
  }

  @override
  Future<Either<DeleteWorkoutSetFailure, Unit>> deleteSet({required String workoutId, required String setId}) async {
    expect(workoutId, 'test');
    deleted.add(setId);
    return right(unit);
  }

  @override
  Future<Either<LogWorkoutSetFailure, String>> recordSet({
    required String workoutId,
    required String plannedExerciseId,
    String? actualExerciseId,
    required WorkoutSetOutcome outcome,
    String? plannedSetId,
    required String kind,
    int? repetitions,
    num? weightKg,
    int? durationSec,
    num? distanceM,
    int? startedAtMs,
    int? finishedAtMs,
  }) async {
    recorded.add(plannedSetId);
    return right('posted-${recorded.length}');
  }
}

class _DelayedSetRepository extends _SetRepository {
  final requests = <Completer<Workout>>[];

  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id) async {
    final request = Completer<Workout>();
    requests.add(request);
    return right(await request.future);
  }
}

class _Log extends Fake implements LogWorkoutSetUseCase {}

class _FakeLoadWorkoutExerciseHistoryUseCase extends Fake implements LoadWorkoutExerciseHistoryUseCase {
  final requests = <String>[];
  String? failOnceFor;
  List<ExerciseSession> sessions = const [];
  @override
  Future<Either<LoadWorkoutExerciseHistoryFailure, JournalHistory>> execute(
    String id,
    String currentId,
    DateTime before,
  ) async {
    requests.add(id);
    if (id == failOnceFor) {
      failOnceFor = null;
      return left(const LoadWorkoutExerciseHistoryFailure.unknown(ApiError(type: ApiErrorType.network)));
    }
    return right((sessions: sessions, bestWorkoutId: null));
  }
}

class _FakeSkipWorkoutExerciseUseCase extends Fake implements SkipWorkoutExerciseUseCase {}

class _FakeUpdateWorkoutExecutionNotesUseCase extends Fake implements UpdateWorkoutExecutionNotesUseCase {}
