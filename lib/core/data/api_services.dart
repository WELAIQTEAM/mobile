enum ApiServices {
  profiles(endpoint: '/api/v1'),
  catalog(endpoint: '/api/v1'),
  workouts(endpoint: '/api/v1/workouts'),
  workoutHistory(endpoint: '/api/v1/workout-history'),
  exercises(endpoint: '/api/v1/exercises'),
  progress(endpoint: '/api/v1/progress');

  const ApiServices({required this.endpoint});

  final String endpoint;
}
