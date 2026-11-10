enum WorkoutFailureType {
  missingWorkoutId,
  listWorkouts,
  loadWorkout,
  createWorkout,
  loadExercise,
  loadExercises,
  alreadyStarted,
  startWorkout,
  selectExercise,
  recordSet,
  addExercise,
  superset,
  updateSet,
  deleteSet,
  finishWorkout,
  invalidVideoUrl,
  openVideo,
}

class WorkoutFailure {
  const WorkoutFailure(this.type, [this.cause]);

  final WorkoutFailureType type;
  final Object? cause;
}
