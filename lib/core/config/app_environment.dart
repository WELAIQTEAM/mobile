enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromName(String name) => switch (name) {
    'dev' || 'development' => AppEnvironment.development,
    'stage' || 'staging' => AppEnvironment.staging,
    'prod' || 'production' => AppEnvironment.production,
    _ => throw FormatException('Unknown APP_ENV: $name'),
  };
}
