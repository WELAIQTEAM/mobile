import 'package:fitai/features/workouts/domain/model/workout_progress.dart';

enum WorkoutSessionMode { list, video }

sealed class WorkoutTransition {
  WorkoutResumeProgress? get next;
}

final class WorkoutAdvanceToSet implements WorkoutTransition {
  const WorkoutAdvanceToSet(this.next);

  @override
  final WorkoutResumeProgress next;
}

/// The user selected an exercise during rest. Keep its position and draft.
final class WorkoutContinueSelection implements WorkoutTransition {
  const WorkoutContinueSelection(this.next);

  @override
  final WorkoutResumeProgress? next;
}

enum WorkoutPlanEnd implements WorkoutTransition {
  waitForFinish,
  finishAutomatically;

  @override
  WorkoutResumeProgress? get next => null;
}
