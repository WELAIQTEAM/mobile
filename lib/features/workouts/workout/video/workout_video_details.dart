import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/presentation/workout_exercise_group.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

extension WorkoutVideoDetails on WorkoutViewState {
  ({String caption, String summary, String logLabel, List<VideoExerciseChip> chips}) videoDetails(
    WorkoutExerciseGroup? group,
  ) {
    final number = group?.number;
    final unit = number == null ? 'Set' : 'Round';
    String target(PlannedSet? set) {
      if (set == null) return '';
      final input = drafts.forSet(set);
      return videoSetTarget(
        set,
        duration: input.durationSec,
        distance: input.distanceM,
        weight: input.weightKg,
        reps: input.repetitions,
      );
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
          final chip = videoExerciseChip(number, i, item.exercise.name, value, current);
          if (current) logLabel = 'LOG ${chip.badge}';
          chips.add(chip);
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

String videoSetTarget(PlannedSet? set, {num? duration, num? distance, num? weight, int? reps}) {
  if (set == null) return '';
  if ((duration ?? set.targetDurationSec) case final seconds?) return '$seconds s';
  if ((distance ?? set.targetDistanceM) case final meters?) return '${historyNumber(meters)} m';
  weight ??= set.targetWeightKg;
  reps ??= set.reps;
  final kg = weight == null || weight == 0 ? '' : '${historyNumber(weight)} kg';
  if (reps == null) return kg;
  return kg.isEmpty ? '$reps reps' : '$kg × $reps';
}

VideoExerciseChip videoExerciseChip(int number, int index, String name, String value, bool current) {
  final shortName = switch (name.toLowerCase()) {
    'romanian deadlift' => 'RDL',
    'goblet squat' => 'Goblet',
    _ => name,
  };
  return (
    badge: '${supersetLetter(number)}${index + 1}',
    label: [shortName, if (value.isNotEmpty) value].join(' '),
    current: current,
  );
}
