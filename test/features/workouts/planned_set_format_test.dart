import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/presentation/planned_set_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PlannedExercise exercise(List<PlannedSet> sets) =>
      PlannedExercise(id: 'plan', exerciseId: 'squat', position: 0, sets: sets);

  String summary(List<(num, int)> targets, {bool template = false, bool roundsShown = false}) => overviewSetSummary(
    exercise([
      for (final (i, (weight, reps)) in targets.indexed)
        PlannedSet(id: template ? '' : 'set-$i', position: i, kind: 'working', targetWeightKg: weight, reps: reps),
    ]),
    roundsShown: roundsShown,
  );

  group('overviewSetSummary', () {
    test('combines identical targets even when superset rounds are shown', () {
      expect(summary([(72.0, 10), (72, 10), (72, 10)], roundsShown: true), '3 sets · 72\u00a0kg\u00a0×\u00a010');
    });
    test('lists different weights in order with one unit', () {
      expect(summary([(60, 10), (68, 10), (72, 8)]), '60\u00a0kg\u00a0×\u00a010, 68\u00a0×\u00a010, 72\u00a0×\u00a08');
    });
    test('only repeats reps when weight is constant', () {
      expect(summary([(60, 15), (60, 12), (60, 10)]), '60\u00a0kg\u00a0×\u00a015, 12, 10');
    });
    test('uses singular for a single set and preserves fractional weights in templates', () {
      expect(summary([(20, 15)]), '1 set · 20\u00a0kg\u00a0×\u00a015');
      expect(summary([(22.5, 8)], template: true), '1 set · 22.5\u00a0kg\u00a0×\u00a08');
    });
    test('keeps all six targets and permits breaks between sets', () {
      final text = summary([(40, 12), (50, 10), (55, 10), (60, 8), (65, 6), (70, 5)]);
      expect(text.split(', '), [
        for (final target in ['40 kg × 12', '50 × 10', '55 × 10', '60 × 8', '65 × 6', '70 × 5'])
          target.replaceAll(' ', '\u00a0'),
      ]);
    });
    test('ignores warmup sets in a working exercise', () {
      expect(
        overviewSetSummary(
          exercise(const [
            PlannedSet(id: '1', position: 0, kind: 'warmup', reps: 15),
            PlannedSet(id: '2', position: 1, kind: 'working', targetWeightKg: 40, reps: 8),
          ]),
        ),
        '1 set · 40\u00a0kg\u00a0×\u00a08',
      );
    });
    test('preserves empty and timed summaries', () {
      expect(overviewSetSummary(exercise([])), 'No sets planned');
      expect(
        overviewSetSummary(
          exercise(const [
            PlannedSet(id: '1', position: 0, kind: 'working', targetDurationSec: 120),
          ]),
        ),
        '2 min',
      );
    });
  });
}
