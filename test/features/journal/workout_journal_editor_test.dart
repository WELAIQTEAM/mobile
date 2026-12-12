import 'package:fitai/features/workouts/domain/model/failures/update_workout_set_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_by_id_failure.dart';
import 'package:fitai/uikit/components/exercise/exercise_note_sheet.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_presentation_view_state.dart';
import 'package:flutter/material.dart';
import 'package:fitai/features/journal/details/journal_exercise_log.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_navigator.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/journal/details/workout_journal_details_view_model.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/failures/update_workout_execution_notes_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_execution_notes_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/update_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/correct_skipped_workout_exercise_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends Fake implements WorkoutRepository {
  int reads = 0;
  int calls = 0;
  bool fail = false;
  String? note;
  int reps = 10;
  Workout get workout => Workout(
    templateId: 't',
    id: 'w',
    title: 'Test',
    status: 'finished',
    plan: const [],
    executions: [
      WorkoutExerciseExecution(
        id: 'e',
        notes: note,
        plannedExerciseId: null,
        actualExerciseId: 'a',
        outcome: 'performed',
        sets: [
          WorkoutSetExecution(
            id: 's',
            plannedSetId: null,
            outcome: WorkoutSetOutcome.performed,
            kind: 'working',
            repetitions: reps,
          ),
        ],
      ),
    ],
  );
  @override
  Future<Either<GetWorkoutByIdFailure, Workout>> getById(String id) async {
    reads++;
    return right(workout);
  }

  @override
  Future<Either<UpdateWorkoutExecutionNotesFailure, String>> updateExecutionNotes({
    required String workoutId,
    required String executionId,
    required String? notes,
  }) async {
    calls++;
    if (fail) return left(const UpdateWorkoutExecutionNotesFailure.unknown(ApiError(type: ApiErrorType.timeout)));
    note = notes;
    return right(executionId);
  }

  @override
  Future<Either<UpdateWorkoutSetFailure, String>> updateSet({
    required String workoutId,
    required String setId,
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
    calls++;
    reps = repetitions!;
    return right(setId);
  }
}

class _Nav extends Fake implements WorkoutJournalDetailsNavigator {
  int errors = 0;
  @override
  void showError(DisplayableError error) {
    errors++;
  }
}

class _Progress extends Fake implements LoadExerciseProgressUseCase {}

