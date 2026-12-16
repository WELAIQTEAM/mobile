import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_order_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/edit_workout_order_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements WorkoutRepository {
  final orders = <List<String>>[];
  final responses = <Completer<Either<ReorderWorkoutExercisesFailure, Workout>>>[];

  @override
  Future<Either<ReorderWorkoutExercisesFailure, Workout>> reorderExercises({
    required String workoutId,
    required List<String> plannedExerciseIds,
  }) {
    expect(workoutId, 'session');
    orders.add(plannedExerciseIds);
    final response = Completer<Either<ReorderWorkoutExercisesFailure, Workout>>();
    responses.add(response);
    return response.future;
  }
}

class _Navigator extends Fake implements WorkoutReorderNavigator {
  final errors = <DisplayableError>[];
  final closed = <Workout?>[];
  @override
  void close([Workout? workout]) => closed.add(workout);
  @override
  void showError(DisplayableError error) => errors.add(error);
}

void main() {
  const editor = EditWorkoutOrderUseCase();
  const exercise = Exercise(id: 'same', name: 'Press', measurementType: 'reps', categoryId: 1, muscles: []);
  final rows = [
    for (final (i, group) in <String?>['A', 'A', 'A', null, 'B', 'B'].indexed)
      WorkoutExercise(
        PlannedExercise(id: 'r$i', exerciseId: exercise.id, position: i, sets: const [], supersetId: group),
        exercise,
      ),
  ];
  final template = WorkoutTemplate(
    templateId: 't',
    programId: 'p',
    title: 'Plan',
    exercises: const [exercise],
    plan: [for (final row in rows) row.planned],
  );
  final original = WorkoutOrderDraft.fromExercises(rows);
  WorkoutStartRequest startRequest(WorkoutOrderDraft draft) {
    final decision = editor.prepareSave(draft, workoutId: template.id, template: template) as WorkoutTemplateOrder;
    return WorkoutStartRequest.fromTemplate(decision.template);
  }

  test('Groups are contiguous and draft snapshots do not change with input or later moves', () {
    final source = [rows[0], rows[3], rows[1], rows[2]];
    final draft = WorkoutOrderDraft.fromExercises(source);
    source.clear();
    expect(draft.groups.map((group) => group.length), [1, 1, 2]);
    final moved = editor.moveGroup(draft, 2, 0);
    expect(moved.orderedIds, ['r1', 'r2', 'r0', 'r3']);
    expect(draft.orderedIds, ['r0', 'r3', 'r1', 'r2']);
    expect(() => moved.groups.first.clear(), throwsUnsupportedError);
    expect(() => moved.orderedIds.clear(), throwsUnsupportedError);
    expect(editor.moveGroup(moved, 0, 2).hasChanges, isFalse);
  });

  test('Overview and reorder agree on empty IDs, standalone rows and disconnected groups', () {
    final exercises = [
      for (final (i, id) in <String?>[null, null, '', '', 'pair', 'pair', null, 'pair', 'pair'].indexed)
        WorkoutExercise(
          PlannedExercise(id: 'row-$i', exerciseId: exercise.id, position: i, sets: const [], supersetId: id),
          exercise,
        ),
    ];
    final overview = groupWorkoutExercises(exercises);
    final draft = WorkoutOrderDraft.fromExercises(exercises);
    expect(overview.map((group) => group.start), [0, 1, 2, 3, 4, 6, 7]);
    expect(overview.map((group) => group.exercises), draft.groups);
    expect(draft.groups.map((group) => group.length), [1, 1, 1, 1, 2, 1, 2]);
  });

  test('Invalid drag and split indices are no-ops', () {
    for (final draft in [
      editor.moveGroup(original, -1, 0),
      editor.moveGroup(original, 0, 3),
      editor.moveWithinSuperset(original, -1, 0, 1),
      editor.moveWithinSuperset(original, 0, 1, 3),
      editor.moveWithinSuperset(original, 0, 1, 1),
      editor.split(original, -1, 0),
      editor.split(original, 1, 0),
      editor.split(original, 2, 2),
      editor.undoSplit(original),
    ]) {
      expect(draft, same(original));
    }
    expect(editor.prepareSave(original, workoutId: 'session', template: null), isNull);
  });

  test('Detaching the last member changes the group even when the row order stays the same', () {
    final draft = editor.split(original, 0, 2);
    expect(draft.orderedIds, original.orderedIds);
    expect(draft.hasChanges, isTrue);
    expect(draft.groups.map((group) => group.length), [2, 1, 1, 2]);
    final request = startRequest(draft);
    expect(request.exerciseOrder, isNull);
    expect(request.detached, ['r2']);
    expect(request.dissolved, isEmpty);
    expect(template.hasLocalEdits, isFalse);
  });

  test('Splitting the remaining pair dissolves the entire original superset', () {
    final first = editor.split(original, 0, 0);
    final second = editor.split(first, 0, 1);
    final request = startRequest(second);
    expect(request.dissolved, ['A']);
    expect(request.detached, isEmpty);
    expect(request.exerciseOrder, ['r1', 'r2', 'r0', 'r3', 'r4', 'r5']);
    expect(startRequest(editor.undoSplit(second)).detached, ['r0']);
  });

  test('Undo uses planned IDs and preserves later moves of the group and its remaining members', () {
    final split = editor.split(original, 0, 1);
    final reordered = editor.moveWithinSuperset(split, 0, 0, 1);
    final moved = editor.moveGroup(reordered, 0, 3);
    final restored = editor.undoSplit(moved);
    expect(restored.groups.map((group) => group.length), [1, 2, 3]);
    expect(restored.orderedIds, ['r3', 'r4', 'r5', 'r2', 'r1', 'r0']);
    expect(restored.splits, isEmpty);
    expect(startRequest(restored).detached, isEmpty);
    expect(startRequest(restored).dissolved, isEmpty);
  });

  test('Two undos restore the original grouping after the detached row moves', () {
    final first = editor.split(original, 0, 0);
    final second = editor.split(first, 0, 1);
    final moved = editor.moveGroup(second, 2, 0);
    final once = editor.undoSplit(moved);
    expect(once.groups[1].map((e) => e.planned.id), ['r1', 'r2']);
    final restored = editor.undoSplit(once);
    expect(restored.orderedIds, original.orderedIds);
    expect(restored.groups.map((group) => group.length), [3, 1, 2]);
    expect(restored.hasChanges, isFalse);
  });

  late _Repository repo;
  late _Navigator navigator;
  WorkoutReorderViewModel open() {
    repo = _Repository();
    navigator = _Navigator();
    final params = WorkoutReorderInitialParams(workoutId: 'session', exercises: rows);
    final vm = WorkoutReorderViewModel(
      WorkoutReorderPresentationViewState.initial(params),
      params,
      navigator,
      ReorderWorkoutExercisesUseCase(repo),
      editor,
    );
    addTearDown(vm.close);
    return vm;
  }

  test('Active session requires Undo and allows saving the remaining reorder', () async {
    final vm = open();
    vm.splitSuperset(2, 0);
    expect(vm.state.splitMessage, 'Superset 2 split into 2 exercises');
    await vm.save();
    expect(navigator.errors.single.message, contains('Use Undo'));
    expect(repo.orders, isEmpty);
    expect(navigator.closed, isEmpty);
    vm.undoSplit();
    expect(vm.state.canSave, isFalse);
    vm.moveWithinSuperset(0, 0, 2);
    final save = vm.save();
    expect(vm.state.isSaving, isTrue);
    expect(vm.state.canSave, isFalse);
    vm.onTapClose();
    vm.splitSuperset(0, 0);
    vm.reorder(0, 2);
    await vm.save();
    expect(repo.orders.single, ['r1', 'r2', 'r0', 'r3', 'r4', 'r5']);
    expect(vm.state.groups.first.first.planned.id, 'r1');
    expect(vm.state.splitMessage, isNull);
    expect(navigator.closed, isEmpty);
    const saved = Workout(templateId: 't', id: 'session', title: 'Saved', status: 'in_progress', plan: []);
    repo.responses.single.complete(right(saved));
    await save;
    expect(navigator.closed, [saved]);
    expect(vm.state.isSaving, isFalse);
  });

  test('Cancelled save stays editable without a message and a retry sends the same row IDs', () async {
    final vm = open()..reorder(1, 0);
    final save = vm.save();
    repo.responses.single.complete(
      left(const ReorderWorkoutExercisesFailure.unknown(ApiError(type: ApiErrorType.cancelled))),
    );
    await save;
    expect(vm.state.canSave, isTrue);
    expect(navigator.errors, isEmpty);
    final retry = vm.save();
    repo.responses.last.complete(
      left(const ReorderWorkoutExercisesFailure.unknown(ApiError(type: ApiErrorType.timeout))),
    );
    await retry;
    expect(repo.orders, hasLength(2));
    expect(repo.orders.first, repo.orders.last);
    expect(navigator.errors, hasLength(1));
    expect(navigator.closed, isEmpty);
    expect(vm.state.canSave, isTrue);
  });
}
