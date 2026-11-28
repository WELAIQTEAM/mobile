import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

extension WorkoutVideoDetails on WorkoutViewState {
  ({String caption, String summary, String logLabel, List<VideoExerciseChip> chips}) get videoDetails {
    final group = groupWorkoutExercises(
      exercises,
    ).where((g) => exerciseIndex >= g.start && exerciseIndex < g.start + g.exercises.length).firstOrNull;
    final number = group?.number;
    final unit = number == null ? 'Set' : 'Round';
    String target(PlannedSet? set) {
      if (set == null) return '';
      final input = setInputs[set.id];
      final recalled = recalledMetrics[set.id];
      if ((recalled?.durationSec ?? set.targetDurationSec) case final seconds?) return '$seconds s';
      if ((recalled?.distanceM ?? set.targetDistanceM) case final meters?) return '$meters m';
      final weight = recalled?.weightKg ?? input?.weight ?? set.targetWeightKg?.round();
      final reps = input?.repetitions ?? set.minReps ?? set.maxReps;
      final kg = weight == null || weight == 0 ? '' : '$weight kg';
      if (reps == null) return kg;
      return kg.isEmpty ? '$reps reps' : '$kg × $reps';
    }

    final chips = <VideoExerciseChip>[];
    var currentTarget = '';
    var logLabel = 'LOG SET';
    if (group != null) {
      for (final (i, item) in group.exercises.indexed) {
        final sets = item.planned.sessionSets;
        final value = target(sets.elementAtOrNull(setNumber - 1));
        final current = group.start + i == exerciseIndex;
        if (current) currentTarget = value;
        if (number != null) {
          final badge = '${supersetLetter(number)}${i + 1}';
          if (current) logLabel = 'LOG $badge';
          final shortName = switch (item.exercise.name.toLowerCase()) {
            'romanian deadlift' => 'RDL',
            'goblet squat' => 'Goblet',
            _ => item.exercise.name,
          };
          chips.add((
            badge: badge,
            label: [shortName, if (value.isNotEmpty) value].join(' '),
            current: current,
          ));
        }
      }
    }
    return (
      caption: [if (number != null) 'Superset $number', '$unit $setNumber of $totalSets'].join(' · '),
      summary: ['$unit $setNumber', if (currentTarget.isNotEmpty) currentTarget].join(' · '),
      logLabel: logLabel,
      chips: chips,
    );
  }
}
