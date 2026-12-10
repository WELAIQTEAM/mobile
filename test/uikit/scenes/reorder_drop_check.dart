import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_layout.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_navigator.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_view_model.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_presentation_view_state.dart';
import 'package:fitai/features/workouts/domain/use_cases/reorder_workout_exercises_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'reorder_design_scene.dart';

class _Navigator extends Fake implements WorkoutReorderNavigator {
  DisplayableError? lastError;
  @override
  void showError(DisplayableError error) => lastError = error;
}

class _Reorder extends Fake implements ReorderWorkoutExercisesUseCase {}

Future<void> verifyReorderDrops(WidgetTester tester, {bool split = false}) async {
  await tester.pumpWidget(MaterialApp(home: reorderDesignScene(const {})));
  final initial = tester.widget<WorkoutReorderLayout>(find.byType(WorkoutReorderLayout)).state;
  final navigator = _Navigator();
  final model = WorkoutReorderViewModel(
    initial,
    const WorkoutReorderInitialParams(workoutId: 'session'),
    navigator,
    _Reorder(),
  );
  addTearDown(model.close);
  final groupMoves = <List<int>>[];
  final outlinesAfterCommit = <int>[];
  void inspectCommitFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final canvas = TestRecordingCanvas();
      for (final e in find.byWidgetPredicate((w) => w is CustomPaint && w.child is ReorderableListView).evaluate()) {
        (e.widget as CustomPaint).foregroundPainter!.paint(canvas, e.size!);
      }
      outlinesAfterCommit.add(canvas.invocations.where((c) => c.invocation.memberName == #drawRRect).length);
    });
  }

  await tester.pumpWidget(
    MaterialApp(
      home: BlocBuilder<WorkoutReorderViewModel, WorkoutReorderViewState>(
        bloc: model,
        builder: (_, state) => WorkoutReorderLayout(
          title: 'Workout',
          state: state,
          onBack: () {},
          onSave: model.save,
          onSplit: model.splitSuperset,
          onUndo: model.undoSplit,
          onReorder: (from, to) {
            groupMoves.add([from, to]);
            inspectCommitFrame();
            model.reorder(from, to);
          },
          onMoveWithinSuperset: (g, from, to) {
            inspectCommitFrame();
            model.moveWithinSuperset(g, from, to);
          },
        ),
      ),
    ),
  );
  Future<void> drop(Finder handle, double step, int steps) async {
    final origin = tester.getCenter(handle).dy;
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < steps; i++) {
      await drag.moveBy(Offset(0, step));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    for (var frame = 0; frame < 42; frame++) {
      await tester.pump(const Duration(milliseconds: 8));
      expect(handle, findsOneWidget);
      final offset = tester.getCenter(handle).dy - origin;
      expect(offset * step.sign, greaterThan(20), reason: 'Returned to origin on drop frame $frame ($offset)');
    }
    await tester.pumpAndSettle();
  }

  if (split) {
    final origin = tester.getCenter(find.text('Goblet squat'));
    final bottom = tester.getBottomLeft(find.text('A2')).dy;
    Future<TestGesture> pull() async {
      final drag = await tester.startGesture(origin);
      await tester.pump(const Duration(milliseconds: 600));
      for (var i = 1; i <= 8; i++) {
        await drag.moveTo(Offset(origin.dx, origin.dy + (bottom + 54 - origin.dy) * i / 8));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.text('RELEASE TO SPLIT FROM SUPERSET'), findsOneWidget);
      return drag;
    }

    final canceled = await pull();
    await canceled.cancel();
    await tester.pumpAndSettle();
    expect(model.state.groups, initial.groups);
    final gesture = await pull();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Superset 1 split into 2 exercises'), findsOneWidget);
    expect(model.state.groups[1].single.planned.id, 'deadlift');
    expect(model.state.groups[2].single.planned.id, 'goblet');
    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();
    expect(navigator.lastError?.message, contains('Saving split supersets'));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(model.state.groups[1].map((e) => e.planned.id), ['deadlift', 'goblet']);
    expect(model.state.canSave, isFalse);
    return;
  }
  expect(model.state.canSave, isFalse);
  await drop(find.text('Goblet squat'), -6, 14);
  expect(model.state.groups[1].map((e) => e.planned.id), ['goblet', 'deadlift']);
  expect(model.state.canSave, isTrue);
  await drop(find.text('SUPERSET 1 · 3 ROUNDS'), 6, 13);
  expect(groupMoves, [
    [1, 2],
  ]);
  expect(model.state.groups[2].map((e) => e.planned.id), ['goblet', 'deadlift']);
  expect(model.state.groups.length, initial.groups.length);
  await drop(find.text('Squat hold'), 8, 20);
  expect(groupMoves.last, [1, 2]);
  expect(outlinesAfterCommit, [0, 0, 0]);
}

Widget splitDesignScene(Map<String, ImageProvider> photos) => BlocProvider(
  create: (_) => WorkoutReorderViewModel(
    reorderDesignState(previouslyEdited: true),
    const WorkoutReorderInitialParams(),
    _Navigator(),
    _Reorder(),
  ),
  child: BlocBuilder<WorkoutReorderViewModel, WorkoutReorderViewState>(
    builder: (context, state) {
      final model = context.read<WorkoutReorderViewModel>();
      return reorderDesignScene(
        photos,
        state: state,
        split: model.splitSuperset,
        undo: model.undoSplit,
        onReorder: model.reorder,
        onMoveWithinSuperset: model.moveWithinSuperset,
      );
    },
  ),
);

Future<TestGesture> pullSupersetRow(WidgetTester tester, String badge) async {
  final row = find.text(badge);
  await tester.pumpAndSettle();
  final origin = tester.getCenter(row);
  final drag = await tester.startGesture(origin);
  for (var i = 0; i < 12; i++) {
    await drag.moveBy(const Offset(0, 4));
    await tester.pump(const Duration(milliseconds: 12));
  }
  await tester.pumpAndSettle();
  expect(find.text('RELEASE TO SPLIT FROM SUPERSET'), findsOneWidget);
  return drag;
}

Future<void> verifyRepeatedSplits() async {
  final row = reorderDesignState().groups[1].first;
  final exercises = [
    for (var i = 0; i < 3; i++)
      WorkoutExercise(
        PlannedExercise(
          id: 'row-$i',
          exerciseId: row.exercise.id,
          position: i,
          sets: row.planned.sets,
          supersetId: 'one',
        ),
        row.exercise,
      ),
  ];
  final params = WorkoutReorderInitialParams(exercises: exercises);
  final model = WorkoutReorderViewModel(
    WorkoutReorderPresentationViewState.initial(params),
    params,
    _Navigator(),
    _Reorder(),
  );
  addTearDown(model.close);
  model.splitSuperset(0, 0);
  expect(model.state.groups.first.map((e) => e.planned.id), ['row-1', 'row-2']);
  model.splitSuperset(0, 1);
  model.reorder(2, 0);
  model.undoSplit();
  expect(model.state.groups.last.map((e) => e.planned.id), ['row-1', 'row-2']);
  model.undoSplit();
  expect(model.state.groups.single.map((e) => e.planned.id), ['row-0', 'row-1', 'row-2']);
  expect(model.state.canSave, isFalse);
}
