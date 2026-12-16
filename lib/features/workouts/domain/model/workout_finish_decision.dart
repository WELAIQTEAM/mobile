import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';

enum WorkoutFinishMode { requireComplete, allowIncomplete }

sealed class WorkoutFinishDecision {
  const WorkoutFinishDecision();
}

final class WorkoutHasRemainingSets extends WorkoutFinishDecision {
  const WorkoutHasRemainingSets(this.resume);

  final WorkoutResumeProgress resume;
}

final class WorkoutNeedsConfirmation extends WorkoutFinishDecision {
  const WorkoutNeedsConfirmation(this.unloggedSetCount, this.plan);

  final int unloggedSetCount;
  final WorkoutReadyToFinish plan;
}

/// The exact skips calculated from the snapshot the user reviewed.
final class WorkoutReadyToFinish extends WorkoutFinishDecision {
  WorkoutReadyToFinish(
    this.workout, {
    List<String> skippedPlannedExerciseIds = const [],
    List<String> skippedPlannedSetIds = const [],
  }) : skippedPlannedExerciseIds = List.unmodifiable(skippedPlannedExerciseIds),
       skippedPlannedSetIds = List.unmodifiable(skippedPlannedSetIds);

  final Workout workout;
  final List<String> skippedPlannedExerciseIds;
  final List<String> skippedPlannedSetIds;
}
