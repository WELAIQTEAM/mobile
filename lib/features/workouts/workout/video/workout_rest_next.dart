import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

class WorkoutRestNext {
  const WorkoutRestNext(this.label, this.title, this.detail, this.images, {this.nextRoundNumber});
  final String label, title, detail;
  final List<String?> images;
  final int? nextRoundNumber;

  static WorkoutRestNext? from(WorkoutViewState state, WorkoutResumeProgress? next) {
    if (next == null) return null;
    final index = next.exerciseIndex;
    final item = state.exercises.elementAtOrNull(index);
    if (item == null) return null;
    final group = groupWorkoutExercises(
      state.exercises,
    ).firstWhere((g) => index >= g.start && index < g.start + g.exercises.length);
    final enteringGroup =
        group.number != null &&
        (state.exerciseIndex < group.start || state.exerciseIndex >= group.start + group.exercises.length);
    String target(int i, int setIndex) {
      final set = state.exercises[i].planned.sessionSets.elementAtOrNull(setIndex);
      if (set == null) return '';
      final input = state.drafts.planned[set.id];
      final weight = input?.weightKg ?? (i == index ? next.weightKg : set.targetWeightKg);
      final reps = input?.repetitions ?? (i == index ? next.repetitions : set.reps);
      if ((input?.durationSec ?? set.targetDurationSec) case final sec?) return '$sec s';
      if ((input?.distanceM ?? set.targetDistanceM) case final metres?) return '${historyNumber(metres)} m';
      if (reps == null || reps == 0) return '';
      return weight == null || weight == 0 ? '$reps reps' : '${historyNumber(weight)} kg × $reps';
    }

    final nextRound = group.number != null && !enteringGroup && index == group.start && next.setIndex > 0;
    if (enteringGroup || nextRound) {
      final counts = group.exercises.map((e) => e.planned.sessionSets.length).toSet();
      return WorkoutRestNext(
        'Up next · Superset ${group.number}${nextRound ? ' · round ${next.setIndex + 1}' : ''}',
        group.exercises.map((e) => e.exercise.name).join(' + '),
        [
          if (!nextRound && counts.length == 1 && counts.first > 0)
            '${counts.first} ${counts.first == 1 ? 'round' : 'rounds'}',
          for (final (i, _) in group.exercises.indexed) target(group.start + i, next.setIndex),
        ].where((s) => s.isNotEmpty).join(' · '),
        [for (final e in group.exercises) e.exercise.imageUrl],
        nextRoundNumber: nextRound ? next.setIndex + 1 : null,
      );
    }
    final setLabel = 'Set ${next.setIndex + 1} of ${item.planned.sessionSets.length}';
    final same = index == state.exerciseIndex;
    return WorkoutRestNext(
      same ? 'Up next · $setLabel' : 'Up next · Exercise',
      item.exercise.name,
      [
        if (!same && item.planned.sessionSets.isNotEmpty) setLabel,
        target(index, next.setIndex),
      ].where((s) => s.isNotEmpty).join(' · '),
      [item.exercise.imageUrl],
    );
  }
}
