import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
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
  test('History merges pages into ordered sessions and waits for a complete rep count', () {
    final state = ExerciseProgressPresentationViewState(
      exerciseName: 'Romanian deadlift',
      period: ProgressPeriod.month,
      hasMore: true,
      setsStatus: const FutureResult.success(null),
      sets: [set('b', 2, 1), set('older', 1, 0), set('a', 2, 0)],
    );
    expect(state.sessions.map((g) => g.map((s) => s.id).toList()), [
      ['a', 'b'],
      ['older'],
    ]);
    expect(state.totalReps, isNull);
    expect(state.copyWith(historyReps: 150).totalReps, 150);
    expect(state.copyWith(hasMore: false).totalReps, 30);
  });
}
