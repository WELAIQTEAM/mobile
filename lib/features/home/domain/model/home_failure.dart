enum HomeFailureType { profile, workouts, createWorkout }

class HomeFailure {
  const HomeFailure(this.type, [this.cause]);

  final HomeFailureType type;
  final Object? cause;
}
