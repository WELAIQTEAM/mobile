enum HomeFailureType { profile, workouts }

class HomeFailure {
  const HomeFailure(this.type, [this.cause]);

  final HomeFailureType type;
  final Object? cause;
}
