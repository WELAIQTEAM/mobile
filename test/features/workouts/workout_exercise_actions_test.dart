import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Exercise menu returns the selected action or dismisses without a selection', (tester) async {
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
}