void main() {
  late _Repo repo;
  late _Nav nav;
  setUp(() {
    repo = _Repo();
    nav = _Nav();
  });
  WorkoutJournalDetailsViewModel editor(JournalDetailsMode mode, {bool empty = false}) {
    final p = WorkoutJournalDetailsInitialParams(workoutId: 'w', mode: mode);
    final w = empty
        ? const Workout(templateId: 't', id: 'w', title: 'Test', status: 'finished', plan: [])
        : repo.workout;
    final vm = WorkoutJournalDetailsViewModel(
      WorkoutJournalDetailsPresentationViewState(workout: w, isLoading: false, mode: mode),
      p,
      nav,
      GetWorkoutByIdUseCase(repo),
      UpdateWorkoutSetUseCase(repo),
      UpdateWorkoutExecutionNotesUseCase(repo),
      CorrectSkippedWorkoutExerciseUseCase(repo),
      _Progress(),
    );
    addTearDown(vm.close);
    return vm;
  }

  test('Completed rows reuse full details and keep history when the schedule date is outside the month', () async {
    final day = DateTime(2024, 12, 10);
    final history = WorkoutHistory(
      templateId: 't',
      id: 'w',
      title: 'Test',
      startedAt: day,
      finishedAt: day,
      exercises: const [],
    );
    final row = HistoryMonth.fromWorkouts(day, [history], [repo.workout]).completed.single;
    final params = WorkoutJournalDetailsInitialParams.fromWorkout(row.workout.plan!);
    final vm = WorkoutJournalDetailsViewModel(
      WorkoutJournalDetailsPresentationViewState.initial(params),
      params,
      nav,
      GetWorkoutByIdUseCase(repo),
      UpdateWorkoutSetUseCase(repo),
      UpdateWorkoutExecutionNotesUseCase(repo),
      CorrectSkippedWorkoutExerciseUseCase(repo),
      _Progress(),
    );
    addTearDown(vm.close);
    vm.onInit();
    expect(vm.state.isLoading, false);
    expect(vm.state.groups, hasLength(1));
    expect(repo.reads, 0);
    final unmatched = HistoryMonth.fromWorkouts(day, [history], []).completed.single;
    expect(unmatched.workout.plan, isNull);
    final fallback = WorkoutJournalDetailsPresentationViewState.initial(
      WorkoutJournalDetailsInitialParams.fromHistory(unmatched.history),
    );
    expect(fallback.history, same(history));
    expect(fallback.copyWith(hasError: true).history, same(history));
  });

  testWidgets('Weight and reps open the keyboard in the set row and update the draft', (tester) async {
    final vm = editor(JournalDetailsMode.history);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StreamBuilder(
            stream: vm.stream,
            builder: (_, snapshot) => JournalExerciseLog(
              state: vm.state,
              item: vm.state.groups.single.exercises.single,
              onChange: vm.changeSet,
            ),
          ),
        ),
      ),
    );
    final fields = find.byType(TextField);
    await tester.tap(fields.first);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.byType(Dialog), findsNothing);
    await tester.enterText(fields.first, '72,5');
    await tester.pump();
    final set = repo.workout.executions.single.sets.single;
    expect(vm.state.values(set).weight, 72.5);
    expect(vm.state.showSave, isTrue);
    await tester.tap(fields.last);
    await tester.enterText(fields.last, '12');
    await tester.pump();
    expect(vm.state.values(set).reps, 12);
    expect(repo.calls, 0);
  });

  test('History keeps changes local, and clears Save after revert or successful save', () async {
    final vm = editor(JournalDetailsMode.history), e = repo.workout.executions.single;
    expect(vm.state.showSave, false);
    vm.changeNote(e, 'new');
    expect(vm.state.showSave, true);
    vm.changeNote(e, '');
    expect(vm.state.showSave, false);
    vm.changeNote(e, 'new');
    expect(repo.calls, 0);
    await vm.save();
    expect(repo.note, 'new');
    expect(vm.state.showSave, false);
    expect(vm.state.mode, JournalDetailsMode.history);
  });
  testWidgets('Cancel preserves the note and Delete returns an empty string', (tester) async {
    String? result = 'initial';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await editJournalNote(context, initial: 'Original', label: 'Superset 1 · A1');
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Draft');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(result, isNull);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete note'));
    await tester.pumpAndSettle();
    expect(result, '');
  });
  test('Deleting an existing note sends an empty string on save', () async {
    repo.note = 'Keep back flat';
    final vm = editor(JournalDetailsMode.history);
    vm.changeNote(repo.workout.executions.single, '');
    expect(repo.note, 'Keep back flat');
    await vm.save();
    expect(repo.note, '');
    expect(vm.state.showSave, false);
  });
  test('Review offers Save immediately and opens sharing without another finish', () async {
    final vm = editor(JournalDetailsMode.review, empty: true);
    expect(vm.state.showSave, true);
    await vm.save();
    expect(vm.state.mode, JournalDetailsMode.share);
    expect(repo.calls, 0);
  });
  test('Partial save retains only unsaved edits and can be retried', () async {
    final vm = editor(JournalDetailsMode.history), e = repo.workout.executions.single;
    vm.changeSet(e.sets.single, (
      outcome: WorkoutSetOutcome.performed,
      weight: null,
      reps: 12,
      seconds: null,
      distance: null,
    ));
    vm.changeNote(e, 'new');
    repo.fail = true;
    await vm.save();
    expect(repo.reps, 12);
    expect(nav.errors, 1);
    expect(vm.state.showSave, true);
    repo.fail = false;
    await vm.save();
    expect(repo.calls, 3);
    expect(vm.state.showSave, false);
  });
}
