import 'dart:async';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const exercise = WorkoutExercise(
    PlannedExercise(
      id: 'plan',
      exerciseId: 'exercise',
      position: 1,
      supersetId: 'group',
      sets: [PlannedSet(id: 'set', position: 1, kind: 'working', minReps: 12)],
    ),
    Exercise(id: 'exercise', name: 'Cable kickback', categoryId: 1, muscles: [], measurementType: 'reps'),
  );

  testWidgets('Exercise menu returns the selected action or dismisses without a selection', (tester) async {
    final results = <WorkoutExerciseAction?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: IconButton(
              icon: const Icon(Icons.more_horiz),
              onPressed: () async {
                results.add(await showWorkoutExerciseActions(context: context, exercise: exercise, supersetNumber: 2));
              },
            ),
          ),
        ),
      ),
    );
    for (final action in [...workoutExerciseSheetActions, null]) {
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      expect(find.text('SUPERSET 2 · 12 REPS'), findsOneWidget);
      if (action == null) {
        await tester.tapAt(const Offset(8, 8));
      } else {
        await tester.tap(find.text(action.label));
      }
      await tester.pumpAndSettle();
      expect(results.last, action?.value);
      expect(find.text('CABLE KICKBACK'), findsNothing);
    }
    expect(results.length, 4);
  });
  testWidgets('List hides empty and skipped sessions, then renders prefetched results if the sheet is open', (
    tester,
  ) async {
    final empty = ExerciseSession('empty', DateTime(2026, 11, 21), 'Empty', []);
    final skipped = ExerciseSession('skipped', DateTime(2026, 11, 20), 'Skipped', const [
      WorkoutHistorySet(id: 's', outcome: WorkoutSetOutcome.skipped),
    ]);
    final mixed = ExerciseSession('logged', DateTime(2026, 11, 13), 'Logged', const [
      WorkoutHistorySet(id: '1', outcome: WorkoutSetOutcome.skipped),
      WorkoutHistorySet(id: '2', outcome: WorkoutSetOutcome.performed, repetitions: 12),
    ]);
    final pending = Completer<JournalHistory>();
    JournalExerciseAction? action;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                action = await showJournalExerciseSheet(
                  context,
                  exercise,
                  null,
                  hasNote: false,
                  history: (sessions: [empty, skipped], bestWorkoutId: null),
                  pendingHistory: pending.future,
                );
              },
              child: const Text('Menu'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('LAST TIME'), findsNothing);
    expect(find.text('See all sessions'), findsNothing);
    expect(find.text('Add note'), findsOneWidget);
    pending.complete((sessions: [empty, skipped, mixed], bestWorkoutId: 'logged'));
    await tester.pumpAndSettle();
    expect(find.text('LAST TIME · FRI, 13 NOV'), findsOneWidget);
    expect(find.text('Set 2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Set 1'), findsNothing);
    await tester.tap(find.text('See all sessions'));
    await tester.pumpAndSettle();
    expect(find.text('ALL SESSIONS · 1'), findsOneWidget);
    expect(find.text('Logged'), findsOneWidget);
    expect(find.text('Empty'), findsNothing);
    expect(find.text('Skipped'), findsNothing);
    await tester.tap(find.text('See progress chart in Progress'));
    await tester.pumpAndSettle();
    expect(action, JournalExerciseAction.progress);
  });

  testWidgets('Video exercise menu returns only its three actions and recognises an existing note', (tester) async {
    JournalExerciseAction? selected;
    var hasNote = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: IconButton(
              icon: const Icon(Icons.more_horiz),
              onPressed: () async {
                selected = await showJournalExerciseSheet(context, exercise, 'Superset 2 · B1', hasNote: hasNote);
              },
            ),
          ),
        ),
      ),
    );
    for (final (label, action) in [
      ('Add note', JournalExerciseAction.note),
      ('Edit note', JournalExerciseAction.note),
      ('Skip exercise', JournalExerciseAction.skip),
      ('Delete exercise', JournalExerciseAction.delete),
    ]) {
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      expect(find.text('See all sessions'), findsNothing);
      expect(find.text('Replace exercise'), findsNothing);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(selected, action);
      expect(find.byType(JournalExerciseSheet), findsNothing);
      hasNote = true;
    }
  });
}
