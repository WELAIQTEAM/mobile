enum ApiServices {
  profiles(endpoint: '/api/v1'),
  catalog(endpoint: '/api/v1'),
  workouts(endpoint: '/api/v1/workouts'),
  exercises(endpoint: '/api/v1/exercises');

  const ApiServices({required this.endpoint});

  final String endpoint;
}
