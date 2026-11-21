class ExerciseProgressInitialParams {
  const ExerciseProgressInitialParams({this.exerciseId = '', this.exerciseName = ''});

  final String exerciseId;
  final String exerciseName;

  static ExerciseProgressInitialParams fromRouteExtra(Object? extra) =>
      extra is ExerciseProgressInitialParams ? extra : const ExerciseProgressInitialParams();
}
