enum ApiServices {
  profiles(endpoint: '/api/v1'),
  workouts(endpoint: '/api/v1/workouts'),
  exercises(endpoint: '/api/v1/exercises'),
  auth(endpoint: '/auth');

  const ApiServices({required this.endpoint});

  final String endpoint;
}
