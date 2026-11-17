sealed class WorkoutSetInputTarget {
  const WorkoutSetInputTarget();
  String get statusKey;
}

class PlannedWorkoutSetInputTarget extends WorkoutSetInputTarget {
  const PlannedWorkoutSetInputTarget(this.exerciseId, this.setId);

  final String exerciseId;
  final String setId;
  @override
  String get statusKey => 'planned:$exerciseId:$setId';
}

class ExtraWorkoutSetInputTarget extends WorkoutSetInputTarget {
  const ExtraWorkoutSetInputTarget(this.exerciseId, this.setId);

  final String exerciseId;
  final int setId;
  @override
  String get statusKey => 'extra:$exerciseId:$setId';
}
