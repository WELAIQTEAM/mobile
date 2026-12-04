import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProgressSet set(String id, int workout, int position) => ProgressSet(
    id: id,
    workoutId: '$workout',
    workoutTitle: 'Legs',
    workoutStartedAtMs: workout,
    exercisePosition: 0,
    setPosition: position,
    kind: 'working',
    weightKg: 72,
    reps: 10,
  );
  test('History merges pages into ordered sessions', () {
    final state = ExerciseProgressPresentationViewState(
      exerciseName: 'Romanian deadlift',
      hasMore: true,
      setsStatus: const FutureResult.success(null),
      sets: [set('b', 2, 1), set('older', 1, 0), set('a', 2, 0)],
    );
    expect(state.sessions.map((g) => g.map((s) => s.id).toList()), [
      ['a', 'b'],
      ['older'],
    ]);
  });
  test('Paging extends history on the left and preserves the full weight scale', () {
    const details = ExerciseProgressDetails(
      exercise: ExerciseProgress(
        id: 'legs',
        name: 'Legs',
        metric: ProgressMetric(type: 'weight', unit: 'kg'),
        chart: [
          ProgressPoint(workoutId: '1', atMs: 1, value: 55),
          ProgressPoint(workoutId: '2', atMs: 2, value: 85),
          ProgressPoint(workoutId: '3', atMs: 3, value: 72),
        ],
      ),
      workoutCount: 3,
    );
    final first = ExerciseProgressPresentationViewState(
      exerciseName: 'Legs',
      details: details,
      hasMore: true,
      sets: [set('c', 3, 0), set('b', 2, 1)],
      setsStatus: const FutureResult.success(null),
    );
    final next = first.copyWith(hasMore: false, sets: [...first.sets, set('a', 2, 0), set('old', 1, 0)]);
    expect(first.series!.points.map((p) => p.value), [85, 72]);
    expect(next.series!.points.map((p) => p.value), [55, 85, 72]);
    expect(first.series!.minimum, next.series!.minimum);
    expect(first.series!.maximum, next.series!.maximum);
    expect(first.series!.points.last.valueLabel, '72 kg × 10');
    expect(next.sessions[1].map((s) => s.id), ['a', 'b']);
  });
}
